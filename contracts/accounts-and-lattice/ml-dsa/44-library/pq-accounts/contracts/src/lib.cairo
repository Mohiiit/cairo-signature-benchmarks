// Called by pinned class hash from Argent in the account's own storage context.
#[starknet::contract]
pub mod ArgentMl44Library {
    use pqbench_ml_dsa_44::cache;
    use starknet::storage::{MutableVecTrait, StoragePointerReadAccess, Vec, VecTrait};
    use starknet::storage_access::{storage_address_from_base_and_offset, storage_base_address_const};
    use starknet::syscalls::{storage_read_syscall, storage_write_syscall};
    use starknet::SyscallResultTrait;
    use core::poseidon::poseidon_hash_span;

    #[storage]
    struct Storage {
        argent_ml44_public_key: Vec<felt252>,
    }

    // tr in slots 0..8 and A-hat in 8..418, at two fixed bases.
    fn slot(i: u32) -> starknet::StorageAddress {
        if i < 256 {
            storage_address_from_base_and_offset(storage_base_address_const::<0x5ca1ab1e0000>(), i.try_into().unwrap())
        } else {
            storage_address_from_base_and_offset(storage_base_address_const::<0x5ca1ab1e1000>(), (i - 256).try_into().unwrap())
        }
    }

    #[external(v0)]
    fn install_ml44(ref self: ContractState, expected: felt252, public_key: Array<felt252>) {
        assert(self.argent_ml44_public_key.len() == 0, 'ml44/already-installed');
        assert(public_key.len() == 43, 'ml44/key-length');
        assert(poseidon_hash_span(public_key.span()) == expected, 'ml44/wrong-key');
        let (tr, a) = cache::precompute(public_key.span()).expect('malformed public key');
        for felt in public_key {
            self.argent_ml44_public_key.push(felt);
        }
        let mut i = 0;
        for felt in tr {
            storage_write_syscall(0, slot(i), felt).unwrap_syscall();
            i += 1;
        }
        for felt in a {
            storage_write_syscall(0, slot(i), felt).unwrap_syscall();
            i += 1;
        }
    }

    #[external(v0)]
    fn verify_ml44(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        let mut pk = array![];
        let len = self.argent_ml44_public_key.len();
        let mut i = 0;
        while i != len {
            pk.append(self.argent_ml44_public_key.at(i).read());
            i += 1;
        }
        if pk.len() != 43 || poseidon_hash_span(pk.span()) != expected {
            return false;
        }
        let mut tr = array![];
        let mut a = array![];
        let mut i = 0;
        while i != cache::TR_FELTS {
            tr.append(storage_read_syscall(0, slot(i)).unwrap_syscall());
            i += 1;
        }
        while i != cache::TR_FELTS + cache::A_FELTS {
            a.append(storage_read_syscall(0, slot(i)).unwrap_syscall());
            i += 1;
        }
        cache::verify_cached(hash, pk.span(), signature, tr.span(), a.span())
    }

}
