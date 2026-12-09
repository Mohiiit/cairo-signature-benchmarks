use super::XmssHash;
use core::poseidon::poseidon_hash_span;

// All three verification inputs are multiples of 16 bytes. Each limb is strictly below 2^128.
// Only output half 0 is needed for verification. Half 1 is separately tagged for the signer PRF.
const TAG: felt252 = 'LXMSS_P0_V1';
fn low(words: Span<felt252>) -> u128 {
    let hash: u256 = poseidon_hash_span(words).into();
    hash.low
}

pub impl PoseidonHash of XmssHash {
    fn pair(pp: u128, address: u64, left: u128, right: u128) -> u128 {
        low(array![TAG, 64, pp.into(), address.into(), left.into(), right.into()].span())
    }

    fn message(pp: u128, address: u64, first: u128, second: u128, randomizer: u128) -> u128 {
        low(array![TAG, 80, pp.into(), address.into(), first.into(), second.into(), randomizer.into()].span())
    }

    fn leaf(pp: u128, address: u64, tips: Span<u128>) -> u128 {
        let mut input = array![TAG, 1056, pp.into(), address.into()];
        for value in tips {
            input.append((*value).into());
        }
        low(input.span())
    }
}
