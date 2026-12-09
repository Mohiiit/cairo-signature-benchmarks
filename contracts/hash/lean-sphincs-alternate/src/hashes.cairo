//! Inputs consist of little-endian nodes, optionally followed by a four-byte counter.
//! The counter is supplied in the same little-endian lane convention as the nodes.

use core::poseidon::hades_permutation;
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
        if words.len() == 4 {
            core::gas::withdraw_gas().expect('shake gas');
            let [w0, w1, w2, w3] = (*words.multi_pop_front::<4>().unwrap()).unbox();
            let (h0, l0) = halves(w0);
            let (h1, l1) = halves(w1);
            let (h2, l2) = halves(w2);
            let (h3, l3) = halves(w3);
            let lanes: [u64; 17] = [l0, h0, l1, h1, l2, h2, l3, h3, 0x1f00000000_u64 + extra.unwrap().into(), 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
            return starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall();
        }
        if words.len() == 5 {
            core::gas::withdraw_gas().expect('shake gas');
            let [w0, w1, w2, w3, w4] = (*words.multi_pop_front::<5>().unwrap()).unbox();
            let (h0, l0) = halves(w0);
            let (h1, l1) = halves(w1);
            let (h2, l2) = halves(w2);
            let (h3, l3) = halves(w3);
            let (h4, l4) = halves(w4);
            let lanes: [u64; 17] = [l0, h0, l1, h1, l2, h2, l3, h3, l4, h4, 0x1f00000000_u64 + extra.unwrap().into(), 0, 0, 0, 0, 0, 0x8000000000000000];
            return starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall();
        }
        if words.len() == 27 {
            core::gas::withdraw_gas().expect('shake gas');
            let [w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11, w12, w13, w14, w15, w16, w17, w18, w19, w20, w21, w22, w23, w24, w25, w26] = (*words.multi_pop_front::<27>().unwrap()).unbox();
            let (h0, l0) = halves(w0);
            let (h1, l1) = halves(w1);
            let (h2, l2) = halves(w2);
            let (h3, l3) = halves(w3);
            let (h4, l4) = halves(w4);
            let (h5, l5) = halves(w5);
            let (h6, l6) = halves(w6);
            let (h7, l7) = halves(w7);
            let (h8, l8) = halves(w8);
            let (h9, l9) = halves(w9);
            let (h10, l10) = halves(w10);
            let (h11, l11) = halves(w11);
            let (h12, l12) = halves(w12);
            let (h13, l13) = halves(w13);
            let (h14, l14) = halves(w14);
            let (h15, l15) = halves(w15);
            let (h16, l16) = halves(w16);
            let (h17, l17) = halves(w17);
            let (h18, l18) = halves(w18);
            let (h19, l19) = halves(w19);
            let (h20, l20) = halves(w20);
            let (h21, l21) = halves(w21);
            let (h22, l22) = halves(w22);
            let (h23, l23) = halves(w23);
            let (h24, l24) = halves(w24);
            let (h25, l25) = halves(w25);
            let (h26, l26) = halves(w26);
            let lanes: [u64; 68] = [l0, h0, l1, h1, l2, h2, l3, h3, l4, h4, l5, h5, l6, h6, l7, h7, l8, h8, l9, h9, l10, h10, l11, h11, l12, h12, l13, h13, l14, h14, l15, h15, l16, h16, l17, h17, l18, h18, l19, h19, l20, h20, l21, h21, l22, h22, l23, h23, l24, h24, l25, h25, l26, h26, 31, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
            return starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall();
        }
        if words.len() == 67 {
            core::gas::withdraw_gas().expect('shake gas');
            let [w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11, w12, w13, w14, w15, w16, w17, w18, w19, w20, w21, w22, w23, w24, w25, w26, w27, w28, w29, w30, w31, w32, w33, w34, w35, w36, w37, w38, w39, w40, w41, w42, w43, w44, w45, w46, w47, w48, w49, w50, w51, w52, w53, w54, w55, w56, w57, w58, w59, w60, w61, w62, w63, w64, w65, w66] = (*words.multi_pop_front::<67>().unwrap()).unbox();
            let (h0, l0) = halves(w0);
            let (h1, l1) = halves(w1);
            let (h2, l2) = halves(w2);
            let (h3, l3) = halves(w3);
            let (h4, l4) = halves(w4);
            let (h5, l5) = halves(w5);
            let (h6, l6) = halves(w6);
            let (h7, l7) = halves(w7);
            let (h8, l8) = halves(w8);
            let (h9, l9) = halves(w9);
            let (h10, l10) = halves(w10);
            let (h11, l11) = halves(w11);
            let (h12, l12) = halves(w12);
            let (h13, l13) = halves(w13);
            let (h14, l14) = halves(w14);
            let (h15, l15) = halves(w15);
            let (h16, l16) = halves(w16);
            let (h17, l17) = halves(w17);
            let (h18, l18) = halves(w18);
            let (h19, l19) = halves(w19);
            let (h20, l20) = halves(w20);
            let (h21, l21) = halves(w21);
            let (h22, l22) = halves(w22);
            let (h23, l23) = halves(w23);
            let (h24, l24) = halves(w24);
            let (h25, l25) = halves(w25);
            let (h26, l26) = halves(w26);
            let (h27, l27) = halves(w27);
            let (h28, l28) = halves(w28);
            let (h29, l29) = halves(w29);
            let (h30, l30) = halves(w30);
            let (h31, l31) = halves(w31);
            let (h32, l32) = halves(w32);
            let (h33, l33) = halves(w33);
            let (h34, l34) = halves(w34);
            let (h35, l35) = halves(w35);
            let (h36, l36) = halves(w36);
            let (h37, l37) = halves(w37);
            let (h38, l38) = halves(w38);
            let (h39, l39) = halves(w39);
            let (h40, l40) = halves(w40);
            let (h41, l41) = halves(w41);
            let (h42, l42) = halves(w42);
            let (h43, l43) = halves(w43);
            let (h44, l44) = halves(w44);
            let (h45, l45) = halves(w45);
            let (h46, l46) = halves(w46);
            let (h47, l47) = halves(w47);
            let (h48, l48) = halves(w48);
            let (h49, l49) = halves(w49);
            let (h50, l50) = halves(w50);
            let (h51, l51) = halves(w51);
            let (h52, l52) = halves(w52);
            let (h53, l53) = halves(w53);
            let (h54, l54) = halves(w54);
            let (h55, l55) = halves(w55);
            let (h56, l56) = halves(w56);
            let (h57, l57) = halves(w57);
            let (h58, l58) = halves(w58);
            let (h59, l59) = halves(w59);
            let (h60, l60) = halves(w60);
            let (h61, l61) = halves(w61);
            let (h62, l62) = halves(w62);
            let (h63, l63) = halves(w63);
            let (h64, l64) = halves(w64);
            let (h65, l65) = halves(w65);
            let (h66, l66) = halves(w66);
            let lanes: [u64; 136] = [l0, h0, l1, h1, l2, h2, l3, h3, l4, h4, l5, h5, l6, h6, l7, h7, l8, h8, l9, h9, l10, h10, l11, h11, l12, h12, l13, h13, l14, h14, l15, h15, l16, h16, l17, h17, l18, h18, l19, h19, l20, h20, l21, h21, l22, h22, l23, h23, l24, h24, l25, h25, l26, h26, l27, h27, l28, h28, l29, h29, l30, h30, l31, h31, l32, h32, l33, h33, l34, h34, l35, h35, l36, h36, l37, h37, l38, h38, l39, h39, l40, h40, l41, h41, l42, h42, l43, h43, l44, h44, l45, h45, l46, h46, l47, h47, l48, h48, l49, h49, l50, h50, l51, h51, l52, h52, l53, h53, l54, h54, l55, h55, l56, h56, l57, h57, l58, h58, l59, h59, l60, h60, l61, h61, l62, h62, l63, h63, l64, h64, l65, h65, l66, h66, 31, 0x8000000000000000];
            return starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall();
        }
        core::panic_with_felt252('invalid hash length')
    }
}


// Experimental sponge over Starknet Hades. One felt per LE 16-byte chunk.
// The capacity binds the scheme, version and exact byte length before absorption.
const DOMAIN: felt252 = 'MADARA_LSP_POS_V1' * 0x100000000;
const B64: felt252 = 0x10000000000000000;
type Triple = (felt252, felt252, felt252);

#[inline(always)]
fn first_half(word: felt252) -> u128 {
    let x: u256 = word.into();
    x.low
}

pub impl Poseidon of Engine {
    type Prefix = (Triple, Triple, felt252);

    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix {
        let f = hades_permutation(seed.into(), tree.into(), DOMAIN + 64);
        let h = hades_permutation(seed.into(), tree.into(), DOMAIN + 80);
        (f, h, addr.into())
    }

    #[inline(always)]
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128 {
        let ((a, b, c), _, lo) = *prefix;
        let (d, _, _) = hades_permutation(a + lo + addr.into() * B64, b + x.into(), c);
        first_half(d)
    }

    #[inline(always)]
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128 {
        let (_, (a, b, c), lo) = *prefix;
        let (d, e, f) = hades_permutation(a + lo + addr.into() * B64, b + x.into(), c);
        let (g, _, _) = hades_permutation(d + y.into(), e, f);
        first_half(g)
    }

    fn many(mut words: Span<u128>, extra: Option<u32>) -> u256 {
        let n: felt252 = words.len().into();
        let mut c = DOMAIN + n * 16 + if extra.is_some() { 4 } else { 0 };
        let mut a = 0_felt252;
        let mut b = 0_felt252;
        while words.len() >= 2 {
            let [x, y] = (*words.multi_pop_front::<2>().unwrap()).unbox();
            let (u, v, w) = hades_permutation(a + x.into(), b + y.into(), c);
            a = u;
            b = v;
            c = w;
        }
        let e: felt252 = extra.unwrap_or(0).into();
        let (u, v, _) = if let Some(last) = words.pop_front() {
            hades_permutation(a + (*last).into(), b + e, c)
        } else {
            // Four full chunks and a counter is the only even-word call.
            assert(extra.is_some(), 'incorrect hash domain');
            hades_permutation(a + e, b, c)
        };
        u256 { low: first_half(u), high: first_half(v) }
    }
}
