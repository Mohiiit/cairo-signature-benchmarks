// The Argent constructor calls install in the account's storage context by pinned class hash.
#[starknet::contract]
pub mod Falcon512ShakeLibrary {
    use core::poseidon::poseidon_hash_span;
    use pqbench_falcon_512::Falcon512ShakeVerifier;
    use starknet::storage::{Map, StorageMapReadAccess, StorageMapWriteAccess, StoragePointerReadAccess, StoragePointerWriteAccess};

    #[storage]
    struct Storage {
        argent_falcon512_shake_installed: bool,
        argent_falcon512_shake_key: Map<u64, felt252>,
    }

    #[external(v0)]
    fn install_falcon(ref self: ContractState, expected: felt252, public_key: Span<felt252>) {
        assert(!self.argent_falcon512_shake_installed.read(), 'falcon/already-installed');
        assert(public_key.len() == 29, 'falcon/key-length');
        assert(poseidon_hash_span(public_key) == expected, 'falcon/wrong-key');
        let mut index: u64 = 0;
        for word in public_key {
            self.argent_falcon512_shake_key.write(index, *word);
            index += 1;
        }
        self.argent_falcon512_shake_installed.write(true);
    }

    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        if !self.argent_falcon512_shake_installed.read() || signature.len() != 60 {
            return false;
        }
        let mut pk = array![];
        let mut index: u64 = 0;
        while index < 29 {
            pk.append(self.argent_falcon512_shake_key.read(index));
            index += 1;
        }
        if poseidon_hash_span(pk.span()) != expected {
            return false;
        }
        Falcon512ShakeVerifier::verify(hash, pk.span(), signature)
    }
}
