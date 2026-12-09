mod aes;
mod keccak;
mod gf;
mod pk;

use core::num::traits::DivRem;
use gf::Mask;

fn masks() -> Array<Mask> {
    array![
        Mask{a:0x0,b:0x0,c:0x0,d:0x0},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0x0,c:0x0,d:0x0},
        Mask{a:0x0,b:0xffffffffffffffffffffffffffffffff,c:0x0,d:0x0},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0xffffffffffffffffffffffffffffffff,c:0x0,d:0x0},
        Mask{a:0x0,b:0x0,c:0xffffffffffffffffffffffffffffffff,d:0x0},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0x0,c:0xffffffffffffffffffffffffffffffff,d:0x0},
        Mask{a:0x0,b:0xffffffffffffffffffffffffffffffff,c:0xffffffffffffffffffffffffffffffff,d:0x0},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0xffffffffffffffffffffffffffffffff,c:0xffffffffffffffffffffffffffffffff,d:0x0},
        Mask{a:0x0,b:0x0,c:0x0,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0x0,c:0x0,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0x0,b:0xffffffffffffffffffffffffffffffff,c:0x0,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0xffffffffffffffffffffffffffffffff,c:0x0,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0x0,b:0x0,c:0xffffffffffffffffffffffffffffffff,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0x0,c:0xffffffffffffffffffffffffffffffff,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0x0,b:0xffffffffffffffffffffffffffffffff,c:0xffffffffffffffffffffffffffffffff,d:0xffffffffffffffffffffffffffffffff},
        Mask{a:0xffffffffffffffffffffffffffffffff,b:0xffffffffffffffffffffffffffffffff,c:0xffffffffffffffffffffffffffffffff,d:0xffffffffffffffffffffffffffffffff},

    ]
}
fn digits(mut x:u128, mut n:u32, table:Span<Mask>,ref out:Array<Mask>) {
    while n!=0 {
        let (hi,lo)=DivRem::div_rem(x,16);
        out.append(*table.at(lo.try_into().unwrap()));
        x=hi;
        n-=1;
    }
}

fn verify(expected:felt252, hash:felt252, signature:Span<felt252>) -> Option<bool> {
    if signature.len()!=10 || *signature.at(0)!=pk::OWNER_0 || *signature.at(1)!=pk::OWNER_1
        || core::poseidon::poseidon_hash_span(signature.slice(0,2))!=expected {return None;}
    let mut input=array![];
    let table=masks();
    let mut i:u32=2;
    while i<9 {
        let limb:u256=(*signature.at(i)).into();
        if limb.high>=0x10000000000000000000000000000 {return None;}
        digits(limb.low,32,table.span(),ref input);
        digits(limb.high,28,table.span(),ref input);
        i+=1;
    }
    let limb:u256=(*signature.at(9)).into();
    if limb.high>=0x100000000000000000000000000 {return None;}
    let (head,body)=DivRem::div_rem(limb.low,0x10000000000);
    digits(body,10,table.span(),ref input);
    let (mid,a)=DivRem::div_rem(head,0x10000000000000000);
    let (c,mid2)=DivRem::div_rem(limb.high,0x10000000000);
    let b=mid+mid2*0x1000000;
    let salt=(a.try_into()?,b.try_into()?,c.try_into()?);
    let (lo,hi,key,iv)=keccak::mayo_challenge(hash,salt);
    let lambda=aes::lambda(key,iv);
    let y=gf::evaluate(input.span(),lambda.span());
    Some(y.lo==lo && y.hi==hi)
}

#[starknet::contract]
pub mod Mayo2 {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self:@ContractState,expected:felt252,hash:felt252,signature:Span<felt252>) -> bool {
        super::verify(expected,hash,signature).unwrap_or(false)
    }
}
