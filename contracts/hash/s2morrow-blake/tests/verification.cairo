use starknet::SyscallResultTrait;
use core::poseidon::poseidon_hash_span;
use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};

fn verify(fault: u32) {
    let class = declare("S2mBlake").unwrap().contract_class();
    let mut fixture = read_txt(@FileTrait::new("fixtures/valid.txt")).span();
    let hash = *fixture.pop_front().unwrap();
    let mut expected = poseidon_hash_span(fixture.slice(0, 2));
    let mut wire = array![];
    for word in fixture {
        let i = wire.len();
        let mut value = *word;
        if (fault == 3 && i == 10) || (fault == 4 && i == 253) { value += 1; }
        if fault == 5 && i == 253 { value += 0x100000000000000000000000000000000000000000000000000000000000000; }
        if fault == 7 && i == 255 { value += 0x100000000000000000000000000; }
        if fault == 8 && i == 1 { value += 0x100; }
        if fault != 6 || i != 255 { wire.append(value); }
    }
    if fault == 2 { expected += 1; }
    if fault == 8 { expected = poseidon_hash_span(wire.span().slice(0, 2)); }
    let hash = if fault == 1 { hash + 1 } else { hash };
    let mut calldata = array![expected, hash];
    wire.serialize(ref calldata);
    let result = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), calldata.span(),
    ).unwrap_syscall();
    let expected_return = if fault == 0 { 1 } else { 0 };
    assert(result.len() == 1 && *result.at(0) == expected_return, 'unexpected result');
}

#[test]
#[available_gas(l2_gas: 90000000000)]
fn valid() { verify(0); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn wrong_message() { verify(1); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn wrong_owner() { verify(2); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn altered_fors() { verify(3); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn altered_path() { verify(4); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn oversized_word() { verify(5); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn short_signature() { verify(6); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn noncanonical_sig_tail() { verify(7); }

#[test]
#[available_gas(l2_gas: 90000000000)]
fn noncanonical_key_tail() { verify(8); }
