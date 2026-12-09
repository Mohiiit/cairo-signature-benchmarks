mod lms;
mod xmss;
use core::num::traits::DivRem;
use core::poseidon::poseidon_hash_span;
use sha_access::{
    SHA256_INITIAL_STATE, Sha256StateHandle, sha256_state_handle_digest, sha256_state_handle_init,
};
use starknet::SyscallResultTrait;

type Hash = [u32; 8];
type Half = [u32; 4];

fn input_is_valid(expected: felt252, s: Span<felt252>, length: usize) -> bool {
    if s.len() != length || poseidon_hash_span(s.slice(0, 5)) != expected {
        return false;
    }
    for v in s {
        let bounded: Option<u128> = (*v).try_into();
        if bounded.is_none() {
            return false;
        }
    }
    let q: u128 = (*s.at(5)).try_into().unwrap();
    q < 1024
}

fn split(value: u128) -> Half {
    let (x, d) = DivRem::div_rem(value, 0x100000000);
    let (y, c) = DivRem::div_rem(x, 0x100000000);
    let (a, b) = DivRem::div_rem(y, 0x100000000);
    [a.try_into().unwrap(), b.try_into().unwrap(), c.try_into().unwrap(), d.try_into().unwrap()]
}

fn as_hash(hi: u128, lo: u128) -> Hash {
    let [a, b, c, d] = split(hi);
    let [e, f, g, h] = split(lo);
    [a, b, c, d, e, f, g, h]
}

fn message(hash: felt252) -> Hash {
    let v: u256 = hash.into();
    as_hash(v.high, v.low)
}

fn read(s: Span<felt252>, pos: usize) -> Hash {
    as_hash((*s.at(pos)).try_into().unwrap(), (*s.at(pos + 1)).try_into().unwrap())
}

fn initial() -> Sha256StateHandle {
    sha256_state_handle_init(BoxTrait::new(SHA256_INITIAL_STATE))
}

#[inline(always)]
fn block(state: Sha256StateHandle, data: [u32; 16]) -> Sha256StateHandle {
    starknet::syscalls::sha256_process_block_syscall(state, BoxTrait::new(data)).unwrap_syscall()
}

#[inline(always)]
fn finish(state: Sha256StateHandle) -> Hash {
    sha256_state_handle_digest(state).unbox()
}

fn coefficients(msg: Hash) -> Array<u32> {
    let mut bytes = array![];
    for v in msg.span() {
        bytes.append(*v / 0x1000000);
        bytes.append((*v / 0x10000) % 256);
        bytes.append((*v / 0x100) % 256);
        bytes.append(*v % 256);
    }
    bytes
}

#[starknet::contract]
pub mod LmsLibrary {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::lms::verify(expected, hash, signature)
    }
}

#[starknet::contract]
pub mod XmssLibrary {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        super::xmss::verify(expected, hash, signature)
    }
}
