//! The digest and address conventions follow lean_sphincs 0.22.0.
//! Nodes are little-endian lanes. Addresses, indices and WOTS+C digits are big-endian.
use core::integer::u128_byte_reverse;
use core::poseidon::poseidon_hash_span;
use crate::hashes::Engine;
use crate::wire::unpack;

const B32: u128 = 0x100000000;
const B64: u128 = 0x10000000000000000;
const B96: u128 = 0x1000000000000000000000000;
const B112: u128 = 0x10000000000000000000000000000;
const B110: NonZero<u128> = 0x4000000000000000000000000000;
const B126: NonZero<u128> = 0x40000000000000000000000000000000;
const LOW_WORD: NonZero<u128> = 0x100000000;

#[inline(always)]
fn address(kind: u128, key: u128, height: u128, index: u128) -> u128 {
    u128_byte_reverse(kind * B96 + key * B64 + height * B32 + index)
}

fn message<impl H: Engine>(seed: u128, root: u128, r: u128, digest: felt252) -> (u128, u128, u128) {
    let m: u256 = digest.into();
    let z = array![r, seed, root, u128_byte_reverse(m.high), u128_byte_reverse(m.low)];
    let first = H::many(z.span(), Some(0));
    let second = H::many(z.span(), Some(0x1000000));
    let hi = u128_byte_reverse(first.low);
    let lo = u128_byte_reverse(first.high);
    // 240 message bits in two groups of twelve 10-bit indices, then 18 tree bits and 8 leaf bits.
    let left = hi / 256;
    let right = (hi % 256) * B112 + lo / 65536;
    let index = (lo % 1024) * 65536 + u128_byte_reverse(second.low) / B112;
    (left, right, index)
}

fn climb<impl H: Engine>(
    seed: u128, tree: u128, kind: u128, key: u128, mut index: u128, mut node: u128,
    height: u128, ref nodes: Span<u128>,
) -> u128 {
    let mut z = 0;
    while z < height {
        let sibling = *nodes.pop_front().unwrap();
        let odd = index % 2;
        index /= 2;
        z += 1;
        let addr = address(kind, key, z, index);
        let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
        node = H::h(seed, tree, addr, left, right);
    }
    node
}

fn fors<impl H: Engine>(
    seed: u128, index: u128, left: u128, right: u128, ref nodes: Span<u128>,
) -> u128 {
    let tree = u128_byte_reverse(index / 256);
    let key = index % 256;
    let mut roots = array![seed, tree, address(4, key, 0, 0)];
    let mut bits = left;
    let mut c: u128 = 0;
    while c < 24 {
        if c == 12 {
            bits = right;
        }
        let (leaf, rem) = DivRem::div_rem(bits, B110);
        bits = rem * 1024;
        let j = c * 1024 + leaf;
        let secret = *nodes.pop_front().unwrap();
        let node = H::f(seed, tree, address(3, key, 0, j), secret);
        roots.append(climb::<H>(seed, tree, 3, key, j, node, 10, ref nodes));
        c += 1;
    }
    H::many(roots.span(), None).low
}

// Check the target sum before starting the chains, bounding even malformed inputs.
fn codeword(mut bits: u128) -> Option<Span<u128>> {
    let mut digits = array![];
    let mut sum: u128 = 0;
    while digits.len() < 64 {
        let (digit, rem) = DivRem::div_rem(bits, B126);
        bits = rem * 4;
        sum += digit;
        digits.append(digit);
    }
    if sum != 128 {
        return None;
    }
    Some(digits.span())
}

fn wots<impl H: Engine>(
    seed: u128, tree: u128, key: u128, msg: u128, counter: u32, ref nodes: Span<u128>,
) -> Option<u128> {
    let input = array![seed, tree, address(7, key, 0, 0), msg];
    let encoded = H::many(input.span(), Some(counter));
    let digits = codeword(u128_byte_reverse(encoded.low))?;
    let mut ends = array![seed, tree, address(1, key, 0, 0)];
    let mut chain = 0;
    for digit in digits {
        let mut j = *digit;
        let mut node = *nodes.pop_front()?;
        while j < 3 {
            node = H::f(seed, tree, address(0, key, chain, j), node);
            j += 1;
        }
        ends.append(node);
        chain += 1;
    }
    Some(H::many(ends.span(), None).low)
}

pub fn verify<impl H: Engine>(expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
    if signature.len() != 252 || poseidon_hash_span(signature.slice(0, 2)) != expected {
        return false;
    }
    let Some(seed): Option<u128> = (*signature.at(0)).try_into() else { return false; };
    let Some(root): Option<u128> = (*signature.at(1)).try_into() else { return false; };
    let Some((mut nodes, mut counters)) = unpack(signature.slice(2, 250)) else { return false; };
    let r = *nodes.pop_front().unwrap();
    let (left, right, mut idx) = message::<H>(seed, root, r, hash);
    let mut node = fors::<H>(seed, idx, left, right, ref nodes);
    let mut layer: u128 = 0;
    while layer < 3 {
        let (height, size) = if layer == 2 { (10, 1024) } else { (8, 256) };
        let key = idx % size;
        idx /= size;
        let tree = u128_byte_reverse(layer * B96 + idx);
        let (remaining, counter) = DivRem::div_rem(counters, LOW_WORD);
        counters = remaining;
        let Some(leaf) = wots::<H>(seed, tree, key, node, counter.try_into().unwrap(), ref nodes) else {
            return false;
        };
        node = climb::<H>(seed, tree, 2, 0, key, leaf, height, ref nodes);
        layer += 1;
    }
    nodes.is_empty() && node == root
}
