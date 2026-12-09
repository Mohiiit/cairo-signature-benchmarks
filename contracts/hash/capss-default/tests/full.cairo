use snforge_std::{declare,ContractClassTrait,DeclareResultTrait};
use snforge_std::fs::{FileTrait,read_txt};
use starknet::SyscallResultTrait;
fn run(path:ByteArray,mode:u32){
 let class=declare("CapssFull").unwrap().contract_class();
 let (a,_)=class.deploy(@array![]).unwrap();
 let input=read_txt(@FileTrait::new(path));
 let x=input.span();
 let pk=core::poseidon::poseidon_hash_span(x.slice(1,8));
 let mut args=array![pk, *x.at(0)+if mode==1{1}else{0},527];
 let mut i=1_u32;
 while i<x.len(){
   let bad=(mode==2 && i==1) || (mode==3 && i==15) || (mode==4 && i==527);
   args.append(*x.at(i)+if bad{1}else{0});i+=1;
 };
 let before=core::testing::get_available_gas();
 let ret=starknet::syscalls::call_contract_syscall(a,selector!("verify_falcon"),args.span()).unwrap_syscall();
 let after=core::testing::get_available_gas();
 println!("delta {}",before-after);
 assert(ret.len()==1 && (*ret.at(0)==1)==(mode==0),'mismatch');
}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_0_0(){run("fixtures/full0.txt",0);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_0_1(){run("fixtures/full0.txt",1);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_0_2(){run("fixtures/full0.txt",2);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_0_3(){run("fixtures/full0.txt",3);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_0_4(){run("fixtures/full0.txt",4);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_1_0(){run("fixtures/full1.txt",0);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_1_1(){run("fixtures/full1.txt",1);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_1_2(){run("fixtures/full1.txt",2);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_1_3(){run("fixtures/full1.txt",3);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_1_4(){run("fixtures/full1.txt",4);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_2_0(){run("fixtures/full2.txt",0);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_2_1(){run("fixtures/full2.txt",1);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_2_2(){run("fixtures/full2.txt",2);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_2_3(){run("fixtures/full2.txt",3);}
#[test]
#[available_gas(l2_gas: 500000000000)]
fn sample_2_4(){run("fixtures/full2.txt",4);}
