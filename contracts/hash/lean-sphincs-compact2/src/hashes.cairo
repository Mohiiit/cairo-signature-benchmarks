//! Inputs consist of little-endian nodes, optionally followed by a four-byte counter.
//! The counter is supplied in the same little-endian lane convention as the nodes.

use core::blake::{blake2s_compress, blake2s_finalize};
use starknet::SyscallResultTrait;

use corelib_imports::bounded_int::{bounded_int_div_rem, BoundedInt, DivRemHelper, UnitInt, upcast};

const TWO_64: NonZero<UnitInt<0x10000000000000000>> = 0x10000000000000000;
const TWO_32: NonZero<UnitInt<0x100000000>> = 0x100000000;

impl Split128 of DivRemHelper<u128, UnitInt<0x10000000000000000>> {
    type DivT = BoundedInt<0, 0xffffffffffffffff>;
    type RemT = BoundedInt<0, 0xffffffffffffffff>;
}
impl Split64 of DivRemHelper<u64, UnitInt<0x100000000>> {
    type DivT = BoundedInt<0, 0xffffffff>;
    type RemT = BoundedInt<0, 0xffffffff>;
}

#[inline(always)]
fn halves(x: u128) -> (u64, u64) {
    let (hi, lo) = bounded_int_div_rem(x, TWO_64);
    (upcast(hi), upcast(lo))
}

#[inline(always)]
fn split64(x: u64) -> (u32, u32) {
    let (hi, lo) = bounded_int_div_rem(x, TWO_32);
    (upcast(hi), upcast(lo))
}

pub trait Engine {
    type Prefix;
    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix;
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128;
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128;
    fn many(words: Span<u128>, extra: Option<u32>) -> u256;
}

pub impl Keccak of Engine {
    type Prefix = (u64, u64, u64, u64, u64);
    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix {
        let (s1, s0) = halves(seed);
        let (t1, t0) = halves(tree);
        (s0, s1, t0, t1, addr.try_into().unwrap())
    }

    #[inline(always)]
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128 {
        let (s0, s1, t0, t1, a0) = *prefix;
        let a1 = addr;
        let (x1, x0) = halves(x);
        let lanes: [u64; 17] = [s0, s1, t0, t1, a0, a1, x0, x1, 1, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }

    #[inline(always)]
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128 {
        let (s0, s1, t0, t1, a0) = *prefix;
        let a1 = addr;
        let (x1, x0) = halves(x);
        let (y1, y0) = halves(y);
        let lanes: [u64; 17] = [s0, s1, t0, t1, a0, a1, x0, x1, y0, y1, 1, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }

    fn many(mut words: Span<u128>, extra: Option<u32>) -> u256 {
        let mut lanes = array![];
        while words.len() >= 8 {
            let [a, b, c, d, e, f, g, h] = (*words.multi_pop_front::<8>().unwrap()).unbox();
            let (hi, lo) = halves(a);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(b);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(c);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(d);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(e);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(f);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(g);
            lanes.append(lo);
            lanes.append(hi);
            let (hi, lo) = halves(h);
            lanes.append(lo);
            lanes.append(hi);
        }
        for word in words {
            let (hi, lo) = halves((*word));
            lanes.append(lo);
            lanes.append(hi);
        }
        // All inputs here are 64+4, 80+4, 432 or 1072 bytes.
        if let Some(c) = extra {
            let n = lanes.len();
            lanes.append(0x100000000_u64 + c.into());
            if n == 8 {
                lanes.append(0);
                lanes.append(0);
            }
            lanes.append(0);
            lanes.append(0);
            lanes.append(0);
            lanes.append(0);
            lanes.append(0);
        } else {
            let n = lanes.len();
            lanes.append(1);
            if n == 54 {
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
                lanes.append(0);
            }
        }
        lanes.append(0x8000000000000000);
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall()
    }
}

#[inline(always)]
fn iv() -> Box<[u32; 8]> {
    // Standard 32-byte BLAKE2s output. Truncation happens after hashing.
    BoxTrait::new([0x6b08e647, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19])
}

#[inline(always)]
fn limbs(x: u128) -> (u32, u32, u32, u32) {
    let (hi, lo) = halves(x);
    let (b, a) = split64(lo);
    let (d, c) = split64(hi);
    (a, b, c, d)
}

#[inline(always)]
fn pack(a: u32, b: u32, c: u32, d: u32) -> u128 {
    let a: felt252 = a.into();
    let b: felt252 = b.into();
    let c: felt252 = c.into();
    let d: felt252 = d.into();
    (a + b * 0x100000000 + c * 0x10000000000000000 + d * 0x1000000000000000000000000).try_into().unwrap()
}

#[inline(always)]
fn block(a: u128, b: u128, c: u128, d: u128) -> Box<[u32; 16]> {
    let (a0, a1, a2, a3) = limbs(a);
    let (b0, b1, b2, b3) = limbs(b);
    let (c0, c1, c2, c3) = limbs(c);
    let (d0, d1, d2, d3) = limbs(d);
    BoxTrait::new([a0, a1, a2, a3, b0, b1, b2, b3, c0, c1, c2, c3, d0, d1, d2, d3])
}

type BlakePrefix = (u32, u32, u32, u32, u32, u32, u32, u32, u32, u32);
#[inline(always)]
fn seed_block(prefix: @BlakePrefix, addr: u64, x: u128) -> Box<[u32; 16]> {
    let (a, b, c, d, e, f, g, h, i, j) = *prefix;
    let (l, k) = split64(addr);
    let (m, n, o, p) = limbs(x);
    BoxTrait::new([a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p])
}

pub impl Blake of Engine {
    type Prefix = BlakePrefix;
    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix {
        let (a, b, c, d) = limbs(seed);
        let (e, f, g, h) = limbs(tree);
        let (j, i) = split64(addr.try_into().unwrap());
        (a, b, c, d, e, f, g, h, i, j)
    }

    #[inline(always)]
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128 {
        let [a, b, c, d, _, _, _, _] = blake2s_finalize(iv(), 64, seed_block(prefix, addr, x)).unbox();
        pack(a, b, c, d)
    }

    #[inline(always)]
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128 {
        let state = blake2s_compress(iv(), 64, seed_block(prefix, addr, x));
        let [a, b, c, d, _, _, _, _] = blake2s_finalize(state, 80, block(y, 0, 0, 0)).unbox();
        pack(a, b, c, d)
    }

    fn many(mut words: Span<u128>, extra: Option<u32>) -> u256 {
        let mut state = iv();
        let mut count = 0;
        while words.len() > 4 || (words.len() == 4 && extra.is_some()) {
            let [a, b, c, d] = (*words.multi_pop_front::<4>().unwrap()).unbox();
            count += 64;
            state = blake2s_compress(state, count, block(a, b, c, d));
        }
        count += 16 * words.len();
        let mut tail = array![];
        tail.append_span(words);
        if let Some(c) = extra {
            tail.append(c.into());
            count += 4;
        }
        while tail.len() < 4 {
            tail.append(0);
        }
        let mut rest = tail.span();
        let [a, b, c, d] = (*rest.multi_pop_front::<4>().unwrap()).unbox();
        let [o0, o1, o2, o3, o4, o5, o6, o7] = blake2s_finalize(state, count, block(a, b, c, d)).unbox();
        u256 { low: pack(o0, o1, o2, o3), high: pack(o4, o5, o6, o7) }
    }
}
