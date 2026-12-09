// Experimental LMS-derived H10, W2 with a personalized full-length BLAKE2s-256 digest.
use core::blake::{blake2s_compress, blake2s_finalize};
use core::num::traits::DivRem;
use core::poseidon::poseidon_hash_span;
type Half = [u32; 4];
type Hash = [u32; 8];

// BLAKE2s-256 sequential, unkeyed, parameter bytes 24..32 = "LMSb2w2A".
const INIT: Hash = [
    0x6b08e647, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x7dd094e7, 0x1ad2ba2b,
];
const ZERO: Hash = [0, 0, 0, 0, 0, 0, 0, 0];

fn split(x: u128) -> Half {
    let (v, a) = DivRem::div_rem(x, 0x100000000);
    let (v, b) = DivRem::div_rem(v, 0x100000000);
    let (d, c) = DivRem::div_rem(v, 0x100000000);
    [a.try_into().unwrap(), b.try_into().unwrap(), c.try_into().unwrap(), d.try_into().unwrap()]
}

fn unpack(lo: u128, hi: u128) -> Hash {
    let [a, b, c, d] = split(lo);
    let [e, f, g, h] = split(hi);
    [a, b, c, d, e, f, g, h]
}

fn read(s: Span<u128>, pos: usize) -> Hash {
    unpack(*s.at(pos), *s.at(pos + 1))
}

#[inline(always)]
fn address(id: Half, node: u32, tag: u32, i: u32, j: u32) -> Hash {
    let [a, b, c, d] = id;
    [a, b, c, d, node, tag, i, j]
}

#[inline(always)]
fn block(left: Hash, right: Hash) -> Box<[u32; 16]> {
    let [a, b, c, d, e, f, g, h] = left;
    let [i, j, k, l, m, n, o, p] = right;
    BoxTrait::new([a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p])
}

fn pair(prefix: Hash, x: Hash, y: Hash) -> Hash {
    let st = blake2s_compress(BoxTrait::new(INIT), 64, block(prefix, x));
    blake2s_finalize(st, 96, block(y, ZERO)).unbox()
}

fn chain(id: Half, q: u32, i: u32, mut j: u32, mut x: Hash) -> Hash {
    let iv = BoxTrait::new(INIT);
    while j < 3 {
        x = blake2s_finalize(iv, 64, block(address(id, q, 0x8484, i, j), x)).unbox();
        j += 1;
    }
    x
}

fn digits(input: Hash) -> Array<u32> {
    let mut result = array![];
    let mut sum = 0_u32;
    for limb in input.span() {
        let mut w = *limb;
        for _ in 0..4_u32 {
            let (rest, v) = DivRem::div_rem(w, 256);
            let (r, d) = DivRem::div_rem(v, 4);
            let (r, c) = DivRem::div_rem(r, 4);
            let (a, b) = DivRem::div_rem(r, 4);
            result.append(a);
            result.append(b);
            result.append(c);
            result.append(d);
            sum += 12 - a - b - c - d;
            w = rest;
        }
    }
    result.append((sum / 256) % 4);
    result.append((sum / 64) % 4);
    result.append((sum / 16) % 4);
    result.append((sum / 4) % 4);
    result.append((sum / 1) % 4);
    result
}

fn public_key(id: Half, q: u32, d: Span<u32>, s: Span<u128>) -> Hash {
    let first = chain(id, q, 0, *d.at(0), read(s, 7));
    let mut st = blake2s_compress(
        BoxTrait::new(INIT), 64, block(address(id, q, 0x8080, 0, 0), first),
    );
    let mut i = 1_u32;
    let mut size = 64_u32;
    while i < 131 {
        let x = chain(id, q, i, *d.at(i), read(s, 7 + 2 * i));
        let y = chain(id, q, i + 1, *d.at(i + 1), read(s, 9 + 2 * i));
        size += 64;
        st = blake2s_compress(st, size, block(x, y));
        i += 2;
    }
    let x = chain(id, q, 131, *d.at(131), read(s, 269));
    let y = chain(id, q, 132, *d.at(132), read(s, 271));
    blake2s_finalize(st, 4288, block(x, y)).unbox()
}

fn verify(expected: felt252, hash: felt252, s: Span<felt252>) -> bool {
    if s.len() != 293 || *s.at(0) != 0xb2e2010a || poseidon_hash_span(s.slice(0, 4)) != expected {
        return false;
    }
    let mut decoded: Array<u128> = array![];
    for v in s {
        match (*v).try_into() {
            Option::Some(x) => decoded.append(x),
            Option::None => { return false; },
        };
    }
    let s = decoded.span();
    if *s.at(4) >= 1024 {
        return false;
    }
    let q: u32 = (*s.at(4)).try_into().unwrap();
    let id = split(*s.at(1));
    let m: u256 = hash.into();
    let digest = pair(address(id, q, 0x8181, 0, 0), read(s, 5), unpack(m.low, m.high));
    let d = digits(digest);
    let key = public_key(id, q, d.span(), s);
    let mut r = 1024 + q;
    let mut node = blake2s_finalize(
        BoxTrait::new(INIT), 64, block(address(id, r, 0x8282, 0, 0), key),
    )
        .unbox();
    for h in 0..10_u32 {
        let auth = read(s, 273 + 2 * h);
        let (parent, bit) = DivRem::div_rem(r, 2);
        let prefix = address(id, parent, 0x8383, 0, 0);
        node = if bit == 0 {
            pair(prefix, node, auth)
        } else {
            pair(prefix, auth, node)
        };
        r = parent;
    }
    node == read(s, 2)
}

#[starknet::contract]
pub mod LmsBlake {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::verify(expected, hash, signature)
    }
}
