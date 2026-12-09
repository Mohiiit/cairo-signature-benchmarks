//! The digest and address conventions follow lean_sphincs 0.22.0.
//! Nodes are little-endian lanes. Addresses, indices and WOTS+C digits are big-endian.
use core::integer::u128_byte_reverse;
use core::poseidon::poseidon_hash_span;
use crate::hashes::Engine;
use corelib_imports::bounded_int::{bounded_int_div_rem, BoundedInt, DivRemHelper, UnitInt, upcast};

const PAIR: NonZero<UnitInt<2>> = 2;
const FOUR: NonZero<UnitInt<4>> = 4;
impl ByFour of DivRemHelper<u128, UnitInt<4>> {
    type DivT = BoundedInt<0, 0x3fffffffffffffffffffffffffffffff>;
    type RemT = BoundedInt<0, 3>;
}
const BYTE: NonZero<UnitInt<256>> = 256;

impl ByTwo of DivRemHelper<u128, UnitInt<2>> {
    type DivT = BoundedInt<0, 0x7fffffffffffffffffffffffffffffff>;
    type RemT = BoundedInt<0, 1>;
}
impl By256 of DivRemHelper<u128, UnitInt<256>> {
    type DivT = BoundedInt<0, 0xffffffffffffffffffffffffffffff>;
    type RemT = BoundedInt<0, 255>;
}

#[inline(always)]
fn shift(index: u128) -> (u128, felt252) {
    let (parent, odd) = bounded_int_div_rem(index, PAIR);
    (upcast(parent), upcast(odd))
}



const B32: u128 = 0x100000000;
const B64: u128 = 0x10000000000000000;
const B96: u128 = 0x1000000000000000000000000;
const B112: u128 = 0x10000000000000000000000000000;
const B110: NonZero<u128> = 0x4000000000000000000000000000;
const B126: NonZero<u128> = 0x40000000000000000000000000000000;
const LOW_WORD: NonZero<u128> = 0x100000000;

#[inline(always)]
fn address(kind: u128, key: u128, height: u128, index: u128) -> u128 {
    let value: felt252 = kind.into() * 0x1000000000000000000000000
        + key.into() * 0x10000000000000000 + height.into() * 0x100000000 + index.into();
    u128_byte_reverse(value.try_into().unwrap())
}

fn message<impl H: Engine, +Drop<H::Prefix>>(seed: u128, root: u128, r: u128, digest: felt252) -> (u128, u128, u128) {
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

#[inline(always)]
fn last_words(height: u128, index: u128) -> u64 {
    // The largest index is 24 * 1024 - 1. Heights and chain numbers fit one byte.
    let (hi, lo) = bounded_int_div_rem(index, BYTE);
    let hi: felt252 = upcast(hi);
    let lo: felt252 = upcast(lo);
    let value: felt252 = height.into() * 0x1000000 + lo * 0x100000000000000
        + hi * 0x1000000000000;
    value.try_into().unwrap()
}

fn climb<impl H: Engine, +Drop<H::Prefix>>(
    prefix: @H::Prefix, mut index: u128, mut node: u128,
    height: u128, ref nodes: Span<felt252>,
) -> Option<u128> {
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(1, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(2, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(3, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(4, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(5, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(6, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(7, parent), left, right);
    let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(8, parent), left, right);
    if height == 10 {
        let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(9, parent), left, right);
        let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(10, parent), left, right);
    }
    Some(node)
}

fn fors<impl H: Engine, +Drop<H::Prefix>>(
    seed: u128, index: u128, left: u128, right: u128, ref nodes: Span<felt252>,
) -> Option<u128> {
    let tree = u128_byte_reverse(index / 256);
    let key = index % 256;
    let mut roots = array![seed, tree, address(4, key, 0, 0)];
    let prefix = H::prefix(seed, tree, address(3, key, 0, 0));
    let mut bits = left;
    let mut c: u128 = 0;
    while c < 24 {
        if c == 12 {
            bits = right;
        }
        let (leaf, rem) = DivRem::div_rem(bits, B110);
        bits = rem * 1024;
        let j = c * 1024 + leaf;
        let secret: u128 = (*nodes.pop_front()?).try_into()?;
        let node = H::f(@prefix, last_words(0, j), secret);
        roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
        c += 1;
    }
    Some(H::many(roots.span(), None).low)
}

// Check the target sum before starting the chains, bounding even malformed inputs.
fn codeword(mut bits: u128) -> Option<Span<felt252>> {
    let mut digits = array![];
    let mut sum: felt252 = 0;
    while digits.len() != 64 {
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
        let (rem, digit) = bounded_int_div_rem(bits, FOUR);
        bits = upcast(rem);
        let value: felt252 = upcast(digit);
        sum += value;
        digits.append(value);
    }
    if sum != 128 {
        return None;
    }
    Some(digits.span())
}

fn wots<impl H: Engine, +Drop<H::Prefix>>(
    seed: u128, tree: u128, key: u128, msg: u128, counter: u32, ref nodes: Span<felt252>,
) -> Option<u128> {
    let input = array![seed, tree, address(7, key, 0, 0), msg];
    let encoded = H::many(input.span(), Some(counter));
    let digits = codeword(u128_byte_reverse(encoded.low))?;
    let mut ends = array![seed, tree, address(1, key, 0, 0)];
    let prefix = H::prefix(seed, tree, address(0, key, 0, 0));
    let mut chain: felt252 = 0;
    let mut digits = digits;
    while !digits.is_empty() {
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
        let digit = digits.pop_back()?;
        let mut node: u128 = (*nodes.pop_front()?).try_into()?;
        if *digit != 3 {
            if *digit == 0 {
                node = H::f(@prefix, chain.try_into().unwrap(), node);
            }
            if *digit != 2 {
                node = H::f(@prefix, (chain + 0x100000000000000).try_into().unwrap(), node);
            }
            node = H::f(@prefix, (chain + 0x200000000000000).try_into().unwrap(), node);
        }
        ends.append(node);
        chain += 0x1000000;
    }
    Some(H::many(ends.span(), None).low)
}

pub fn verify<impl H: Engine, +Drop<H::Prefix>>(expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
    if signature.len() != 486 || poseidon_hash_span(signature.slice(0, 2)) != expected {
        return false;
    }
    let Some(seed): Option<u128> = (*signature.at(0)).try_into() else { return false; };
    let Some(root): Option<u128> = (*signature.at(1)).try_into() else { return false; };
    let mut nodes = signature.slice(2, 483);
    let Some(mut counters): Option<u128> = (*signature.at(485)).try_into() else { return false; };
    if counters >= B96 { return false; }
    let Some(r): Option<u128> = (*nodes.pop_front().unwrap()).try_into() else { return false; };
    let (left, right, mut idx) = message::<H>(seed, root, r, hash);
    let Some(mut node) = fors::<H>(seed, idx, left, right, ref nodes) else { return false; };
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
        let prefix = H::prefix(seed, tree, address(2, 0, 0, 0));
        let Some(top) = climb::<H>(@prefix, key, leaf, height, ref nodes) else { return false; };
        node = top;
        layer += 1;
    }
    nodes.is_empty() && node == root
}
