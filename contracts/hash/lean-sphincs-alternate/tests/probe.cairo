use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};
use starknet::SyscallResultTrait;
use core::poseidon::poseidon_hash_span;

fn probe(name: ByteArray, path: ByteArray, fault: u32) {
    let class = declare(name).unwrap().contract_class();
    let mut fixture = read_txt(@FileTrait::new(path)).span();
    let mut hash = *fixture.pop_front().unwrap();
    assert(fixture.len() == 252, 'fixture length');
    let mut expected = poseidon_hash_span(fixture.slice(0, 2));
    if fault == 1 { hash += 1; }
    if fault == 2 { expected += 1; }
    let mut wire = array![];
    for word in fixture {
        let mut value = *word;
        let i = wire.len();
        if (fault == 3 && i == 10) || (fault == 4 && i == 251) {
            value += 1;
        }
        if fault == 7 && i == 251 { value += 0x100000000000000000000000000000000000000000000000000000000; }
        if fault == 9 && i == 226 {
            value += 0x1000000000000000000000000000000000000000000000000;
        }
        if fault == 5 && i == 3 {
            value += 0x100000000000000000000000000000000000000000000000000000000000000;
        }
        if fault != 6 || i != 251 {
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
fn shake_valid1() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 0);
}

#[test]
fn shake_valid2() {
    probe("LeanSphincsShake256", "fixtures/shake2.txt", 0);
}

#[test]
fn shake_valid3() {
    probe("LeanSphincsShake256", "fixtures/shake3.txt", 0);
}

#[test]
fn shake_wrong_message() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 1);
}

#[test]
fn shake_wrong_key() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 2);
}

#[test]
fn shake_fors() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 3);
}

#[test]
fn shake_top_path() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 4);
}

#[test]
fn shake_noncanonical() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 5);
}

#[test]
fn shake_short() {
    probe("LeanSphincsShake256", "fixtures/shake1.txt", 6);
}

#[test]
fn poseidon_valid1() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 0);
}

#[test]
fn poseidon_valid2() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon2.txt", 0);
}

#[test]
fn poseidon_valid3() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon3.txt", 0);
}

#[test]
fn poseidon_wrong_message() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 1);
}

#[test]
fn poseidon_wrong_key() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 2);
}

#[test]
fn poseidon_fors() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 3);
}

#[test]
fn poseidon_top_path() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 4);
}

#[test]
fn poseidon_noncanonical() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 5);
}

#[test]
fn poseidon_short() {
    probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 6);
}

#[test]
fn shake_wire() { probe("LeanSphincsShake256", "fixtures/shake1.txt", 7); }

#[test]
fn poseidon_wire() { probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 7); }

#[test]
fn poseidon_cross_scheme() { probe("LeanSphincsPoseidon", "fixtures/shake1.txt", 8); }

#[test]
fn poseidon_noncanonical_header() { probe("LeanSphincsPoseidon", "fixtures/poseidon1.txt", 9); }

#[test]
fn shake_cross_scheme() { probe("LeanSphincsShake256", "fixtures/poseidon1.txt", 8); }

#[test]
fn shake_noncanonical_header() { probe("LeanSphincsShake256", "fixtures/shake1.txt", 9); }
