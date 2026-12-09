"""Disposable RFC 8391 / RFC 8554 signer for a single local, durable directory per key."""
import argparse
import fcntl
import json
import os
import secrets
from hashlib import sha256
from pathlib import Path
from struct import pack

HEIGHT = 10
N = 1 << HEIGHT
FIELD = 2**251 + 17 * 2**192 + 1


def u32(x):
    return x.to_bytes(4, 'big')


def word(x):
    return x.to_bytes(32, 'big')


def digest(data):
    return sha256(data).digest()


def halves(data):
    assert len(data) % 16 == 0
    return [int.from_bytes(data[i:i + 16], 'big') for i in range(0, len(data), 16)]


def prf(seed, value):
    return digest(word(3) + seed + word(value))


def xor(a, b):
    return word(int.from_bytes(a, 'big') ^ int.from_bytes(b, 'big'))


class Xmss:
    def __init__(self, master, randomizer, seed):
        self.master = master
        self.randomizer = randomizer
        self.seed = seed
        self.prf_prefix = word(3) + seed + bytes(12)

    def pair(self, typ, leaf, height, index, left, right):
        prefix = self.prf_prefix + pack('>IIII', typ, leaf, height, index)
        key = digest(prefix + u32(0))
        lmask = digest(prefix + u32(1))
        rmask = digest(prefix + u32(2))
        return digest(word(1) + key + xor(left, lmask) + xor(right, rmask))

    def parent(self, r, left, right):
        level = r.bit_length() - 1
        return self.pair(2, 0, HEIGHT - 1 - level, r - (1 << level), left, right)

    def wots(self, q, lengths):
        seed = prf(self.master, q)
        elements = []
        for i, length in enumerate(lengths):
            value = prf(seed, i)
            prefix = self.prf_prefix + pack('>III', 0, q, i)
            for j in range(length):
                addr = prefix + u32(j)
                key = digest(addr + u32(0))
                mask = digest(addr + u32(1))
                value = digest(word(0) + key + xor(value, mask))
            elements.append(value)
        return elements

    def leaf(self, q):
        nodes = self.wots(q, [15] * 67)
        height = 0
        while len(nodes) > 1:
            layer = [self.pair(1, q, height, i // 2, nodes[i], nodes[i + 1])
                     for i in range(0, len(nodes) - 1, 2)]
            if len(nodes) % 2:
                layer.append(nodes[-1])
            nodes = layer
            height += 1
        return nodes[0]

    def public(self, root):
        return [1, *halves(root + self.seed)]

    def sign(self, q, root, message, path):
        r = prf(self.randomizer, q)
        msg = digest(word(2) + r + root + word(q) + message)
        digits = [int(n, 16) for n in msg.hex()]
        digits += [int(n, 16) for n in f'{sum(15 - d for d in digits):03x}']
        signature = r + b''.join(self.wots(q, digits)) + path
        return [q, *halves(signature)]


class Lms:
    def __init__(self, master, identifier):
        self.master = master
        self.identifier = identifier

    def parent(self, r, left, right):
        return digest(self.identifier + u32(r) + b'\x83\x83' + left + right)

    def lmots(self, q, lengths):
        parts = []
        for i, length in enumerate(lengths):
            addr = self.identifier + pack('>IH', q, i)
            value = digest(addr + b'\xff' + self.master)
            for j in range(length):
                value = digest(addr + bytes([j]) + value)
            parts.append(value)
        return b''.join(parts)

    def leaf(self, q):
        ends = self.lmots(q, [255] * 34)
        public = digest(self.identifier + u32(q) + b'\x80\x80' + ends)
        return digest(self.identifier + u32(N + q) + b'\x82\x82' + public)

    def public(self, root):
        return [6, 4, *halves(self.identifier + root)]

    def sign(self, q, root, message, path):
        c = secrets.token_bytes(32)
        msg = digest(self.identifier + u32(q) + b'\x81\x81' + c + message)
        digits = msg + sum(255 - d for d in msg).to_bytes(2, 'big')
        return [q, 4, *halves(c + self.lmots(q, digits)), 6, *halves(path)]


def save(path, data):
    with path.open('xb') as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


def flush_directory(path):
    fd = os.open(path, os.O_RDONLY | os.O_DIRECTORY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def instance(scheme, material):
    return (Xmss(material[:32], material[32:64], material[64:]) if scheme == 'xmss'
            else Lms(material[:32], material[32:]))


def generate(scheme, directory):
    directory.mkdir(mode=0o700, exist_ok=False)
    material = secrets.token_bytes(96 if scheme == 'xmss' else 48)
    key = instance(scheme, material)
    nodes = [bytes(32)] * (2 * N)
    for q in range(N):
        nodes[N + q] = key.leaf(q)
    for r in range(N - 1, 0, -1):
        nodes[r] = key.parent(r, nodes[2 * r], nodes[2 * r + 1])
    save(directory / 'tree', b''.join(nodes))
    save(directory / 'next', u32(0))
    save(directory / 'key', scheme.encode() + b'\n' + material)
    flush_directory(directory)
    flush_directory(directory.parent)
    return key.public(nodes[1])


def reserve(directory):
    # Lock the stable key inode, not the atomically replaced counter.
    raw = (directory / 'next').read_bytes()
    if len(raw) != 4:
        raise ValueError('corrupt index')
    q = int.from_bytes(raw, 'big')
    if q >= N:
        raise ValueError('key exhausted')
    tmp = directory / ('next-' + secrets.token_hex(8))
    save(tmp, u32(q + 1))
    os.replace(tmp, directory / 'next')
    flush_directory(directory)
    return q


def sign(scheme, directory, value):
    if not 0 <= value < FIELD:
        raise ValueError('invalid Stark field element')
    with (directory / 'key').open('rb') as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        if handle.readline().strip().decode() != scheme:
            raise ValueError('wrong scheme')
        material = handle.read()
        tree = (directory / 'tree').read_bytes()
        if len(tree) != 2 * N * 32 or len(material) != (96 if scheme == 'xmss' else 48):
            raise ValueError('corrupt key material')
        q = reserve(directory)
    key = instance(scheme, material)
    root = tree[32:64]
    r = N + q
    path = []
    while r > 1:
        sibling = r ^ 1
        path.append(tree[32 * sibling:32 * (sibling + 1)])
        r //= 2
    return key.public(root) + key.sign(q, root, word(value), b''.join(path))


if __name__ == '__main__':
    os.umask(0o077)
    parser = argparse.ArgumentParser()
    parser.add_argument('scheme', choices=['xmss', 'lms'])
    parser.add_argument('op', choices=['keygen', 'sign'])
    parser.add_argument('path', type=Path)
    parser.add_argument('message', nargs='?', type=lambda v: int(v, 0))
    args = parser.parse_args()
    if (args.op == 'sign') != (args.message is not None):
        parser.error('sign requires a hash and keygen takes none')
    result = (generate(args.scheme, args.path) if args.op == 'keygen'
              else sign(args.scheme, args.path, args.message))
    print(json.dumps([hex(v) for v in result]))
