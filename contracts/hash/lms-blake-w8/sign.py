"""Experimental LMS-inspired BLAKE2s-256 H10/W8. Single durable directory per key."""
import argparse
import fcntl
import json
import os
import secrets
from hashlib import blake2s
from pathlib import Path
from struct import pack

N = 1024
FIELD = 2**251 + 17 * 2**192 + 1
SCHEME = 0xb8e2010a


def u32(x):
    return x.to_bytes(4, 'big') # internal durable counter only


def word(x):
    return x.to_bytes(32, 'little')


def digest(data):
    return blake2s(data, person=b'LMSb2w8A').digest()


def halves(data):
    assert len(data) % 16 == 0
    return [int.from_bytes(data[i:i + 16], 'little') for i in range(0, len(data), 16)]


class Lms:
    def __init__(self, master, identifier):
        assert len(master) == 32 and len(identifier) == 16
        self.master, self.identifier = master, identifier

    def addr(self, node, domain, i=0, j=0):
        return self.identifier + pack('<IIII', node, domain, i, j)

    def parent(self, r, left, right):
        return digest(self.addr(r, 0x8383) + left + right)

    def lmots(self, q, lengths):
        assert len(lengths) == 34
        parts = []
        for i, length in enumerate(lengths):
            prefix = self.addr(q, 0x8484, i)[:28]
            value = digest(self.addr(q, 0x8585, i) + self.master)
            for j in range(length):
                value = digest(prefix + pack('<I', j) + value)
            parts.append(value)
        return b''.join(parts)

    def leaf(self, q):
        ends = self.lmots(q, [255] * 34)
        public = digest(self.addr(q, 0x8080) + ends)
        return digest(self.addr(N + q, 0x8282) + public)

    def public(self, root):
        return [SCHEME, *halves(self.identifier + root)]

    def sign(self, q, root, message, path):
        c = secrets.token_bytes(32)
        msg = digest(self.addr(q, 0x8181) + c + message)
        digits = [(b >> s) & 255 for b in msg for s in range(0, -1, -8)]
        checksum = sum(255 - d for d in digits)
        digits += [(checksum >> s) & 255 for s in range(8, -1, -8)]
        return [q, *halves(c + self.lmots(q, digits) + path)]


def instance(scheme, material):
    if scheme != 'blms8':
        raise ValueError('unknown suite')
    return Lms(material[:32], material[32:])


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


def generate(scheme, directory):
    directory.mkdir(mode=0o700, exist_ok=False)
    material = secrets.token_bytes(48)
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
        if len(tree) != 2 * N * 32 or len(material) != (48):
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
    parser.add_argument('scheme', choices=['blms8'])
    parser.add_argument('op', choices=['keygen', 'sign'])
    parser.add_argument('path', type=Path)
    parser.add_argument('message', nargs='?', type=lambda v: int(v, 0))
    args = parser.parse_args()
    if (args.op == 'sign') != (args.message is not None):
        parser.error('sign requires a hash and keygen takes none')
    result = (generate(args.scheme, args.path) if args.op == 'keygen'
              else sign(args.scheme, args.path, args.message))
    print(json.dumps([hex(v) for v in result]))
