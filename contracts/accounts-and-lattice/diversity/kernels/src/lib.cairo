mod keccak;
use core::num::traits::DivRem;
use starknet::SyscallResultTrait;

fn add(ref out:Array<u64>, source:Span<u64>) {
    for w in source {out.append(*w);}
}

// The caller supplies the final partial lane, including the transcript tag and SHAKE suffix.
fn shake128(mut a:Array<u64>, end:u64) -> Array<u64> {
    let (_,used)=DivRem::div_rem(a.len(),21);
    if used==20 {
        a.append(end^0x8000000000000000);
    } else {
        a.append(end);
        let mut i=used+1;
        while i<20 {a.append(0);i+=1;}
        a.append(0x8000000000000000);
    }
    let mut st=array![0_u64,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
    let mut input=a.span();
    while !input.is_empty() {
        let mut next=array![];
        let mut i:u32=0;
        while i<21 {
            next.append(*st.at(i)^*input.pop_front().unwrap());
            i+=1;
        }
        add(ref next,st.span().slice(21,4));
        st=keccak::permute(next);
    }
    st
}

// Partial transcript only. hcom, vtilde and a0 are captured outputs of native verification.
fn faest(hash:felt252,p:Span<u64>) -> bool {
    if p.len()!=259 || *p.at(258)>=0x200000000000000 || *p.at(256)>=0x100000000 || *p.at(210)>=0x1000000000000 { return false; }
    let (m0,m1,m2,m3)=keccak::hash_words(hash);
    let mu=shake128(array![*p.at(0),*p.at(1),*p.at(2),*p.at(3),m0,m1,m2,m3],0x1f08);
    let mut iv_src=array![*p.at(4),*p.at(5)];
    add(ref iv_src,mu.span().slice(0,4));
    let iv=shake128(iv_src,0x1f04);
    if *iv.at(0)!=*p.at(6) || *iv.at(1)!=*p.at(7) {return false;}
    let mut one=array![];
    add(ref one,mu.span().slice(0,4));
    add(ref one,p.slice(8,4));
    add(ref one,p.slice(12,198));
    let (i0,i1)=DivRem::div_rem(*p.at(4),65536);
    let (j0,j1)=DivRem::div_rem(*p.at(5),65536);
    one.append(*p.at(210)+i1*0x1000000000000);
    one.append(i0+j1*0x1000000000000);
    let h1=shake128(one,j0+0x1f09000000000000);
    let mut two=array![];
    add(ref two,h1.span().slice(0,17));
    add(ref two,p.slice(211,31));
    let h2=shake128(two,0x1f0a);
    let mut three=array![];
    add(ref three,h2.span().slice(0,7));
    add(ref three,p.slice(242,14));
    let h3=shake128(three,*p.at(256)+0x1f0b00000000);
    *h3.at(0)==*p.at(257) && *h3.at(1)==*p.at(258)
}

// Partial check only. The native verifier supplies the commitment curve A encoding.
fn sqi(hash:felt252,p:Span<felt252>) -> Option<bool> {
    if p.len()!=26 {return None;}
    let mut normalized=false;
    for m in p.slice(0,4) {
        let x:u256=(*m).into();
        let midpoint:u128=0x200000000000000000;
        if x.high>=midpoint*2 {return None;}
        if !normalized {
            if x.high>midpoint || (x.high==midpoint && x.low!=0) {return None;}
            normalized=x.high<midpoint && (x.low!=0 || x.high!=0);
        }
    }
    let challenge:u128=(*p.at(4)).try_into()?;
    let mut words=array![];
    for w in p.slice(5,21) {
        let v:u64=(*w).try_into()?;
        words.append(v);
    }
    if (*words.at(0)&0xffffff)!=0x495153 {return None;}
    let (m0,m1,m2,m3)=keccak::hash_words(hash);
    add(ref words,array![m0,m1,m2,m3,0x1f,0,0,0,0,0,0,0,0x8000000000000000].span());
    Some(starknet::syscalls::keccak_syscall(words.span()).unwrap_syscall().low==challenge)
}

#[starknet::contract]
pub mod TranscriptKernels {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn faest_kernel(self:@ContractState,hash:felt252,p:Span<u64>) -> bool {
        super::faest(hash,p)
    }
    #[external(v0)]
    fn sqi_kernel(self:@ContractState,hash:felt252,p:Span<felt252>) -> bool {
        super::sqi(hash,p).unwrap_or(false)
    }
}
