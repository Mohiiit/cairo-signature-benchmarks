//! Inputs consist of little-endian nodes, optionally followed by a four-byte counter.
//! The counter is supplied in the same little-endian lane convention as the nodes.

use core::blake::{blake2s_compress, blake2s_finalize};
use starknet::SyscallResultTrait;

#[inline(always)]
fn halves(x: u128) -> (u64, u64) {
    let (hi, lo) = DivRem::div_rem(x, TWO_64);
    (hi.try_into().unwrap(), lo.try_into().unwrap())
}

const TWO_64: NonZero<u128> = 0x10000000000000000;
const TWO_32: NonZero<u64> = 0x100000000;

#[inline(always)]
fn split64(x: u64) -> (u32, u32) {
    let (hi, lo) = DivRem::div_rem(x, TWO_32);
    (hi.try_into().unwrap(), lo.try_into().unwrap())
}

pub trait Engine {
    fn f(seed: u128, tree: u128, addr: u128, x: u128) -> u128;
    fn h(seed: u128, tree: u128, addr: u128, x: u128, y: u128) -> u128;
    fn many(words: Span<u128>, extra: Option<u32>) -> u256;
}

pub impl Keccak of Engine {
    fn f(seed: u128, tree: u128, addr: u128, x: u128) -> u128 {
        let (s1, s0) = halves(seed);
        let (t1, t0) = halves(tree);
        let (a1, a0) = halves(addr);
        let (x1, x0) = halves(x);
        let lanes = array![s0, s1, t0, t1, a0, a1, x0, x1, 1, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }

    fn h(seed: u128, tree: u128, addr: u128, x: u128, y: u128) -> u128 {
        let (s1, s0) = halves(seed);
        let (t1, t0) = halves(tree);
        let (a1, a0) = halves(addr);
        let (x1, x0) = halves(x);
        let (y1, y0) = halves(y);
        let lanes = array![s0, s1, t0, t1, a0, a1, x0, x1, y0, y1, 1, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }

    fn many(words: Span<u128>, extra: Option<u32>) -> u256 {
        let mut lanes = array![];
        for word in words {
            let (hi, lo) = halves((*word));
            lanes.append(lo);
            lanes.append(hi);
        }
        match extra {
            Some(c) => core::keccak::cairo_keccak(ref lanes, c.into(), 4),
            None => core::keccak::cairo_keccak(ref lanes, 0, 0),
        }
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
    let a: u128 = a.into();
    let b: u128 = b.into();
    let c: u128 = c.into();
    let d: u128 = d.into();
    a + b * 0x100000000 + c * 0x10000000000000000 + d * 0x1000000000000000000000000
}

#[inline(always)]
fn block(a: u128, b: u128, c: u128, d: u128) -> Box<[u32; 16]> {
    let (a0, a1, a2, a3) = limbs(a);
    let (b0, b1, b2, b3) = limbs(b);
    let (c0, c1, c2, c3) = limbs(c);
    let (d0, d1, d2, d3) = limbs(d);
    BoxTrait::new([a0, a1, a2, a3, b0, b1, b2, b3, c0, c1, c2, c3, d0, d1, d2, d3])
}

pub impl Blake of Engine {
    fn f(seed: u128, tree: u128, addr: u128, x: u128) -> u128 {
        let [a, b, c, d, _, _, _, _] = blake2s_finalize(iv(), 64, block(seed, tree, addr, x)).unbox();
        pack(a, b, c, d)
    }

    fn h(seed: u128, tree: u128, addr: u128, x: u128, y: u128) -> u128 {
        let state = blake2s_compress(iv(), 64, block(seed, tree, addr, x));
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
