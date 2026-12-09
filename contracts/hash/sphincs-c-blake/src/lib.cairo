mod hashes;
mod verify;
mod wire;


#[starknet::contract]
pub mod PlusCB {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        crate::verify::verify(0, expected, hash, signature).is_some()
    }
}

