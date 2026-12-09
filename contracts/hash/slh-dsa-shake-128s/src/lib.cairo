// Research adapter for the pinned SLH-DSA-SHAKE-128s Cairo verifier.
#[starknet::contract]
pub mod StandardShake {
    use core::poseidon::poseidon_hash_span;
    use pqbench_slh_dsa_128s::SlhDsa128sVerifier;

    #[storage]
    struct Storage {}

    #[external(v0)]
    fn verify_falcon(
        self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        if signature.len() != 256 {
            return false;
        };
        let key = signature.slice(0, 2);
        if poseidon_hash_span(key) != expected {
            return false;
        };
        SlhDsa128sVerifier::verify(hash, key, signature.slice(2, 254))
    }
}
