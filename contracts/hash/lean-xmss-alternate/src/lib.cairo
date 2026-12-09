mod sponge;
mod poseidon;

use core::integer::u128_byte_reverse;
use core::num::traits::DivRem;
use core::poseidon::poseidon_hash_span;

trait XmssHash {
    fn pair(pp: u128, address: u64, left: u128, right: u128) -> u128;
    fn message(pp: u128, address: u64, first: u128, second: u128, randomizer: u128) -> u128;
    fn leaf(pp: u128, address: u64, tips: Span<u128>) -> u128;
}

// The low 64 address bits are LE32(index), LE24(level), type | (chain_step << 5).
// Its high 64 bits are always zero.
fn address(kind: u64, level: u64, index: u32) -> u64 {
    kind * 0x100000000000000 + level * 0x100000000 + index.into()
}

// The first two words carry the public key, followed by index, randomizer, 64 chain openings
// and 32 authentication nodes. Every 16-byte field is passed as one little-endian u128.
fn verify<impl H: XmssHash>(
    expected: felt252, hash: felt252, signature: Span<felt252>,
) -> Option<bool> {
    let decoded = unpack(signature)?;
    verify_uncompressed::<H>(expected, hash, decoded.span())
}

// A pair contains one full LE128 digest, then the low 122 bits of the next.
// The two remaining words store three groups of six-bit high fragments, the index and R.
fn unpack(wire: Span<felt252>) -> Option<Array<felt252>> {
    if wire.len() != 52 {
        return None;
    }
    let metadata: u256 = (*wire.at(50)).into();
    let header: u256 = (*wire.at(51)).into();
    let (end, index) = DivRem::div_rem(header.high, 0x100000000);
    if metadata.low >= 0x40000000000000000000000000000000
        || metadata.high >= 0x1000000000000000000000000000000
        || end >= 0x40000000000 {
        return None;
    }
    let mut spill = metadata.low;
    let mut decoded = array![*wire.at(0), *wire.at(1), index.into(), header.low.into()];
    let mut i: u32 = 0;
    while i < 48 {
        if i == 21 {
            spill = metadata.high;
        }
        if i == 41 {
            spill = end;
        }
        let pair: u256 = (*wire.at(i+2)).into();
        let radix = 0x4000000000000000000000000000000_u128;
        if pair.high >= radix {
            return None;
        }
        let (rest, top) = DivRem::div_rem(spill, 64);
        spill = rest;
        decoded.append(pair.low.into());
        decoded.append((pair.high + top * radix).into());
        i += 1;
    }
    Some(decoded)
}

fn verify_uncompressed<impl H: XmssHash>(
    expected: felt252, hash: felt252, signature: Span<felt252>,
) -> Option<bool> {
    if signature.len() != 100 || poseidon_hash_span(signature.slice(0, 2)) != expected {
        return None;
    }
    let root: u128 = (*signature.at(0)).try_into()?;
    let pp: u128 = (*signature.at(1)).try_into()?;
    let index: u32 = (*signature.at(2)).try_into()?;
    let randomizer: u128 = (*signature.at(3)).try_into()?;
    let message: u256 = hash.into();
    let mut digest = H::message(
        pp, address(12, 0, index), u128_byte_reverse(message.high),
        u128_byte_reverse(message.low), randomizer,
    );
    let mut digits = array![];
    let mut sum: u128 = 0;
    while digits.len() < 64 {
        let (remaining, digit) = DivRem::div_rem(digest, 4);
        digits.append(digit);
        sum += digit;
        digest = remaining;
    }
    if sum != 133 {
        return None;
    }
    let mut tips = array![];
    let mut i: u32 = 0;
    for digit in digits {
        let mut step: u64 = digit.try_into()?;
        let mut word: u128 = (*signature.at(4 + i)).try_into()?;
        while step < 3 {
            word = H::pair(pp, address(1 + 32 * step, 0, index), word, i.into());
            step += 1;
        }
        tips.append(word);
        i += 1;
    }
    let mut node = H::leaf(pp, address(2, 0, index), tips.span());
    let mut pos = index;
    let mut level: u32 = 1;
    while level <= 32 {
        let sibling: u128 = (*signature.at(67 + level)).try_into()?;
        let (parent, child) = DivRem::div_rem(pos, 2);
        let (left, right) = if child == 0 { (node, sibling) } else { (sibling, node) };
        node = H::pair(pp, address(3, level.into(), parent), left, right);
        level += 1;
        pos = parent;
    }
    Some(node == root)
}

#[starknet::contract]
pub mod LeanXmssPoseidon {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        super::verify::<super::poseidon::PoseidonHash>(expected, hash, signature).unwrap_or(false)
    }
}

#[starknet::contract]
pub mod LeanXmssShake256 {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        super::verify::<super::sponge::SpongeHash<0x1f>>(expected, hash, signature).unwrap_or(false)
    }
}

#[starknet::contract]
pub mod LeanXmssSha3256 {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        super::verify::<super::sponge::SpongeHash<0x06>>(expected, hash, signature).unwrap_or(false)
    }
}

