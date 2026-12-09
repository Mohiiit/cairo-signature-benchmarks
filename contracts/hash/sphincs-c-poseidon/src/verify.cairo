use core::integer::u128_byte_reverse;
use core::poseidon::poseidon_hash_span;
use crate::hashes::{Poseidon,Prefix,chain as advance};
use crate::wire::unpack;

const B32:u128=0x100000000;
const B64:u128=0x10000000000000000;
const B96:u128=0x1000000000000000000000000;


fn addr(kind:u128,key:u128) -> u128 {
    u128_byte_reverse(kind * B96 + key * B64)
}

fn last(height:u128,index:u128) -> u64 {
    (u128_byte_reverse(height*B32+index)/B64).try_into().unwrap()
}

fn climb(pre:@Prefix, mut index:u128, mut node:u128, height:u128, ref nodes:Span<u128>) -> Option<u128> {
    let mut z=0_u128;
    while z<height {
        z+=1;
        let sibling=*nodes.pop_front()?;
        let (x,y)=if index%2==0 { (node,sibling) } else { (sibling,node) };
        index/=2;
        node=Poseidon::h(pre,last(z,index),x,y);
    }
    Some(node)
}

fn counter(cs:Span<u128>, i:u32) -> Option<u128> {
    let mut word=*cs.at(i/4);
    let mut n=i%4;
    while n!=0 { word/=B32; n-=1; }
    let c=word%B32;
    if c==0 { return None; }
    Some(c)
}

fn checksum(mut code:u128, small:bool) -> Option<Span<u128>> {
    let (mut n, w, target) = if small { (18_u32,128_u128,1143_u128) } else { (32,16,240) };
    let mut sum=0_u128;
    let mut digits=array![];
    while n>0 {
        let v=code%w;
        digits.append(v);
        sum+=v;
        code/=w;
        n-=1;
    }
    if code!=0 || sum!=target { return None; }
    Some(digits.span())
}

pub fn verify(profile:u32,expected:felt252,hash:felt252,signature:Span<felt252>) -> Option<()> {
    if profile != 0 {return None;}
    let (size,count,fors_h,k,d,tree_h) = (483_u32,926_u32,9_u128,19_u128,21_u32,3_u128);
    if signature.len()!=size || poseidon_hash_span(signature.slice(0,2))!=expected { return None; }
    let seed:u128=(*signature.at(0)).try_into()?;
    let root:u128=(*signature.at(1)).try_into()?;
    let data=unpack(signature.slice(2,size-2))?;
    let mut nodes=data.slice(0,count);
    let cs=data.slice(count,data.len()-count);
    let r=*nodes.pop_front()?;
    let m:u256=hash.into();
    let input=array![r,seed,root,u128_byte_reverse(m.high),u128_byte_reverse(m.low)];
    let extra=Some(counter(cs,0)?.try_into()?);
    let mut bits=Poseidon::many(input.span(),extra);
    let hi=u128_byte_reverse(bits.high);
    if bits.low%256!=0 { return None; }
    bits/=256;
    let (mut idx,mut leaf,radix)=((hi/256)%0x1000000000000000,hi%8,8);
    let tree=u128_byte_reverse(idx);
    let pre=Poseidon::prefix(seed,tree,addr(3,leaf));
    let mut roots=array![seed,tree,addr(4,leaf)];
    let bound=if fors_h==9 {512_u128} else {8192_u128};
    let mut i=0_u128;
    while i<k {
        let j=i*bound+bits.low%bound;
        bits/=bound.into();
        let sk=*nodes.pop_front()?;
        let node=Poseidon::f(@pre,last(0,j),sk);
        roots.append(climb(@pre,j,node,fors_h,ref nodes)?);
        i+=1;
    }
    let mut node=Poseidon::many(roots.span(),None).low;

    let mut layer=0_u32;
    while layer<d {
        let l:u128=layer.into();
        let t=u128_byte_reverse(l*B96+idx);
        let c=counter(cs,layer+1)?;
        let prefix=Poseidon::prefix(seed,t,addr(7,leaf));
        let digits=checksum(Poseidon::f(@prefix,c.try_into()?,node),false)?;
        let prefix=Poseidon::prefix(seed,t,addr(0,leaf));
        let mut ends=array![seed,t,addr(1,leaf)];
        let mut chain=0_u128;
        for digit in digits {
            let x=advance(@prefix,chain,*digit,*nodes.pop_front()?);
            ends.append(x);
            chain+=1;
        }
        let acc=Poseidon::many(ends.span(),None).low;
        let path=Poseidon::prefix(seed,t,addr(2,0));
        node=climb(@path,leaf,acc,tree_h,ref nodes)?;
        leaf=idx%radix;
        idx/=radix;
        layer+=1;
    }
    if node==root && nodes.is_empty() { Some(()) } else { None }
}
