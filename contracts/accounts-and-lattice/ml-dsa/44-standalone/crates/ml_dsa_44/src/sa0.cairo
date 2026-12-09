use crate::kc0::{SHAKE256_RATE,absorb};
const TAU:u32=39;
use corelib_imports::bounded_int::{BoundedInt as ZB,DivRemHelper as ZD,UnitInt as ZU,bounded_int as zq,upcast as zu};
use core::internal::bounded_int::{ConstrainHelper,constrain};
const N1000000:NonZero<ZU<0x1000000>>=0x1000000;
const N100:NonZero<ZU<0x100>>=0x100;
const N10000:NonZero<ZU<0x10000>>=0x10000;
const N800000:NonZero<ZU<0x800000>>=0x800000;
type U64=ZB<0,0xffffffffffffffff>;
pub(crate)type C24=ZB<0,0xffffff>;
type C23=ZB<0,0x7fffff>;
type B1=ZB<0,1>;
type R40=ZB<0,0xffffffffff>;
type R16=ZB<0,0xffff>;
type R8=ZB<0,0xff>;
type R56=ZB<0,0xffffffffffffff>;
type R48=ZB<0,0xffffffffffff>;
impl D24 of ZD<U64,ZU<0x1000000>>{type DivT=R40;type RemT=C24;}
impl D24b of ZD<R40,ZU<0x1000000>>{type DivT=R16;type RemT=C24;}
impl D8 of ZD<U64,ZU<0x100>>{type DivT=R56;type RemT=R8;}
impl D24c of ZD<R56,ZU<0x1000000>>{type DivT=ZB<0,0xffffffff>;type RemT=C24;}
impl D24d of ZD<ZB<0,0xffffffff>,ZU<0x1000000>>{type DivT=R8;type RemT=C24;}
impl D16 of ZD<U64,ZU<0x10000>>{type DivT=R48;type RemT=R16;}
impl D24e of ZD<R48,ZU<0x1000000>>{type DivT=C24;type RemT=C24;}
impl D23 of ZD<C24,ZU<0x800000>>{type DivT=B1;type RemT=C23;}
impl KQ of ConstrainHelper<C23,8380417>{
type LowT=ZB<0,8380416>;
type HighT=ZB<8380417,0x7fffff>;
}
type Q104=ZB<0,0xffffffffffffffffffffffffff>;
type Q80=ZB<0,0xffffffffffffffffffff>;
type Q120=ZB<0,0xffffffffffffffffffffffffffffff>;
type Q96=ZB<0,0xffffffffffffffffffffffff>;
type Q72=ZB<0,0xffffffffffffffffff>;
type Q112=ZB<0,0xffffffffffffffffffffffffffff>;
type Q88=ZB<0,0xffffffffffffffffffffff>;
impl W24a of ZD<u128,ZU<0x1000000>>{type DivT=Q104;type RemT=C24;}
impl W24b of ZD<Q104,ZU<0x1000000>>{type DivT=Q80;type RemT=C24;}
impl W8a of ZD<u128,ZU<0x100>>{type DivT=Q120;type RemT=R8;}
impl W24c of ZD<Q120,ZU<0x1000000>>{type DivT=Q96;type RemT=C24;}
impl W24d of ZD<Q96,ZU<0x1000000>>{type DivT=Q72;type RemT=C24;}
impl W16a of ZD<u128,ZU<0x10000>>{type DivT=Q112;type RemT=R16;}
impl W24e of ZD<Q112,ZU<0x1000000>>{type DivT=Q88;type RemT=C24;}
#[inline(always)]
pub(crate)fn candidates(l0:u128,l1:u128,l2:u128,ref a:Array<C24>){
let(x,c0)=zq::div_rem(l0,N1000000);
let(c2_low,c1)=zq::div_rem(x,N1000000);
let(x,c2_high)=zq::div_rem(l1,N100);
let(x,c3)=zq::div_rem(x,N1000000);
let(c5_low,c4)=zq::div_rem(x,N1000000);
let(x,c5_high)=zq::div_rem(l2,N10000);
let(c7,c6)=zq::div_rem(x,N1000000);
keep(c0,ref a);
keep(c1,ref a);
let c2:felt252=zu::<Q80,felt252>(c2_low)+zu::<R8,felt252>(c2_high)*0x10000;
keep(c2.try_into().unwrap(),ref a);
keep(c3,ref a);
keep(c4,ref a);
let c5:felt252=zu::<Q72,felt252>(c5_low)+zu::<R16,felt252>(c5_high)*0x100;
keep(c5.try_into().unwrap(),ref a);
keep(c6,ref a);
let c7:felt252=zu::<Q88,felt252>(c7);
keep(c7.try_into().unwrap(),ref a);
}
impl K1 of ConstrainHelper<C24,8380417>{
type LowT=ZB<0,8380416>;
type HighT=ZB<8380417,0xffffff>;
}
impl K2 of ConstrainHelper<ZB<8380417,0xffffff>,0x800000>{
type LowT=ZB<8380417,0x7fffff>;
type HighT=ZB<0x800000,0xffffff>;
}
impl K3 of ConstrainHelper<ZB<0x800000,0xffffff>,16769025>{
type LowT=ZB<0x800000,16769024>;
type HighT=ZB<16769025,0xffffff>;
}
#[inline(always)]
pub(crate)fn keep(candidate:C24,ref a:Array<C24>){
if let Ok(c)=constrain::<C24,8380417>(candidate){
a.append(zu(c));
}
}
pub fn expand_a(rho:Span<u8>)->Array<Span<C24>>{
let mut b=rho;
let mut lanes:Array<u128>=array![];
let mut l=0;
while l !=4{
let mut v:u128=0;
let mut scale:u128=1;
let mut k=0;
while k !=8{
v+=(*b.pop_front().unwrap()).into()*scale;
if k !=7{
scale*=256;
}
k+=1;
}
lanes.append(v);
l+=1;
}
expand_a_lanes(*lanes.at(0),*lanes.at(1),*lanes.at(2),*lanes.at(3))
}
pub fn expand_a_lanes(r0:u128,r1:u128,r2:u128,r3:u128)->Array<Span<C24>>{
let mut out:Array<Span<C24>>=array![];
crate::x2::expand_a_from(r0,r1,r2,r3,0,ref out);
out
}
pub(crate)const BIT:[u128;128]=[
0x1,0x2,0x4,0x8,0x10,0x20,0x40,0x80,0x100,0x200,0x400,0x800,0x1000,0x2000,0x4000,
0x8000,0x10000,0x20000,0x40000,0x80000,0x100000,0x200000,0x400000,0x800000,0x1000000,
0x2000000,0x4000000,0x8000000,0x10000000,0x20000000,0x40000000,0x80000000,0x100000000,
0x200000000,0x400000000,0x800000000,0x1000000000,0x2000000000,0x4000000000,0x8000000000,
0x10000000000,0x20000000000,0x40000000000,0x80000000000,0x100000000000,0x200000000000,
0x400000000000,0x800000000000,0x1000000000000,0x2000000000000,0x4000000000000,
0x8000000000000,0x10000000000000,0x20000000000000,0x40000000000000,0x80000000000000,
0x100000000000000,0x200000000000000,0x400000000000000,0x800000000000000,
0x1000000000000000,0x2000000000000000,0x4000000000000000,0x8000000000000000,
0x10000000000000000,0x20000000000000000,0x40000000000000000,0x80000000000000000,
0x100000000000000000,0x200000000000000000,0x400000000000000000,0x800000000000000000,
0x1000000000000000000,0x2000000000000000000,0x4000000000000000000,0x8000000000000000000,
0x10000000000000000000,0x20000000000000000000,0x40000000000000000000,0x80000000000000000000,
0x100000000000000000000,0x200000000000000000000,0x400000000000000000000,0x800000000000000000000,
0x1000000000000000000000,0x2000000000000000000000,0x4000000000000000000000,0x8000000000000000000000,
0x10000000000000000000000,0x20000000000000000000000,0x40000000000000000000000,0x80000000000000000000000,
0x100000000000000000000000,0x200000000000000000000000,0x400000000000000000000000,0x800000000000000000000000,
0x1000000000000000000000000,0x2000000000000000000000000,0x4000000000000000000000000,0x8000000000000000000000000,
0x10000000000000000000000000,0x20000000000000000000000000,0x40000000000000000000000000,0x80000000000000000000000000,
0x100000000000000000000000000,0x200000000000000000000000000,0x400000000000000000000000000,0x800000000000000000000000000,
0x1000000000000000000000000000,0x2000000000000000000000000000,0x4000000000000000000000000000,0x8000000000000000000000000000,
0x10000000000000000000000000000,0x20000000000000000000000000000,0x40000000000000000000000000000,0x80000000000000000000000000000,
0x100000000000000000000000000000,0x200000000000000000000000000000,0x400000000000000000000000000000,0x800000000000000000000000000000,
0x1000000000000000000000000000000,0x2000000000000000000000000000000,0x4000000000000000000000000000000,0x8000000000000000000000000000000,
0x10000000000000000000000000000000,0x20000000000000000000000000000000,0x40000000000000000000000000000000,0x80000000000000000000000000000000,
];
pub fn ball_offsets_lanes(l0:u128,l1:u128,l2:u128,l3:u128)->Array<u32>{
let h:u128=0x10000000000000000;
ball_offsets(
crate::k2::keccak_f1600_x2(
[l0*h,l1*h,l2*h,l3*h,0x1f*h,0,0,0,0,0,0,0,0,0,0,0,0x8000000000000000*h,0,0,0,0,0,0,0,0],
),
)
}
pub fn ball_offsets_bytes(c_tilde:Span<u8>)->Array<u32>{
let[s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,s16,s17,s18,s19,s20,s21,s22,s23,s24]=absorb(c_tilde,SHAKE256_RATE);
let h:u128=0x10000000000000000;
ball_offsets([s0*h,s1*h,s2*h,s3*h,s4*h,s5*h,s6*h,s7*h,s8*h,s9*h,s10*h,s11*h,s12*h,s13*h,s14*h,s15*h,s16*h,s17*h,s18*h,s19*h,s20*h,s21*h,s22*h,s23*h,s24*h])
}
impl Hl64 of ZD<u128,ZU<0x10000000000000000>>{type DivT=U64;type RemT=U64;}
impl Bd56 of ZD<R56,ZU<0x100>>{type DivT=R48;type RemT=R8;}
impl Bd48 of ZD<R48,ZU<0x100>>{type DivT=R40;type RemT=R8;}
impl Bd40 of ZD<R40,ZU<0x100>>{type DivT=ZB<0,0xffffffff>;type RemT=R8;}
impl Bd32 of ZD<ZB<0,0xffffffff>,ZU<0x100>>{type DivT=C24;type RemT=R8;}
impl Bd24 of ZD<C24,ZU<0x100>>{type DivT=R16;type RemT=R8;}
impl Bd16 of ZD<R16,ZU<0x100>>{type DivT=R8;type RemT=R8;}
impl SignBit of ZD<U64,ZU<2>>{type DivT=ZB<0,0x7fffffffffffffff>;type RemT=B1;}
impl J128 of ConstrainHelper<R8,128>{type LowT=ZB<0,127>;type HighT=ZB<128,255>;}
impl JHi of corelib_imports::bounded_int::bounded_int::SubHelper<ZB<128,255>,ZU<128>>{type Result=ZB<0,127>;}
impl OffM of corelib_imports::bounded_int::MulHelper<B1,ZU<256>>{type Result=ZB<0,256>;}
impl OffA of corelib_imports::bounded_int::AddHelper<ZB<0,256>,ZU<256>>{type Result=ZB<256,512>;}
impl OffS of corelib_imports::bounded_int::bounded_int::SubHelper<ZB<256,512>,R8>{type Result=ZB<1,512>;}
/// A hit: position `j` already held a sign, which moves to `i`; `off` is the new entry for `j`.
#[inline(never)]
fn ball_hit(ref list:Array<u32>,ref hi:u128,i:u32,j:u32,off:u32){
let mut moved:u32=0;
let mut new:Array<u32>=array![];
let plus=256-j;
let minus=512-j;
for e in list.span(){
let o=*e;
if o==plus{
moved=256-i;
}else if o==minus{
moved=512-i;
}else{
new.append(o);
}
}
new.append(off);
new.append(moved);
list=new;
hi=hi+*BIT.span().at(i-128);
}
/// One SampleInBall draw: byte `j` against the current index `i` (skipped when j > i).
#[inline(always)]
fn bstep(j:R8,ref signs:U64,ref lo:u128,ref hi:u128,ref list:Array<u32>,ref i:u32,two:NonZero<ZU<2>>,k256:ZU<256>,n128:ZU<128>,bit:Span<u128>){
let ju:u32=zu(j);
if ju>i{
return;
}
let(rest,sb)=zq::div_rem(signs,two);
signs=zu(rest);
let off:u32=zu(zq::sub(zq::add(zq::mul(sb,k256),k256),j));
match constrain::<R8,128>(j){
Ok(jl)=>{
let b=*bit.at(zu(jl));
if lo&b==0{
lo=lo+b;
list.append(off);
}else{
ball_hit(ref list,ref hi,i,ju,off);
}
},
Err(jh)=>{
let b=*bit.at(zu(zq::sub(jh,n128)));
if hi&b==0{
hi=hi+b;
list.append(off);
}else{
ball_hit(ref list,ref hi,i,ju,off);
}
},
}
i+=1;
}
pub(crate)fn ball_offsets(state:[u128;25])->Array<u32>{
let st=state.span();
let ns:NonZero<ZU<0x10000000000000000>>=0x10000000000000000;
let(signs,_)=zq::div_rem(*st.at(0),ns);
let mut signs:U64=signs;
let mut words=st.slice(1,16);
let two:NonZero<ZU<2>>=2;
let n8:NonZero<ZU<0x100>>=N100;
let k256:ZU<256>=256;
let n128:ZU<128>=128;
let bit=BIT.span();
let mut lo:u128=0;
let mut hi:u128=0;
let mut list:Array<u32>=array![];
let mut i:u32=256-TAU;
let mut slow=false;
loop{
let w=match words.pop_front(){
Some(w)=>*w,
None=>{
slow=true;
break;
},
};
let(w,_)=zq::div_rem(w,ns);
let(w,b0)=zq::div_rem(w,n8);
bstep(b0,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(w,b1)=zq::div_rem(w,n8);
bstep(b1,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(w,b2)=zq::div_rem(w,n8);
bstep(b2,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(w,b3)=zq::div_rem(w,n8);
bstep(b3,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(w,b4)=zq::div_rem(w,n8);
bstep(b4,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(w,b5)=zq::div_rem(w,n8);
bstep(b5,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
let(b7,b6)=zq::div_rem(w,n8);
bstep(b6,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
bstep(b7,ref signs,ref lo,ref hi,ref list,ref i,two,k256,n128,bit);
if i==256{break;}
};
if slow{
return ball_slow(state,zu(signs),lo,hi,list,i);
}
list
}
#[inline(always)]
fn ball_step(bit:Span<u128>,ref lo:u128,ref hi:u128,ref list:Array<u32>,i:u32,j:u32,s:u32){
let hit=if j<128{
let b=*bit.at(j);
if lo&b==0{
lo=lo+b;
false
}else{
true
}
}else{
let b=*bit.at(j-128);
if hi&b==0{
hi=hi+b;
false
}else{
true
}
};
if hit{
ball_hit(ref list,ref hi,i,j,s-j);
}else{
list.append(s-j);
}
}
fn ball_slow(state:[u128;25],signs:u128,lo:u128,hi:u128,list:Array<u32>,i:u32)->Array<u32>{
let mut signs=signs;
let mut lo=lo;
let mut hi=hi;
let mut list=list;
let mut i=i;
let mut st=crate::k2::keccak_f1600_x2(state);
let mut words=st.span().slice(0,17);
let mut cur:u128=0;
let mut left:u32=0;
let two:NonZero<u128>=2_u128.try_into().unwrap();
let byte:NonZero<u128>=256_u128.try_into().unwrap();
let bit=BIT.span();
while i !=256{
if left==0{
let w=match words.pop_front(){
Some(w)=>*w,
None=>{
st=crate::k2::keccak_f1600_x2(st);
let mut l=st.span().slice(0,17);
let first=*l.pop_front().unwrap();
words=l;
first
},
};
let(_,c)=crate::x2::halves(w);
cur=c;
left=8;
}
let(rest,b)=DivRem::div_rem(cur,byte);
cur=rest;
left-=1;
let j:u32=b.try_into().unwrap();
if j<=i{
let(rest,sign)=DivRem::div_rem(signs,two);
signs=rest;
let s:u32=if sign==0{
256
}else{
512
};
ball_step(bit,ref lo,ref hi,ref list,i,j,s);
i+=1;
}
}
list
}
// qalias
