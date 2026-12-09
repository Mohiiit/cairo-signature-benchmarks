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
fn pluscp_valid1() { probe("PlusCP", "fixtures/pluscp1.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_valid2() { probe("PlusCP", "fixtures/pluscp2.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_valid3() { probe("PlusCP", "fixtures/pluscp3.txt", 0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_wrong_message() { probe("PlusCP", "fixtures/pluscp1.txt", 1); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_wrong_key() { probe("PlusCP", "fixtures/pluscp1.txt", 2); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_fors() { probe("PlusCP", "fixtures/pluscp1.txt", 3); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_path() { probe("PlusCP", "fixtures/pluscp1.txt", 4); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_overflow() { probe("PlusCP", "fixtures/pluscp1.txt", 5); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn pluscp_short() { probe("PlusCP", "fixtures/pluscp1.txt", 6); }

