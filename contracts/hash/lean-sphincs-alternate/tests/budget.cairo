use snforge_std::{declare, DeclareResultTrait};
use snforge_std::fs::{read_txt, FileTrait};
use starknet::ClassHash;
use core::gas::{gas_reserve_create, gas_reserve_utilize};
use core::testing::get_available_gas;

fn attempt(library: ClassHash, data: Span<felt252>, limit: u128) -> bool {
    let reserve = gas_reserve_create(get_available_gas() - limit - 79160).unwrap();
    let before = get_available_gas();
    let result = starknet::syscalls::library_call_syscall(library, selector!("verify_falcon"), data);
    gas_reserve_utilize(reserve);
    assert(before == limit + 79160, 'bad limit');
    match result {
        Result::Ok(r) => r.len() == 1 && *r.at(0) == 1,
        Result::Err(_) => false,
    }
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn threshold() {
    let class = declare("LeanSphincsShake256").unwrap().contract_class();
    let mut payload = read_txt(@FileTrait::new("fixtures/shake1.txt")).span();
    let hash = *payload.pop_front().unwrap();
    let owner = core::poseidon::poseidon_hash_span(payload.slice(0, 2));
    let mut call = array![owner, hash, payload.len().into()];
    call.append_span(payload);
    let data = call.span();
    let mut low = 96000000_u128;
    let mut high = 130000000_u128;
    assert(attempt(*class.class_hash, data, high), 'fails high');
    assert(!attempt(*class.class_hash, data, low), 'passes low');
    while high - low > 100 {
        let mid = (high + low) / 2;
        if attempt(*class.class_hash, data, mid) { high = mid; } else { low = mid; }
    }
    println!("min direct gas within 100 = {}", high);
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn poseidon_threshold() {
    let class = declare("LeanSphincsPoseidon").unwrap().contract_class();
    let mut payload = read_txt(@FileTrait::new("fixtures/poseidon1.txt")).span();
    let hash = *payload.pop_front().unwrap();
    let owner = core::poseidon::poseidon_hash_span(payload.slice(0, 2));
    let mut call = array![owner, hash, payload.len().into()];
    call.append_span(payload);
    let data = call.span();
    let mut low = 100000_u128;
    let mut high = 15000000_u128;
    assert(attempt(*class.class_hash, data, high), 'fails high');
    assert(!attempt(*class.class_hash, data, low), 'passes low');
    while high - low > 100 {
        let mid = (high + low) / 2;
        if attempt(*class.class_hash, data, mid) { high = mid; } else { low = mid; }
    }
    println!("Poseidon min direct gas within 100 = {}", high);
}
