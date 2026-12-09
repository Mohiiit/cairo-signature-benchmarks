mod hashes;
mod verify;
mod wire;

#[starknet::contract]
pub mod LeanSphincsKeccak {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        crate::verify::verify::<crate::hashes::Keccak>(expected, hash, signature)
    }
}

#[starknet::contract]
pub mod LeanSphincsBlake2s {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        crate::verify::verify::<crate::hashes::Blake>(expected, hash, signature)
    }
}
