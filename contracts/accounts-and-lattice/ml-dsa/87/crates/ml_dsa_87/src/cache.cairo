//! The account's path. What a verification computes from the public key alone (tr, the expanded
//! matrix A_hat and t1_hat) is worked out once, in parts small enough for a transaction each, and
//! stored by the account (MlDsa87Account); each transaction is then checked from it.
//!
use crate::nttu;
use corelib_imports::bounded_int::{BoundedInt as ZB,UnitInt as ZU,upcast as zu};
use core::num::traits::{WrappingAdd,WrappingSub,WrappingMul};


pub const PARTS:u32=7;
const TR_FELTS:u32=1;
const HALF_FELTS:u32=51*16+4;
const CACHE_FELTS:u32=TR_FELTS+2*HALF_FELTS;

/// Part `index` of the key's work, or None for a malformed key or an index past the last part.
pub fn part(public_key: Span<felt252>, index: u32) -> Option<Array<felt252>> {
if!key_ok(public_key)||index>=PARTS{
        return None;
    }
let mut out:Array<felt252>=array![];
window(public_key,if index>3{wa(index,1)}else{index},ref out);
if index==3{
window(public_key,4,ref out);
}
    Some(out)
}

/// The windows (half, first, last, skip, len, lanes), in stream order: the window over groups
/// first..=last of half `half` (columns 4 * half to 4 * half + 3), keeping `len` felts after
/// `skip`, from `lanes` key lanes (324 when it needs tr). Parts 0 to 2 are windows 0 to 2, part 3 is windows 3 and 4, parts 4 to 6 windows 5 to 7.
const WINDOWS:[(u32,u32,u32,u32,u32,u32);8]=[(0,0,6,0,105,324),(0,6,22,9,256,4),(0,22,38,9,256,4),(0,38,50,9,204,324),(1,0,3,1,52,4),(1,3,19,5,256,4),(1,19,35,5,256,4),(1,35,50,5,256,324)];
/// Per row 0 to 7: its coefficient's weight in a cache felt, i of its pair (rows 2i and 2i + 1)
/// and the weight of its fifth coefficient.
const WEIGHTS:[(felt252,u32,felt252);8]=[(1,0,P151),(0x4000000000000,0,P200),(0x10000000000000000000000000,1,P151),(0x100000000000000000000000000000000,1,P200),(0x400000000000000000000000000000000000000000000,2,P151),(0x1000000000000000000000000000000000000000000000000000000000,2,P200),(0x800000,3,P151),(0x2000000000000000000,3,P200)];

/// Window `e` of WINDOWS: tr (or 0) first, then for each group of five
/// coefficients and each column its four felts, then (group 50) each column's last coefficient
/// with the column's tr bits; `len` felts after the first `skip` are appended to `out`.
#[inline(never)]
fn window(public_key: Span<felt252>, e: u32, ref out: Array<felt252>) {
let(h,first,last,skip,len,r)=*WINDOWS.span()[e];
let mut stream:Array<felt252>=ea();
let lanes=read_bits(public_key,0,0,0x10000000000000000,0x800000000000010f7ffffffffffffef00000000000000000000000000000001,64,r);
let rho=(*lanes.span().multi_pop_front::<4>().unwrap()).unbox();
let(t0,w)=if r==4{(0,ea().span())}else{tr_of(lanes)};
stream.append(t0);
let count=wa(wm(last,5),6);
let mut polys:Array<Span<felt252>>=ea();
let mut n=wm(h,32);
let end=wa(n,32);
while n!=end{
let(j,r)=DivRem::div_rem(n,N8);
polys.append(if j<7{
crate::sampling::rej_ntt_rho(rho,j,r,count)
}else{
t1_hat_row(public_key,r).span()
});
n=wa(n,1);
}
let ps=polys.span();
let mut o=wm(first,16);
let end=wa(wm(last,16),20);
while o!=end{
stream.append(cell(ps,o,w,h));
o=wa(o,1);
}
out.append_span(stream.span().slice(skip,len));
}

/// Felt `o` of half `h`'s stream after tr: `o / 16` the group, `o % 16 / 4` the column and
/// `o % 4` the felt; group 51 holds each column's last coefficient with its tr bits from `w`.
#[inline(always)]
fn cell(ps:Span<Span<felt252>>,o:u32,w:Span<felt252>,h:u32)->felt252{
let(g,ci)=DivRem::div_rem(o,B16);
let(c,i)=DivRem::div_rem(ci,B4);
let k=wm(g,5);
let(base,n,m,i,add)=if g==51{(wm(ci,8),255,255,4,gap(w,wa(wm(h,4),ci)))}else{(wm(c,8),wa(k,i),wa(k,4),i,crate::rowp::MARK)};
coefs(ps,base,n,m,i)+add
}

/// The column of rows `ps[base..base + 8]`: coefficient `n` of each row at its row's weight, and
/// coefficient `m` of rows 2i and 2i + 1 at 2^151 and 2^201 (no row for i = 4).
#[inline(always)]
fn coefs(ps:Span<Span<felt252>>,base:u32,n:u32,m:u32,i:u32)->felt252{
let mut acc=0;
let mut wt=WEIGHTS.span();
let mut r=base;
while let Some(x)=wt.pop_front(){
let(w,q,pm)=*x;
let p=match ps.get(r){Some(p)=>*p.unbox(),None=>ea::<felt252>().span()};
acc+=at0(p,n)*w;
if q==i{
acc+=at0(p,m)*pm;
}
r=wa(r,1);
}
acc
}
/// The weights of a felt's two fifth coefficients (`coefs`).
const P151:felt252=0x80000000000000000000000000000000000000;
const P200:felt252=0x200000000000000000000000000000000000000000000000000;
const B16:NonZero<u32>=16;
const B4:NonZero<u32>=4;
const N8:NonZero<u32>=8;
const N2:NonZero<u32>=2;
#[inline(never)]
fn wm(a:u32,b:u32)->u32{
WrappingMul::wrapping_mul(a,b)
}
#[inline(never)]
fn wa(a:u32,b:u32)->u32{
WrappingAdd::wrapping_add(a,b)
}
#[inline(never)]
fn at0(p:Span<felt252>,n:u32)->felt252{
match p.get(n){Some(x)=>*x.unbox(),None=>0}
}

#[inline(always)]
pub(crate)fn oz()->u32{
0
}

pub(crate)fn ea<T,+Drop<T>>()->Array<T>{
array![]
}

#[inline(always)]
fn key_ok(public_key:Span<felt252>)->bool{if public_key.len()!=84{return false;}let mut high:u128=0;for felt in public_key{let v:u256=(*felt).into();if v.high>=0x1000000000000000000000000000000{return false;}high=v.high;}high<0x1000000}

#[inline(never)]
fn read_bits(public_key:Span<felt252>,f:u32,skip:felt252,d:NonZero<u128>,dinv:felt252,width:u32,count:u32)->Array<u128>{let mut keys=public_key.slice(f,WrappingSub::wrapping_sub(public_key.len(),f));let mut out:Array<u128>=ea();let mut acc:felt252=0;let mut m:felt252=1;let mut nb:u32=oz();let mut skip=skip;let mut k:felt252=31;let mut lo:u128=0;let mut hi:u128=0;while out.len()!=count{if nb>=width{let a:u256=acc.into();let(q,r)=DivRem::div_rem(a.low,d);out.append(r);acc=q.into();m*=dinv;nb=WrappingSub::wrapping_sub(nb,width);}else{if k==31{let cur:u256=(*keys.pop_front().unwrap()).into();lo=cur.low;hi=cur.high;k=0;}let(q,r)=DivRem::div_rem(lo,B8);lo=q;if skip==0{acc+=r.into()*m;m*=256;nb=WrappingAdd::wrapping_add(nb,8);}else{skip-=1;}k+=1;if k==16{lo=hi;}}}out}
const B8:NonZero<u128>=0x100;
const B31:NonZero<u32>=31;

#[inline(always)]
fn gap(w:Span<felt252>,j:u32)->felt252{
let(k,b)=DivRem::div_rem(j,N2);
let w:u256=at0(w,k).into();
let w=w.low;
if b==0{(w&0xffffffc000003ffffff).into()*0x80000000000000000000000000000000000000}else{(w&0x3fffff0000003fffffc000000).into()*0x20000000000000000000000000000000}
}
/// tr = H(pk, 64) (Algorithm 8, step 6) from the key's 324 little-endian 64-bit lanes: its
/// first 251 bits as one felt, and the rest as the three words `gap` spreads over group 51.
#[inline(always)]
fn tr_of(key_lanes:Array<u128>)->(felt252,Span<felt252>){
let mut lanes=key_lanes;
lanes.append(0x1f);
lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);
lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);lanes.append(0);
lanes.append(0x8000000000000000);
let mut st=BoxTrait::new([0_u128;25]);
let mut rest=lanes.span();
while let Some(b)=rest.multi_pop_front::<17>(){
let[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16]=(*b).unbox();
let[s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,s16,s17,s18,s19,s20,s21,s22,s23,s24]=st.unbox();
st=crate::fk::keccak_f1600(BoxTrait::new([
s0^b0,s1^b1,s2^b2,s3^b3,s4^b4,s5^b5,s6^b6,s7^b7,s8^b8,s9^b9,s10^b10,
s11^b11,s12^b12,s13^b13,s14^b14,s15^b15,s16^b16,s17,s18,s19,s20,s21,s22,s23,s24,
]));
    }
let[l0,l1,l2,l3,l4,l5,l6,l7,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_]=st.unbox();
let(h3,a3)=DivRem::div_rem(l3,0x800000000000000);
let f0:felt252=l0.into()+l1.into()*0x10000000000000000+l2.into()*0x100000000000000000000000000000000+a3.into()*0x1000000000000000000000000000000000000000000000000;
let(l6h,l6l)=DivRem::div_rem(l6,0x400000000);
let w0:felt252=l4.into()+h3.into()*0x10000000000000000;
let w1:felt252=l5.into()+l6l.into()*0x10000000000000000;
let w2:felt252=l6h.into()+l7.into()*0x40000000;
(f0,array![w0,w1,w2].span())
}

#[inline(never)]
fn t1_hat_row(public_key:Span<felt252>,row:u32)->Array<felt252>{
let mut t1:Array<nttu::ZP>=ea();
let(f,b)=DivRem::div_rem(wa(32,wm(320,row)),B31);
let bits=read_bits(public_key,f,b.into(),1024,0x7fe000000000010fbc000000000000000000000000000000000000000000001,10,256);
let mut s=bits.span();
while let Some(p)=s.multi_pop_front::<2>(){
let[lo,hi]=p.unbox();
let v:felt252=lo.into()+hi.into()*0x100000000000000000000000000000;
let v:u128=v.try_into().unwrap();
t1.append(nttu::ZP{v:zu(v)});
}
let mut neg:Array<felt252>=ea();
let mut ts=t1.span();
let Some(f)=nttu::ntt_z(ref ts,nttu::qn_cell(),nttu::zw_cell()) else{return neg;};
let[g0,g1,g2]=f.groups;
scale_into(nttu::window_span(@g0),ref neg);
scale_into(nttu::window_span(@g1),ref neg);
scale_into(nttu::window_span(@g2),ref neg);
neg.append(scale_key(f.tail));
neg
}
#[inline(always)]
pub fn verify_cached(message_hash:felt252,cache:Span<felt252>,signature:Span<felt252>)->bool{
if cache.len()!=CACHE_FELTS{
return false;
}
let(c_tilde,z,re,pos)=match crate::zread::sig_parts(signature){
Some(d)=>d,
None=>{return false;},
};
let mut cols=cache;
let k0=*cols.pop_front().unwrap();
let mut tb=cols.slice(HALF_FELTS-4,HALF_FELTS+4);
let[f0,f1,f2,f3]=(*tb.multi_pop_front::<4>().unwrap()).unbox();
let mut ends=tb;
let[f4,f5,f6,f7]=(*ends.multi_pop_back::<4>().unwrap()).unbox();
let(l0,c0,a0)=split(f0);
let(l1,c1,a1)=split(f1);
let(l2,c2,a2)=split(f2);
let(l3,c3,a3)=split(f3);
let(l4,c4,a4)=split(f4);
let(l5,c5,a5)=split(f5);
let tr=match crate::keccak::lanes8t(k0,(a0+a1*0x4000000)*INV23,(a2+a3*0x4000000)*INV23,(a4+a5*0x4000000)*INV23){
Some(l)=>l,
None=>{return false;},
};
crate::verify::verify_decoded(tr,cols,tb,[f6,f7],message_hash,c_tilde,z,re,@pos,[(l0,c0),(l1,c1),(l2,c2),(l3,c3),(l4,c4),(l5,c5)])
}
const INV23:felt252=0x7fffff000000010ffffde000000000000000000000000000000000000000001;
#[inline(always)]
fn split(f:felt252)->(u128,u128,felt252){
let v:u256=f.into();
let h=v.high&0xfffffff0000001fffffc0000007fffff;
(v.low,h,v.high.into()-h.into())
}

/// Appends `scale_key` of each residue of `s` to `neg`.
#[inline(always)]
fn scale_into(s:Span<nttu::Residue>,ref neg:Array<felt252>){
let mut s=s;
while let Some(r)=s.pop_front(){neg.append(scale_key(*r));}
}
#[inline(never)]fn scale_key(r:nttu::Residue)->felt252{
let k:ZU<7615069>=7615069;
let p:ZB<0,63817446088704>=nttu::Sm(r,k);
let t:u128=zu(nttu::mod_q(zu(p)));
t.into()
}
