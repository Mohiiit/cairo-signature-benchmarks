// RFC 8391 XMSS-SHA2_10_256. All integers are big-endian on the wire.
use sha_access::Sha256StateHandle;
use super::{Hash, block, coefficients, finish, initial, input_is_valid, message, read};

// SHA-256 block common to every PRF call for this key. The saved handle includes the real public
// seed.
fn prefix(domain: u32, key: Hash) -> Sha256StateHandle {
    let [a, b, c, d, e, f, g, h] = key;
    block(initial(), [0, 0, 0, 0, 0, 0, 0, domain, a, b, c, d, e, f, g, h])
}

fn last32(state: Sha256StateHandle, data: Hash, bits: u32) -> Hash {
    let [a, b, c, d, e, f, g, h] = data;
    finish(block(state, [a, b, c, d, e, f, g, h, 0x80000000, 0, 0, 0, 0, 0, 0, bits]))
}

fn prf(seed: Sha256StateHandle, typ: u32, leaf: u32, x: u32, y: u32, k: u32) -> Hash {
    // Layer 0 and tree address 0 for single-tree XMSS.
    last32(seed, [0, 0, 0, typ, leaf, x, y, k], 768)
}

fn masked(v: Hash, mask: Hash) -> Hash {
    let [a, b, c, d, e, f, g, h] = v;
    let [i, j, k, l, m, n, o, p] = mask;
    [a ^ i, b ^ j, c ^ k, d ^ l, e ^ m, f ^ n, g ^ o, h ^ p]
}

fn pair(
    seed: Sha256StateHandle, typ: u32, leaf: u32, height: u32, index: u32, left: Hash, right: Hash,
) -> Hash {
    let key = prf(seed, typ, leaf, height, index, 0);
    let [a, b, c, d, e, f, g, h] = masked(left, prf(seed, typ, leaf, height, index, 1));
    let [i, j, k, l, m, n, o, p] = masked(right, prf(seed, typ, leaf, height, index, 2));
    let state = block(prefix(1, key), [a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p]);
    finish(block(state, [0x80000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1024]))
}

fn chain(seed: Sha256StateHandle, q: u32, i: u32, mut j: u32, mut value: Hash) -> Hash {
    while j < 15 {
        let key = prf(seed, 0, q, i, j, 0);
        let mask = prf(seed, 0, q, i, j, 1);
        value = last32(prefix(0, key), masked(value, mask), 768);
        j += 1;
    }
    value
}

fn wots_digits(r: Hash, root: Hash, q: u32, hash: felt252) -> Array<u32> {
    // H_msg(r || root || toByte(q,32), M), 160 bytes including the domain prefix.
    let [a, b, c, d, e, f, g, h] = root;
    let state = block(prefix(2, r), [a, b, c, d, e, f, g, h, 0, 0, 0, 0, 0, 0, 0, q]);
    let digest = last32(state, message(hash), 1280);
    let mut digits = array![];
    let mut checksum = 0_u32;
    for byte in coefficients(digest).span() {
        let high = *byte / 16;
        let low = *byte % 16;
        digits.append(high);
        digits.append(low);
        checksum += 30 - high - low;
    }
    // len_2 is three base-16 digits. This is the RFC left-aligned 12-bit checksum.
    digits.append(checksum / 256);
    digits.append((checksum / 16) % 16);
    digits.append(checksum % 16);
    digits
}

fn ltree(seed: Sha256StateHandle, q: u32, mut nodes: Array<Hash>) -> Hash {
    let mut height = 0;
    while nodes.len() > 1 {
        let mut parents = array![];
        let n = nodes.len();
        for i in 0..n / 2 {
            parents.append(pair(seed, 1, q, height, i, *nodes.at(2 * i), *nodes.at(2 * i + 1)));
        }
        if n % 2 == 1 {
            parents.append(*nodes.at(n - 1));
        }
        nodes = parents;
        height += 1;
    }
    return *nodes.at(0);
}

pub fn verify(expected: felt252, hash: felt252, s: Span<felt252>) -> bool {
    if !input_is_valid(expected, s, 162) || *s.at(0) != 1 {
        return false;
    }
    let root = read(s, 1);
    let seed = prefix(3, read(s, 3));
    let q: u32 = (*s.at(5)).try_into().unwrap();
    let digits = wots_digits(read(s, 6), root, q, hash);
    let mut ends = array![];
    for i in 0..67_u32 {
        ends.append(chain(seed, q, i, *digits.at(i), read(s, 8 + 2 * i)));
    }
    let mut node = ltree(seed, q, ends);
    let mut index = q;
    for height in 0..10_u32 {
        let sibling = read(s, 142 + 2 * height);
        let (left, right) = if index % 2 == 0 {
            (node, sibling)
        } else {
            (sibling, node)
        };
        index /= 2;
        node = pair(seed, 2, 0, height, index, left, right);
    }
    node == root
}
