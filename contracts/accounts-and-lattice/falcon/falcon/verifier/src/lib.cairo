#[starknet::contract]
pub mod Falcon512ShakeLibrary {
    use pqbench_falcon_512::Falcon512ShakeVerifier;

    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify(self: @ContractState, hash: felt252, public_key: Span<felt252>, signature: Span<felt252>) -> bool {
        Falcon512ShakeVerifier::verify(hash, public_key, signature)
    }
}
