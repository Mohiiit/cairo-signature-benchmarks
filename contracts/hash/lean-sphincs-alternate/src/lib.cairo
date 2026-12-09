mod hashes;
mod verify;
mod wire;

#[starknet::contract]
pub mod LeanSphincsShake256 {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        crate::verify::verify::<crate::hashes::Shake256>(expected, hash, signature)
    }
}

#[starknet::contract]
pub mod LeanSphincsPoseidon {
    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        crate::verify::verify::<crate::hashes::Poseidon>(expected, hash, signature)
    }
}
