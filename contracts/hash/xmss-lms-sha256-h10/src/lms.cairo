// RFC 8554. LMS_SHA256_M32_H10 (type 6), LMOTS_SHA256_N32_W8 (type 4).
use core::num::traits::DivRem;
use core::sha256::compute_sha256_u32_array;
use super::{Half, Hash, block, coefficients, finish, initial, input_is_valid, message, read, split};

fn tagged(id: Half, node: u32, domain: u32, chunks: Span<Hash>) -> Hash {
    // I || u32(node) || u16(domain) || concatenate(chunks)
    let [a, b, c, d] = id;
    let mut words = array![a, b, c, d, node];
    let mut carry = domain;
    for chunk in chunks {
        for v in (*chunk).span() {
            let (hi, lo) = DivRem::div_rem(*v, 0x10000);
            words.append(carry * 0x10000 + hi);
            carry = lo;
        }
    }
    compute_sha256_u32_array(words, carry, 2)
}

fn chain(id: Half, q: u32, i: u32, mut j: u32, mut x: Hash) -> Hash {
    // Exactly 55 bytes before SHA-256 padding. Each compression consumes one LM-OTS step.
    let [a, b, c, d] = id;
    let init = initial();
    while j < 255 {
        let [v0, v1, v2, v3, v4, v5, v6, v7] = x;
        let (hi0, lo0) = DivRem::div_rem(v0, 0x1000000);
        let (hi1, lo1) = DivRem::div_rem(v1, 0x1000000);
        let (hi2, lo2) = DivRem::div_rem(v2, 0x1000000);
        let (hi3, lo3) = DivRem::div_rem(v3, 0x1000000);
        let (hi4, lo4) = DivRem::div_rem(v4, 0x1000000);
        let (hi5, lo5) = DivRem::div_rem(v5, 0x1000000);
        let (hi6, lo6) = DivRem::div_rem(v6, 0x1000000);
        let (hi7, lo7) = DivRem::div_rem(v7, 0x1000000);
        x =
            finish(
                block(
                    init,
                    [
                        a, b, c, d, q, i * 65536 + j * 256 + hi0, lo0 * 256 + hi1, lo1 * 256 + hi2,
                        lo2 * 256 + hi3, lo3 * 256 + hi4, lo4 * 256 + hi5, lo5 * 256 + hi6,
                        lo6 * 256 + hi7, lo7 * 256 + 0x80, 0, 440,
                    ],
                ),
            );
        j += 1;
    }
    x
}

pub fn verify(expected: felt252, hash: felt252, s: Span<felt252>) -> bool {
    if !input_is_valid(expected, s, 98)
        || *s.at(0) != 6
        || *s.at(1) != 4
        || *s.at(6) != 4
        || *s.at(77) != 6 {
        return false;
    }
    let id = split((*s.at(2)).try_into().unwrap());
    let q: u32 = (*s.at(5)).try_into().unwrap();
    let digest = tagged(id, q, 0x8181, array![read(s, 7), message(hash)].span());
    let mut digits = coefficients(digest);
    let mut checksum = 0_u32;
    for v in digits.span() {
        checksum += 255 - *v;
    }
    digits.append(checksum / 256);
    digits.append(checksum % 256);
    let mut ends = array![];
    for i in 0..34_u32 {
        ends.append(chain(id, q, i, *digits.at(i), read(s, 9 + 2 * i)));
    }
    let k = tagged(id, q, 0x8080, ends.span());
    let mut r = 1024 + q;
    let mut node = tagged(id, r, 0x8282, array![k].span());
    for h in 0..10_u32 {
        let sibling = read(s, 78 + 2 * h);
        let pair = if r % 2 == 0 {
            array![node, sibling]
        } else {
            array![sibling, node]
        };
        r /= 2;
        node = tagged(id, r, 0x8383, pair.span());
    }
    node == read(s, 3)
}
