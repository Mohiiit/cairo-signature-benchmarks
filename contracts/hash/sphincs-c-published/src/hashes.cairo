//! Inputs consist of little-endian nodes, optionally followed by a four-byte counter.
//! The counter is supplied in the same little-endian lane convention as the nodes.


use starknet::SyscallResultTrait;

use corelib_imports::bounded_int::{bounded_int_div_rem, BoundedInt, DivRemHelper, UnitInt, upcast};

const TWO_64: NonZero<UnitInt<0x10000000000000000>> = 0x10000000000000000;
impl Split128 of DivRemHelper<u128, UnitInt<0x10000000000000000>> {
    type DivT = BoundedInt<0, 0xffffffffffffffff>;
    type RemT = BoundedInt<0, 0xffffffffffffffff>;
}
#[inline(always)]
fn halves(x: u128) -> (u64, u64) {
    let (hi, lo) = bounded_int_div_rem(x, TWO_64);
    (upcast(hi), upcast(lo))
}

pub trait Engine {
    type Prefix;
    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix;
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128;
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128;
    fn many(words: Span<u128>, extra: Option<u32>) -> u256;
}

pub impl Shake256 of Engine {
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
        let lanes: [u64; 17] = [s0, s1, t0, t1, a0, a1, x0, x1, 31, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }

    #[inline(always)]
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128 {
        let (s0, s1, t0, t1, a0) = *prefix;
        let a1 = addr;
        let (x1, x0) = halves(x);
        let (y1, y0) = halves(y);
        let lanes: [u64; 17] = [s0, s1, t0, t1, a0, a1, x0, x1, y0, y1, 31, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
    }


    fn many(mut words: Span<u128>, extra: Option<u32>) -> u256 {
        let mut lanes = array![];
        for word in words {
            let (hi,lo) = halves(*word);
            lanes.append(lo);
            lanes.append(hi);
        }
        if let Some(c) = extra { lanes.append(0x1f00000000_u64 + c.into()); }
        else if lanes.len()%17 == 16 {
            lanes.append(0x800000000000001f);
            return starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall();
        } else { lanes.append(31); }
        while lanes.len()%17 != 16 { lanes.append(0); }
        lanes.append(0x8000000000000000);
        starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall()
    }
}
