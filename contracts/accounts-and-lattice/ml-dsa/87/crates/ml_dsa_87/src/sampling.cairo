//! ExpandA and SampleInBall (FIPS 204, Section 7.3).
use crate::keccak;
use crate::fk;

use core::dict::Felt252Dict;
use keccak::{SHAKE128_RATE,absorb,keccak_f1600};
use crate::ntt::Q;
use corelib_imports::bounded_int::{AddHelper,BoundedInt,DivRemHelper,MulHelper,UnitInt,bounded_int_div_rem,downcast,upcast};
use corelib_imports::bounded_int as bint;
use core::internal::OptionRev;
use core::internal::bounded_int::{ConstrainHelper,TrimMaxHelper,constrain,trim_max};
use crate::nttu::ZP;
extern fn bitwise(lhs:u128,rhs:u128)->(u128,u128,u128)implicits(core::integer::Bitwise)nopanic;

const BALL_START: B7 = 68;

/// RejNTTPoly (Algorithm 30, with CoeffFromThreeBytes, Algorithm 14): a uniform NTT-domain
/// polynomial from SHAKE-128 of `seed`. The candidates are the output's 3-byte little-endian
/// integers with bit 23 dropped, kept when below q, read straight from the state: a block's 21
/// lanes are 7 runs of 3 lanes, 8 candidates each. Whole blocks are read, so the polynomial is
/// the first 256 kept.
pub fn rej_ntt_poly(seed: Span<u8>) -> Span<felt252> {
    let mut state = absorb(seed, SHAKE128_RATE);
    let mut a: Array<felt252> = array![];
    loop {
        let [
            l0,
            l1,
            l2,
            l3,
            l4,
            l5,
            l6,
            l7,
            l8,
            l9,
            l10,
            l11,
            l12,
            l13,
            l14,
            l15,
            l16,
            l17,
            l18,
            l19,
            l20,
            _,
            _,
            _,
            _,
        ] =
            state;
        candidates(l0, l1, l2, ref a);
        candidates(l3, l4, l5, ref a);
        candidates(l6, l7, l8, ref a);
        candidates(l9, l10, l11, ref a);
        candidates(l12, l13, l14, ref a);
        candidates(l15, l16, l17, ref a);
        candidates(l18, l19, l20, ref a);
        if a.len() >= 256 {
            break;
        }
        state = keccak_f1600(state);
    }
    a.span().slice(0, 256)
}

#[inline(always)]
pub fn rej_ntt_rho(rho:[u128;4],s:u32,r:u32,count:u32)->Span<felt252>{
let[r0,r1,r2,r3]=rho;
let c:UnitInt<0x100>=0x100;
let t:BoundedInt<0,0xffffffff00>=crate::nttu::Sm(r,c);
let o:UnitInt<0x1f0000>=0x1f0000;
let l4:BoundedInt<0,0x100fffffeff>=crate::nttu::sA(s,t);
let l4:BoundedInt<0x1f0000,0x101001efeff>=crate::nttu::sA(l4,o);
let l4:u128=upcast(l4);
let z=z0();
let state=fk::keccak_f1600(BoxTrait::new(
[r0,r1,r2,r3,l4,z,z,z,z,z,z,z,z,z,z,z,z,z,z,z,0x8000000000000000,z,z,z,z],
));
rej_more(state,array![],count).span()
}
/// Zero as a run-time value: storing it takes a shorter instruction than storing a constant.
#[inline(never)]
pub(crate) fn z0()->u128{0}
#[inline(never)]
fn rej_more(state:Box<[u128;25]>,mut a:Array<felt252>,count:u32)->Array<felt252>{
let mut sp=lanes_of(@state);
while let Some(t)=sp.multi_pop_front::<3>(){
let[l0,l1,l2]=t.unbox();
candidates_b(l0,l1,l2,ref a);if a.len()>=count{break;}if sp.len()==4{break;}
}
if a.len()>=count{return a;}
rej_more(fk::keccak_f1600(state),a,count)
}
#[inline(always)]
pub(crate) fn lanes_of(state:@Box<[u128;25]>)->Span<u128>{
BoxTrait::as_snapshot(state).span()
}
const TWO8: NonZero<u128> = 0x100;
const TWO16: NonZero<u128> = 0x10000;
const TWO24: NonZero<u128> = 0x1000000;

/// The 8 candidates in 3 consecutive lanes (24 bytes, bits 24k to 24k + 23 for candidate k).
#[inline(always)]
fn candidates(l0: u128, l1: u128, l2: u128, ref a: Array<felt252>) {
    let (x, c0) = DivRem::div_rem(l0, TWO24);
    let (c2_low, c1) = DivRem::div_rem(x, TWO24);
    let (x, c2_high) = DivRem::div_rem(l1, TWO8);
    let (x, c3) = DivRem::div_rem(x, TWO24);
    let (c5_low, c4) = DivRem::div_rem(x, TWO24);
    let (x, c5_high) = DivRem::div_rem(l2, TWO16);
    let (c7, c6) = DivRem::div_rem(x, TWO24);
    keep(c0, ref a);
    keep(c1, ref a);
    keep(c2_low + c2_high * 0x10000, ref a);
    keep(c3, ref a);
    keep(c4, ref a);
    keep(c5_low + c5_high * 0x100, ref a);
    keep(c6, ref a);
    keep(c7, ref a);
}

/// A candidate with bit 23 dropped (CoeffFromThreeBytes), kept when below q.
#[inline(always)]
fn keep(candidate: u128, ref a: Array<felt252>) {
    let coeff = candidate & 0x7fffff;
    if coeff < Q.into() {
        a.append(coeff.into());
    }
}

/// ExpandA (Algorithm 32): A_hat[r][s] = RejNTTPoly(rho || s || r), at index 7 * r + s.
pub fn expand_a(rho: Span<u8>) -> Array<Span<felt252>> {
    let mut out: Array<Span<felt252>> = array![];
    let mut r: u8 = 0;
    while r != 8 {
        out.append_span(expand_a_row(rho, r).span());
        r += 1;
    }
    out
}

/// Row r of ExpandA: A_hat[r][s] for s in 0..7.
pub fn expand_a_row(rho: Span<u8>, r: u8) -> Array<Span<felt252>> {
    let mut out: Array<Span<felt252>> = array![];
    let mut s: u8 = 0;
    while s != 7 {
        let mut seed: Array<u8> = array![];
        seed.append_span(rho);
        seed.append(s);
        seed.append(r);
        out.append(rej_ntt_poly(seed.span()));
        s += 1;
    }
    out
}

/// SampleInBall (Algorithm 29) from c_tilde: TAU coefficients of +-1, as values mod q. The first
/// 8 bytes of SHAKE-256(c_tilde) are the signs, least significant bit first.
pub fn sample_in_ball(c_tilde: Span<u8>) -> Array<felt252> {
let mut l:Array<u128> =array![];
let mut k=0;
while k!=8{
let mut v:u128=0;
let mut sc:u128=1;
for b in c_tilde.slice(8*k,8){
v+=(*b).into()*sc;
if sc!=0x100000000000000{
sc*=256;
}
}
l.append(v);
k+=1;
}
let mut out:Array<felt252> =array![];
for x in sample_in_ball_lanes([*l[0],*l[1],*l[2],*l[3],*l[4],*l[5],*l[6],*l[7]]){
let v:u128=(upcast::<_,felt252>(x.v)+0x100000000000000000000000000001).try_into().unwrap();
let(hi,lo)=DivRem::div_rem(v,0x100000000000000000000000000000);
out.append(ball_mod_q(lo));
out.append(ball_mod_q(hi));
}
out
}
fn ball_mod_q(v:u128)->felt252{
if v==0{
8380416
}else{
(v-1).into()
}
}
pub fn sample_in_ball_lanes(c_tilde:[u128;8])->Array<ZP>{
let[c0,c1,c2,c3,c4,c5,c6,c7]=c_tilde;
sample_in_ball_state(keccak_f1600([
c0,c1,c2,c3,c4,c5,c6,c7,0x1f,0,0,0,0,0,0,0,0x8000000000000000,0,0,0,0,0,0,0,0,
]))
}
#[inline(always)]pub(crate)fn sample_in_ball_first(rate:[L64;10],more:crate::k2::Tail,tr:[fk::u;8],message_hash:felt252,c_tilde:[fk::u;8])->Array<ZP>{
let e=match ball_first(rate){
Ok(e)=>e,
Err(r)=>match ball_last(crate::k2::tail7(more),r){
Ok(e)=>e,
Err(rest)=>{
let[c0,c1,c2,c3,c4,c5,c6,c7]=c_tilde;let z=z0();
ball_more(fk::keccak_f1600(BoxTrait::new([upcast(c0),upcast(c1),upcast(c2),upcast(c3),upcast(c4),upcast(c5),upcast(c6),upcast(c7),0x1f,z,z,z,z,z,z,z,0x8000000000000000,z,z,z,z,z,z,z,z])),rest)
},
},
};
ball_out(e)
}
#[inline(always)]pub fn sample_in_ball_state(first:[u128;25])->Array<ZP>{
let[l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,l10,l11,l12,l13,l14,l15,l16,_,_,_,_,_,_,_,_]=first;
let z=d(0);
match ball_lanes([d(l0),d(l1),d(l2),d(l3),d(l4),d(l5),d(l6),d(l7),d(l8),d(l9)],[fk::aa(z,d(l10)),fk::aa(z,d(l11)),fk::aa(z,d(l12)),fk::aa(z,d(l13)),fk::aa(z,d(l14)),fk::aa(z,d(l15)),fk::aa(z,d(l16))]){
Ok(e)=>ball_done(e),
Err(rest)=>ball_done(ball_more(BoxTrait::new(first),rest)),
}
}
fn d(l:u128)->L64{
downcast(l).unwrap()
}
type SB24=BoundedInt<0,0xffffff>;
type SB16=BoundedInt<0,0xffff>;
type SB8=BoundedInt<0,0xff>;
type SB32=BoundedInt<0,0xffffffff>;
const SN32:NonZero<Qc> =0x100000000;
impl SDL of DivRemHelper<L64,Qc>{type DivT=SB32;type RemT=SB32;}
impl SD32 of DivRemHelper<SB32,Qa>{type DivT=SB24;type RemT=SB8;}
impl SD24 of DivRemHelper<SB24,Qa>{type DivT=SB16;type RemT=SB8;}
impl SD16 of DivRemHelper<SB16,Qa>{type DivT=SB8;type RemT=SB8;}
/// One SampleInBall step for byte j at position i (stored as i - 128). Returns the next cursor;
/// 128 ends the scan. Indices are below 128 and sign words below 2^128, so the lookup failure
/// arms are unreachable; they take the end-of-scan exit.
#[inline(always)]
fn bstep(j:SB8,i:B7,ref signs:L64,ref ol:u128,ref oh:u128,ref nl:felt252,ref nh:felt252,pow:@Array<u128>,t2:NonZero<UnitInt<2>>)->Cursor{
let one:UnitInt<1>=1;
let next:BoundedInt<1,128>=crate::nttu::sA(i,one);
match constrain::<SB8,128>(j){
Ok(lo)=>{
let(rest,s)=bounded_int_div_rem(signs,t2);
signs=upcast(rest);
let sf:felt252=upcast(s);
let Some(bj)=pow.get(upcast::<B7,u32>(lo)) else {return upcast(C128);};let bj= *bj.unbox();
let(a,_,o)=bitwise(ol,bj);
let Some(occupied)=TryInto::<u128,NonZero<u128>>::try_into(a) else {
ol=o;
nl+=sf*bj.into();
return upcast(next);
};
let Some(bi)=pow.get(upcast::<B7,u32>(i)) else {return upcast(C128);};let bi= *bi.unbox();
let Some(old)=bit_at(nl,occupied,t2) else {return upcast(C128);};
oh+=bi;
nh+=old*bi.into();
nl+=(sf-old)*bj.into();
return upcast(next);
},
Err(hi)=>{
let h=bint::bounded_int::sub(hi,C128);
if upcast::<B7,u32>(h)>upcast::<B7,u32>(i){
return upcast(i);
}
let(rest,s)=bounded_int_div_rem(signs,t2);
signs=upcast(rest);
let sf:felt252=upcast(s);
let Some(bj)=pow.get(upcast::<B7,u32>(h)) else {return upcast(C128);};let bj= *bj.unbox();
let(a,_,o)=bitwise(oh,bj);
let Some(occupied)=TryInto::<u128,NonZero<u128>>::try_into(a) else {
oh=o;
nh+=sf*bj.into();
return upcast(next);
};
let Some(bi)=pow.get(upcast::<B7,u32>(i)) else {return upcast(C128);};let bi= *bi.unbox();
let Some(old)=bit_at(nh,occupied,t2) else {return upcast(C128);};
oh+=bi;
nh+=old*bi.into()+(sf-old)*bj.into();
upcast(next)
},
}
}
type B7=BoundedInt<0,127>;
type Cursor=BoundedInt<0,128>;
impl TrimCursor of TrimMaxHelper<Cursor>{type Target=B7;}
type SB8H=BoundedInt<128,255>;
const C128:UnitInt<128> =128;
impl SB8Con of ConstrainHelper<SB8,128>{
type LowT=B7;
type HighT=SB8H;
}
impl SB8Sub of bint::bounded_int::SubHelper<SB8H,UnitInt<128>>{
type Result=B7;
}
/// Bit log2(b) of m, or None when m is not a u128.
#[inline(always)]
fn bit_at(m:felt252,b:NonZero<u128>,t2:NonZero<UnitInt<2>>)->Option<felt252>{
let mu:u128=m.try_into()?;
let(q,_)=DivRem::div_rem(mu,b);
let(_,r)=bounded_int_div_rem(upcast::<u128,B128>(q),t2);
Some(upcast(r))
}

#[inline(always)]
fn ball_lanes(first:[L64;10],more:[u128;7])->Result<BallEnd,BallRest>{match ball_first(first){Ok(c)=>Ok(c),Err(r)=>ball_last(more,r)}}
#[inline(always)]
fn ball_first(first:[L64;10])->Result<BallEnd,BallRest>{
let[l0,l1,l2,l3,l4,l5,l6,l7,l8,l9]=first;
let mut signs:L64=l0;
let mut hs:Array<L64> =array![];
hs.append(l1);
hs.append(l2);
hs.append(l3);
hs.append(l4);
hs.append(l5);
hs.append(l6);
hs.append(l7);
hs.append(l8);
hs.append(l9);
let mut ol:u128=0;
let mut oh:u128=0;
let mut nl:felt252=0;
let mut nh:felt252=0;
let mut i:B7=BALL_START;
if ball_scan(hs.span(),ref i,ref signs,ref ol,ref oh,ref nl,ref nh){
return Ok((ol,oh,nl,nh));
}
Err((i,signs,ol,oh,nl,nh))}
#[inline(always)]
fn ball_last(more:[u128;7],rest:BallRest)->Result<BallEnd,BallRest>{
let(mut i,mut signs,mut ol,mut oh,mut nl,mut nh)=rest;
let[l10,l11,l12,l13,l14,l15,l16]=more;
let mut hs:Array<L64> =array![];
let(l,_)=keccak::hb(l10);hs.append(l);
let(l,_)=keccak::hb(l11);hs.append(l);
let(l,_)=keccak::hb(l12);hs.append(l);
let(l,_)=keccak::hb(l13);hs.append(l);
let(l,_)=keccak::hb(l14);hs.append(l);
let(l,_)=keccak::hb(l15);hs.append(l);
let(l,_)=keccak::hb(l16);hs.append(l);
if ball_scan(hs.span(),ref i,ref signs,ref ol,ref oh,ref nl,ref nh){
return Ok((ol,oh,nl,nh));
}
Err((i,signs,ol,oh,nl,nh))
}
#[inline(always)]
fn ball_scan(hs:Span<L64>,ref i:B7,ref signs:L64,ref ol:u128,ref oh:u128,ref nl:felt252,ref nh:felt252)->bool{
bsr(hs,ref i,ref signs,ref ol,ref oh,ref nl,ref nh,powers::span().into(),B256,TWO)
}
// Split a lane only when reached. Visit its low word before its high word.
fn bsr(hs:Span<L64>,ref i:B7,ref signs:L64,ref ol:u128,ref oh:u128,ref nl:felt252,ref nh:felt252,pow:@Array<u128>,dv:NonZero<Qa>,t2:NonZero<UnitInt<2>>)->bool{
let mut hs=hs;
match hs.pop_front(){
Some(hv)=>{
let(hi,lo)=bounded_int_div_rem(*hv,SN32);
let(r,b)=bounded_int_div_rem(lo,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let(r,b)=bounded_int_div_rem(r,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let(r,b)=bounded_int_div_rem(r,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let OptionRev::Some(k)=trim_max(bstep(r,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let(r,b)=bounded_int_div_rem(hi,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let(r,b)=bounded_int_div_rem(r,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let(r,b)=bounded_int_div_rem(r,dv);
let OptionRev::Some(k)=trim_max(bstep(b,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
let OptionRev::Some(k)=trim_max(bstep(r,i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,t2)) else {return true;};
i=k;
bsr(hs,ref i,ref signs,ref ol,ref oh,ref nl,ref nh,pow,dv,t2)
},
None=>false,
}
}
/// The final SampleInBall state: membership masks and sign words of the low and high halves.
type BallEnd=(u128,u128,felt252,felt252);
#[inline(never)]
fn ball_done(e:BallEnd)->Array<ZP>{
ball_out(e)
}
/// Expands a final SampleInBall state into the challenge polynomial's coefficients.
#[inline(always)]
fn ball_out(e:BallEnd)->Array<ZP>{
let(olu,ohu,nl,nh)=e;
let nlu:u128=nl.try_into().unwrap();
let nhu:u128=nh.try_into().unwrap();
let mut out:Array<ZP> =array![];
let tt=span_from_tuple(BoxTrait::new(@QF)).span();
bits(olu,nlu,tt,ref out);
bits(ohu,nhu,tt,ref out);
out
}
const B256:NonZero<Qa> =256;
const TWO:NonZero<UnitInt<2>> =2;
impl DrByte of DivRemHelper<B128,Qa>{
type DivT=BoundedInt<0,0xffffffffffffffffffffffffffffff>;
type RemT=BoundedInt<0,255>;
}
impl DrPar of DivRemHelper<B128,UnitInt<2>>{
type DivT=BoundedInt<0,0x7fffffffffffffffffffffffffffffff>;
type RemT=BoundedInt<0,1>;
}
impl DrSign of DivRemHelper<L64,UnitInt<2>>{
type DivT=BoundedInt<0,0x7fffffffffffffff>;
type RemT=BoundedInt<0,1>;
}
type BallRest=(B7,L64,u128,u128,felt252,felt252);
/// SampleInBall past its first block: permutes `first`, the state that produced the last block
/// read, and continues the scan from `rest` over the new block's 17 rate lanes, block after block.
#[inline(never)]
fn ball_more(first:Box<[u128;25]>,rest:BallRest)->BallEnd{
let(mut i,mut signs,mut ol,mut oh,mut nl,mut nh)=rest;
let state=fk::keccak_f1600(first);
let mut hs:Array<L64> =array![];
let mut lanes=lanes_of(@state).slice(0,17);
while let Some(lane)=lanes.pop_front(){
if let Some(v)=downcast::<u128,L64>(*lane){hs.append(v);}
}
if ball_scan(hs.span(),ref i,ref signs,ref ol,ref oh,ref nl,ref nh){
return (ol,oh,nl,nh);
}
ball_more(state,(i,signs,ol,oh,nl,nh))
}
#[inline(always)]
fn bits(p:u128,n:u128,tt:Span<Digit>,ref out:Array<ZP>){
    let mask:u128=0x33333333333333333333333333333333;
    let pe:felt252=(p & mask).into();
    let ne:felt252=(n & mask).into();
    let ev=pe+3*ne;
    let even:u128=ev.try_into().unwrap();
    let odd:u128=((p.into()+3*n.into()-ev)*0x60000000000000cc00000000000000000000000000000000000000000000001).try_into().unwrap();
    let(eh,el)=bounded_int_div_rem::<B128,UnitInt<0x10000000000000000>,halves::Half>(upcast(even),halves::N);
    let(oh,ol)=bounded_int_div_rem::<B128,UnitInt<0x10000000000000000>,halves::Half>(upcast(odd),halves::N);
    let _=group_low(el,ol,B256,tt,ref out); let _=group_low(eh,oh,B256,tt,ref out);
}
mod halves{use super::{B128,L64,DivRemHelper,UnitInt};
pub const N:NonZero<UnitInt<0x10000000000000000>>=0x10000000000000000;
pub impl Half of DivRemHelper<B128,UnitInt<0x10000000000000000>>{type DivT=L64;type RemT=L64;}}
mod byte_peel {
    use super::{BoundedInt, DivRemHelper, Qa, SB8};
    pub type Bits16 = BoundedInt<0, 0xffff>;
    pub type Bits24 = BoundedInt<0, 0xffffff>;
    pub type Bits32 = BoundedInt<0, 0xffffffff>;
    pub type Bits40 = BoundedInt<0, 0xffffffffff>;
    pub type Bits48 = BoundedInt<0, 0xffffffffffff>;
    pub type Bits56 = BoundedInt<0, 0xffffffffffffff>;
    pub type Bits64 = BoundedInt<0, 0xffffffffffffffff>;
    pub impl Div16 of DivRemHelper<Bits16, Qa> { type DivT = SB8; type RemT = SB8; }
    pub impl Div24 of DivRemHelper<Bits24, Qa> { type DivT = Bits16; type RemT = SB8; }
    pub impl Div32 of DivRemHelper<Bits32, Qa> { type DivT = Bits24; type RemT = SB8; }
    pub impl Div40 of DivRemHelper<Bits40, Qa> { type DivT = Bits32; type RemT = SB8; }
    pub impl Div48 of DivRemHelper<Bits48, Qa> { type DivT = Bits40; type RemT = SB8; }
    pub impl Div56 of DivRemHelper<Bits56, Qa> { type DivT = Bits48; type RemT = SB8; }
    pub impl Div64 of DivRemHelper<Bits64, Qa> { type DivT = Bits56; type RemT = SB8; }
}
#[inline(always)]
fn emit_digit(a:SB8,b:SB8,tt:Span<Digit>,ref out:Array<ZP>)->Option<()>{
    let[a0,a2]=*tt.get(upcast::<_,u32>(a))?.unbox();
    let[a1,a3]=*tt.get(upcast::<_,u32>(b))?.unbox();
    out.append(ZP{v:upcast(a0)});out.append(ZP{v:upcast(a1)});
    out.append(ZP{v:upcast(a2)});out.append(ZP{v:upcast(a3)});
    Some(())
}
/// Appends the digits of eight byte pairs of `e` and `o`, low byte first. Byte indices always
/// fall inside the 256-entry table, so the result is always `Some`.
#[inline(never)]
fn group_low(e:L64,o:L64,d:NonZero<Qa>,tt:Span<Digit>,ref out:Array<ZP>)->Option<()>{
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div64>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div64>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div56>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div56>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div48>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div48>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div40>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div40>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div32>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div32>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div24>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div24>(o,d);
    emit_digit(a,b,tt,ref out)?;
    let(e,a)=bounded_int_div_rem::<_,_,byte_peel::Div16>(e,d);
    let(o,b)=bounded_int_div_rem::<_,_,byte_peel::Div16>(o,d);
    emit_digit(a,b,tt,ref out)?;
    emit_digit(e,o,tt,ref out)?;
    Some(())
}
type B128=BoundedInt<0,0xffffffffffffffffffffffffffffffff>;
type Digit=[i128;2];
const H:i128=0x100000000000000000000000000000;
const HM:i128=0xfffffffffffffffffffffffffffff;
const HP:i128=0x100000000000000000000000000001;
#[derive(Copy, Drop)]
struct MaskTable {
    d0: Digit, d1: Digit, d2: Digit, d3: Digit, d4: Digit, d5: Digit, d6: Digit, d7: Digit,
    d8: Digit, d9: Digit, d10: Digit, d11: Digit, d12: Digit, d13: Digit, d14: Digit, d15: Digit,
    d16: Digit, d17: Digit, d18: Digit, d19: Digit, d20: Digit, d21: Digit, d22: Digit, d23: Digit,
    d24: Digit, d25: Digit, d26: Digit, d27: Digit, d28: Digit, d29: Digit, d30: Digit, d31: Digit,
    d32: Digit, d33: Digit, d34: Digit, d35: Digit, d36: Digit, d37: Digit, d38: Digit, d39: Digit,
    d40: Digit, d41: Digit, d42: Digit, d43: Digit, d44: Digit, d45: Digit, d46: Digit, d47: Digit,
    d48: Digit, d49: Digit, d50: Digit, d51: Digit, d52: Digit, d53: Digit, d54: Digit, d55: Digit,
    d56: Digit, d57: Digit, d58: Digit, d59: Digit, d60: Digit, d61: Digit, d62: Digit, d63: Digit,
    d64: Digit, d65: Digit, d66: Digit, d67: Digit, d68: Digit, d69: Digit, d70: Digit, d71: Digit,
    d72: Digit, d73: Digit, d74: Digit, d75: Digit, d76: Digit, d77: Digit, d78: Digit, d79: Digit,
    d80: Digit, d81: Digit, d82: Digit, d83: Digit, d84: Digit, d85: Digit, d86: Digit, d87: Digit,
    d88: Digit, d89: Digit, d90: Digit, d91: Digit, d92: Digit, d93: Digit, d94: Digit, d95: Digit,
    d96: Digit, d97: Digit, d98: Digit, d99: Digit, d100: Digit, d101: Digit, d102: Digit, d103: Digit,
    d104: Digit, d105: Digit, d106: Digit, d107: Digit, d108: Digit, d109: Digit, d110: Digit, d111: Digit,
    d112: Digit, d113: Digit, d114: Digit, d115: Digit, d116: Digit, d117: Digit, d118: Digit, d119: Digit,
    d120: Digit, d121: Digit, d122: Digit, d123: Digit, d124: Digit, d125: Digit, d126: Digit, d127: Digit,
    d128: Digit, d129: Digit, d130: Digit, d131: Digit, d132: Digit, d133: Digit, d134: Digit, d135: Digit,
    d136: Digit, d137: Digit, d138: Digit, d139: Digit, d140: Digit, d141: Digit, d142: Digit, d143: Digit,
    d144: Digit, d145: Digit, d146: Digit, d147: Digit, d148: Digit, d149: Digit, d150: Digit, d151: Digit,
    d152: Digit, d153: Digit, d154: Digit, d155: Digit, d156: Digit, d157: Digit, d158: Digit, d159: Digit,
    d160: Digit, d161: Digit, d162: Digit, d163: Digit, d164: Digit, d165: Digit, d166: Digit, d167: Digit,
    d168: Digit, d169: Digit, d170: Digit, d171: Digit, d172: Digit, d173: Digit, d174: Digit, d175: Digit,
    d176: Digit, d177: Digit, d178: Digit, d179: Digit, d180: Digit, d181: Digit, d182: Digit, d183: Digit,
    d184: Digit, d185: Digit, d186: Digit, d187: Digit, d188: Digit, d189: Digit, d190: Digit, d191: Digit,
    d192: Digit, d193: Digit, d194: Digit, d195: Digit, d196: Digit, d197: Digit, d198: Digit, d199: Digit,
    d200: Digit, d201: Digit, d202: Digit, d203: Digit, d204: Digit, d205: Digit, d206: Digit, d207: Digit,
    d208: Digit, d209: Digit, d210: Digit, d211: Digit, d212: Digit, d213: Digit, d214: Digit, d215: Digit,
    d216: Digit, d217: Digit, d218: Digit, d219: Digit, d220: Digit, d221: Digit, d222: Digit, d223: Digit,
    d224: Digit, d225: Digit, d226: Digit, d227: Digit, d228: Digit, d229: Digit, d230: Digit, d231: Digit,
    d232: Digit, d233: Digit, d234: Digit, d235: Digit, d236: Digit, d237: Digit, d238: Digit, d239: Digit,
    d240: Digit, d241: Digit, d242: Digit, d243: Digit, d244: Digit, d245: Digit, d246: Digit, d247: Digit,
    d248: Digit, d249: Digit, d250: Digit, d251: Digit, d252: Digit, d253: Digit, d254: Digit, d255: Digit,
}
extern fn span_from_tuple<T>(table: Box<@T>) -> @Array<Digit> nopanic;
const QF: MaskTable = MaskTable {
    d0: [0,0], d1: [1,0], d2: [H,0], d3: [HP,0], d4: [-1,0], d5: [0,0], d6: [HM,0], d7: [H,0],
    d8: [-H,0], d9: [-HM,0], d10: [0,0], d11: [1,0], d12: [-HP,0], d13: [-H,0], d14: [-1,0], d15: [0,0],
    d16: [0,1], d17: [1,1], d18: [H,1], d19: [HP,1], d20: [-1,1], d21: [0,1], d22: [HM,1], d23: [H,1],
    d24: [-H,1], d25: [-HM,1], d26: [0,1], d27: [1,1], d28: [-HP,1], d29: [-H,1], d30: [-1,1], d31: [0,1],
    d32: [0,H], d33: [1,H], d34: [H,H], d35: [HP,H], d36: [-1,H], d37: [0,H], d38: [HM,H], d39: [H,H],
    d40: [-H,H], d41: [-HM,H], d42: [0,H], d43: [1,H], d44: [-HP,H], d45: [-H,H], d46: [-1,H], d47: [0,H],
    d48: [0,HP], d49: [1,HP], d50: [H,HP], d51: [HP,HP], d52: [-1,HP], d53: [0,HP], d54: [HM,HP], d55: [H,HP],
    d56: [-H,HP], d57: [-HM,HP], d58: [0,HP], d59: [1,HP], d60: [-HP,HP], d61: [-H,HP], d62: [-1,HP], d63: [0,HP],
    d64: [0,-1], d65: [1,-1], d66: [H,-1], d67: [HP,-1], d68: [-1,-1], d69: [0,-1], d70: [HM,-1], d71: [H,-1],
    d72: [-H,-1], d73: [-HM,-1], d74: [0,-1], d75: [1,-1], d76: [-HP,-1], d77: [-H,-1], d78: [-1,-1], d79: [0,-1],
    d80: [0,0], d81: [1,0], d82: [H,0], d83: [HP,0], d84: [-1,0], d85: [0,0], d86: [HM,0], d87: [H,0],
    d88: [-H,0], d89: [-HM,0], d90: [0,0], d91: [1,0], d92: [-HP,0], d93: [-H,0], d94: [-1,0], d95: [0,0],
    d96: [0,HM], d97: [1,HM], d98: [H,HM], d99: [HP,HM], d100: [-1,HM], d101: [0,HM], d102: [HM,HM], d103: [H,HM],
    d104: [-H,HM], d105: [-HM,HM], d106: [0,HM], d107: [1,HM], d108: [-HP,HM], d109: [-H,HM], d110: [-1,HM], d111: [0,HM],
    d112: [0,H], d113: [1,H], d114: [H,H], d115: [HP,H], d116: [-1,H], d117: [0,H], d118: [HM,H], d119: [H,H],
    d120: [-H,H], d121: [-HM,H], d122: [0,H], d123: [1,H], d124: [-HP,H], d125: [-H,H], d126: [-1,H], d127: [0,H],
    d128: [0,-H], d129: [1,-H], d130: [H,-H], d131: [HP,-H], d132: [-1,-H], d133: [0,-H], d134: [HM,-H], d135: [H,-H],
    d136: [-H,-H], d137: [-HM,-H], d138: [0,-H], d139: [1,-H], d140: [-HP,-H], d141: [-H,-H], d142: [-1,-H], d143: [0,-H],
    d144: [0,-HM], d145: [1,-HM], d146: [H,-HM], d147: [HP,-HM], d148: [-1,-HM], d149: [0,-HM], d150: [HM,-HM], d151: [H,-HM],
    d152: [-H,-HM], d153: [-HM,-HM], d154: [0,-HM], d155: [1,-HM], d156: [-HP,-HM], d157: [-H,-HM], d158: [-1,-HM], d159: [0,-HM],
    d160: [0,0], d161: [1,0], d162: [H,0], d163: [HP,0], d164: [-1,0], d165: [0,0], d166: [HM,0], d167: [H,0],
    d168: [-H,0], d169: [-HM,0], d170: [0,0], d171: [1,0], d172: [-HP,0], d173: [-H,0], d174: [-1,0], d175: [0,0],
    d176: [0,1], d177: [1,1], d178: [H,1], d179: [HP,1], d180: [-1,1], d181: [0,1], d182: [HM,1], d183: [H,1],
    d184: [-H,1], d185: [-HM,1], d186: [0,1], d187: [1,1], d188: [-HP,1], d189: [-H,1], d190: [-1,1], d191: [0,1],
    d192: [0,-HP], d193: [1,-HP], d194: [H,-HP], d195: [HP,-HP], d196: [-1,-HP], d197: [0,-HP], d198: [HM,-HP], d199: [H,-HP],
    d200: [-H,-HP], d201: [-HM,-HP], d202: [0,-HP], d203: [1,-HP], d204: [-HP,-HP], d205: [-H,-HP], d206: [-1,-HP], d207: [0,-HP],
    d208: [0,-H], d209: [1,-H], d210: [H,-H], d211: [HP,-H], d212: [-1,-H], d213: [0,-H], d214: [HM,-H], d215: [H,-H],
    d216: [-H,-H], d217: [-HM,-H], d218: [0,-H], d219: [1,-H], d220: [-HP,-H], d221: [-H,-H], d222: [-1,-H], d223: [0,-H],
    d224: [0,-1], d225: [1,-1], d226: [H,-1], d227: [HP,-1], d228: [-1,-1], d229: [0,-1], d230: [HM,-1], d231: [H,-1],
    d232: [-H,-1], d233: [-HM,-1], d234: [0,-1], d235: [1,-1], d236: [-HP,-1], d237: [-H,-1], d238: [-1,-1], d239: [0,-1],
    d240: [0,0], d241: [1,0], d242: [H,0], d243: [HP,0], d244: [-1,0], d245: [0,0], d246: [HM,0], d247: [H,0],
    d248: [-H,0], d249: [-HM,0], d250: [0,0], d251: [1,0], d252: [-HP,0], d253: [-H,0], d254: [-1,0], d255: [0,0],
};
mod powers {
#[derive(Copy,Drop)]
struct Table {
    p0:u128,p1:u128,p2:u128,p3:u128,p4:u128,p5:u128,p6:u128,p7:u128,
    p8:u128,p9:u128,p10:u128,p11:u128,p12:u128,p13:u128,p14:u128,p15:u128,
    p16:u128,p17:u128,p18:u128,p19:u128,p20:u128,p21:u128,p22:u128,p23:u128,
    p24:u128,p25:u128,p26:u128,p27:u128,p28:u128,p29:u128,p30:u128,p31:u128,
    p32:u128,p33:u128,p34:u128,p35:u128,p36:u128,p37:u128,p38:u128,p39:u128,
    p40:u128,p41:u128,p42:u128,p43:u128,p44:u128,p45:u128,p46:u128,p47:u128,
    p48:u128,p49:u128,p50:u128,p51:u128,p52:u128,p53:u128,p54:u128,p55:u128,
    p56:u128,p57:u128,p58:u128,p59:u128,p60:u128,p61:u128,p62:u128,p63:u128,
    p64:u128,p65:u128,p66:u128,p67:u128,p68:u128,p69:u128,p70:u128,p71:u128,
    p72:u128,p73:u128,p74:u128,p75:u128,p76:u128,p77:u128,p78:u128,p79:u128,
    p80:u128,p81:u128,p82:u128,p83:u128,p84:u128,p85:u128,p86:u128,p87:u128,
    p88:u128,p89:u128,p90:u128,p91:u128,p92:u128,p93:u128,p94:u128,p95:u128,
    p96:u128,p97:u128,p98:u128,p99:u128,p100:u128,p101:u128,p102:u128,p103:u128,
    p104:u128,p105:u128,p106:u128,p107:u128,p108:u128,p109:u128,p110:u128,p111:u128,
    p112:u128,p113:u128,p114:u128,p115:u128,p116:u128,p117:u128,p118:u128,p119:u128,
    p120:u128,p121:u128,p122:u128,p123:u128,p124:u128,p125:u128,p126:u128,p127:u128,
}
extern fn span_from_tuple<T>(t:Box<@T>)->@Array<u128> nopanic;
#[inline(always)]
pub(crate)fn span()->Span<u128>{span_from_tuple(BoxTrait::new(@POW2)).span()}
const POW2:Table=Table{
    p0:0x1,p1:0x2,p2:0x4,p3:0x8,p4:0x10,p5:0x20,p6:0x40,p7:0x80,
    p8:0x100,p9:0x200,p10:0x400,p11:0x800,p12:0x1000,p13:0x2000,p14:0x4000,p15:0x8000,
    p16:0x10000,p17:0x20000,p18:0x40000,p19:0x80000,p20:0x100000,p21:0x200000,p22:0x400000,p23:0x800000,
    p24:0x1000000,p25:0x2000000,p26:0x4000000,p27:0x8000000,p28:0x10000000,p29:0x20000000,p30:0x40000000,p31:0x80000000,
    p32:0x100000000,p33:0x200000000,p34:0x400000000,p35:0x800000000,p36:0x1000000000,p37:0x2000000000,p38:0x4000000000,p39:0x8000000000,
    p40:0x10000000000,p41:0x20000000000,p42:0x40000000000,p43:0x80000000000,p44:0x100000000000,p45:0x200000000000,p46:0x400000000000,p47:0x800000000000,
    p48:0x1000000000000,p49:0x2000000000000,p50:0x4000000000000,p51:0x8000000000000,p52:0x10000000000000,p53:0x20000000000000,p54:0x40000000000000,p55:0x80000000000000,
    p56:0x100000000000000,p57:0x200000000000000,p58:0x400000000000000,p59:0x800000000000000,p60:0x1000000000000000,p61:0x2000000000000000,p62:0x4000000000000000,p63:0x8000000000000000,
    p64:0x10000000000000000,p65:0x20000000000000000,p66:0x40000000000000000,p67:0x80000000000000000,p68:0x100000000000000000,p69:0x200000000000000000,p70:0x400000000000000000,p71:0x800000000000000000,
    p72:0x1000000000000000000,p73:0x2000000000000000000,p74:0x4000000000000000000,p75:0x8000000000000000000,p76:0x10000000000000000000,p77:0x20000000000000000000,p78:0x40000000000000000000,p79:0x80000000000000000000,
    p80:0x100000000000000000000,p81:0x200000000000000000000,p82:0x400000000000000000000,p83:0x800000000000000000000,p84:0x1000000000000000000000,p85:0x2000000000000000000000,p86:0x4000000000000000000000,p87:0x8000000000000000000000,
    p88:0x10000000000000000000000,p89:0x20000000000000000000000,p90:0x40000000000000000000000,p91:0x80000000000000000000000,p92:0x100000000000000000000000,p93:0x200000000000000000000000,p94:0x400000000000000000000000,p95:0x800000000000000000000000,
    p96:0x1000000000000000000000000,p97:0x2000000000000000000000000,p98:0x4000000000000000000000000,p99:0x8000000000000000000000000,p100:0x10000000000000000000000000,p101:0x20000000000000000000000000,p102:0x40000000000000000000000000,p103:0x80000000000000000000000000,
    p104:0x100000000000000000000000000,p105:0x200000000000000000000000000,p106:0x400000000000000000000000000,p107:0x800000000000000000000000000,p108:0x1000000000000000000000000000,p109:0x2000000000000000000000000000,p110:0x4000000000000000000000000000,p111:0x8000000000000000000000000000,
    p112:0x10000000000000000000000000000,p113:0x20000000000000000000000000000,p114:0x40000000000000000000000000000,p115:0x80000000000000000000000000000,p116:0x100000000000000000000000000000,p117:0x200000000000000000000000000000,p118:0x400000000000000000000000000000,p119:0x800000000000000000000000000000,
    p120:0x1000000000000000000000000000000,p121:0x2000000000000000000000000000000,p122:0x4000000000000000000000000000000,p123:0x8000000000000000000000000000000,p124:0x10000000000000000000000000000000,p125:0x20000000000000000000000000000000,p126:0x40000000000000000000000000000000,p127:0x80000000000000000000000000000000,
};
}
type L64=BoundedInt<0,0xffffffffffffffff>;
type C24=BoundedInt<0,0xffffff>;
type C23=BoundedInt<0,0x7fffff>;
type C16=BoundedInt<0,0xffff>;
type C8=BoundedInt<0,0xff>;
type Q40=BoundedInt<0,0xffffffffff>;
type Q56=BoundedInt<0,0xffffffffffffff>;
type Q32=BoundedInt<0,0xffffffff>;
type Q48=BoundedInt<0,0xffffffffffff>;
type U24=UnitInt<0x1000000>;
type U16=UnitInt<0x10000>;
type U8=UnitInt<0x100>;
impl DrA of DivRemHelper<L64,U24>{
type DivT=Q40;
type RemT=C24;
}
impl DrB of DivRemHelper<Q40,U24>{
type DivT=C16;
type RemT=C24;
}
impl DrC of DivRemHelper<L64,U8>{
type DivT=Q56;
type RemT=C8;
}
impl DrD of DivRemHelper<Q56,U24>{
type DivT=Q32;
type RemT=C24;
}
impl DrE of DivRemHelper<Q32,U24>{
type DivT=C8;
type RemT=C24;
}
impl DrF of DivRemHelper<L64,U16>{
type DivT=Q48;
type RemT=C16;
}
impl DrG of DivRemHelper<Q48,U24>{
type DivT=C24;
type RemT=C24;
}
impl MuA of MulHelper<C8,U16>{
type Result=BoundedInt<0,0xff0000>;
}
impl AdA of AddHelper<C16,BoundedInt<0,0xff0000>>{
type Result=C24;
}
impl MuB of MulHelper<C16,U8>{
type Result=BoundedInt<0,0xffff00>;
}
impl AdB of AddHelper<C8,BoundedInt<0,0xffff00>>{
type Result=C24;
}
impl CoA of DivRemHelper<C24,Qd>{
type DivT=BoundedInt<0,1>;
type RemT=C23;
}
impl CoB of ConstrainHelper<C23,0x7fe001>{
type LowT=BoundedInt<0,0x7fe000>;
type HighT=BoundedInt<0x7fe001,0x7fffff>;
}
const NU24:NonZero<U24> =0x1000000;
const NU16:NonZero<U16> =0x10000;
const NU8:NonZero<U8> =0x100;
const U2_23:NonZero<Qd> =0x800000;
#[inline(never)]
fn keep_b(c:C24,ref a:Array<felt252>){
let(_,v)=bounded_int_div_rem(c,U2_23);
match constrain::<C23,0x7fe001>(v){
Ok(k)=>{let m:UnitInt<3765607>=3765607;let p:BoundedInt<0,0x1cb384d32000>=crate::nttu::Sm(k,m);a.append(upcast(crate::nttu::mod_q(upcast(p))));},
Err(_)=>{},
}
}
#[inline(always)]
fn candidates_b(l0:u128,l1:u128,l2:u128,ref a:Array<felt252>){
let(_,l0)=bounded_int_div_rem::<_,_,halves::Half>(upcast(l0),halves::N);
let(_,l1)=bounded_int_div_rem::<_,_,halves::Half>(upcast(l1),halves::N);
let(_,l2)=bounded_int_div_rem::<_,_,halves::Half>(upcast(l2),halves::N);
let(x,c0)=bounded_int_div_rem(l0,NU24);
let(c2_low,c1)=bounded_int_div_rem(x,NU24);
let(x,c2_high)=bounded_int_div_rem(l1,NU8);
let(x,c3)=bounded_int_div_rem(x,NU24);
let(c5_low,c4)=bounded_int_div_rem(x,NU24);
let(x,c5_high)=bounded_int_div_rem(l2,NU16);
let(c7,c6)=bounded_int_div_rem(x,NU24);
let u16:U16=0x10000;
let u8:U8=0x100;
keep_b(c0,ref a);keep_b(c1,ref a);keep_b(bint::bounded_int::add(c2_low,bint::bounded_int::mul(c2_high,u16)),ref a);keep_b(c3,ref a);keep_b(c4,ref a);keep_b(bint::bounded_int::add(c5_low,bint::bounded_int::mul(c5_high,u8)),ref a);keep_b(c6,ref a);keep_b(c7,ref a);
}
type Qa=UnitInt<256>;type Qb=UnitInt<16>;type Qc=UnitInt<0x100000000>;type Qd=UnitInt<0x800000>;
