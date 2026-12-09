// RFC 9858 and RFC 8554. SHAKE256-192/256 using Starknet's raw Keccak-f interface.
use core::integer::u128_byte_reverse;
use core::num::traits::DivRem;
use core::poseidon::poseidon_hash_span;
use starknet::SyscallResultTrait;

type H = [u64; 4];
type Id = [u64; 2];

fn split(x: u128) -> Id {
    let (b, a) = DivRem::div_rem(x, 0x10000000000000000);
    [a.try_into().unwrap(), b.try_into().unwrap()]
}

fn unpack(lo: u128, hi: u128) -> H {
    let [a, b] = split(lo);
    let [c, d] = split(hi);
    [a, b, c, d]
}

fn read(s: Span<felt252>, pos: usize, small: bool) -> H {
    if small {
        let a: u256 = (*s.at(pos)).into();
        unpack(a.low, a.high)
    } else {
        unpack((*s.at(pos)).try_into().unwrap(), (*s.at(pos + 1)).try_into().unwrap())
    }
}

fn finish(input: Span<u64>, small: bool) -> H {
    let v = starknet::syscalls::keccak_syscall(input).unwrap_syscall();
    let [a, b, c, d] = unpack(v.low, v.high);
    [a, b, c, if small {
        0
    } else {
        d
    }]
}

fn node_bytes(r: u32) -> u64 {
    let (hi, lo) = DivRem::div_rem(r, 256);
    hi.into() * 0x10000_u64 + lo.into() * 0x1000000_u64
}

fn tagged(id: Id, r: u32, tag: u64, data: Span<H>, with_message: bool, small: bool) -> H {
    let [a, b] = id;
    let mut words = array![a, b];
    let mut carry = node_bytes(r) + tag * 0x100000000;
    let mut n = data.len();
    for v in data {
        n -= 1;
        let lanes: u32 = if small && !(with_message && n == 0) {
            3
        } else {
            4
        };
        for i in 0..lanes {
            let (rest, lo) = DivRem::div_rem(*(*v).span().at(i), 0x10000);
            words.append(carry + lo * 0x1000000000000);
            carry = rest;
        }
    }
    // SHAKE suffix on the first spare byte. N24's long public key hash has
    // 134 bytes in its last rate block, so both padding bytes share a lane.
    if words.len() % 17 == 16 {
        words.append(carry + 0x801f000000000000);
    } else {
        words.append(carry + 0x001f000000000000);
        while words.len() % 17 != 16 {
            words.append(0);
        }
        words.append(0x8000000000000000);
    }
    finish(words.span(), small)
}

fn chain(id: Id, q: u32, i: u32, mut j: u32, mut x: H, small: bool) -> H {
    let [a, b] = id;
    let addr = node_bytes(q) + i.into() * 0x10000000000_u64;
    while j < 3 {
        let [v0, v1, v2, v3] = x;
        let (r0, l0) = DivRem::div_rem(v0, 256);
        let (r1, l1) = DivRem::div_rem(v1, 256);
        let (r2, l2) = DivRem::div_rem(v2, 256);
        let (r3, l3) = DivRem::div_rem(v3, 256);
        let c = addr + j.into() * 0x1000000000000_u64 + l0 * 0x100000000000000;
        let d = r0 + l1 * 0x100000000000000;
        let e = r1 + l2 * 0x100000000000000;
        let (f, g) = if small {
            (r2 + 0x1f00000000000000, 0)
        } else {
            (r2 + l3 * 0x100000000000000, r3 + 0x1f00000000000000)
        };
        let words = array![a, b, c, d, e, f, g, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
        x = finish(words.span(), small);
        j += 1;
    }
    x
}

fn digits(d: H, small: bool) -> Array<u32> {
    let mut a = array![];
    let mut sum = 0_u32;
    let lanes: u32 = if small {
        3
    } else {
        4
    };
    for i in 0..lanes {
        let mut x = *d.span().at(i);
        for _ in 0..8_u32 {
            let (next, v) = DivRem::div_rem(x, 256);
            let byte: u32 = v.try_into().unwrap();
            let (t, d) = DivRem::div_rem(byte, 4);
            let (t, c) = DivRem::div_rem(t, 4);
            let (h, b) = DivRem::div_rem(t, 4);
            a.append(h);
            a.append(b);
            a.append(c);
            a.append(d);
            sum += 12 - h - b - c - d;
            x = next;
        }
    }
    a.append(sum / 256);
    a.append((sum / 64) % 4);
    a.append((sum / 16) % 4);
    a.append((sum / 4) % 4);
    a.append(sum % 4);
    a
}

fn verify(expected: felt252, msg: felt252, s: Span<felt252>, small: bool) -> bool {
    let (size, pklen, ls, ots, chains, step, path) = if small {
        (119, 4, 21, 14, 101, 1, 109)
    } else {
        (296, 5, 16, 10, 133, 2, 276)
    };
    if s.len() != size
        || *s.at(0) != ls
        || *s.at(1) != ots
        || *s.at(pklen + 1) != ots
        || *s.at(path - 1) != ls
        || poseidon_hash_span(s.slice(0, pklen)) != expected {
        return false;
    }
    let id: Option<u128> = (*s.at(2)).try_into();
    let Some(id) = id else {
        return false;
    };
    let id = split(id);
    let q: Option<u32> = (*s.at(pklen)).try_into();
    let Some(q) = q else {
        return false;
    };
    if q >= 1024 {
        return false;
    }
    for v in s {
        let x: u256 = (*v).into();
        if x.high > (if small {
            0xffffffffffffffff
        } else {
            0
        }) {
            return false;
        }
    }
    let m: u256 = msg.into();
    let r = read(s, pklen + 2, small);
    let tx = unpack(u128_byte_reverse(m.high), u128_byte_reverse(m.low));
    let digest = tagged(id, q, 0x8181, array![r, tx].span(), true, small);
    let d = digits(digest, small);
    let mut tips = array![];
    for i in 0_u32..chains {
        let h = read(s, pklen + 2 + (i + 1) * step, small);
        tips.append(chain(id, q, i, *d.at(i), h, small));
    }
    let k = tagged(id, q, 0x8080, tips.span(), false, small);
    let mut idx = q + 1024;
    let mut node = tagged(id, idx, 0x8282, array![k].span(), false, small);
    for h in 0..10_u32 {
        let sibling = read(s, path + step * h, small);
        let pair = if idx % 2 == 0 {
            array![node, sibling]
        } else {
            array![sibling, node]
        };
        idx /= 2;
        node = tagged(id, idx, 0x8383, pair.span(), false, small);
    }
    node == read(s, 3, small)
}
#[starknet::contract]
pub mod LmsShake24 {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::verify(expected, hash, signature, true)
    }
}
#[starknet::contract]
pub mod LmsShake32 {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::verify(expected, hash, signature, false)
    }
}
