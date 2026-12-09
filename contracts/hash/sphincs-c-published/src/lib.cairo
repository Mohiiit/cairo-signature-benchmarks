mod hashes;
mod verify;
mod wire;
mod alpha;

#[starknet::contract]
pub mod PlusCF {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        crate::verify::verify(0, expected, hash, signature).is_some()
    }
}

#[starknet::contract]
pub mod PlusCS {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        crate::verify::verify(1, expected, hash, signature).is_some()
    }
}

#[starknet::contract]
pub mod AlphaS {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        crate::verify::verify(2, expected, hash, signature).is_some()
    }
}
