use snforge_std::{declare,ContractClassTrait,DeclareResultTrait};
use snforge_std::fs::{FileTrait,read_txt};
use starknet::SyscallResultTrait;
fn run(path:ByteArray,ok:bool){
 let class=declare("CapssHash").unwrap().contract_class();
 let (a,_)=class.deploy(@array![]).unwrap();
 let args=read_txt(@FileTrait::new(path));
 let before=core::testing::get_available_gas();
 let ret=starknet::syscalls::call_contract_syscall(a,selector!("replay"),args.span()).unwrap_syscall();
 let after=core::testing::get_available_gas();
 println!("delta {}",before-after);
 assert(ret.len()==1 && (*ret.at(0)==1)==ok,'mismatch');
}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_0_0(){run("fixtures/profile_0_0.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_0_1(){run("fixtures/profile_0_1.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_0_2(){run("fixtures/profile_0_2.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn known_0(){run("fixtures/known_0.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn corrupt_0(){run("fixtures/corrupt_0.txt",false);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn known_1(){run("fixtures/known_1.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn corrupt_1(){run("fixtures/corrupt_1.txt",false);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn known_2(){run("fixtures/known_2.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn corrupt_2(){run("fixtures/corrupt_2.txt",false);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_1_0(){run("fixtures/profile_1_0.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_1_1(){run("fixtures/profile_1_1.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_1_2(){run("fixtures/profile_1_2.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_2_0(){run("fixtures/profile_2_0.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_2_1(){run("fixtures/profile_2_1.txt",true);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn profile_2_2(){run("fixtures/profile_2_2.txt",true);}
