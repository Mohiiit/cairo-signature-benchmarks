"""Pack 1,556 XMSS signature bytes into 50 felts, keeping the original two public key felts."""
PAIR_LOW_MASK = (1 << 122) - 1


def group(i):
    if i < 21:
        return 0, i
    if i < 41:
        return 1, i - 21
    return 2, i - 41


def pack(sig):
    if len(sig) != 100 or not 0 <= sig[2] < 2**32 or any(not 0 <= v < 2**128 for v in sig):
        raise ValueError('Malformed uncompressed XMSS input')
    pairs = []
    spill = [0, 0, 0]
    for i in range(48):
        x, y = sig[4 + 2*i:6 + 2*i]
        pairs.append(x + ((y & PAIR_LOW_MASK) << 128))
        part, offset = group(i)
        spill[part] |= (y >> 122) << (6 * offset)
    extras = [spill[0] + (spill[1] << 128), sig[3] + (sig[2] << 128) + (spill[2] << 160)]
    return sig[:2] + pairs + extras


def unpack(w):
    if len(w) != 52 or any(v < 0 or v >= 1 << 250 for v in w):
        raise ValueError('Invalid length or pair padding')
    if any(v >= 1 << 128 for v in w[:2]):
        raise ValueError('Invalid public-key padding')
    mask = (1 << 128) - 1
    high = [w[50] & mask, w[50] >> 128, w[51] >> 160]
    if any(v >= 1 << n for v, n in zip(high, [126, 120, 42])):
        raise ValueError('Invalid metadata padding')
    decoded = w[:2] + [(w[51] >> 128) & ((1 << 32) - 1), w[51] & mask]
    for i, v in enumerate(w[2:50]):
        part, _ = group(i)
        decoded.extend([v & mask, (v >> 128) + ((high[part] & 63) << 122)])
        high[part] >>= 6
    return decoded
