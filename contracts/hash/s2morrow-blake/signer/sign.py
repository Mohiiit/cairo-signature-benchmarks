"""Ephemeral signer for the 128s blake_hash,sparse_addr s2morrow Cairo verifier."""
import hashlib
import hmac
import json
import os
from pathlib import Path
import struct
import sys

PROFILE = "s2morrow-sphincs-blake2s-128s-sparse"
FIELD = 2**251 + 17*2**192 + 1


def swap_words(data):
    """Convert BE serialized u32s to BLAKE2s LE words (and vice versa)."""
    assert len(data) % 4 == 0
    return b"".join(data[i:i+4][::-1] for i in range(0, len(data), 4))


def address(layer, tree, kind, keypair=0, height=0, index=0, wots=0):
    return struct.pack("<8I", layer, tree >> 32, tree & 0xffffffff, kind, keypair, height, index, wots)


def indices(randomizer, pk, message):
    # seed, R and pk are in little-endian bytes corresponding to Cairo u32s.
    # message is the canonical big-endian transaction hash on the wire.
    seed = hashlib.blake2s(randomizer + pk + swap_words(message)).digest()
    digest = swap_words(hashlib.blake2s(randomizer + pk[:16] + seed + bytes(4)).digest())[:30]
    m = int.from_bytes(digest[:21], "little")
    return ([m >> (12*i) & 4095 for i in range(14)],
            int.from_bytes(digest[21:28], "big") & ((1<<54)-1),
            int.from_bytes(digest[28:30], "big") & 511)


def wots_lengths(node):
    digits = [int(nibble, 16) for nibble in swap_words(node).hex()]
    checksum = sum(15-x for x in digits)
    return digits + [checksum >> 8, (checksum >> 4) & 15, checksum & 15]


class Trees:
    def __init__(self, pk_seed, sk_seed=None):
        self.base = hashlib.blake2s(pk_seed + bytes(48))
        self.sk_seed = sk_seed

    def thash(self, addr, *nodes):
        h = self.base.copy()
        data = addr + b"".join(nodes)
        h.update(data + bytes(-len(data) % 64))
        return h.digest()[:16]

    def secret(self, addr):
        # s2morrow ships verification; signer-only choice, distinct PRF addresses.
        return hashlib.blake2s(addr, key=self.sk_seed, person=b"S2Mprf01").digest()[:16]

    def wots_chain(self, start, length, node, layer, tree, leaf, chain):
        prefix = address(layer, tree, 0, leaf)[:28]
        for step in range(start, start + length):
            node = self.thash(prefix + struct.pack("<I", (chain << 8) + step), node)
        return node

    def wots_leaf(self, layer, tree, leaf, lengths):
        public = []
        signature = []
        for chain in range(35):
            node = self.secret(address(layer, tree, 5, leaf, wots=chain << 8))
            stop = lengths[chain] if lengths is not None else 15
            part = self.wots_chain(0, stop, node, layer, tree, leaf, chain)
            public.append(self.wots_chain(stop, 15-stop, part, layer, tree, leaf, chain))
            if lengths is not None:
                signature.append(part)
        return self.thash(address(layer, tree, 1, leaf), *public), signature

    def reduce(self, level, chosen, height, addr_at):
        path = []
        for h in range(1, height + 1):
            if chosen is not None:
                path.append(level[chosen ^ 1])
                chosen >>= 1
            level = [self.thash(addr_at(h, i//2), level[i], level[i+1])
                     for i in range(0, len(level), 2)]
        return level[0], path

    def xmss(self, layer, tree, chosen=None, node=None):
        lengths = None if node is None else wots_lengths(node)
        leaves = []
        signature = []
        for i in range(512):
            leaf, parts = self.wots_leaf(layer, tree, i, lengths if i == chosen else None)
            leaves.append(leaf)
            if i == chosen:
                signature = parts
        root, path = self.reduce(leaves, chosen, 9, lambda h, i: address(layer, tree, 2, height=h, index=i))
        return root, signature + path

    def fors(self, tree, leaf, locations):
        signature, roots = [], []
        for k, selected in enumerate(locations):
            leaves = []
            offset = k << 12
            for i in range(4096):
                sk = self.secret(address(0, tree, 6, leaf, index=offset + i))
                leaves.append(self.thash(address(0, tree, 3, leaf, index=offset+i), sk))
                if i == selected:
                    signature.append(sk)
            root, path = self.reduce(leaves, selected, 12, lambda h, i: address(0, tree, 3, leaf, h, (offset>>h)+i))
            roots.append(root)
            signature.extend(path)
        return self.thash(address(0, tree, 4, leaf), *roots), signature


def keygen():
    sk_seed, sk_prf, pk_seed = (os.urandom(16) for _ in range(3))
    root, _ = Trees(pk_seed, sk_seed).xmss(6, 0)
    return sk_seed + sk_prf + pk_seed + root


def sign(key, message):
    pk = key[32:]
    r = hashlib.blake2s(os.urandom(32)+message, key=key[16:32], person=b"S2Mrand1").digest()[:16]
    locations, tree, leaf = indices(r, pk, message)
    trees = Trees(pk[:16], key[:16])
    node, sig = trees.fors(tree, leaf, locations)
    for layer in range(7):
        node, parts = trees.xmss(layer, tree, leaf, node)
        sig.extend(parts)
        tree, leaf = tree >> 9, tree & 511
    assert hmac.compare_digest(node, pk[16:])
    return swap_words(r + b"".join(sig))


def verify(pk_wire, sig_wire, msg):
    if (len(pk_wire), len(sig_wire), len(msg)) != (32, 7856, 32):
        return False
    pk, sig = swap_words(pk_wire), swap_words(sig_wire)
    r = sig[:16]
    chunks = iter(sig[i:i+16] for i in range(16, len(sig), 16))
    locations, tree, leaf = indices(r, pk, msg)
    trees = Trees(pk[:16])
    roots = []
    for k, idx in enumerate(locations):
        idx += k << 12
        node = trees.thash(address(0, tree, 3, leaf, index=idx), next(chunks))
        for h in range(1, 13):
            other = next(chunks)
            addr = address(0, tree, 3, leaf, h, idx >> 1)
            node = trees.thash(addr, other, node) if idx & 1 else trees.thash(addr, node, other)
            idx >>= 1
        roots.append(node)
    node = trees.thash(address(0, tree, 4, leaf), *roots)
    for layer in range(7):
        wots = []
        for chain, length in enumerate(wots_lengths(node)):
            wots.append(trees.wots_chain(length, 15-length, next(chunks), layer, tree, leaf, chain))
        node = trees.thash(address(layer, tree, 1, leaf), *wots)
        idx = leaf
        for h in range(1, 10):
            other = next(chunks)
            addr = address(layer, tree, 2, height=h, index=idx >> 1)
            node = trees.thash(addr, other, node) if idx & 1 else trees.thash(addr, node, other)
            idx >>= 1
        tree, leaf = tree >> 9, tree & 511
    assert next(chunks, None) is None
    return hmac.compare_digest(node, pk[16:])


def pack(data):
    return [hex(int.from_bytes(data[i:i+31], "little")) for i in range(0, len(data), 31)]


def main():
    mode, action, location, *args = sys.argv[1:]
    if mode not in {"slhb", "slhb128s", "128", PROFILE} or action not in {"keygen", "sign"}:
        raise SystemExit("use slhb keygen DIR or slhb sign DIR HASH")
    path = Path(location)
    os.umask(0o077)
    path.mkdir(exist_ok=True, mode=0o700)
    keypath = path / "sk.bin" if path.is_dir() else path
    if not keypath.exists() and action == "keygen":
        from tempfile import NamedTemporaryFile
        with NamedTemporaryFile(dir=path, delete=False) as f:
            temp = Path(f.name)
            try:
                f.write(keygen())
                f.flush()
                os.fsync(f.fileno())
                try:
                    os.link(temp, keypath)
                except FileExistsError:
                    pass
            finally:
                temp.unlink(missing_ok=True)
    key = keypath.read_bytes()
    assert len(key) == 64
    pk = swap_words(key[32:])
    if action == "keygen" and not args:
        print(json.dumps(pack(pk)))
    elif action == "sign" and len(args) == 1:
        value = int(args[0], 0)
        if not 0 <= value < FIELD:
            raise ValueError("transaction hash outside the Stark field")
        msg = value.to_bytes(32, "big")
        sig = sign(key, msg)
        if not verify(pk, sig, msg):
            raise ValueError("local signature verification failed")
        print(json.dumps(pack(pk) + pack(sig)))
    else:
        raise SystemExit("unexpected arguments")


if __name__ == "__main__":
    main()
