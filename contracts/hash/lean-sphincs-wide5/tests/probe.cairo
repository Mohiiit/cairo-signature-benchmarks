use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};
use starknet::SyscallResultTrait;
use core::poseidon::poseidon_hash_span;

fn probe(name: ByteArray, path: ByteArray, fault: u32) {
    let class = declare(name).unwrap().contract_class();
    let mut fixture = read_txt(@FileTrait::new(path)).span();
    let mut hash = *fixture.pop_front().unwrap();
    assert(fixture.len() == 486, 'fixture length');
    let mut expected = poseidon_hash_span(fixture.slice(0, 2));
    if fault == 1 { hash += 1; }
    if fault == 2 { expected += 1; }
    let mut wire = array![];
    for word in fixture {
        let mut value = *word;
        let i = wire.len();
        if (fault == 3 && i == 10) || (fault == 4 && i == 484) {
            value += 1;
        }
        if fault == 7 && i == 485 { value += 0x100000000000000000000000000000000000000000000000000000000; }
        if fault == 5 && i == 3 {
            value += 0x100000000000000000000000000000000000000000000000000000000000000;
        }
        if fault != 6 || i != 485 {
            wire.append(value);
        }
    }
    let mut calldata = array![expected, hash];
    wire.serialize(ref calldata);
    let result = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), calldata.span(),
    ).unwrap_syscall();
    let expected_return = if fault == 0 { 1 } else { 0 };
    assert(result.len() == 1 && *result.at(0) == expected_return, 'invalid result');
}

#[test]
fn keccak_valid1() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 0);
}

#[test]
fn keccak_valid2() {
    probe("LeanSphincsKeccak", "fixtures/keccak2.txt", 0);
}

#[test]
fn keccak_valid3() {
    probe("LeanSphincsKeccak", "fixtures/keccak3.txt", 0);
}

#[test]
fn keccak_wrong_message() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 1);
}

#[test]
fn keccak_wrong_key() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 2);
}

#[test]
fn keccak_fors() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 3);
}

#[test]
fn keccak_top_path() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 4);
}

#[test]
fn keccak_noncanonical() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 5);
}

#[test]
fn keccak_short() {
    probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 6);
}

#[test]
fn blake_valid1() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 0);
}

#[test]
fn blake_valid2() {
    probe("LeanSphincsBlake2s", "fixtures/blake2.txt", 0);
}

#[test]
fn blake_valid3() {
    probe("LeanSphincsBlake2s", "fixtures/blake3.txt", 0);
}

#[test]
fn blake_wrong_message() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 1);
}

#[test]
fn blake_wrong_key() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 2);
}

#[test]
fn blake_fors() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 3);
}

#[test]
fn blake_top_path() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 4);
}

#[test]
fn blake_noncanonical() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 5);
}

#[test]
fn blake_short() {
    probe("LeanSphincsBlake2s", "fixtures/blake1.txt", 6);
}

#[test]
fn keccak_wire() { probe("LeanSphincsKeccak", "fixtures/keccak1.txt", 7); }
