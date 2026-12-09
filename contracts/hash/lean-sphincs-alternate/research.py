"""Research hash substitutions in the leanSPHINCS 0.22.0 format. No standard security claims."""
from hashlib import shake_256
from struct import pack
from poseidon_py.c_bindings import hades_permutation

HEIGHTS = (8, 8, 10)
TAG = b"leanSPHINCS"
P = 2**251 + 17*2**192 + 1
IV = int.from_bytes(b"MADARA_LSP_POS_V1","big") << 32


def poseidon(data):
    # The 32-bit input length distinguishes trailing zeros and partial/odd blocks.
    if not (0 < len(data) < 2**32):
        raise ValueError('invalid hash input length')
    a,b,c = 0, 0, IV+len(data)
    for i in range(0,len(data),32):
        x=int.from_bytes(data[i:i+16],'little')
        y=int.from_bytes(data[i+16:i+32],'little')
        a,b,c=hades_permutation([(a+x)%P,(b+y)%P,c])
    return a.to_bytes(32,'little')[:16]+b.to_bytes(32,'little')[:16]


def shake(data):
    return shake_256(data).digest(32)


def word(x):
    return x.to_bytes(4, 'big')


def digits(d):
    return [(b >> offset) & 3 for b in d for offset in (6, 4, 2, 0)]


def indices(H, pk, r, msg):
    z = r + pk + msg
    digest = H(z + word(0)) + H(z + word(1))
    md = int.from_bytes(digest[:30], 'big')
    leaves = [(md >> (230 - 10 * i)) & 1023 for i in range(24)]
    return int.from_bytes(digest[30:34], 'big') & 0x3ffffff, leaves


def reduce_tree(level, target, parent):
    siblings = []
    height = 0
    while len(level) > 1:
        siblings.append(level[target ^ 1])
        target //= 2
        height += 1
        level = [parent(height, j // 2, level[j] + level[j+1])
                 for j in range(0, len(level), 2)]
    return level[0], b''.join(siblings)


class Key:
    def __init__(self, seed, H, cached=None):
        if len(seed) != 32:
            raise ValueError("seed size")
        self.H = H
        self.seed = seed
        self.pk_seed = H(TAG + seed + b'\x00')[:16]
        self.prf = H(TAG + seed + b'\x01')
        if cached is not None and len(cached) != 1024*16:
            raise ValueError("cache size")
        self.top = self.leaves(2, 0) if cached is None else [cached[i:i+16] for i in range(0,len(cached),16)]
        root, _ = self.path(2, 0, self.top, 0)
        self.public_key = self.pk_seed + root

    def prefix(self, layer, tree):
        return self.pk_seed + pack('>IIQ', layer, 0, tree)

    def wots(self, prefix, leaf, stops):
        out = []
        chain = prefix + pack('>II', 0, leaf)
        secret = prefix + pack('>II', 5, leaf)
        for i, stop in enumerate(stops):
            node = self.H(secret + pack('>II', i, 0) + self.seed)[:16]
            for j in range(stop):
                node = self.H(chain + pack('>II', i, j) + node)[:16]
            out.append(node)
        return b''.join(out)

    def leaves(self, layer, tree):
        prefix = self.prefix(layer, tree)
        return [self.H(prefix + pack('>IIII', 1, leaf, 0, 0)
                       + self.wots(prefix, leaf, [3] * 64))[:16]
                for leaf in range(1 << HEIGHTS[layer])]

    def path(self, layer, tree, leaves, target):
        prefix = self.prefix(layer, tree) + pack('>II', 2, 0)
        def parent(height, index, pair):
            return self.H(prefix + pack('>II', height, index) + pair)[:16]
        return reduce_tree(leaves, target, parent)

    def forest(self, tree, leaf, selected):
        prefix = self.prefix(0, tree)
        nodes = prefix + pack('>II', 3, leaf)
        prf = prefix + pack('>III', 6, leaf, 0)
        roots, openings = [], []
        for c, pick in enumerate(selected):
            def parent(height, index, message):
                address = pack('>II', height, (c << (10-height)) + index)
                return self.H(nodes + address + message)[:16]
            secrets = [self.H(prf + word(c*1024+i) + self.seed)[:16] for i in range(1024)]
            leaves = [parent(0, i, secret) for i, secret in enumerate(secrets)]
            root, path = reduce_tree(leaves, pick, parent)
            roots.append(root)
            openings.append(secrets[pick] + path)
        return self.H(prefix + pack('>IIII', 4, leaf, 0, 0) + b''.join(roots))[:16], b''.join(openings)

    def sign(self, msg):
        if len(msg) != 32:
            raise ValueError("message size")
        r = self.H(self.prf + self.pk_seed + bytes([0, len(TAG)]) + TAG + msg)[:16]
        idx, selected = indices(self.H, self.public_key, r, msg)
        node, opening = self.forest(idx >> 8, idx & 255, selected)
        parts = [r, opening]
        for layer, height in enumerate(HEIGHTS):
            tree, leaf = divmod(idx, 1 << height)
            prefix = self.prefix(layer, tree)
            encoder = prefix + pack('>IIII', 7, leaf, 0, 0) + node
            for counter in range(2**32):
                stops = digits(self.H(encoder + word(counter))[:16])
                if sum(stops) == 128:
                    break
            else:
                raise ValueError("WOTS+C counter exhausted")
            sig = self.wots(prefix, leaf, stops)
            leaves = self.top if layer == 2 else self.leaves(layer, tree)
            node, path = self.path(layer, tree, leaves, leaf)
            parts.extend((word(counter), sig, path))
            idx = tree
        if node != self.public_key[16:]:
            raise ValueError("inconsistent root")
        return b''.join(parts)
