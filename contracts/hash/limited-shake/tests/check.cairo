use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};
use starknet::SyscallResultTrait;
use core::poseidon::poseidon_hash_span;

fn check(path: ByteArray, fault: u32) {
    let class = declare("LimitedShake").unwrap().contract_class();
    let mut data = read_txt(@FileTrait::new(path)).span();
    let mut digest = *data.pop_front().unwrap();
    let mut key = poseidon_hash_span(data.slice(0, 2));
    if fault == 1 { digest += 1; }
    if fault == 2 { key += 1; }
    let mut input = array![];
    for word in data {
        let i = input.len();
        let corrupt = (fault == 3 && i == 126) || (fault == 4 && i == 9) || (fault == 5 && i == 103);
        if fault != 6 || i != 126 {
            input.append(if corrupt { *word + 1 } else { *word });
        }
    }
    let mut calldata = array![key, digest];
    input.serialize(ref calldata);
    let ret = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), calldata.span(),
    ).unwrap_syscall();
    let want = if fault == 0 { 1 } else { 0 };
    assert(ret.len() == 1 && *ret.at(0) == want, 'wrong verification');
}

#[test]
fn valid() { check("sample.txt", 0); }
#[test]
fn bad_message() { check("sample.txt", 1); }
#[test]
fn bad_key() { check("sample.txt", 2); }
#[test]
fn bad_path() { check("sample.txt", 3); }
#[test]
fn bad_fors() { check("sample.txt", 4); }
#[test]
fn bad_wots() { check("sample.txt", 5); }
#[test]
fn short_input() { check("sample.txt", 6); }

#[test]
fn live_0() { check("live0.txt", 0); }

#[test]
fn live_1() { check("live1.txt", 0); }

#[test]
fn live_2() { check("live2.txt", 0); }
