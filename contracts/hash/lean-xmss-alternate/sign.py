#!/usr/bin/env python3
"""Disposable single-host test signer. Every attempt reserves a new leaf durably before use."""
import argparse
import fcntl
import hashlib
import json
import os
import stat
from pathlib import Path

from hashes import HASHES, poseidon_message_prefix, poseidon

FIRST, LAST = 0, 15
PRIME = (1 << 251) + 17 * (1 << 192) + 1
LOW_BITS = ((1 << 128) - 1) // 3


def le(value, size=16):
    return value.to_bytes(size, 'little')


def addr(kind, lo, hi=0, step=0):
    return le(lo, 4) + le(hi, 3) + bytes([kind + step * 32]) + bytes(8)


def split_words(data):
    assert len(data) % 16 == 0
    return [int.from_bytes(data[i:i + 16], 'little') for i in range(0, len(data), 16)]


def digits(data):
    value = int.from_bytes(data, 'little')
    return [(value >> (2 * i)) & 3 for i in range(64)]


def chain(digest, pp, leaf, i, start, end, value):
    for step in range(start, end):
        value = digest(pp + addr(1, leaf, step=step) + value + le(i))[:16]
    return value


class PrunedTree:
    """The protocol 5 tree construction parameterized by a 256-bit hash."""
    def __init__(self, key, digest):
        self.digest = digest
        self.seed = digest(b'leanXMSS' + key)
        self.pp = digest(bytes(16) + addr(5, 0) + self.seed + le(FIRST, 4) + le(LAST, 4))[:16]
        live = []
        for leaf in range(LAST + 1):
            tips = [chain(digest, self.pp, leaf, i, 0, 3, sk) for i, sk in enumerate(self.secrets(leaf))]
            live.append(digest(self.pp + addr(2, leaf) + b''.join(tips))[:16])
        self.levels = [live]
        for level in range(1, 33):
            below = self.levels[-1]
            if len(below) == 1:
                below.append(digest(self.pp + addr(6, 1, level - 1) + self.seed)[:16])
            self.levels.append([digest(self.pp + addr(3, j // 2, level) + below[j] + below[j+1])[:16]
                                for j in range(0, len(below), 2)])
        self.public_key = self.levels[-1][0] + self.pp

    def secrets(self, leaf):
        pairs = [self.digest(self.pp + addr(0, leaf, j) + self.seed) for j in range(32)]
        return [pair[start:start+16] for pair in pairs for start in (0, 16)]

    def sign(self, message, leaf):
        if not FIRST <= leaf <= LAST:
            raise ValueError('Pruned leaf range exhausted')
        first = self.digest(self.pp + addr(7, leaf) + self.seed + message)[:16]
        base = int.from_bytes(first, 'little')
        prefix = self.pp + addr(12, leaf) + message
        candidate = poseidon_message_prefix(prefix) if self.digest is poseidon else None
        for trial in range(1 << 32):
            r = (base + trial) & ((1 << 128)-1)
            value = candidate(r) if candidate else int.from_bytes(self.digest(prefix + le(r))[:16], 'little')
            if (value & LOW_BITS).bit_count() + 2 * ((value >> 1) & LOW_BITS).bit_count() == 133:
                break
        else:
            raise ValueError('No target-sum codeword')
        randomizer = le(r)
        out = self.digest(prefix + randomizer)[:16]
        if int.from_bytes(out,'little')!=value:
            raise ValueError('Prefix cache mismatch')
        code = digits(out)
        sig = [chain(self.digest, self.pp, leaf, i, 0, code[i], sk) for i, sk in enumerate(self.secrets(leaf))]
        path = [self.levels[level][(leaf >> level) ^ 1] for level in range(32)]
        return le(leaf, 4) + randomizer + b''.join(sig + path)


def expand(scheme,seed):
    return PrunedTree(seed,HASHES[scheme])


def verify(digest,pk,message,signature):
    if len(signature)!=1556 or len(pk)!=32 or len(message)!=32:
        return False
    root, pp = pk[:16], pk[16:]
    leaf = int.from_bytes(signature[:4], 'little')
    code = digits(digest(pp + addr(12, leaf) + message + signature[4:20])[:16])
    if sum(code) != 133:
        return False
    opened = [signature[i:i+16] for i in range(20, len(signature), 16)]
    tips = [chain(digest, pp, leaf, i, pos, 3, opened[i]) for i, pos in enumerate(code)]
    node = digest(pp + addr(2, leaf) + b''.join(tips))[:16]
    for level, sibling in enumerate(opened[64:], 1):
        values = sibling + node if leaf & 1 else node + sibling
        leaf >>= 1
        node = digest(pp + addr(3, leaf, level) + values)[:16]
    return node == root


def emit(words):
    print(json.dumps([hex(v) for v in words]))


def create_key(path, scheme):
    seed = os.urandom(32)
    tree = expand(scheme, seed)
    record = json.dumps(dict(version=1, scheme=scheme, seed=seed.hex(), public=tree.public_key.hex()))
    # A new key file must never replace an existing reservation log.
    with os.fdopen(os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'wb') as out:
        out.write(record.encode() + b'\n')
        out.flush()
        os.fsync(out.fileno())
    emit(split_words(tree.public_key))


def reserve(path, scheme):
    fd = os.open(path, os.O_RDWR | os.O_APPEND | os.O_NOFOLLOW)
    with os.fdopen(fd, 'r+b', buffering=0) as state:
        fcntl.flock(fd, fcntl.LOCK_EX)
        st = os.fstat(fd)
        if not stat.S_ISREG(st.st_mode) or st.st_mode & 0o077 or st.st_nlink != 1:
            raise ValueError('Expected a private regular key file')
        raw = state.read()
        if not raw.endswith(b'\n'):
            raise ValueError('Partial reservation record. Retire this key')
        header, *rows = raw.splitlines()
        data = json.loads(header)
        if data['scheme'] != scheme or data['version'] != 1:
            raise ValueError('Wrong key type')
        if rows != [str(i).encode() for i in range(len(rows))]:
            raise ValueError('Reservation log damaged')
        leaf = len(rows)
        if leaf > LAST:
            raise ValueError('No leaves left. Generate a new key')
        row = str(leaf).encode() + b'\n'
        if state.write(row) != len(row):
            raise OSError('Incomplete reservation')
        os.fsync(fd)
    return data, leaf


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('scheme', choices=sorted(HASHES))
    parser.add_argument('action', choices=['keygen','sign'])
    parser.add_argument('key', type=Path)
    parser.add_argument('hash', nargs='?')
    args = parser.parse_args()
    if args.action == 'keygen':
        create_key(args.key, args.scheme)
        return
    value = int(args.hash, 0)
    if not 0 <= value < PRIME:
        raise ValueError('Not a Starknet field element')
    data, leaf = reserve(args.key, args.scheme)
    tree = expand(args.scheme, bytes.fromhex(data['seed']))
    if tree.public_key.hex() != data['public']:
        raise ValueError('Public key mismatch')
    message = value.to_bytes(32, 'big')
    sig = tree.sign(message, leaf)
    if len(sig) != 1556 or sig[:4] != le(leaf,4):
        raise ValueError('Unexpected signature')
    if not verify(HASHES[args.scheme],tree.public_key,message,sig):
        raise ValueError('Verification failed')
    from codec import pack
    emit(pack(split_words(tree.public_key) + [leaf] + split_words(sig[4:])))


if __name__ == '__main__':
    main()
