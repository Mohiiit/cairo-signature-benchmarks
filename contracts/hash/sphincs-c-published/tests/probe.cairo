use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};
use starknet::SyscallResultTrait;
use core::poseidon::poseidon_hash_span;

fn probe(name: ByteArray, path: ByteArray, fault: u32) {
    let class = declare(name).unwrap().contract_class();
    let mut fixture = read_txt(@FileTrait::new(path)).span();
    let mut hash = *fixture.pop_front().unwrap();
    let n = fixture.len();
    let mut expected = poseidon_hash_span(fixture.slice(0, 2));
    if fault == 1 { hash += 1; }
    if fault == 2 { expected += 1; }
    let mut wire = array![];
    for word in fixture {
        let mut value = *word;
        let i = wire.len();
        if (fault == 3 && i == 10) || (fault == 4 && i == n - 8) {
            value += 1;
        }
        if fault == 7 && i == 251 { value += 0x100000000000000000000000000000000000000000000000000000000; }
        if fault == 9 && i == 226 {
            value += 0x1000000000000000000000000000000000000000000000000;
        }
        if fault == 5 && i == 3 {
            value += 0x100000000000000000000000000000000000000000000000000000000000000;
        }
        if fault != 6 || i != n-1 {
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
#[available_gas(l2_gas: 90000000000)]
fn plusc_valid1() { probe("PlusCF", "fixtures/plusc1.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_valid2() { probe("PlusCF", "fixtures/plusc2.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_valid3() { probe("PlusCF", "fixtures/plusc3.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_wrong_message() { probe("PlusCF", "fixtures/plusc1.txt", 1); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_wrong_key() { probe("PlusCF", "fixtures/plusc1.txt", 2); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_fors() { probe("PlusCF", "fixtures/plusc1.txt", 3); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_path() { probe("PlusCF", "fixtures/plusc1.txt", 4); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_overflow() { probe("PlusCF", "fixtures/plusc1.txt", 5); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn plusc_short() { probe("PlusCF", "fixtures/plusc1.txt", 6); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_valid1() { probe("PlusCS", "fixtures/pluscs1.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_valid2() { probe("PlusCS", "fixtures/pluscs2.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_valid3() { probe("PlusCS", "fixtures/pluscs3.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_wrong_message() { probe("PlusCS", "fixtures/pluscs1.txt", 1); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_wrong_key() { probe("PlusCS", "fixtures/pluscs1.txt", 2); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_fors() { probe("PlusCS", "fixtures/pluscs1.txt", 3); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_path() { probe("PlusCS", "fixtures/pluscs1.txt", 4); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_overflow() { probe("PlusCS", "fixtures/pluscs1.txt", 5); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscs_short() { probe("PlusCS", "fixtures/pluscs1.txt", 6); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_valid1() { probe("AlphaS", "fixtures/alpha1.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_valid2() { probe("AlphaS", "fixtures/alpha2.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_valid3() { probe("AlphaS", "fixtures/alpha3.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_wrong_message() { probe("AlphaS", "fixtures/alpha1.txt", 1); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_wrong_key() { probe("AlphaS", "fixtures/alpha1.txt", 2); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_fors() { probe("AlphaS", "fixtures/alpha1.txt", 3); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_path() { probe("AlphaS", "fixtures/alpha1.txt", 4); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_overflow() { probe("AlphaS", "fixtures/alpha1.txt", 5); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn alpha_short() { probe("AlphaS", "fixtures/alpha1.txt", 6); }
