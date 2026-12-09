"""CLI for the isolated two-scheme benchmark. Never writes seeds to stdout."""
from pathlib import Path
import json
import os
import secrets
import sys
from research import Key, poseidon, shake


def little(data):
    return int.from_bytes(data, 'little')


def public_words(pk):
    assert len(pk) == 32
    return [little(pk[:16]), little(pk[16:])]


def pack_signature(sig):
    if len(sig) != 7740:
        raise ValueError('expected a 7740-byte signature')
    # Extract the 3 four-byte big-endian counters. All other values are 16-byte nodes.
    nodes = bytearray(sig[:4240])
    counters = bytearray()
    at = 4240
    for height in (8, 8, 10):
        counters.extend(sig[at:at+4])
        end = at + 4 + 16 * (64 + height)
        nodes.extend(sig[at+4:end])
        at = end
    assert len(nodes) == 483 * 16 and at == len(sig)
    # A pair of nodes uses 31 bytes in one felt and a byte in the group header.
    words = []
    for start in range(0, 241, 31):
        group = [nodes[32*i:32*i+32] for i in range(start, min(241, start+31))]
        words.append(little(bytes(pair[16] for pair in group)))
        words.extend(little(pair[:16]+pair[17:]) for pair in group)
    words.append(little(nodes[-16:] + counters))
    assert len(words) == 250
    return words


def load_key(scheme, seed, cached=None):
    return Key(seed, {'lean-poseidon':poseidon, 'lean-shake256':shake}[scheme], cached)


def signed_words(scheme, key, digest):
    if not 0 <= digest < 2**251 + 17*2**192 + 1:
        raise ValueError('expected a Stark field element')
    msg = digest.to_bytes(32, 'big')
    sig = key.sign(msg)
    return public_words(key.public_key) + pack_signature(sig)


def main():
    os.umask(0o077)
    scheme, action, filename, *args = sys.argv[1:]
    path = Path(filename)
    if action == 'keygen' and not args:
        seed = secrets.token_bytes(32)
        key = load_key(scheme, seed)
        with path.open('xb') as stream:
            stream.write(scheme.encode('ascii') + b'\n' + seed + b''.join(key.top))
        out = public_words(key.public_key)
    elif action == 'sign' and len(args) == 1:
        label, secret = path.read_bytes().split(b'\n', 1)
        seed, cached = secret[:32], secret[32:]
        if label != scheme.encode('ascii') or len(seed) != 32:
            raise ValueError('key mismatch')
        out = signed_words(scheme, load_key(scheme, seed, cached), int(args[0], 0))
    else:
        raise ValueError('use SCHEME keygen FILE or SCHEME sign FILE 0xHASH')
    print(json.dumps([hex(w) for w in out]))


if __name__ == '__main__':
    main()
