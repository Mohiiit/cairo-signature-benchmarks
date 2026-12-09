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

const B123: u128 = 10633823966279326983230456482242756608;
// Each group of 48 256-bit values stores 48 low 251-bit words and a final
// word holding two runs of 24 five-bit remainders plus a ten-bit metadata slot.
fn decode32(s: Span<felt252>) -> Option<(u32, Array<H>)> {
    let mut elements = array![];
    let mut q = 0;
    for g in 0..3_u32 {
        let side: u256 = (*s.at(149 + g)).into();
        let (t0, lo) = DivRem::div_rem(side.low, 1329227995784915872903807060280344576);
        let (t1, hi) = DivRem::div_rem(side.high, 1329227995784915872903807060280344576);
        let meta = t0 + t1 * 256;
        if g == 0 {
            if meta >= 1024 {
                return Option::None;
            }
            q = meta.try_into().unwrap();
        } else if (g == 1 && meta != 10) || (g == 2 && meta != 16) {
            return Option::None;
        }
        let mut start = 5 + 48 * g;
        for b in array![lo, hi].span() {
            let mut stream = *b;
            for _ in 0..24_u32 {
                let word: u256 = (*s.at(start)).into();
                if word.high >= B123 {
                    return Option::None;
                }
                let (next, high) = DivRem::div_rem(stream, 32);
                elements.append(unpack(word.low, word.high + high * B123));
                stream = next;
                start += 1;
            }
        }
    }
    Option::Some((q, elements))
}

// 86 complete low 192-bit words. The first 78 carry a 59-bit slice of
// one tail lane each. The remaining eight carry their five-bit high parts.
fn decode24(s: Span<felt252>) -> Option<(u32, Array<H>)> {
    let mut elements = array![];
    let mut tail: Array<u64> = array![];
    let mut tags: Array<u64> = array![];
    let mut sides: Array<u64> = array![];
    for i in 0..86_u32 {
        let x: u256 = (*s.at(4 + i)).into();
        if x.high >= B123 {
            return Option::None;
        }
        let [a, b] = split(x.low);
        let [c, bits] = split(x.high);
        elements.append([a, b, c, 0]);
        if i < 78 {
            sides.append(bits);
        } else {
            tags.append(bits);
        }
    }
    let mut q = 0;
    for g in 0..8_u32 {
        let mut tag = *tags.at(g);
        let count: u32 = if g == 7 {
            8
        } else {
            10
        };
        for j in 0..count {
            let (rest, hi) = DivRem::div_rem(tag, 32);
            tail.append(*sides.at(10 * g + j) + hi * 0x800000000000000);
            tag = rest;
        }
        if g == 7 {
            if tag >= 1024 {
                return Option::None;
            }
            q = tag.try_into().unwrap();
        } else if (g == 0 && tag != 14) || (g == 1 && tag != 21) || (g >= 2 && tag != 0) {
            return Option::None;
        }
    }
    for i in 0..26_u32 {
        elements.append([*tail.at(3 * i), *tail.at(3 * i + 1), *tail.at(3 * i + 2), 0]);
    }
    Option::Some((q, elements))
}

fn verify(expected: felt252, msg: felt252, s: Span<felt252>, small: bool) -> bool {
    let (size, pklen, ls, ots, chains) = if small {
        (90, 4, 21, 14, 101)
    } else {
        (152, 5, 16, 10, 133)
    };
    if s.len() != size
        || *s.at(0) != ls
        || *s.at(1) != ots
        || poseidon_hash_span(s.slice(0, pklen)) != expected {
        return false;
    }
    let id: Option<u128> = (*s.at(2)).try_into();
    let Some(id) = id else {
        return false;
    };
    let id = split(id);
    for v in s.slice(3, pklen - 3) {
        let x: u256 = (*v).into();
        if x.high > (if small {
            0xffffffffffffffff
        } else {
            0
        }) {
            return false;
        }
    }
    let decoded = if small {
        decode24(s)
    } else {
        decode32(s)
    };
    let Some((q, items)) = decoded else {
        return false;
    };
    let m: u256 = msg.into();
    let r = *items.at(0);
    let tx = unpack(u128_byte_reverse(m.high), u128_byte_reverse(m.low));
    let digest = tagged(id, q, 0x8181, array![r, tx].span(), true, small);
    let d = digits(digest, small);
    let mut tips = array![];
    for i in 0_u32..chains {
        let h = *items.at(i + 1);
        tips.append(chain(id, q, i, *d.at(i), h, small));
    }
    let k = tagged(id, q, 0x8080, tips.span(), false, small);
    let mut idx = q + 1024;
    let mut node = tagged(id, idx, 0x8282, array![k].span(), false, small);
    for h in 0..10_u32 {
        let sibling = *items.at(chains + 1 + h);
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
pub mod CompactShake24 {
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
pub mod CompactShake32 {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::verify(expected, hash, signature, false)
    }
}
