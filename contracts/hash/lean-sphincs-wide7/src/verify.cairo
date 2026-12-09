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
    let [sib0, sib1, sib2, sib3, sib4, sib5, sib6, sib7] = (*nodes.multi_pop_front::<8>()?).unbox();
    let sibling: u128 = sib0.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(1, parent), left, right);
    let sibling: u128 = sib1.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(2, parent), left, right);
    let sibling: u128 = sib2.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(3, parent), left, right);
    let sibling: u128 = sib3.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(4, parent), left, right);
    let sibling: u128 = sib4.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(5, parent), left, right);
    let sibling: u128 = sib5.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, last_words(6, parent), left, right);
    let sibling: u128 = sib6.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, (0x7000000_felt252 + parent.into() * 0x100000000000000).try_into().unwrap(), left, right);
    let sibling: u128 = sib7.try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, (0x8000000_felt252 + parent.into() * 0x100000000000000).try_into().unwrap(), left, right);
    if height == 10 {
        let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, (0x9000000_felt252 + parent.into() * 0x100000000000000).try_into().unwrap(), left, right);
        let sibling: u128 = (*nodes.pop_front()?).try_into()?;
    let (parent, odd) = shift(index);
    index = parent;
    let (left, right) = if odd == 0 { (node, sibling) } else { (sibling, node) };
    node = H::h(prefix, (0xa000000_felt252 + parent.into() * 0x100000000000000).try_into().unwrap(), left, right);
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
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 0_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 1024_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 2048_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 3072_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 4096_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 5120_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 6144_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 7168_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 8192_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 9216_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 10240_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 11264_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    bits = right;
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 12288_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 13312_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 14336_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 15360_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 16384_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 17408_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 18432_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 19456_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 20480_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 21504_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 22528_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    let (leaf, rem) = DivRem::div_rem(bits, B110);
    bits = rem * 1024;
    let j = 23552_u128 + leaf;
    let secret: u128 = (*nodes.pop_front()?).try_into()?;
    let node = H::f(@prefix, last_words(0, j), secret);
    roots.append(climb::<H>(@prefix, j, node, 10, ref nodes)?);
    Some(H::many(roots.span(), None).low)
}

// Check the target sum before starting the chains, bounding even malformed inputs.
fn codeword(mut bits: u128) -> Option<Span<felt252>> {
    let mut digits = array![];
    let mut sum: felt252 = 0;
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
    if sum != 128 {
        return None;
    }
    Some(digits.span())
}

fn wots<impl H: Engine, +Drop<H::Prefix>>(
    seed: u128, tree: u128, key: u128, msg: u128, counter: u32, ref nodes: Span<felt252>,
) -> Option<u128> {
    core::gas::withdraw_gas().expect('wots entry');
    let input = array![seed, tree, address(7, key, 0, 0), msg];
    let encoded = H::many(input.span(), Some(counter));
    let digits = codeword(u128_byte_reverse(encoded.low))?;
    let mut ends = array![seed, tree, address(1, key, 0, 0)];
    let prefix = H::prefix(seed, tree, address(0, key, 0, 0));
    let mut digits = digits;
    let [digit0, digit1, digit2, digit3, digit4, digit5, digit6, digit7, digit8, digit9, digit10, digit11, digit12, digit13, digit14, digit15, digit16, digit17, digit18, digit19, digit20, digit21, digit22, digit23, digit24, digit25, digit26, digit27, digit28, digit29, digit30, digit31, digit32, digit33, digit34, digit35, digit36, digit37, digit38, digit39, digit40, digit41, digit42, digit43, digit44, digit45, digit46, digit47, digit48, digit49, digit50, digit51, digit52, digit53, digit54, digit55, digit56, digit57, digit58, digit59, digit60, digit61, digit62, digit63] = (*digits.multi_pop_front::<64>()?).unbox();
    let [node0, node1, node2, node3, node4, node5, node6, node7, node8, node9, node10, node11, node12, node13, node14, node15, node16, node17, node18, node19, node20, node21, node22, node23, node24, node25, node26, node27, node28, node29, node30, node31, node32, node33, node34, node35, node36, node37, node38, node39, node40, node41, node42, node43, node44, node45, node46, node47, node48, node49, node50, node51, node52, node53, node54, node55, node56, node57, node58, node59, node60, node61, node62, node63] = (*nodes.multi_pop_front::<64>()?).unbox();
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit63;
    let mut node: u128 = node0.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x0, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000000000000, node);
        }
        node = H::f(@prefix, 0x200000000000000, node);
    }
    ends.append(node);
    let digit = digit62;
    let mut node: u128 = node1.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000001000000, node);
        }
        node = H::f(@prefix, 0x200000001000000, node);
    }
    ends.append(node);
    let digit = digit61;
    let mut node: u128 = node2.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000002000000, node);
        }
        node = H::f(@prefix, 0x200000002000000, node);
    }
    ends.append(node);
    let digit = digit60;
    let mut node: u128 = node3.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000003000000, node);
        }
        node = H::f(@prefix, 0x200000003000000, node);
    }
    ends.append(node);
    let digit = digit59;
    let mut node: u128 = node4.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x4000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000004000000, node);
        }
        node = H::f(@prefix, 0x200000004000000, node);
    }
    ends.append(node);
    let digit = digit58;
    let mut node: u128 = node5.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x5000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000005000000, node);
        }
        node = H::f(@prefix, 0x200000005000000, node);
    }
    ends.append(node);
    let digit = digit57;
    let mut node: u128 = node6.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x6000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000006000000, node);
        }
        node = H::f(@prefix, 0x200000006000000, node);
    }
    ends.append(node);
    let digit = digit56;
    let mut node: u128 = node7.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x7000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000007000000, node);
        }
        node = H::f(@prefix, 0x200000007000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit55;
    let mut node: u128 = node8.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x8000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000008000000, node);
        }
        node = H::f(@prefix, 0x200000008000000, node);
    }
    ends.append(node);
    let digit = digit54;
    let mut node: u128 = node9.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x9000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000009000000, node);
        }
        node = H::f(@prefix, 0x200000009000000, node);
    }
    ends.append(node);
    let digit = digit53;
    let mut node: u128 = node10.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xa000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000a000000, node);
        }
        node = H::f(@prefix, 0x20000000a000000, node);
    }
    ends.append(node);
    let digit = digit52;
    let mut node: u128 = node11.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xb000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000b000000, node);
        }
        node = H::f(@prefix, 0x20000000b000000, node);
    }
    ends.append(node);
    let digit = digit51;
    let mut node: u128 = node12.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xc000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000c000000, node);
        }
        node = H::f(@prefix, 0x20000000c000000, node);
    }
    ends.append(node);
    let digit = digit50;
    let mut node: u128 = node13.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xd000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000d000000, node);
        }
        node = H::f(@prefix, 0x20000000d000000, node);
    }
    ends.append(node);
    let digit = digit49;
    let mut node: u128 = node14.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xe000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000e000000, node);
        }
        node = H::f(@prefix, 0x20000000e000000, node);
    }
    ends.append(node);
    let digit = digit48;
    let mut node: u128 = node15.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0xf000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000000f000000, node);
        }
        node = H::f(@prefix, 0x20000000f000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit47;
    let mut node: u128 = node16.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x10000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000010000000, node);
        }
        node = H::f(@prefix, 0x200000010000000, node);
    }
    ends.append(node);
    let digit = digit46;
    let mut node: u128 = node17.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x11000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000011000000, node);
        }
        node = H::f(@prefix, 0x200000011000000, node);
    }
    ends.append(node);
    let digit = digit45;
    let mut node: u128 = node18.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x12000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000012000000, node);
        }
        node = H::f(@prefix, 0x200000012000000, node);
    }
    ends.append(node);
    let digit = digit44;
    let mut node: u128 = node19.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x13000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000013000000, node);
        }
        node = H::f(@prefix, 0x200000013000000, node);
    }
    ends.append(node);
    let digit = digit43;
    let mut node: u128 = node20.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x14000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000014000000, node);
        }
        node = H::f(@prefix, 0x200000014000000, node);
    }
    ends.append(node);
    let digit = digit42;
    let mut node: u128 = node21.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x15000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000015000000, node);
        }
        node = H::f(@prefix, 0x200000015000000, node);
    }
    ends.append(node);
    let digit = digit41;
    let mut node: u128 = node22.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x16000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000016000000, node);
        }
        node = H::f(@prefix, 0x200000016000000, node);
    }
    ends.append(node);
    let digit = digit40;
    let mut node: u128 = node23.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x17000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000017000000, node);
        }
        node = H::f(@prefix, 0x200000017000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit39;
    let mut node: u128 = node24.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x18000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000018000000, node);
        }
        node = H::f(@prefix, 0x200000018000000, node);
    }
    ends.append(node);
    let digit = digit38;
    let mut node: u128 = node25.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x19000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000019000000, node);
        }
        node = H::f(@prefix, 0x200000019000000, node);
    }
    ends.append(node);
    let digit = digit37;
    let mut node: u128 = node26.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1a000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001a000000, node);
        }
        node = H::f(@prefix, 0x20000001a000000, node);
    }
    ends.append(node);
    let digit = digit36;
    let mut node: u128 = node27.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1b000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001b000000, node);
        }
        node = H::f(@prefix, 0x20000001b000000, node);
    }
    ends.append(node);
    let digit = digit35;
    let mut node: u128 = node28.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1c000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001c000000, node);
        }
        node = H::f(@prefix, 0x20000001c000000, node);
    }
    ends.append(node);
    let digit = digit34;
    let mut node: u128 = node29.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1d000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001d000000, node);
        }
        node = H::f(@prefix, 0x20000001d000000, node);
    }
    ends.append(node);
    let digit = digit33;
    let mut node: u128 = node30.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1e000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001e000000, node);
        }
        node = H::f(@prefix, 0x20000001e000000, node);
    }
    ends.append(node);
    let digit = digit32;
    let mut node: u128 = node31.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x1f000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000001f000000, node);
        }
        node = H::f(@prefix, 0x20000001f000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit31;
    let mut node: u128 = node32.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x20000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000020000000, node);
        }
        node = H::f(@prefix, 0x200000020000000, node);
    }
    ends.append(node);
    let digit = digit30;
    let mut node: u128 = node33.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x21000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000021000000, node);
        }
        node = H::f(@prefix, 0x200000021000000, node);
    }
    ends.append(node);
    let digit = digit29;
    let mut node: u128 = node34.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x22000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000022000000, node);
        }
        node = H::f(@prefix, 0x200000022000000, node);
    }
    ends.append(node);
    let digit = digit28;
    let mut node: u128 = node35.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x23000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000023000000, node);
        }
        node = H::f(@prefix, 0x200000023000000, node);
    }
    ends.append(node);
    let digit = digit27;
    let mut node: u128 = node36.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x24000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000024000000, node);
        }
        node = H::f(@prefix, 0x200000024000000, node);
    }
    ends.append(node);
    let digit = digit26;
    let mut node: u128 = node37.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x25000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000025000000, node);
        }
        node = H::f(@prefix, 0x200000025000000, node);
    }
    ends.append(node);
    let digit = digit25;
    let mut node: u128 = node38.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x26000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000026000000, node);
        }
        node = H::f(@prefix, 0x200000026000000, node);
    }
    ends.append(node);
    let digit = digit24;
    let mut node: u128 = node39.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x27000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000027000000, node);
        }
        node = H::f(@prefix, 0x200000027000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit23;
    let mut node: u128 = node40.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x28000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000028000000, node);
        }
        node = H::f(@prefix, 0x200000028000000, node);
    }
    ends.append(node);
    let digit = digit22;
    let mut node: u128 = node41.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x29000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000029000000, node);
        }
        node = H::f(@prefix, 0x200000029000000, node);
    }
    ends.append(node);
    let digit = digit21;
    let mut node: u128 = node42.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2a000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002a000000, node);
        }
        node = H::f(@prefix, 0x20000002a000000, node);
    }
    ends.append(node);
    let digit = digit20;
    let mut node: u128 = node43.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2b000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002b000000, node);
        }
        node = H::f(@prefix, 0x20000002b000000, node);
    }
    ends.append(node);
    let digit = digit19;
    let mut node: u128 = node44.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2c000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002c000000, node);
        }
        node = H::f(@prefix, 0x20000002c000000, node);
    }
    ends.append(node);
    let digit = digit18;
    let mut node: u128 = node45.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2d000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002d000000, node);
        }
        node = H::f(@prefix, 0x20000002d000000, node);
    }
    ends.append(node);
    let digit = digit17;
    let mut node: u128 = node46.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2e000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002e000000, node);
        }
        node = H::f(@prefix, 0x20000002e000000, node);
    }
    ends.append(node);
    let digit = digit16;
    let mut node: u128 = node47.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x2f000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000002f000000, node);
        }
        node = H::f(@prefix, 0x20000002f000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit15;
    let mut node: u128 = node48.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x30000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000030000000, node);
        }
        node = H::f(@prefix, 0x200000030000000, node);
    }
    ends.append(node);
    let digit = digit14;
    let mut node: u128 = node49.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x31000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000031000000, node);
        }
        node = H::f(@prefix, 0x200000031000000, node);
    }
    ends.append(node);
    let digit = digit13;
    let mut node: u128 = node50.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x32000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000032000000, node);
        }
        node = H::f(@prefix, 0x200000032000000, node);
    }
    ends.append(node);
    let digit = digit12;
    let mut node: u128 = node51.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x33000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000033000000, node);
        }
        node = H::f(@prefix, 0x200000033000000, node);
    }
    ends.append(node);
    let digit = digit11;
    let mut node: u128 = node52.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x34000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000034000000, node);
        }
        node = H::f(@prefix, 0x200000034000000, node);
    }
    ends.append(node);
    let digit = digit10;
    let mut node: u128 = node53.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x35000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000035000000, node);
        }
        node = H::f(@prefix, 0x200000035000000, node);
    }
    ends.append(node);
    let digit = digit9;
    let mut node: u128 = node54.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x36000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000036000000, node);
        }
        node = H::f(@prefix, 0x200000036000000, node);
    }
    ends.append(node);
    let digit = digit8;
    let mut node: u128 = node55.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x37000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000037000000, node);
        }
        node = H::f(@prefix, 0x200000037000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
    let digit = digit7;
    let mut node: u128 = node56.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x38000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000038000000, node);
        }
        node = H::f(@prefix, 0x200000038000000, node);
    }
    ends.append(node);
    let digit = digit6;
    let mut node: u128 = node57.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x39000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x100000039000000, node);
        }
        node = H::f(@prefix, 0x200000039000000, node);
    }
    ends.append(node);
    let digit = digit5;
    let mut node: u128 = node58.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3a000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003a000000, node);
        }
        node = H::f(@prefix, 0x20000003a000000, node);
    }
    ends.append(node);
    let digit = digit4;
    let mut node: u128 = node59.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3b000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003b000000, node);
        }
        node = H::f(@prefix, 0x20000003b000000, node);
    }
    ends.append(node);
    let digit = digit3;
    let mut node: u128 = node60.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3c000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003c000000, node);
        }
        node = H::f(@prefix, 0x20000003c000000, node);
    }
    ends.append(node);
    let digit = digit2;
    let mut node: u128 = node61.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3d000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003d000000, node);
        }
        node = H::f(@prefix, 0x20000003d000000, node);
    }
    ends.append(node);
    let digit = digit1;
    let mut node: u128 = node62.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3e000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003e000000, node);
        }
        node = H::f(@prefix, 0x20000003e000000, node);
    }
    ends.append(node);
    let digit = digit0;
    let mut node: u128 = node63.try_into()?;
    if digit != 3 {
        if digit == 0 {
            node = H::f(@prefix, 0x3f000000, node);
        }
        if digit != 2 {
            node = H::f(@prefix, 0x10000003f000000, node);
        }
        node = H::f(@prefix, 0x20000003f000000, node);
    }
    ends.append(node);
    core::gas::redeposit_gas();
    core::gas::withdraw_gas().expect('WOTS gas');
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
        core::gas::withdraw_gas().expect('layer gas');
        let Some(leaf) = wots::<H>(seed, tree, key, node, counter.try_into().unwrap(), ref nodes) else {
            return false;
        };
        core::gas::withdraw_gas().expect('path gas');
        let prefix = H::prefix(seed, tree, address(2, 0, 0, 0));
        let Some(top) = climb::<H>(@prefix, key, leaf, height, ref nodes) else { return false; };
        node = top;
        layer += 1;
    }
    nodes.is_empty() && node == root
}
