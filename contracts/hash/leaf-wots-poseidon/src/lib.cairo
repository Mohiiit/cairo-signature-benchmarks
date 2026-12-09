mod wots;

#[starknet::contract]
pub mod LeafPoseidon {
    use starknet::storage::{Map, StorageMapReadAccess, StorageMapWriteAccess};
    use core::poseidon::poseidon_hash_span;
    use super::wots::{LEN, verify};

    #[storage]
    struct Storage {
        argent_lab_leaf_wots_next_v1: Map<felt252, u32>,
    }

    #[external(v0)]
    fn verify_falcon(
        ref self: ContractState, expected: felt252, hash: felt252, signature: Span<felt252>,
    ) -> bool {
        // This adapter authorizes only the current transaction. The caller supplies the pinned owner.
        if signature.len() != 3 + LEN + 9 || poseidon_hash_span(signature.slice(0, 2)) != expected
            || hash != starknet::get_tx_info().unbox().transaction_hash {
            return false;
        }
        let leaf: u32 = match (*signature.at(2)).try_into() {
            Some(i) => i,
            None => { return false; },
        };
        // Height 9, epoch 0, 512 leaves. The last sixteenth is reserved for off-chain messages.
        if leaf >= 480 || leaf < self.argent_lab_leaf_wots_next_v1.read(expected) {
            return false;
        }
        let valid = verify(
            signature.slice(3, LEN), hash, leaf, signature.slice(3 + LEN, 9),
            *signature.at(0), *signature.at(1), 0,
        );
        if valid {
            self.argent_lab_leaf_wots_next_v1.write(expected, leaf + 1);
        }
        valid
    }
}
