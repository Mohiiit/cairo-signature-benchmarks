use core::poseidon::poseidon_hash_span;
use sphincs_plus::sphincs::{SphincsSignature, SphincsPublicKey, verify_128s};
use sphincs_plus::word_array::WordSpanTrait;

// This word-swapping step translates the 31-byte little-endian wire format to
// the big-endian numeric u32 words used in upstream's test-vector serializer.
fn swap32(x: u32) -> u32 {
    let (hi, lo) = DivRem::div_rem(x, 0x10000);
    let (a, b) = DivRem::div_rem(hi, 0x100);
    let (c, d) = DivRem::div_rem(lo, 0x100);
    d * 0x1000000 + c * 0x10000 + b * 0x100 + a
}

#[derive(Drop)]
struct WordDecoder {
    words: Array<felt252>,
    carry: u32,
    carry_bytes: u32,
}

fn decode_limb(ref out: WordDecoder, mut limb: u128, mut nbytes: u32) {
    if out.carry_bytes != 0 {
        let needs = 4 - out.carry_bytes;
        // The only short final limbs are the 1-byte key tail and the
        // 13-byte signature tail. Both inputs end on a u32 boundary.
        assert(needs <= nbytes, 'bad partial limb');
        let (radix, scale): (NonZero<u128>, u32) = match needs {
            1 => (0x100, 0x1000000),
            2 => (0x10000, 0x10000),
            _ => (0x1000000, 0x100),
        };
        let (rest, part) = DivRem::div_rem(limb, radix);
        let word = out.carry + part.try_into().unwrap() * scale;
        out.words.append(swap32(word).into());
        limb = rest;
        nbytes -= needs;
        out.carry_bytes = 0;
        out.carry = 0;
    }
    while nbytes >= 4 {
        let (rest, part) = DivRem::div_rem(limb, 0x100000000);
        out.words.append(swap32(part.try_into().unwrap()).into());
        limb = rest;
        nbytes -= 4;
    }
    out.carry = limb.try_into().unwrap();
    out.carry_bytes = nbytes;
}

// Fixed lengths uniquely encode both byte strings. Reject redundant high bits.
fn unpack(mut input: Span<felt252>, tail: u32) -> Option<Array<felt252>> {
    let mut out = WordDecoder { words: array![], carry: 0, carry_bytes: 0 };
    while let Some(x) = input.pop_front() {
        let value: u256 = (*x).into();
        if input.is_empty() {
            let limit: u128 = if tail == 1 { 0x100 } else { 0x100000000000000000000000000 };
            if value.high != 0 || value.low >= limit { return None; }
            decode_limb(ref out, value.low, tail);
        } else {
            if value.high >= 0x1000000000000000000000000000000 { return None; }
            decode_limb(ref out, value.low, 16);
            decode_limb(ref out, value.high, 15);
        }
    }
    assert(out.carry_bytes == 0, 'unaligned words');
    Some(out.words)
}

fn append_hash_half(ref message: Array<u32>, half: u128) {
    let (hi, d) = DivRem::div_rem(half, 0x100000000);
    let (hi, c) = DivRem::div_rem(hi, 0x100000000);
    let (a, b) = DivRem::div_rem(hi, 0x100000000);
    message.append(a.try_into().unwrap());
    message.append(b.try_into().unwrap());
    message.append(c.try_into().unwrap());
    message.append(d.try_into().unwrap());
}

pub fn validate(expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
    if signature.len() != 256 { return false; }
    let key = signature.slice(0, 2);
    if poseidon_hash_span(key) != expected { return false; }
    let Some(pk_words) = unpack(key, 1) else { return false; };
    let Some(sig_words) = unpack(signature.slice(2, 254), 13) else { return false; };
    let mut pk_words = pk_words.span();
    let mut sig_words = sig_words.span();
    let pk: SphincsPublicKey = Serde::deserialize(ref pk_words).unwrap();
    let sig: SphincsSignature = Serde::deserialize(ref sig_words).unwrap();
    assert(pk_words.is_empty() && sig_words.is_empty(), 'unused words');
    let hash: u256 = hash.into();
    let mut msg = array![];
    append_hash_half(ref msg, hash.high);
    append_hash_half(ref msg, hash.low);
    verify_128s(WordSpanTrait::new(msg.span(), 0, 0), sig, pk)
}

#[starknet::contract]
pub mod S2mBlake {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::validate(expected, hash, signature)
    }
}
