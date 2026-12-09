use core::bytes_31::bytes31;
#[feature("bounded-int-utils")]
use core::internal::bounded_int::{UnitInt,DivRemHelper,upcast};
extern type BoundedInt<const MIN:felt252,const MAX:felt252>;
impl BIDrop<const MIN:felt252,const MAX:felt252> of Drop<BoundedInt<MIN,MAX>>;
impl BICopy<const MIN:felt252,const MAX:felt252> of Copy<BoundedInt<MIN,MAX>>;
extern fn bounded_int_div_rem<Lhs,Rhs,impl H:DivRemHelper<Lhs,Rhs>>(lhs:Lhs,rhs:NonZero<Rhs>)->(H::DivT,H::RemT) implicits(core::RangeCheck) nopanic;
trait BAdd<L,R> { type Result; }
trait BMul<L,R> { type Result; }
extern fn bounded_int_add<L,R,impl H:BAdd<L,R>>(lhs:L,rhs:R)->H::Result nopanic;
extern fn bounded_int_mul<L,R,impl H:BMul<L,R>>(lhs:L,rhs:R)->H::Result nopanic;
extern fn downcast<F,T>(x:F)->Option<T> implicits(core::RangeCheck) nopanic;
mod bh {
pub impl D<L,R,const QH:felt252,const RH:felt252> of super::DivRemHelper<L,R> {
type DivT=super::BoundedInt<0,QH>;
type RemT=super::BoundedInt<0,RH>;
}
pub impl A<L,R,const HI:felt252> of super::BAdd<L,R> { type Result=super::BoundedInt<0,HI>; }
pub impl M<L,R,const HI:felt252> of super::BMul<L,R> { type Result=super::BoundedInt<0,HI>; }
}
#[inline(always)]
fn bd<L,const D:felt252,const QH:felt252,const RH:felt252>(x:L,d:NonZero<UnitInt<D>>)->(BoundedInt<0,QH>,BoundedInt<0,RH>) {
bounded_int_div_rem::<L,UnitInt<D>,bh::D<L,UnitInt<D>,QH,RH>>(x,d)
}
#[inline(always)]
fn ba<L,R,const HI:felt252>(l:L,r:R)->BoundedInt<0,HI> { bounded_int_add::<L,R,bh::A<L,R,HI>>(l,r) }
#[inline(always)]
fn bm<L,R,const HI:felt252>(l:L,r:R)->BoundedInt<0,HI> { bounded_int_mul::<L,R,bh::M<L,R,HI>>(l,r) }
const BU8:UnitInt<0x100>=0x100;
const BK16:UnitInt<0x10>=0x10;
const BF0:UnitInt<0x1f0000>=0x1f0000;
const BU16:UnitInt<0x10000>=0x10000;
const BU24:UnitInt<0x1000000>=0x1000000;
const BU32:UnitInt<0x100000000>=0x100000000;
const BU40:UnitInt<0x10000000000>=0x10000000000;
const BU48:UnitInt<0x1000000000000>=0x1000000000000;
const BU56:UnitInt<0x100000000000000>=0x100000000000000;
use core::internal::bounded_int::ConstrainHelper;
mod bg {
pub impl A<L,R,const LO:felt252,const HI:felt252> of super::BAdd<L,R> { type Result=super::BoundedInt<LO,HI>; }
pub impl M<L,R,const LO:felt252,const HI:felt252> of super::BMul<L,R> { type Result=super::BoundedInt<LO,HI>; }
pub impl C<T,const B:felt252,const LL:felt252,const LH:felt252,const HL:felt252,const HH:felt252> of super::ConstrainHelper<T,B> {
type LowT=super::BoundedInt<LL,LH>;
type HighT=super::BoundedInt<HL,HH>;
}
}
#[inline(always)]
fn ga<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->BoundedInt<LO,HI> { bounded_int_add::<L,R,bg::A<L,R,LO,HI>>(l,r) }
#[inline(always)]
fn gm<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->BoundedInt<LO,HI> { bounded_int_mul::<L,R,bg::M<L,R,LO,HI>>(l,r) }
type Dg=BoundedInt<0,15>;
const BX56:UnitInt<0x100000000000000>=0x100000000000000;
const BX64:UnitInt<0x10000000000000000>=0x10000000000000000;
const BX48:UnitInt<0x1000000000000>=0x1000000000000;
const BL1:UnitInt<0x1000000>=0x1000000;
const BL2:UnitInt<0x2000000>=0x2000000;
const BL3:UnitInt<0x3000000>=0x3000000;
const BL8:UnitInt<0x8000000>=0x8000000;
const BL9:UnitInt<0x9000000>=0x9000000;
const BL10:UnitInt<0xa000000>=0xa000000;
const BL11:UnitInt<0xb000000>=0xb000000;
const BL12:UnitInt<0xc000000>=0xc000000;
const CI0:UnitInt<0x0>=0x0;
const CI4:UnitInt<0x4000000>=0x4000000;
const CI8:UnitInt<0x8000000>=0x8000000;
const CI12:UnitInt<0xc000000>=0xc000000;
const CI16:UnitInt<0x10000000>=0x10000000;
const CI20:UnitInt<0x14000000>=0x14000000;
const CI24:UnitInt<0x18000000>=0x18000000;
const CI28:UnitInt<0x1c000000>=0x1c000000;
const CI32:UnitInt<0x20000000>=0x20000000;
mod bg2 {
pub impl D<L,R,const QL:felt252,const QH:felt252,const RL:felt252,const RH:felt252> of super::DivRemHelper<L,R> {
type DivT=super::BoundedInt<QL,QH>;
type RemT=super::BoundedInt<RL,RH>;
}
}
const BFT:UnitInt<0x3000000>=0x3000000;
const BFR:UnitInt<0x4000000>=0x4000000;
enum U128sFromFelt252Result { Narrow:u128, Wide:(u128,u128) }
extern fn u128s_from_felt252(a:felt252)->U128sFromFelt252Result implicits(core::RangeCheck) nopanic;
// Fast-path split for felts in [2^128, 2^248): no Narrow/Wide branch merge on the hot path.
// Narrow (< 2^128) felts fall back to decode_sig_cold which uses fsplit_any.
#[inline(always)]
fn fsplit(f:felt252)->Option<(BoundedInt<0,0xffffffffffffffffffffffffffffff>,u128)> {
match u128s_from_felt252(f) {
U128sFromFelt252Result::Narrow(_x)=>None,
U128sFromFelt252Result::Wide((h,l))=>match downcast(h) { Option::Some(x)=>Some((x,l)),Option::None=>None },
}
}
#[inline(always)]
fn fsplit_any(f:felt252)->Option<(BoundedInt<0,0xffffffffffffffffffffffffffffff>,u128)> {
match u128s_from_felt252(f) {
U128sFromFelt252Result::Narrow(l)=>Some((upcast::<UnitInt<0>,_>(0),l)),
U128sFromFelt252Result::Wide((h,l))=>match downcast(h) { Option::Some(x)=>Some((x,l)),Option::None=>None },
}
}
use core::integer::u128_byte_reverse;
use starknet::SyscallResultTrait;
use starknet::syscalls::keccak_syscall;
const PAD:u64=0x8000000000000000;
const SHIFT24:u64=0x1000000;
const POW256:[u128; 16]=[
0x1,0x100,0x10000,0x1000000,0x100000000,0x10000000000,0x1000000000000,0x100000000000000,
0x10000000000000000,0x1000000000000000000,0x100000000000000000000,0x10000000000000000000000,
0x1000000000000000000000000,0x100000000000000000000000000,0x10000000000000000000000000000,
0x1000000000000000000000000000000,
];
const WOTS_HASH:u64=0;
const WOTS_PK:u64=1;
const TREE:u64=2;
const FORS_TREE:u64=3;
const FORS_ROOTS:u64=4;
const LEN:u32=35;
const HP:u32=9;
const A:u32=12;
const K:u32=14;
const D:u32=7;
const XMSS_LANES:u32=88;
const FORS_TREE_LANES:u32=26;
const FORS_START:u32=2;
const K255:UnitInt<255>=255;
const K15:UnitInt<15>=15;
#[inline(always)]
fn split(x:u128)->(u64,u64) {
split_by(x,0x10000000000000000)
}
#[inline(always)]
fn split_by(x:u128,d:NonZero<UnitInt<0x10000000000000000>>)->(u64,u64) {
let (hi,lo)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(x,d);
(upcast(lo),upcast(hi))
}
#[inline(always)]
fn bs32(w:u64)->u64 {
if w < 256 {
return w * SHIFT24;
}
let (hi,lo)=DivRem::div_rem(w,256);
lo * SHIFT24 + hi * 0x10000
}
#[inline(always)]
fn bs64(t:u64)->u64 {
let (hi,_lo)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(u128_byte_reverse(t.into()),0x10000000000000000);
upcast(hi)
}
#[inline(always)]
fn bs32b(wb:BoundedInt<0,0xffff>,k:NonZero<UnitInt<0x100>>)->BoundedInt<0,0xffff000000000000> {
let (hi,lo)=bd::<_,0x100,0xff,0xff>(wb,k);
ga::<_,_,0,0xffff000000000000>(gm::<_,_,0,0xff00000000000000>(lo,BX56),gm::<_,_,0,0xff000000000000>(hi,BX48))
}
const BWPK:UnitInt<0x1000000>=0x1000000;
#[derive(Copy,Drop)]
struct Seed {
s0:u64,
s1:u64,
d:NonZero<UnitInt<0x10000000000000000>>,
k256:NonZero<UnitInt<0x100>>,
c1f:u64,
z:u64,
pad:u64,
t2:u64,
}
#[inline(always)]
fn h(s:Seed,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->(u64,u64) {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
let out=keccak_syscall(block.span()).unwrap_syscall();
split_by(out.low,s.d)
}
#[inline(always)]
fn hr(s:Seed,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->u128 {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
keccak_syscall(block.span()).unwrap_syscall().low
}
#[derive(Copy,Drop)]
struct Dv {
d64:NonZero<UnitInt<0x10000000000000000>>,
d120:NonZero<UnitInt<0x1000000000000000000000000000000>>,
}
#[inline(always)]
fn g8(g:[felt252; 8],ref out:Array<u64>,v:Dv)->bool {
let [f0,f1,f2,f3,f4,f5,f6,f7]=g;
let (d0_hc,d0_l)=match fsplit(f0) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (d0_l1,d0_l0)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(d0_l,v.d64);
out.append(upcast(d0_l0));
out.append(upcast(d0_l1));
let (d0_t,d0_m)=bd::<_,0x10000000000000000,0xffffffffffffff,0xffffffffffffffff>(d0_hc,v.d64);
out.append(upcast(d0_m));
let (d1_hc,d1_l)=match fsplit(f1) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d1_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffffff>(d0_t,bm::<_,_,0xffffffffffffffffffffffffffffffff00000000000000>(d1_l,BU56));
let (d1_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffffff,0xffffffffffffffff>(d1_l_joined,v.d64);
out.append(upcast(lane));
let (d1_carry,lane)=bd::<_,0x10000000000000000,0xffffffffffffff,0xffffffffffffffff>(d1_l_joined_rest,v.d64);
out.append(upcast(lane));
let d1_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffff>(d1_carry,bm::<_,_,0xffffffffffffffffffffffffffffff00000000000000>(d1_hc,BU56));
let (d1_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffff,0xffffffffffffffff>(d1_hc_joined,v.d64);
out.append(upcast(lane));
let (d1_t,lane)=bd::<_,0x10000000000000000,0xffffffffffff,0xffffffffffffffff>(d1_hc_joined_rest,v.d64);
out.append(upcast(lane));
let (d2_hc,d2_l)=match fsplit(f2) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d2_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffff>(d1_t,bm::<_,_,0xffffffffffffffffffffffffffffffff000000000000>(d2_l,BU48));
let (d2_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffff,0xffffffffffffffff>(d2_l_joined,v.d64);
out.append(upcast(lane));
let (d2_carry,lane)=bd::<_,0x10000000000000000,0xffffffffffff,0xffffffffffffffff>(d2_l_joined_rest,v.d64);
out.append(upcast(lane));
let d2_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffff>(d2_carry,bm::<_,_,0xffffffffffffffffffffffffffffff000000000000>(d2_hc,BU48));
let (d2_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffff,0xffffffffffffffff>(d2_hc_joined,v.d64);
out.append(upcast(lane));
let (d2_t,lane)=bd::<_,0x10000000000000000,0xffffffffff,0xffffffffffffffff>(d2_hc_joined_rest,v.d64);
out.append(upcast(lane));
let (d3_hc,d3_l)=match fsplit(f3) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d3_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffff>(d2_t,bm::<_,_,0xffffffffffffffffffffffffffffffff0000000000>(d3_l,BU40));
let (d3_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffff,0xffffffffffffffff>(d3_l_joined,v.d64);
out.append(upcast(lane));
let (d3_carry,lane)=bd::<_,0x10000000000000000,0xffffffffff,0xffffffffffffffff>(d3_l_joined_rest,v.d64);
out.append(upcast(lane));
let d3_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffff>(d3_carry,bm::<_,_,0xffffffffffffffffffffffffffffff0000000000>(d3_hc,BU40));
let (d3_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffff,0xffffffffffffffff>(d3_hc_joined,v.d64);
out.append(upcast(lane));
let (d3_t,lane)=bd::<_,0x10000000000000000,0xffffffff,0xffffffffffffffff>(d3_hc_joined_rest,v.d64);
out.append(upcast(lane));
let (d4_hc,d4_l)=match fsplit(f4) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d4_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffff>(d3_t,bm::<_,_,0xffffffffffffffffffffffffffffffff00000000>(d4_l,BU32));
let (d4_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffff,0xffffffffffffffff>(d4_l_joined,v.d64);
out.append(upcast(lane));
let (d4_carry,lane)=bd::<_,0x10000000000000000,0xffffffff,0xffffffffffffffff>(d4_l_joined_rest,v.d64);
out.append(upcast(lane));
let d4_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffff>(d4_carry,bm::<_,_,0xffffffffffffffffffffffffffffff00000000>(d4_hc,BU32));
let (d4_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffff,0xffffffffffffffff>(d4_hc_joined,v.d64);
out.append(upcast(lane));
let (d4_t,lane)=bd::<_,0x10000000000000000,0xffffff,0xffffffffffffffff>(d4_hc_joined_rest,v.d64);
out.append(upcast(lane));
let (d5_hc,d5_l)=match fsplit(f5) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d5_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffff>(d4_t,bm::<_,_,0xffffffffffffffffffffffffffffffff000000>(d5_l,BU24));
let (d5_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffff,0xffffffffffffffff>(d5_l_joined,v.d64);
out.append(upcast(lane));
let (d5_carry,lane)=bd::<_,0x10000000000000000,0xffffff,0xffffffffffffffff>(d5_l_joined_rest,v.d64);
out.append(upcast(lane));
let d5_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffff>(d5_carry,bm::<_,_,0xffffffffffffffffffffffffffffff000000>(d5_hc,BU24));
let (d5_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffff,0xffffffffffffffff>(d5_hc_joined,v.d64);
out.append(upcast(lane));
let (d5_t,lane)=bd::<_,0x10000000000000000,0xffff,0xffffffffffffffff>(d5_hc_joined_rest,v.d64);
out.append(upcast(lane));
let (d6_hc,d6_l)=match fsplit(f6) { Option::Some(x)=>x,Option::None=>{ return false; } };
let d6_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffff>(d5_t,bm::<_,_,0xffffffffffffffffffffffffffffffff0000>(d6_l,BU16));
let (d6_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffff,0xffffffffffffffff>(d6_l_joined,v.d64);
out.append(upcast(lane));
let (d6_carry,lane)=bd::<_,0x10000000000000000,0xffff,0xffffffffffffffff>(d6_l_joined_rest,v.d64);
out.append(upcast(lane));
let d6_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffff>(d6_carry,bm::<_,_,0xffffffffffffffffffffffffffffff0000>(d6_hc,BU16));
let (d6_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffff,0xffffffffffffffff>(d6_hc_joined,v.d64);
out.append(upcast(lane));
let (d6_t,lane)=bd::<_,0x10000000000000000,0xff,0xffffffffffffffff>(d6_hc_joined_rest,v.d64);
out.append(upcast(lane));
let d7_b:bytes31=match f7.try_into() { Option::Some(x)=>x,Option::None=>{ return false; } };
let (d7_hi,d7_lo)=bd::<_,0x1000000000000000000000000000000,0xffffffffffffffffffffffffffffffff,0xffffffffffffffffffffffffffffff>(d7_b,v.d120);
let joined=ba::<_,_,0xffffffffffffffffffffffffffffffff>(d6_t,bm::<_,_,0xffffffffffffffffffffffffffffff00>(d7_lo,BU8));
let (d7_l1,d7_s)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(joined,v.d64);
out.append(upcast(d7_s));
let (d7_t,d7_m)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(d7_hi,v.d64);
out.append(upcast(d7_l1));
out.append(upcast(d7_m));
out.append(upcast(d7_t));
true
}
#[derive(Copy,Drop)]
struct FeltGroup {
    x0:[felt252; 8],
    x1:[felt252; 8],
    x2:[felt252; 8],
    x3:[felt252; 8],
    x4:[felt252; 8],
    x5:[felt252; 8],
}
#[inline(never)]
fn group48(ref out:Array<u64>,v:Dv,g:FeltGroup) {
let FeltGroup { x0,x1,x2,x3,x4,x5 }=g;
if !g8(x0,ref out,v) { return; }
if !g8(x1,ref out,v) { return; }
if !g8(x2,ref out,v) { return; }
if !g8(x3,ref out,v) { return; }
if !g8(x4,ref out,v) { return; }
if !g8(x5,ref out,v) { return; }
}
#[inline(always)]
fn group8(g:[felt252; 8],ref out:Array<u64>,v:Dv)->bool {
g8(g,ref out,v)
}
#[inline(never)]
fn push_le_lanes(mut val:u128,mut count:u32,ref lane:u128,ref mult:u128,ref out:Array<u64>) {
while count != 0 {
let (q,r)=DivRem::div_rem(val,256);
lane += r * mult;
mult *= 256;
if mult == 0x10000000000000000 {
out.append(lane.try_into().unwrap());
lane=0;
mult=1;
}
val=q;
count -= 1;
}
}
#[inline(never)]
fn decode_sig_cold(mut s:Span<felt252>)->Option<Array<u64>> {
let mut out:Array<u64>=array![];
let mut lane:u128=0;
let mut mult:u128=1;
let mut i:u32=0;
while i != 253 {
let f=*match s.pop_front() { Option::Some(x)=>x, Option::None=>{ return None; } };
let (hi,lo)=match fsplit_any(f) { Option::Some(x)=>x, Option::None=>{ return None; } };
push_le_lanes(lo,16,ref lane,ref mult,ref out);
push_le_lanes(upcast(hi),15,ref lane,ref mult,ref out);
i += 1;
}
let f_last=*match s.pop_front() { Option::Some(x)=>x, Option::None=>{ return None; } };
let z_last:BoundedInt<0,0xffffffffffffffffffffffffff>=match downcast(f_last) { Option::Some(x)=>x, Option::None=>{ return None; } };
push_le_lanes(upcast(z_last),13,ref lane,ref mult,ref out);
Some(out)
}
#[inline(always)]
fn tail6(g:[felt252; 6],ref out:Array<u64>,v:Dv)->bool {
let [f0,f1,f2,f3,f4,f5]=g;
let (e0_hc,e0_l)=match fsplit(f0) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (e1_hc,e1_l)=match fsplit(f1) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (e2_hc,e2_l)=match fsplit(f2) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (e3_hc,e3_l)=match fsplit(f3) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (e4_hc,e4_l)=match fsplit(f4) { Option::Some(x)=>x,Option::None=>{ return false; } };
let (e0_l1,e0_l0)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(e0_l,v.d64);
let (e0_t,e0_m)=bd::<_,0x10000000000000000,0xffffffffffffff,0xffffffffffffffff>(e0_hc,v.d64);
out.append(upcast(e0_l0));
out.append(upcast(e0_l1));
out.append(upcast(e0_m));
let e1_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffffff>(e0_t,bm::<_,_,0xffffffffffffffffffffffffffffffff00000000000000>(e1_l,BU56));
let (e1_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffffff,0xffffffffffffffff>(e1_l_joined,v.d64);
out.append(upcast(lane));
let (e1_carry,lane)=bd::<_,0x10000000000000000,0xffffffffffffff,0xffffffffffffffff>(e1_l_joined_rest,v.d64);
out.append(upcast(lane));
let e1_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffff>(e1_carry,bm::<_,_,0xffffffffffffffffffffffffffffff00000000000000>(e1_hc,BU56));
let (e1_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffff,0xffffffffffffffff>(e1_hc_joined,v.d64);
out.append(upcast(lane));
let (e1_t,lane)=bd::<_,0x10000000000000000,0xffffffffffff,0xffffffffffffffff>(e1_hc_joined_rest,v.d64);
out.append(upcast(lane));
let e2_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffffff>(e1_t,bm::<_,_,0xffffffffffffffffffffffffffffffff000000000000>(e2_l,BU48));
let (e2_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffffff,0xffffffffffffffff>(e2_l_joined,v.d64);
out.append(upcast(lane));
let (e2_carry,lane)=bd::<_,0x10000000000000000,0xffffffffffff,0xffffffffffffffff>(e2_l_joined_rest,v.d64);
out.append(upcast(lane));
let e2_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffff>(e2_carry,bm::<_,_,0xffffffffffffffffffffffffffffff000000000000>(e2_hc,BU48));
let (e2_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffff,0xffffffffffffffff>(e2_hc_joined,v.d64);
out.append(upcast(lane));
let (e2_t,lane)=bd::<_,0x10000000000000000,0xffffffffff,0xffffffffffffffff>(e2_hc_joined_rest,v.d64);
out.append(upcast(lane));
let e3_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffffff>(e2_t,bm::<_,_,0xffffffffffffffffffffffffffffffff0000000000>(e3_l,BU40));
let (e3_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffffff,0xffffffffffffffff>(e3_l_joined,v.d64);
out.append(upcast(lane));
let (e3_carry,lane)=bd::<_,0x10000000000000000,0xffffffffff,0xffffffffffffffff>(e3_l_joined_rest,v.d64);
out.append(upcast(lane));
let e3_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffff>(e3_carry,bm::<_,_,0xffffffffffffffffffffffffffffff0000000000>(e3_hc,BU40));
let (e3_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffff,0xffffffffffffffff>(e3_hc_joined,v.d64);
out.append(upcast(lane));
let (e3_t,lane)=bd::<_,0x10000000000000000,0xffffffff,0xffffffffffffffff>(e3_hc_joined_rest,v.d64);
out.append(upcast(lane));
let e4_l_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffffff>(e3_t,bm::<_,_,0xffffffffffffffffffffffffffffffff00000000>(e4_l,BU32));
let (e4_l_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffffff,0xffffffffffffffff>(e4_l_joined,v.d64);
out.append(upcast(lane));
let (e4_carry,lane)=bd::<_,0x10000000000000000,0xffffffff,0xffffffffffffffff>(e4_l_joined_rest,v.d64);
out.append(upcast(lane));
let e4_hc_joined=ba::<_,_,0xffffffffffffffffffffffffffffffffffffff>(e4_carry,bm::<_,_,0xffffffffffffffffffffffffffffff00000000>(e4_hc,BU32));
let (e4_hc_joined_rest,lane)=bd::<_,0x10000000000000000,0xffffffffffffffffffffff,0xffffffffffffffff>(e4_hc_joined,v.d64);
out.append(upcast(lane));
let (e4_t,lane)=bd::<_,0x10000000000000000,0xffffff,0xffffffffffffffff>(e4_hc_joined_rest,v.d64);
out.append(upcast(lane));
let z68:BoundedInt<0,0xffffffffffffffffffffffffff>=match downcast(f5) { Option::Some(x)=>x,Option::None=>{ return false; } };
let joined=ba::<_,_,0xffffffffffffffffffffffffffffffff>(e4_t,bm::<_,_,0xffffffffffffffffffffffffff000000>(z68,BU24));
let (z69,z72)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(joined,v.d64);
out.append(upcast(z72));
out.append(upcast(z69));
true
}
#[inline(always)]
fn pk_lanes_by(felts:Span<felt252>,d:NonZero<UnitInt<0x10000000000000000>>)->Option<(u64,u64,u64,u64)> {
let bx:@Box<[felt252; 2]>=match felts.try_into() { Option::Some(b)=>b, Option::None=>{ return None; } };
let [f0,f1]=(*bx).unbox();
let (z1,low)=fsplit_any(f0)?;
let (z2,z3)=bd::<_,0x10000000000000000,0xffffffffffffffff,0xffffffffffffffff>(low,d);
let (z4,z5)=bd::<_,0x10000000000000000,0xffffffffffffff,0xffffffffffffffff>(z1,d);
let z6:BoundedInt<0,0xff>=match downcast(f1) { Option::Some(x)=>x,Option::None=>{ return None; } };
let z7:BoundedInt<0,0xff00000000000000>=bm::<_,_,0xff00000000000000>(z6,BU56);
let z8:BoundedInt<0,0xffffffffffffffff>=ba::<_,_,0xffffffffffffffff>(z4,z7);
Some((upcast(z3),upcast(z2),upcast(z5),upcast(z8)))
}
#[inline(always)]
pub fn pk_lanes(felts:Span<felt252>)->Option<(u64,u64,u64,u64)> {
pk_lanes_by(felts,0x10000000000000000)
}
pub fn bytes_to_lanes(bytes:Span<u8>)->Array<u64> {
let mut out:Array<u64>=array![];
let mut at=0;
while at != bytes.len() {
let mut lane:u64=0;
let mut k=8;
while k != 0 {
k -= 1;
lane=lane * 256 + (*bytes.at(at + k)).into();
}
out.append(lane);
at += 8;
}
out
}
#[cfg(test)]
fn out_bytes(x:u256)->Array<u8> {
let mut out:Array<u8>=array![];
let mut lo=x.low;
let mut k=0;
while k != 16 {
let (above,b)=DivRem::div_rem(lo,256);
out.append(b.try_into().unwrap());
lo=above;
k += 1;
}
let mut hi=x.high;
let mut k=0;
while k != 14 {
let (above,b)=DivRem::div_rem(hi,256);
out.append(b.try_into().unwrap());
hi=above;
k += 1;
}
out
}
#[inline(always)]
fn nibbles(b:B8,k16:NonZero<UnitInt<16>>)->(Dg,Dg) {
let (hi,lo)=bd::<_,16,15,15>(b,k16);
(lo,hi)
}
type Nb=(BoundedInt<0,15>,BoundedInt<0,15>,BoundedInt<0,15>);
#[inline(always)]
fn append_fors_group(group:BoundedInt<0,0xffffff>,k16:NonZero<UnitInt<0x10>>)->(Nb,Nb) {
let (g1,n0)=bd::<_,0x10,0xfffff,0xf>(group,k16);
let (g2,n1)=bd::<_,0x10,0xffff,0xf>(g1,k16);
let (g3,n2)=bd::<_,0x10,0xfff,0xf>(g2,k16);
let (g4,n3)=bd::<_,0x10,0xff,0xf>(g3,k16);
let (n5,n4)=bd::<_,0x10,0xf,0xf>(g4,k16);
((n3,n0,n1),(n4,n5,n2))
}
#[inline(always)]
fn digest_fields(
hm:u256,byte_radix:NonZero<UnitInt<256>>,k16:NonZero<UnitInt<16>>,
)->Option<(
[Nb; 14],
BoundedInt<0,0x3fffffffffffff>,
BoundedInt<0,0x1ff>,
BoundedInt<0,0xffff000000000000>,
u64,
)> {
let (rest_byte0,b0)=bd::<_,256,1329227995784915872903807060280344575,255>(hm.low,byte_radix);
let (lo0,hi0)=nibbles(b0,k16);
let (rest_byte1,b1)=bd::<_,256,5192296858534827628530496329220095,255>(rest_byte0,byte_radix);
let (lo1,hi1)=nibbles(b1,k16);
let (rest_byte2,b2)=bd::<_,256,20282409603651670423947251286015,255>(rest_byte1,byte_radix);
let (lo2,hi2)=nibbles(b2,k16);
let (rest_byte3,b3)=bd::<_,256,79228162514264337593543950335,255>(rest_byte2,byte_radix);
let (lo3,hi3)=nibbles(b3,k16);
let (rest_byte4,b4)=bd::<_,256,309485009821345068724781055,255>(rest_byte3,byte_radix);
let (lo4,hi4)=nibbles(b4,k16);
let (rest_byte5,b5)=bd::<_,256,1208925819614629174706175,255>(rest_byte4,byte_radix);
let (lo5,hi5)=nibbles(b5,k16);
let (rest_byte6,b6)=bd::<_,256,4722366482869645213695,255>(rest_byte5,byte_radix);
let (lo6,hi6)=nibbles(b6,k16);
let (rest_byte7,b7)=bd::<_,256,18446744073709551615,255>(rest_byte6,byte_radix);
let (lo7,hi7)=nibbles(b7,k16);
let (rest_byte8,b8)=bd::<_,256,72057594037927935,255>(rest_byte7,byte_radix);
let (lo8,hi8)=nibbles(b8,k16);
let (rest_byte9,b9)=bd::<_,256,281474976710655,255>(rest_byte8,byte_radix);
let (lo9,hi9)=nibbles(b9,k16);
let (rest_byte10,b10)=bd::<_,256,1099511627775,255>(rest_byte9,byte_radix);
let (lo10,hi10)=nibbles(b10,k16);
let (rest_byte11,b11)=bd::<_,256,4294967295,255>(rest_byte10,byte_radix);
let (lo11,hi11)=nibbles(b11,k16);
let (rest_byte12,b12)=bd::<_,256,16777215,255>(rest_byte11,byte_radix);
let (lo12,hi12)=nibbles(b12,k16);
let (rest_byte13,b13)=bd::<_,256,65535,255>(rest_byte12,byte_radix);
let (lo13,hi13)=nibbles(b13,k16);
let (rest_byte14,b14)=bd::<_,256,255,255>(rest_byte13,byte_radix);
let (lo14,hi14)=nibbles(b14,k16);
let b15=rest_byte14;
let (lo15,hi15)=nibbles(b15,k16);
let (rest_byte16,b16)=bd::<_,256,1329227995784915872903807060280344575,255>(hm.high,byte_radix);
let (lo16,hi16)=nibbles(b16,k16);
let (rest_byte17,b17)=bd::<_,256,5192296858534827628530496329220095,255>(rest_byte16,byte_radix);
let (lo17,hi17)=nibbles(b17,k16);
let (rest_byte18,b18)=bd::<_,256,20282409603651670423947251286015,255>(rest_byte17,byte_radix);
let (lo18,hi18)=nibbles(b18,k16);
let (rest_byte19,b19)=bd::<_,256,79228162514264337593543950335,255>(rest_byte18,byte_radix);
let (lo19,hi19)=nibbles(b19,k16);
let (high_40_up,b20)=bd::<_,256,309485009821345068724781055,255>(rest_byte19,byte_radix);
let (lo20,hi20)=nibbles(b20,k16);
let i0=(hi1,lo0,hi0);
let i1=(lo2,hi2,lo1);
let i2=(hi4,lo3,hi3);
let i3=(lo5,hi5,lo4);
let i4=(hi7,lo6,hi6);
let i5=(lo8,hi8,lo7);
let i6=(hi10,lo9,hi9);
let i7=(lo11,hi11,lo10);
let i8=(hi13,lo12,hi12);
let i9=(lo14,hi14,lo13);
let i10=(hi16,lo15,hi15);
let i11=(lo17,hi17,lo16);
let i12=(hi19,lo18,hi18);
let i13=(lo20,hi20,lo19);
// Preserve both serialized addresses and clear all unused digest bits in one mask.
let word:u128=upcast(high_40_up);
let serial:BoundedInt<0,0xffffffffffffffffff>=downcast(word & 0xff01ffffffffffff3f)?;
let (leaf_bytes,tree_bytes)=bd::<_,0x100000000000000,0xffff,0xffffffffffffff>(serial,0x100000000000000);
let leaf_lane=gm::<_,_,0,0xffff000000000000>(leaf_bytes,BX48);
let tree_lane:u64=upcast(gm::<_,_,0,0xffffffffffffff00>(tree_bytes,BU8));
let aligned=gm::<_,_,0,0xffffffffffffffffff00000000000000>(serial,BU56);
let rev=u128_byte_reverse(upcast(aligned));
let (tree_be,leaf_be)=bd::<_,0x10000,0xffffffffffffffffffffffffffff,0xffff>(rev,0x10000);
// The mask clears the top two tree bits and the top seven leaf bits.
let tree=downcast(tree_be)?;
let leaf=downcast(leaf_be)?;
Some((
[i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,i10,i11,i12,i13],
tree,
leaf,
leaf_lane,
tree_lane,
))
}
#[inline(always)]
fn message_lane(m:Span<u8>,at:u32)->u64 {
(*m.at(at)).into()
+ (*m.at(at + 1)).into() * 0x100
+ (*m.at(at + 2)).into() * 0x10000
+ (*m.at(at + 3)).into() * 0x1000000
+ (*m.at(at + 4)).into() * 0x100000000
+ (*m.at(at + 5)).into() * 0x10000000000
+ (*m.at(at + 6)).into() * 0x1000000000000
+ (*m.at(at + 7)).into() * 0x100000000000000
}
fn h_msg_general(sig:Span<u64>,pk:Span<u64>,m:Span<u8>)->u256 {
let mut lanes =
array![*sig.at(0),*sig.at(1),*pk.at(0),*pk.at(1),*pk.at(2),*pk.at(3)];
let len=48 + m.len();
let total=(len + 136) / 136 * 136;
let mut at=48;
while at != total {
let mut lane:u64=0;
let mut k=8;
while k != 0 {
k -= 1;
let index=at + k;
let mut byte:u64=if index < len {
(*m.at(index - 48)).into()
} else if index == len {
0x1f
} else {
0
};
if index == total - 1 {
byte=byte | 0x80;
}
lane=lane * 256 + byte;
}
lanes.append(lane);
at += 8;
}
keccak_syscall(lanes.span()).unwrap_syscall()
}
#[inline(always)]
fn h_msg(sig:Span<u64>,pk:Span<u64>,m:Span<u8>)->u256 {
if m.len() != 34 {
return h_msg_general(sig,pk,m);
}
let tail:u64=(*m.at(32)).into() + (*m.at(33)).into() * 0x100 + 0x1f0000;
let block:Array<u64>=array![
*sig.at(0),
*sig.at(1),
*pk.at(0),
*pk.at(1),
*pk.at(2),
*pk.at(3),
message_lane(m,0),
message_lane(m,8),
message_lane(m,16),
message_lane(m,24),
tail,
0,
0,
0,
0,
0,
PAD,
];
keccak_syscall(block.span()).unwrap_syscall()
}
trait BSub<L,R> { type Result; }
extern fn bounded_int_sub<L,R,impl H:BSub<L,R>>(lhs:L,rhs:R)->H::Result nopanic;
impl CsumSub of BSub<UnitInt<480>,BoundedInt<0,480>> { type Result=BoundedInt<0,480>; }
const C480:UnitInt<480>=480;
type B8=BoundedInt<0,255>;
const NMASK:u128=0x0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f;
const KF15:UnitInt<15>=15;
// The bias is at least the static upper bound of z and is congruent to
// 16*(240 + 256*240) + 15 modulo 16*65535.
const CHECKSUM_BIAS:UnitInt<5444517870735015415413993718908292370175>=5444517870735015415413993718908292370175;
impl ChecksumComplement of BSub<UnitInt<5444517870735015415413993718908292370175>,BoundedInt<0,5444517870735015415413993718908291383280>> { type Result=BoundedInt<986895,5444517870735015415413993718908292370175>; }
// Each parity has at most 240 nibble units. Complement both byte sums
// before folding modulo 16*(256^2-1). The low four bits supply the 0xf
// padding digit for the existing pair of WOTS checksum bytes.

#[derive(Copy,Drop)]
struct HashOperands {
    byte_radix:NonZero<UnitInt<256>>,
    nibble_radix:NonZero<UnitInt<16>>,
    k8:NonZero<UnitInt<8>>,
    c1f:u64,
    z:u64,
    pad:u64,
    t2:u64,
    d120:NonZero<UnitInt<0x1000000000000000000000000000000>>,
    d48:NonZero<UnitInt<0x1000000000000>>,
    d40:NonZero<UnitInt<0x10000000000>>,
    nmask:u128,
    tree_radix:NonZero<UnitInt<512>>,
    checksum_radix:NonZero<UnitInt<4096>>,
    checksum_modulus:NonZero<UnitInt<1048560>>,
    checksum_bias:UnitInt<5444517870735015415413993718908292370175>,
}
#[inline(always)]
fn hash_operands()->HashOperands {
    HashOperands { byte_radix:256, nibble_radix:16, k8:8, c1f:0x1f, z:0, pad:PAD, t2:0x2000000, d120:0x1000000000000000000000000000000, d48:0x1000000000000, d40:0x10000000000, nmask:NMASK, tree_radix:512, checksum_radix:4096,
        checksum_modulus:1048560, checksum_bias:CHECKSUM_BIAS }
}

type WotsCheck=BoundedInt<0,8175>;

#[cfg(test)]
#[inline(always)]
fn digits(
r:u128,
k256:NonZero<UnitInt<0x100>>,
k4096:NonZero<UnitInt<4096>>,
)->Option<(
[Y; 8],
[Y; 8],
(Y,Y),
)> {
Some(digits_prepared(r,k256,wots_check(r,hash_operands())))
}

#[inline(always)]
fn wots_check(r:u128,ops:HashOperands)->WotsCheck {
let lo:u128=r & ops.nmask;
let z=ga::<_,_,0,5444517870735015415413993718908291383280>(r,gm::<_,_,0,5104235503814076951950619111476523171825>(lo,KF15));
let complement=bounded_int_sub::<_,_,ChecksumComplement>(ops.checksum_bias,z);
let (_,f)=bd::<_,1048560,5192376087906286159508272029171713,1048559>(complement,ops.checksum_modulus);
let (o,e16)=bd::<_,4096,255,4095>(f,ops.checksum_radix);
let padded=ga::<_,_,0,8175>(e16,gm::<_,_,0,4080>(o,BK16));
padded
}

#[inline(always)]
fn digits_prepared(r:u128,k256:NonZero<UnitInt<0x100>>,cs:WotsCheck)->([Y; 8],[Y; 8],(Y,Y)) {
let (cq,cbb)=bd::<_,256,31,255>(cs,k256);
let (q0,b0)=bd::<_,0x100,0xffffffffffffffffffffffffffffff,0xff>(r,k256);
let (q1,b1)=bd::<_,0x100,0xffffffffffffffffffffffffffff,0xff>(q0,k256);
let (q2,b2)=bd::<_,0x100,0xffffffffffffffffffffffffff,0xff>(q1,k256);
let (q3,b3)=bd::<_,0x100,0xffffffffffffffffffffffff,0xff>(q2,k256);
let (q4,b4)=bd::<_,0x100,0xffffffffffffffffffffff,0xff>(q3,k256);
let (q5,b5)=bd::<_,0x100,0xffffffffffffffffffff,0xff>(q4,k256);
let (q6,b6)=bd::<_,0x100,0xffffffffffffffffff,0xff>(q5,k256);
let (q7,b7)=bd::<_,0x100,0xffffffffffffffff,0xff>(q6,k256);
let (q8,b8)=bd::<_,0x100,0xffffffffffffff,0xff>(q7,k256);
let (q9,b9)=bd::<_,0x100,0xffffffffffff,0xff>(q8,k256);
let (q10,b10)=bd::<_,0x100,0xffffffffff,0xff>(q9,k256);
let (q11,b11)=bd::<_,0x100,0xffffffff,0xff>(q10,k256);
let (q12,b12)=bd::<_,0x100,0xffffff,0xff>(q11,k256);
let (q13,b13)=bd::<_,0x100,0xffff,0xff>(q12,k256);
let (q14,b14)=bd::<_,0x100,0xff,0xff>(q13,k256);
([ef(b0),ef(b1),ef(b2),ef(b3),ef(b4),ef(b5),ef(b6),ef(b7)],[ef(b8),ef(b9),ef(b10),ef(b11),ef(b12),ef(b13),ef(b14),ef(q14)],(ef(upcast(cq)),ef(cbb)))
}
#[derive(Copy,Drop)]
enum Y {Aa,Ab,Ac,Ad,Ae,Af,Ag,Ah,Ai,Aj,Ak,Al,Am,An,Ao,Ap,Aq,Ar,As,At,Au,Av,Aw,Ax,Ay,Az,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,AK,AL,AM,AN,AO,AP,AQ,AR,AS,AT,AU,AV,AW,AX,AY,AZ,Ba,Bb,Bc,Bd,Be,Bf,Bg,Bh,Bi,Bj,Bk,Bl,Bm,Bn,Bo,Bp,Bq,Br,Bs,Bt,Bu,Bv,Bw,Bx,By,Bz,BA,BB,BC,BD,BE,BF,BG,BH,BI,BJ,BK,BL,BM,BN,BO,BP,BQ,BR,BS,BT,BU,BV,BW,BX,BY,BZ,Ca,Cb,Cc,Cd,Ce,Cf,Cg,Ch,Ci,Cj,Ck,Cl,Cm,Cn,Co,Cp,Cq,Cr,Cs,Ct,Cu,Cv,Cw,Cx,Cy,Cz,CA,CB,CC,CD,CE,CF,CG,CH,CI,CJ,CK,CL,CM,CN,CO,CP,CQ,CR,CS,CT,CU,CV,CW,CX,CY,CZ,Da,Db,Dc,Dd,De,Df,Dg,Dh,Di,Dj,Dk,Dl,Dm,Dn,Do,Dp,Dq,Dr,Ds,Dt,Du,Dv,Dw,Dx,Dy,Dz,DA,DB,DC,DD,DE,DF,DG,DH,DI,DJ,DK,DL,DM,DN,DO,DP,DQ,DR,DS,DT,DU,DV,DW,DX,DY,DZ,Ea,Eb,Ec,Ed,Ee,Ef,Eg,Eh,Ei,Ej,Ek,El,Em,En,Eo,Ep,Eq,Er,Es,Et,Eu,Ev,Ew,Ex,Ey,Ez,EA,EB,EC,ED,EE,EF,EG,EH,EI,EJ,EK,EL,EM,EN,EO,EP,EQ,ER,ES,ET,EU,EV}
extern fn enum_from_bounded_int<E>(v:BoundedInt<0,255>)->(E,) nopanic;
#[inline(always)]
fn ef(b:B8)->Y { let (e,)=enum_from_bounded_int(b); e }
#[derive(Copy,Drop)]
enum E16 { V0,V1,V2,V3,V4,V5,V6,V7,V8,V9,V10,V11,V12,V13,V14,V15 }
mod m16 { pub extern fn enum_from_bounded_int<E>(v:super::BoundedInt<0,15>)->(E,) nopanic; }
#[inline(always)]
fn e16(b:BoundedInt<0,15>)->E16 { let (e,)=m16::enum_from_bounded_int(b); e }
#[derive(Copy,Drop)]
enum E8 { V0,V1,V2,V3,V4,V5,V6,V7 }
mod m8 { pub extern fn enum_from_bounded_int<E>(v:super::BoundedInt<0,7>)->(E,) nopanic; }
#[inline(always)]
fn e8(b:BoundedInt<0,7>)->E8 { let (e,)=m8::enum_from_bounded_int(b); e }
#[derive(Copy,Drop)]
struct SL {
s0:u64,
s1:u64,
d:NonZero<UnitInt<0x10000000000000000>>,
c1f:u64,
z:u64,
pad:u64,
}
const LJ0_0:UnitInt<0>=0;
const LJ0_1:UnitInt<72057594037927936>=72057594037927936;
const LJ0_2:UnitInt<144115188075855872>=144115188075855872;
const LJ0_3:UnitInt<216172782113783808>=216172782113783808;
const LJ0_4:UnitInt<288230376151711744>=288230376151711744;
const LJ0_5:UnitInt<360287970189639680>=360287970189639680;
const LJ0_6:UnitInt<432345564227567616>=432345564227567616;
const LJ0_7:UnitInt<504403158265495552>=504403158265495552;
const LJ0_8:UnitInt<576460752303423488>=576460752303423488;
const LJ0_9:UnitInt<648518346341351424>=648518346341351424;
const LJ0_10:UnitInt<720575940379279360>=720575940379279360;
const LJ0_11:UnitInt<792633534417207296>=792633534417207296;
const LJ0_12:UnitInt<864691128455135232>=864691128455135232;
const LJ0_13:UnitInt<936748722493063168>=936748722493063168;
const LJ0_14:UnitInt<1008806316530991104>=1008806316530991104;
const LJ1_0:UnitInt<16777216>=16777216;
const LJ1_1:UnitInt<72057594054705152>=72057594054705152;
const LJ1_2:UnitInt<144115188092633088>=144115188092633088;
const LJ1_3:UnitInt<216172782130561024>=216172782130561024;
const LJ1_4:UnitInt<288230376168488960>=288230376168488960;
const LJ1_5:UnitInt<360287970206416896>=360287970206416896;
const LJ1_6:UnitInt<432345564244344832>=432345564244344832;
const LJ1_7:UnitInt<504403158282272768>=504403158282272768;
const LJ1_8:UnitInt<576460752320200704>=576460752320200704;
const LJ1_9:UnitInt<648518346358128640>=648518346358128640;
const LJ1_10:UnitInt<720575940396056576>=720575940396056576;
const LJ1_11:UnitInt<792633534433984512>=792633534433984512;
const LJ1_12:UnitInt<864691128471912448>=864691128471912448;
const LJ1_13:UnitInt<936748722509840384>=936748722509840384;
const LJ1_14:UnitInt<1008806316547768320>=1008806316547768320;
const LJ2_0:UnitInt<33554432>=33554432;
const LJ2_1:UnitInt<72057594071482368>=72057594071482368;
const LJ2_2:UnitInt<144115188109410304>=144115188109410304;
const LJ2_3:UnitInt<216172782147338240>=216172782147338240;
const LJ2_4:UnitInt<288230376185266176>=288230376185266176;
const LJ2_5:UnitInt<360287970223194112>=360287970223194112;
const LJ2_6:UnitInt<432345564261122048>=432345564261122048;
const LJ2_7:UnitInt<504403158299049984>=504403158299049984;
const LJ2_8:UnitInt<576460752336977920>=576460752336977920;
const LJ2_9:UnitInt<648518346374905856>=648518346374905856;
const LJ2_10:UnitInt<720575940412833792>=720575940412833792;
const LJ2_11:UnitInt<792633534450761728>=792633534450761728;
const LJ2_12:UnitInt<864691128488689664>=864691128488689664;
const LJ2_13:UnitInt<936748722526617600>=936748722526617600;
const LJ2_14:UnitInt<1008806316564545536>=1008806316564545536;
const LJ3_0:UnitInt<50331648>=50331648;
const LJ3_1:UnitInt<72057594088259584>=72057594088259584;
const LJ3_2:UnitInt<144115188126187520>=144115188126187520;
const LJ3_3:UnitInt<216172782164115456>=216172782164115456;
const LJ3_4:UnitInt<288230376202043392>=288230376202043392;
const LJ3_5:UnitInt<360287970239971328>=360287970239971328;
const LJ3_6:UnitInt<432345564277899264>=432345564277899264;
const LJ3_7:UnitInt<504403158315827200>=504403158315827200;
const LJ3_8:UnitInt<576460752353755136>=576460752353755136;
const LJ3_9:UnitInt<648518346391683072>=648518346391683072;
const LJ3_10:UnitInt<720575940429611008>=720575940429611008;
const LJ3_11:UnitInt<792633534467538944>=792633534467538944;
const LJ3_12:UnitInt<864691128505466880>=864691128505466880;
const LJ3_13:UnitInt<936748722543394816>=936748722543394816;
const LJ3_14:UnitInt<1008806316581322752>=1008806316581322752;
#[inline(always)]
fn ho(s:Seed,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->Option<(u64,u64)> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(split_by(o.low,s.d)), Result::Err(_)=>None }
}
#[inline(always)]
fn hor(s:Seed,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->Option<u128> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(o.low), Result::Err(_)=>None }
}
#[inline(always)]
fn hlo(s:SL,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->Option<(u64,u64)> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(split_by(o.low,s.d)), Result::Err(_)=>None }
}
#[inline(always)]
fn hlor(s:SL,a0:u64,a1:u64,a2:u64,a3:u64,l0:u64,l1:u64,r0:u64,r1:u64)->Option<u128> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,l0,l1,r0,r1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(o.low), Result::Err(_)=>None }
}
#[inline(always)]
fn fo(s:SL,a0:u64,a1:u64,a2:u64,a3:u64,m0:u64,m1:u64)->Option<(u64,u64)> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,m0,m1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(split_by(o.low,s.d)), Result::Err(_)=>None }
}
#[inline(always)]
fn fr(s:SL,a0:u64,a1:u64,a2:u64,a3:u64,m0:u64,m1:u64)->Option<u128> {
let block:Array<u64>=array![s.s0,s.s1,a0,a1,a2,a3,m0,m1,s.c1f,s.z,s.z,s.z,s.z,s.z,s.z,s.z,s.pad];
match keccak_syscall(block.span()) { Result::Ok(o)=>Some(o.low), Result::Err(_)=>None }
}
mod rung {
    pub impl Sub<L,R,const LO:felt252,const HI:felt252> of super::BSub<L,R> { type Result=super::BoundedInt<LO,HI>; }
}
#[inline(always)]
fn c0_0(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_1(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<1008806316530991104>,rung::Sub<_,UnitInt<1008806316530991104>,0,570425344>>(cb,1008806316530991104)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_1(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_2(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<936748722493063168>,rung::Sub<_,UnitInt<936748722493063168>,72057594037927936,72057594608353280>>(cb,936748722493063168)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_2(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_3(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<864691128455135232>,rung::Sub<_,UnitInt<864691128455135232>,144115188075855872,144115188646281216>>(cb,864691128455135232)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_3(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_4(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<792633534417207296>,rung::Sub<_,UnitInt<792633534417207296>,216172782113783808,216172782684209152>>(cb,792633534417207296)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_4(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_5(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<720575940379279360>,rung::Sub<_,UnitInt<720575940379279360>,288230376151711744,288230376722137088>>(cb,720575940379279360)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_5(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_6(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<648518346341351424>,rung::Sub<_,UnitInt<648518346341351424>,360287970189639680,360287970760065024>>(cb,648518346341351424)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_6(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_7(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<576460752303423488>,rung::Sub<_,UnitInt<576460752303423488>,432345564227567616,432345564797992960>>(cb,576460752303423488)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_7(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_8(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<504403158265495552>,rung::Sub<_,UnitInt<504403158265495552>,504403158265495552,504403158835920896>>(cb,504403158265495552)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_8(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_9(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<432345564227567616>,rung::Sub<_,UnitInt<432345564227567616>,576460752303423488,576460752873848832>>(cb,432345564227567616)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_9(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_10(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<360287970189639680>,rung::Sub<_,UnitInt<360287970189639680>,648518346341351424,648518346911776768>>(cb,360287970189639680)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_10(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_11(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<288230376151711744>,rung::Sub<_,UnitInt<288230376151711744>,720575940379279360,720575940949704704>>(cb,288230376151711744)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_11(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_12(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<216172782113783808>,rung::Sub<_,UnitInt<216172782113783808>,792633534417207296,792633534987632640>>(cb,216172782113783808)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_12(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_13(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<144115188075855872>,rung::Sub<_,UnitInt<144115188075855872>,864691128455135232,864691129025560576>>(cb,144115188075855872)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_13(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; c0_14(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<72057594037927936>,rung::Sub<_,UnitInt<72057594037927936>,936748722493063168,936748723063488512>>(cb,72057594037927936)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c0_14(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<u128> { let (x0,x1)=x; fr(s,a0,a1,a2,upcast(cb),x0,x1) }
#[inline(always)]
fn c1_0(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_1(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<1008806316514213888>,rung::Sub<_,UnitInt<1008806316514213888>,16777216,587202560>>(cb,1008806316514213888)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_1(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_2(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<936748722476285952>,rung::Sub<_,UnitInt<936748722476285952>,72057594054705152,72057594625130496>>(cb,936748722476285952)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_2(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_3(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<864691128438358016>,rung::Sub<_,UnitInt<864691128438358016>,144115188092633088,144115188663058432>>(cb,864691128438358016)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_3(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_4(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<792633534400430080>,rung::Sub<_,UnitInt<792633534400430080>,216172782130561024,216172782700986368>>(cb,792633534400430080)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_4(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_5(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<720575940362502144>,rung::Sub<_,UnitInt<720575940362502144>,288230376168488960,288230376738914304>>(cb,720575940362502144)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_5(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_6(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<648518346324574208>,rung::Sub<_,UnitInt<648518346324574208>,360287970206416896,360287970776842240>>(cb,648518346324574208)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_6(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_7(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<576460752286646272>,rung::Sub<_,UnitInt<576460752286646272>,432345564244344832,432345564814770176>>(cb,576460752286646272)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_7(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_8(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<504403158248718336>,rung::Sub<_,UnitInt<504403158248718336>,504403158282272768,504403158852698112>>(cb,504403158248718336)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_8(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_9(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<432345564210790400>,rung::Sub<_,UnitInt<432345564210790400>,576460752320200704,576460752890626048>>(cb,432345564210790400)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_9(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_10(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<360287970172862464>,rung::Sub<_,UnitInt<360287970172862464>,648518346358128640,648518346928553984>>(cb,360287970172862464)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_10(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_11(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<288230376134934528>,rung::Sub<_,UnitInt<288230376134934528>,720575940396056576,720575940966481920>>(cb,288230376134934528)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_11(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_12(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<216172782097006592>,rung::Sub<_,UnitInt<216172782097006592>,792633534433984512,792633535004409856>>(cb,216172782097006592)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_12(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_13(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<144115188059078656>,rung::Sub<_,UnitInt<144115188059078656>,864691128471912448,864691129042337792>>(cb,144115188059078656)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_13(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c1_14(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<72057594021150720>,rung::Sub<_,UnitInt<72057594021150720>,936748722509840384,936748723080265728>>(cb,72057594021150720)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c1_14(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; fo(s,a0,a1,a2,upcast(ga::<_,UnitInt<16777216>,1008806316547768320,1008806317118193664>(cb,16777216)),x0,x1) }
#[inline(always)]
fn c2_0(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_1(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<1008806316497436672>,rung::Sub<_,UnitInt<1008806316497436672>,33554432,603979776>>(cb,1008806316497436672)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_1(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_2(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<936748722459508736>,rung::Sub<_,UnitInt<936748722459508736>,72057594071482368,72057594641907712>>(cb,936748722459508736)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_2(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_3(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<864691128421580800>,rung::Sub<_,UnitInt<864691128421580800>,144115188109410304,144115188679835648>>(cb,864691128421580800)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_3(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_4(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<792633534383652864>,rung::Sub<_,UnitInt<792633534383652864>,216172782147338240,216172782717763584>>(cb,792633534383652864)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_4(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_5(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<720575940345724928>,rung::Sub<_,UnitInt<720575940345724928>,288230376185266176,288230376755691520>>(cb,720575940345724928)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_5(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_6(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<648518346307796992>,rung::Sub<_,UnitInt<648518346307796992>,360287970223194112,360287970793619456>>(cb,648518346307796992)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_6(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_7(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<576460752269869056>,rung::Sub<_,UnitInt<576460752269869056>,432345564261122048,432345564831547392>>(cb,576460752269869056)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_7(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_8(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<504403158231941120>,rung::Sub<_,UnitInt<504403158231941120>,504403158299049984,504403158869475328>>(cb,504403158231941120)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_8(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_9(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<432345564194013184>,rung::Sub<_,UnitInt<432345564194013184>,576460752336977920,576460752907403264>>(cb,432345564194013184)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_9(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_10(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<360287970156085248>,rung::Sub<_,UnitInt<360287970156085248>,648518346374905856,648518346945331200>>(cb,360287970156085248)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_10(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_11(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<288230376118157312>,rung::Sub<_,UnitInt<288230376118157312>,720575940412833792,720575940983259136>>(cb,288230376118157312)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_11(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_12(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<216172782080229376>,rung::Sub<_,UnitInt<216172782080229376>,792633534450761728,792633535021187072>>(cb,216172782080229376)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_12(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_13(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<144115188042301440>,rung::Sub<_,UnitInt<144115188042301440>,864691128488689664,864691129059115008>>(cb,144115188042301440)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_13(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c2_14(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<72057594004373504>,rung::Sub<_,UnitInt<72057594004373504>,936748722526617600,936748723097042944>>(cb,72057594004373504)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c2_14(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; fo(s,a0,a1,a2,upcast(ga::<_,UnitInt<33554432>,1008806316564545536,1008806317134970880>(cb,33554432)),x0,x1) }
#[inline(always)]
fn c3_0(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_1(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<1008806316480659456>,rung::Sub<_,UnitInt<1008806316480659456>,50331648,620756992>>(cb,1008806316480659456)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_1(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_2(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<936748722442731520>,rung::Sub<_,UnitInt<936748722442731520>,72057594088259584,72057594658684928>>(cb,936748722442731520)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_2(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_3(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<864691128404803584>,rung::Sub<_,UnitInt<864691128404803584>,144115188126187520,144115188696612864>>(cb,864691128404803584)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_3(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_4(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<792633534366875648>,rung::Sub<_,UnitInt<792633534366875648>,216172782164115456,216172782734540800>>(cb,792633534366875648)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_4(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_5(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<720575940328947712>,rung::Sub<_,UnitInt<720575940328947712>,288230376202043392,288230376772468736>>(cb,720575940328947712)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_5(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_6(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<648518346291019776>,rung::Sub<_,UnitInt<648518346291019776>,360287970239971328,360287970810396672>>(cb,648518346291019776)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_6(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_7(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<576460752253091840>,rung::Sub<_,UnitInt<576460752253091840>,432345564277899264,432345564848324608>>(cb,576460752253091840)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_7(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_8(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<504403158215163904>,rung::Sub<_,UnitInt<504403158215163904>,504403158315827200,504403158886252544>>(cb,504403158215163904)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_8(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_9(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<432345564177235968>,rung::Sub<_,UnitInt<432345564177235968>,576460752353755136,576460752924180480>>(cb,432345564177235968)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_9(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_10(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<360287970139308032>,rung::Sub<_,UnitInt<360287970139308032>,648518346391683072,648518346962108416>>(cb,360287970139308032)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_10(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_11(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<288230376101380096>,rung::Sub<_,UnitInt<288230376101380096>,720575940429611008,720575941000036352>>(cb,288230376101380096)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_11(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_12(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<216172782063452160>,rung::Sub<_,UnitInt<216172782063452160>,792633534467538944,792633535037964288>>(cb,216172782063452160)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_12(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_13(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<144115188025524224>,rung::Sub<_,UnitInt<144115188025524224>,864691128505466880,864691129075892224>>(cb,144115188025524224)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_13(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; c3_14(fo(s,a0,a1,a2,upcast(bounded_int_sub::<_,UnitInt<72057593987596288>,rung::Sub<_,UnitInt<72057593987596288>,936748722543394816,936748723113820160>>(cb,72057593987596288)),x0,x1)?,cb,s,a0,a1,a2) }
#[inline(always)]
fn c3_14(x:(u64,u64),cb:BoundedInt<1008806316530991104,1008806317101416448>,s:SL,a0:u64,a1:u64,a2:u64)->Option<(u64,u64)> { let (x0,x1)=x; fo(s,a0,a1,a2,upcast(ga::<_,UnitInt<50331648>,1008806316581322752,1008806317151748096>(cb,50331648)),x0,x1) }
#[inline(never)]
fn ladder4(ref rb:Array<u64>,x00:u64,x01:u64,x10:u64,x11:u64,ea:Y,x20:u64,x21:u64,x30:u64,x31:u64,eb:Y,cb:BoundedInt<1008806316530991104,1008806317101416448>,s0:u64,s1:u64,d:NonZero<UnitInt<0x10000000000000000>>,c1f:u64,z:u64,pad:u64,a0:u64,a1:u64,a2:u64) {
let s=SL { s0,s1,d,c1f,z,pad };
core::internal::revoke_ap_tracking();
let o1:u128=match ea {
Y::Aa | Y::Ab | Y::Ac | Y::Ad | Y::Ae | Y::Af | Y::Ag | Y::Ah | Y::Ai | Y::Aj | Y::Ak | Y::Al | Y::Am | Y::An | Y::Ao | Y::Ap=>match c0_0((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Aq | Y::Ar | Y::As | Y::At | Y::Au | Y::Av | Y::Aw | Y::Ax | Y::Ay | Y::Az | Y::AA | Y::AB | Y::AC | Y::AD | Y::AE | Y::AF=>match c0_1((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::AG | Y::AH | Y::AI | Y::AJ | Y::AK | Y::AL | Y::AM | Y::AN | Y::AO | Y::AP | Y::AQ | Y::AR | Y::AS | Y::AT | Y::AU | Y::AV=>match c0_2((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::AW | Y::AX | Y::AY | Y::AZ | Y::Ba | Y::Bb | Y::Bc | Y::Bd | Y::Be | Y::Bf | Y::Bg | Y::Bh | Y::Bi | Y::Bj | Y::Bk | Y::Bl=>match c0_3((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Bm | Y::Bn | Y::Bo | Y::Bp | Y::Bq | Y::Br | Y::Bs | Y::Bt | Y::Bu | Y::Bv | Y::Bw | Y::Bx | Y::By | Y::Bz | Y::BA | Y::BB=>match c0_4((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::BC | Y::BD | Y::BE | Y::BF | Y::BG | Y::BH | Y::BI | Y::BJ | Y::BK | Y::BL | Y::BM | Y::BN | Y::BO | Y::BP | Y::BQ | Y::BR=>match c0_5((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::BS | Y::BT | Y::BU | Y::BV | Y::BW | Y::BX | Y::BY | Y::BZ | Y::Ca | Y::Cb | Y::Cc | Y::Cd | Y::Ce | Y::Cf | Y::Cg | Y::Ch=>match c0_6((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Ci | Y::Cj | Y::Ck | Y::Cl | Y::Cm | Y::Cn | Y::Co | Y::Cp | Y::Cq | Y::Cr | Y::Cs | Y::Ct | Y::Cu | Y::Cv | Y::Cw | Y::Cx=>match c0_7((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Cy | Y::Cz | Y::CA | Y::CB | Y::CC | Y::CD | Y::CE | Y::CF | Y::CG | Y::CH | Y::CI | Y::CJ | Y::CK | Y::CL | Y::CM | Y::CN=>match c0_8((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::CO | Y::CP | Y::CQ | Y::CR | Y::CS | Y::CT | Y::CU | Y::CV | Y::CW | Y::CX | Y::CY | Y::CZ | Y::Da | Y::Db | Y::Dc | Y::Dd=>match c0_9((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::De | Y::Df | Y::Dg | Y::Dh | Y::Di | Y::Dj | Y::Dk | Y::Dl | Y::Dm | Y::Dn | Y::Do | Y::Dp | Y::Dq | Y::Dr | Y::Ds | Y::Dt=>match c0_10((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Du | Y::Dv | Y::Dw | Y::Dx | Y::Dy | Y::Dz | Y::DA | Y::DB | Y::DC | Y::DD | Y::DE | Y::DF | Y::DG | Y::DH | Y::DI | Y::DJ=>match c0_11((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::DK | Y::DL | Y::DM | Y::DN | Y::DO | Y::DP | Y::DQ | Y::DR | Y::DS | Y::DT | Y::DU | Y::DV | Y::DW | Y::DX | Y::DY | Y::DZ=>match c0_12((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Ea | Y::Eb | Y::Ec | Y::Ed | Y::Ee | Y::Ef | Y::Eg | Y::Eh | Y::Ei | Y::Ej | Y::Ek | Y::El | Y::Em | Y::En | Y::Eo | Y::Ep=>match c0_13((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::Eq | Y::Er | Y::Es | Y::Et | Y::Eu | Y::Ev | Y::Ew | Y::Ex | Y::Ey | Y::Ez | Y::EA | Y::EB | Y::EC | Y::ED | Y::EE | Y::EF=>match c0_14((x00,x01),cb,s,a0,a1,a2) { Some(o)=>o, None=>{ return; } },
Y::EG | Y::EH | Y::EI | Y::EJ | Y::EK | Y::EL | Y::EM | Y::EN | Y::EO | Y::EP | Y::EQ | Y::ER | Y::ES | Y::ET | Y::EU | Y::EV=>upcast(ga::<_,_,0,0xffffffffffffffffffffffffffffffff>(x00,gm::<_,_,0,0xffffffffffffffff0000000000000000>(x01,BX64))),
};
let (v0,v1)=split_by(o1,d); rb.append(v0); rb.append(v1);
match ea {
Y::Aa | Y::Aq | Y::AG | Y::AW | Y::Bm | Y::BC | Y::BS | Y::Ci | Y::Cy | Y::CO | Y::De | Y::Du | Y::DK | Y::Ea | Y::Eq | Y::EG=>match c1_0((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ab | Y::Ar | Y::AH | Y::AX | Y::Bn | Y::BD | Y::BT | Y::Cj | Y::Cz | Y::CP | Y::Df | Y::Dv | Y::DL | Y::Eb | Y::Er | Y::EH=>match c1_1((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ac | Y::As | Y::AI | Y::AY | Y::Bo | Y::BE | Y::BU | Y::Ck | Y::CA | Y::CQ | Y::Dg | Y::Dw | Y::DM | Y::Ec | Y::Es | Y::EI=>match c1_2((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ad | Y::At | Y::AJ | Y::AZ | Y::Bp | Y::BF | Y::BV | Y::Cl | Y::CB | Y::CR | Y::Dh | Y::Dx | Y::DN | Y::Ed | Y::Et | Y::EJ=>match c1_3((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ae | Y::Au | Y::AK | Y::Ba | Y::Bq | Y::BG | Y::BW | Y::Cm | Y::CC | Y::CS | Y::Di | Y::Dy | Y::DO | Y::Ee | Y::Eu | Y::EK=>match c1_4((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Af | Y::Av | Y::AL | Y::Bb | Y::Br | Y::BH | Y::BX | Y::Cn | Y::CD | Y::CT | Y::Dj | Y::Dz | Y::DP | Y::Ef | Y::Ev | Y::EL=>match c1_5((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ag | Y::Aw | Y::AM | Y::Bc | Y::Bs | Y::BI | Y::BY | Y::Co | Y::CE | Y::CU | Y::Dk | Y::DA | Y::DQ | Y::Eg | Y::Ew | Y::EM=>match c1_6((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ah | Y::Ax | Y::AN | Y::Bd | Y::Bt | Y::BJ | Y::BZ | Y::Cp | Y::CF | Y::CV | Y::Dl | Y::DB | Y::DR | Y::Eh | Y::Ex | Y::EN=>match c1_7((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ai | Y::Ay | Y::AO | Y::Be | Y::Bu | Y::BK | Y::Ca | Y::Cq | Y::CG | Y::CW | Y::Dm | Y::DC | Y::DS | Y::Ei | Y::Ey | Y::EO=>match c1_8((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Aj | Y::Az | Y::AP | Y::Bf | Y::Bv | Y::BL | Y::Cb | Y::Cr | Y::CH | Y::CX | Y::Dn | Y::DD | Y::DT | Y::Ej | Y::Ez | Y::EP=>match c1_9((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ak | Y::AA | Y::AQ | Y::Bg | Y::Bw | Y::BM | Y::Cc | Y::Cs | Y::CI | Y::CY | Y::Do | Y::DE | Y::DU | Y::Ek | Y::EA | Y::EQ=>match c1_10((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Al | Y::AB | Y::AR | Y::Bh | Y::Bx | Y::BN | Y::Cd | Y::Ct | Y::CJ | Y::CZ | Y::Dp | Y::DF | Y::DV | Y::El | Y::EB | Y::ER=>match c1_11((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Am | Y::AC | Y::AS | Y::Bi | Y::By | Y::BO | Y::Ce | Y::Cu | Y::CK | Y::Da | Y::Dq | Y::DG | Y::DW | Y::Em | Y::EC | Y::ES=>match c1_12((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::An | Y::AD | Y::AT | Y::Bj | Y::Bz | Y::BP | Y::Cf | Y::Cv | Y::CL | Y::Db | Y::Dr | Y::DH | Y::DX | Y::En | Y::ED | Y::ET=>match c1_13((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ao | Y::AE | Y::AU | Y::Bk | Y::BA | Y::BQ | Y::Cg | Y::Cw | Y::CM | Y::Dc | Y::Ds | Y::DI | Y::DY | Y::Eo | Y::EE | Y::EU=>match c1_14((x10,x11),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ap | Y::AF | Y::AV | Y::Bl | Y::BB | Y::BR | Y::Ch | Y::Cx | Y::CN | Y::Dd | Y::Dt | Y::DJ | Y::DZ | Y::Ep | Y::EF | Y::EV=>{ rb.append(x10); rb.append(x11); },
};
match eb {
Y::Aa | Y::Ab | Y::Ac | Y::Ad | Y::Ae | Y::Af | Y::Ag | Y::Ah | Y::Ai | Y::Aj | Y::Ak | Y::Al | Y::Am | Y::An | Y::Ao | Y::Ap=>match c2_0((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Aq | Y::Ar | Y::As | Y::At | Y::Au | Y::Av | Y::Aw | Y::Ax | Y::Ay | Y::Az | Y::AA | Y::AB | Y::AC | Y::AD | Y::AE | Y::AF=>match c2_1((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::AG | Y::AH | Y::AI | Y::AJ | Y::AK | Y::AL | Y::AM | Y::AN | Y::AO | Y::AP | Y::AQ | Y::AR | Y::AS | Y::AT | Y::AU | Y::AV=>match c2_2((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::AW | Y::AX | Y::AY | Y::AZ | Y::Ba | Y::Bb | Y::Bc | Y::Bd | Y::Be | Y::Bf | Y::Bg | Y::Bh | Y::Bi | Y::Bj | Y::Bk | Y::Bl=>match c2_3((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Bm | Y::Bn | Y::Bo | Y::Bp | Y::Bq | Y::Br | Y::Bs | Y::Bt | Y::Bu | Y::Bv | Y::Bw | Y::Bx | Y::By | Y::Bz | Y::BA | Y::BB=>match c2_4((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::BC | Y::BD | Y::BE | Y::BF | Y::BG | Y::BH | Y::BI | Y::BJ | Y::BK | Y::BL | Y::BM | Y::BN | Y::BO | Y::BP | Y::BQ | Y::BR=>match c2_5((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::BS | Y::BT | Y::BU | Y::BV | Y::BW | Y::BX | Y::BY | Y::BZ | Y::Ca | Y::Cb | Y::Cc | Y::Cd | Y::Ce | Y::Cf | Y::Cg | Y::Ch=>match c2_6((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ci | Y::Cj | Y::Ck | Y::Cl | Y::Cm | Y::Cn | Y::Co | Y::Cp | Y::Cq | Y::Cr | Y::Cs | Y::Ct | Y::Cu | Y::Cv | Y::Cw | Y::Cx=>match c2_7((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Cy | Y::Cz | Y::CA | Y::CB | Y::CC | Y::CD | Y::CE | Y::CF | Y::CG | Y::CH | Y::CI | Y::CJ | Y::CK | Y::CL | Y::CM | Y::CN=>match c2_8((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::CO | Y::CP | Y::CQ | Y::CR | Y::CS | Y::CT | Y::CU | Y::CV | Y::CW | Y::CX | Y::CY | Y::CZ | Y::Da | Y::Db | Y::Dc | Y::Dd=>match c2_9((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::De | Y::Df | Y::Dg | Y::Dh | Y::Di | Y::Dj | Y::Dk | Y::Dl | Y::Dm | Y::Dn | Y::Do | Y::Dp | Y::Dq | Y::Dr | Y::Ds | Y::Dt=>match c2_10((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Du | Y::Dv | Y::Dw | Y::Dx | Y::Dy | Y::Dz | Y::DA | Y::DB | Y::DC | Y::DD | Y::DE | Y::DF | Y::DG | Y::DH | Y::DI | Y::DJ=>match c2_11((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::DK | Y::DL | Y::DM | Y::DN | Y::DO | Y::DP | Y::DQ | Y::DR | Y::DS | Y::DT | Y::DU | Y::DV | Y::DW | Y::DX | Y::DY | Y::DZ=>match c2_12((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ea | Y::Eb | Y::Ec | Y::Ed | Y::Ee | Y::Ef | Y::Eg | Y::Eh | Y::Ei | Y::Ej | Y::Ek | Y::El | Y::Em | Y::En | Y::Eo | Y::Ep=>match c2_13((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Eq | Y::Er | Y::Es | Y::Et | Y::Eu | Y::Ev | Y::Ew | Y::Ex | Y::Ey | Y::Ez | Y::EA | Y::EB | Y::EC | Y::ED | Y::EE | Y::EF=>match c2_14((x20,x21),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::EG | Y::EH | Y::EI | Y::EJ | Y::EK | Y::EL | Y::EM | Y::EN | Y::EO | Y::EP | Y::EQ | Y::ER | Y::ES | Y::ET | Y::EU | Y::EV=>{ rb.append(x20); rb.append(x21); },
};
match eb {
Y::Aa | Y::Aq | Y::AG | Y::AW | Y::Bm | Y::BC | Y::BS | Y::Ci | Y::Cy | Y::CO | Y::De | Y::Du | Y::DK | Y::Ea | Y::Eq | Y::EG=>match c3_0((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(v1); }, None=>{ return; } },
Y::Ab | Y::Ar | Y::AH | Y::AX | Y::Bn | Y::BD | Y::BT | Y::Cj | Y::Cz | Y::CP | Y::Df | Y::Dv | Y::DL | Y::Eb | Y::Er | Y::EH=>match c3_1((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(v0)); rb.append(v1); }, None=>{ return; } },
Y::Ac | Y::As | Y::AI | Y::AY | Y::Bo | Y::BE | Y::BU | Y::Ck | Y::CA | Y::CQ | Y::Dg | Y::Dw | Y::DM | Y::Ec | Y::Es | Y::EI=>match c3_2((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v0))); rb.append(v1); }, None=>{ return; } },
Y::Ad | Y::At | Y::AJ | Y::AZ | Y::Bp | Y::BF | Y::BV | Y::Cl | Y::CB | Y::CR | Y::Dh | Y::Dx | Y::DN | Y::Ed | Y::Et | Y::EJ=>match c3_3((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v0)))); rb.append(v1); }, None=>{ return; } },
Y::Ae | Y::Au | Y::AK | Y::Ba | Y::Bq | Y::BG | Y::BW | Y::Cm | Y::CC | Y::CS | Y::Di | Y::Dy | Y::DO | Y::Ee | Y::Eu | Y::EK=>match c3_4((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(upcast::<u64,u64>(v1)); }, None=>{ return; } },
Y::Af | Y::Av | Y::AL | Y::Bb | Y::Br | Y::BH | Y::BX | Y::Cn | Y::CD | Y::CT | Y::Dj | Y::Dz | Y::DP | Y::Ef | Y::Ev | Y::EL=>match c3_5((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(v0)); rb.append(upcast::<u64,u64>(v1)); }, None=>{ return; } },
Y::Ag | Y::Aw | Y::AM | Y::Bc | Y::Bs | Y::BI | Y::BY | Y::Co | Y::CE | Y::CU | Y::Dk | Y::DA | Y::DQ | Y::Eg | Y::Ew | Y::EM=>match c3_6((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v0))); rb.append(upcast::<u64,u64>(v1)); }, None=>{ return; } },
Y::Ah | Y::Ax | Y::AN | Y::Bd | Y::Bt | Y::BJ | Y::BZ | Y::Cp | Y::CF | Y::CV | Y::Dl | Y::DB | Y::DR | Y::Eh | Y::Ex | Y::EN=>match c3_7((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v0)))); rb.append(upcast::<u64,u64>(v1)); }, None=>{ return; } },
Y::Ai | Y::Ay | Y::AO | Y::Be | Y::Bu | Y::BK | Y::Ca | Y::Cq | Y::CG | Y::CW | Y::Dm | Y::DC | Y::DS | Y::Ei | Y::Ey | Y::EO=>match c3_8((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v1))); }, None=>{ return; } },
Y::Aj | Y::Az | Y::AP | Y::Bf | Y::Bv | Y::BL | Y::Cb | Y::Cr | Y::CH | Y::CX | Y::Dn | Y::DD | Y::DT | Y::Ej | Y::Ez | Y::EP=>match c3_9((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(v0)); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v1))); }, None=>{ return; } },
Y::Ak | Y::AA | Y::AQ | Y::Bg | Y::Bw | Y::BM | Y::Cc | Y::Cs | Y::CI | Y::CY | Y::Do | Y::DE | Y::DU | Y::Ek | Y::EA | Y::EQ=>match c3_10((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v0))); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v1))); }, None=>{ return; } },
Y::Al | Y::AB | Y::AR | Y::Bh | Y::Bx | Y::BN | Y::Cd | Y::Ct | Y::CJ | Y::CZ | Y::Dp | Y::DF | Y::DV | Y::El | Y::EB | Y::ER=>match c3_11((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v0)))); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v1))); }, None=>{ return; } },
Y::Am | Y::AC | Y::AS | Y::Bi | Y::By | Y::BO | Y::Ce | Y::Cu | Y::CK | Y::Da | Y::Dq | Y::DG | Y::DW | Y::Em | Y::EC | Y::ES=>match c3_12((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(v0); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v1)))); }, None=>{ return; } },
Y::An | Y::AD | Y::AT | Y::Bj | Y::Bz | Y::BP | Y::Cf | Y::Cv | Y::CL | Y::Db | Y::Dr | Y::DH | Y::DX | Y::En | Y::ED | Y::ET=>match c3_13((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(v0)); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v1)))); }, None=>{ return; } },
Y::Ao | Y::AE | Y::AU | Y::Bk | Y::BA | Y::BQ | Y::Cg | Y::Cw | Y::CM | Y::Dc | Y::Ds | Y::DI | Y::DY | Y::Eo | Y::EE | Y::EU=>match c3_14((x30,x31),cb,s,a0,a1,a2) { Some((v0,v1))=>{ rb.append(upcast::<u64,u64>(upcast::<u64,u64>(v0))); rb.append(upcast::<u64,u64>(upcast::<u64,u64>(upcast::<u64,u64>(v1)))); }, None=>{ return; } },
Y::Ap | Y::AF | Y::AV | Y::Bl | Y::BB | Y::BR | Y::Ch | Y::Cx | Y::CN | Y::Dd | Y::Dt | Y::DJ | Y::DZ | Y::Ep | Y::EF | Y::EV=>{ rb.append(x30); rb.append(x31); },
};
}
// WOTS uses the first seventy lanes. The authentication path uses the final eighteen.
#[derive(Copy,Drop)]
struct XmssLanes {
    q0:u64, q1:u64, q2:u64, q3:u64, q4:u64, q5:u64, q6:u64,
    q7:u64, q8:u64, q9:u64, q10:u64, q11:u64, q12:u64, q13:u64,
    q14:u64, q15:u64, q16:u64, q17:u64, q18:u64, q19:u64, q20:u64,
    q21:u64, q22:u64, q23:u64, q24:u64, q25:u64, q26:u64, q27:u64,
    q28:u64, q29:u64, q30:u64, q31:u64, q32:u64, q33:u64, q34:u64,
    q35:u64, q36:u64, q37:u64, q38:u64, q39:u64, q40:u64, q41:u64,
    q42:u64, q43:u64, q44:u64, q45:u64, q46:u64, q47:u64, q48:u64,
    q49:u64, q50:u64, q51:u64, q52:u64, q53:u64, q54:u64, q55:u64,
    q56:u64, q57:u64, q58:u64, q59:u64, q60:u64, q61:u64, q62:u64,
    q63:u64, q64:u64, q65:u64, q66:u64, q67:u64, q68:u64, q69:u64,
    w0:u64, w1:u64, w2:u64, w3:u64, w4:u64, w5:u64, w6:u64,
    w7:u64, w8:u64, w9:u64, w10:u64, w11:u64, w12:u64, w13:u64,
    w14:u64, w15:u64, w16:u64, w17:u64,
}
mod xmss_block {
    pub extern fn tuple_from_span<T>(span:@Array<u64>)->Option<@Box<T>> nopanic;
}
#[inline(always)]
fn wg0(
bx:@Box<XmssLanes>,b0:Y,b1:Y,b2:Y,b3:Y,b4:Y,b5:Y,s:SL,a0:u64,a1:u64,a2:u64,ref rb:Array<u64>,
) {
let XmssLanes { q0,q1,q2,q3,q4,q5,q6,q7,.. }=(*bx).unbox();
ladder4(ref rb,q0,q1,q2,q3,b0,q4,q5,q6,q7,b1,upcast::<UnitInt<1008806316530991104>,_>(1008806316530991104),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q8,q9,q10,q11,q12,q13,q14,q15,.. }=(*bx).unbox();
ladder4(ref rb,q8,q9,q10,q11,b2,q12,q13,q14,q15,b3,upcast::<UnitInt<1008806316598099968>,_>(1008806316598099968),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q16,q17,q18,q19,q20,q21,q22,q23,.. }=(*bx).unbox();
ladder4(ref rb,q16,q17,q18,q19,b4,q20,q21,q22,q23,b5,upcast::<UnitInt<1008806316665208832>,_>(1008806316665208832),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
}
#[inline(always)]
fn wg1(
bx:@Box<XmssLanes>,b6:Y,b7:Y,b8:Y,b9:Y,b10:Y,b11:Y,s:SL,a0:u64,a1:u64,a2:u64,ref rb:Array<u64>,
) {
let XmssLanes { q24,q25,q26,q27,q28,q29,q30,q31,.. }=(*bx).unbox();
ladder4(ref rb,q24,q25,q26,q27,b6,q28,q29,q30,q31,b7,upcast::<UnitInt<1008806316732317696>,_>(1008806316732317696),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q32,q33,q34,q35,q36,q37,q38,q39,.. }=(*bx).unbox();
ladder4(ref rb,q32,q33,q34,q35,b8,q36,q37,q38,q39,b9,upcast::<UnitInt<1008806316799426560>,_>(1008806316799426560),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q40,q41,q42,q43,q44,q45,q46,q47,.. }=(*bx).unbox();
ladder4(ref rb,q40,q41,q42,q43,b10,q44,q45,q46,q47,b11,upcast::<UnitInt<1008806316866535424>,_>(1008806316866535424),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
}
#[inline(always)]
fn wg2(
bx:@Box<XmssLanes>,b12:Y,b13:Y,b14:Y,b15:Y,ca:Y,cbb:Y,s:SL,a0:u64,a1:u64,a2:u64,ref rb:Array<u64>,
) {
let XmssLanes { q48,q49,q50,q51,q52,q53,q54,q55,.. }=(*bx).unbox();
ladder4(ref rb,q48,q49,q50,q51,b12,q52,q53,q54,q55,b13,upcast::<UnitInt<1008806316933644288>,_>(1008806316933644288),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q56,q57,q58,q59,q60,q61,q62,q63,.. }=(*bx).unbox();
ladder4(ref rb,q56,q57,q58,q59,b14,q60,q61,q62,q63,b15,upcast::<UnitInt<1008806317000753152>,_>(1008806317000753152),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
let XmssLanes { q64,q65,q66,q67,q68,q69,.. }=(*bx).unbox();
ladder4(ref rb,q64,q65,q66,q67,ca,q68,q69,s.c1f,s.z,cbb,upcast::<UnitInt<1008806317067862016>,_>(1008806317067862016),s.s0,s.s1,s.d,s.c1f,s.z,s.pad,a0,a1,a2);
}
#[inline(always)]
fn wots_pk(
bx:@Box<XmssLanes>,
low:[Y; 8],
high:[Y; 8],
check:(Y,Y),
s:SL,
a0:u64,
a1:u64,
kb:BoundedInt<0,0xffff000000000000>,
)->Option<(u64,u64)> {
let a2:u64=upcast(kb);
let mut root_block:Array<u64>=array![
s.s0,
s.s1,
a0,
a1,
upcast(ga::<_,_,0x1000000,0xffff000001000000>(kb,BWPK)),
s.z,
];
let [b0,b1,b2,b3,b4,b5,b6,b7]=low;
let [b8,b9,b10,b11,b12,b13,b14,b15]=high;
let (ca,cbb)=check;
wg0(bx,b0,b1,b2,b3,b4,b5,s,a0,a1,a2,ref root_block);
wg1(bx,b6,b7,b8,b9,b10,b11,s,a0,a1,a2,ref root_block);
wg2(bx,b12,b13,b14,b15,ca,cbb,s,a0,a1,a2,ref root_block);
root_block.append(s.z); root_block.append(s.z); root_block.append(s.z); root_block.append(s.z); root_block.append(s.z); root_block.append(s.z); root_block.append(s.pad);
match keccak_syscall(root_block.span()) { Result::Ok(o)=>Some(split_by(o.low,s.d)), Result::Err(_)=>None }
}
#[inline(always)]
fn fors_tree(
lanes:[u64; 26],s:SL,a1:u64,a2:u64,ix:(E16,E16,E16,BoundedInt<0,1080863910568919040>),
k:FK,
)->(u64,u64) {
let [k0,k1,w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,w18,w19,w20,w21,w22,w23]=lanes;
split_by(climb8(ix,k0,k1,w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,w18,w19,w20,w21,w22,w23,s,a1,a2,k),s.d)
}
const FK37:UnitInt<4503599627370496>=4503599627370496;
const TK0:UnitInt<0>=0;
const TK1:UnitInt<1>=1;
const TK8000000000000000:UnitInt<9223372036854775808>=9223372036854775808;
const TK4000000000000000:UnitInt<4611686018427387904>=4611686018427387904;
const TK2000000000000000:UnitInt<2305843009213693952>=2305843009213693952;
const TK2:UnitInt<2>=2;
const TK1000000000000:UnitInt<281474976710656>=281474976710656;
const TK3:UnitInt<3>=3;
const TK8001000000000000:UnitInt<9223653511831486464>=9223653511831486464;
const TKc000000000000000:UnitInt<13835058055282163712>=13835058055282163712;
const TK6000000000000000:UnitInt<6917529027641081856>=6917529027641081856;
const TK4:UnitInt<4>=4;
const TK2000000000000:UnitInt<562949953421312>=562949953421312;
const TK5:UnitInt<5>=5;
const TK8002000000000000:UnitInt<9223934986808197120>=9223934986808197120;
const TK4001000000000000:UnitInt<4611967493404098560>=4611967493404098560;
const TKa000000000000000:UnitInt<11529215046068469760>=11529215046068469760;
const TK6:UnitInt<6>=6;
const TK3000000000000:UnitInt<844424930131968>=844424930131968;
const TK7:UnitInt<7>=7;
const TK8003000000000000:UnitInt<9224216461784907776>=9224216461784907776;
const TKc001000000000000:UnitInt<13835339530258874368>=13835339530258874368;
const TKe000000000000000:UnitInt<16140901064495857664>=16140901064495857664;
const TK8:UnitInt<8>=8;
const TK4000000000000:UnitInt<1125899906842624>=1125899906842624;
const TK9:UnitInt<9>=9;
const TK8004000000000000:UnitInt<9224497936761618432>=9224497936761618432;
const TK4002000000000000:UnitInt<4612248968380809216>=4612248968380809216;
const TK2001000000000000:UnitInt<2306124484190404608>=2306124484190404608;
const TKa:UnitInt<10>=10;
const TK5000000000000:UnitInt<1407374883553280>=1407374883553280;
const TKb:UnitInt<11>=11;
const TK8005000000000000:UnitInt<9224779411738329088>=9224779411738329088;
const TKc002000000000000:UnitInt<13835621005235585024>=13835621005235585024;
const TK6001000000000000:UnitInt<6917810502617792512>=6917810502617792512;
const TKc:UnitInt<12>=12;
const TK6000000000000:UnitInt<1688849860263936>=1688849860263936;
const TKd:UnitInt<13>=13;
const TK8006000000000000:UnitInt<9225060886715039744>=9225060886715039744;
const TK4003000000000000:UnitInt<4612530443357519872>=4612530443357519872;
const TKa001000000000000:UnitInt<11529496521045180416>=11529496521045180416;
#[derive(Copy,Drop)]
// k5 through k8 include the fixed height byte of each parent address.
// Address operands for one FORS tree. y = 256 * middle_nibble + tree_number.
struct FK {
y4:BoundedInt<0,1084523085266157568>,
k5:BoundedInt<0,9225060886798925824>,
k6:BoundedInt<0,13835621005336248320>,
k7:BoundedInt<0,16140901064613298176>,
k8:BoundedInt<0,14987979560023228416>,
k9:BoundedInt<0,7493989780095500288>, 
k10:BoundedInt<0,3746994890140024832>, 
k11:BoundedInt<0,1873497445170675712>, 
k12:BoundedInt<0,936748722694389760>, 
}
const FR0:UnitInt<2>=2;
const FR1:UnitInt<4>=4;
const FR2:UnitInt<8>=8;
const FR3:UnitInt<16>=16;
const FR4:UnitInt<576460752303423488>=576460752303423488;
const FR5:UnitInt<9223372036854775808>=9223372036854775808;
const FR6:UnitInt<281474976710656>=281474976710656;
const FR7:UnitInt<288230376151711744>=288230376151711744;
const FR8:UnitInt<4611686018427387904>=4611686018427387904;
const FR9:UnitInt<144115188075855872>=144115188075855872;
const FR10:UnitInt<2305843009213693952>=2305843009213693952;
const FR11:UnitInt<72057594037927936>=72057594037927936;
const FR12:UnitInt<1152921504606846976>=1152921504606846976;
const FR13:UnitInt<16777216>=16777216;
const FR14:UnitInt<33554432>=33554432;
const FR15:UnitInt<50331648>=50331648;
const FR16:UnitInt<67108864>=67108864;
const FR17:UnitInt<72057594054705152>=72057594054705152;
const FR18:UnitInt<144115188092633088>=144115188092633088;
const FR19:UnitInt<72057594071482368>=72057594071482368;
const FR20:UnitInt<216172782130561024>=216172782130561024;
const FR21:UnitInt<288230376168488960>=288230376168488960;
const FR22:UnitInt<144115188109410304>=144115188109410304;
const FR23:UnitInt<72057594088259584>=72057594088259584;
const FR24:UnitInt<360287970206416896>=360287970206416896;
const FR25:UnitInt<432345564244344832>=432345564244344832;
const FR26:UnitInt<216172782147338240>=216172782147338240;
const FR27:UnitInt<504403158282272768>=504403158282272768;
const FR28:UnitInt<83886080>=83886080;
const FR29:UnitInt<100663296>=100663296;
const FR30:UnitInt<117440512>=117440512;
const FR31:UnitInt<134217728>=134217728;
const FR32:UnitInt<72057594121814016>=72057594121814016;
const FR33:UnitInt<144115188159741952>=144115188159741952;
const FR34:UnitInt<72057594138591232>=72057594138591232;
const FR35:UnitInt<216172782197669888>=216172782197669888;
const FR36:UnitInt<288230376235597824>=288230376235597824;
const FR37:UnitInt<144115188176519168>=144115188176519168;
const FR38:UnitInt<72057594155368448>=72057594155368448;
const FR39:UnitInt<360287970273525760>=360287970273525760;
const FR40:UnitInt<432345564311453696>=432345564311453696;
const FR41:UnitInt<216172782214447104>=216172782214447104;
const FR42:UnitInt<504403158349381632>=504403158349381632;
const FR43:UnitInt<150994944>=150994944;
const FR44:UnitInt<167772160>=167772160;
const FR45:UnitInt<184549376>=184549376;
const FR46:UnitInt<201326592>=201326592;
const FR47:UnitInt<72057594188922880>=72057594188922880;
const FR48:UnitInt<144115188226850816>=144115188226850816;
const FR49:UnitInt<72057594205700096>=72057594205700096;
const FR50:UnitInt<216172782264778752>=216172782264778752;
const FR51:UnitInt<288230376302706688>=288230376302706688;
const FR52:UnitInt<144115188243628032>=144115188243628032;
const FR53:UnitInt<72057594222477312>=72057594222477312;
const FR54:UnitInt<360287970340634624>=360287970340634624;
const FR55:UnitInt<432345564378562560>=432345564378562560;
const FR56:UnitInt<216172782281555968>=216172782281555968;
const FR57:UnitInt<504403158416490496>=504403158416490496;
const TP1_0:UnitInt<0>=0;
const TP2_0:UnitInt<0>=0;
const TP3_0:UnitInt<0>=0;
const TP1_1:UnitInt<9223372036854775808>=9223372036854775808;
const TP2_1:UnitInt<4611686018427387904>=4611686018427387904;
const TP3_1:UnitInt<2305843009213693952>=2305843009213693952;
const TP1_2:UnitInt<281474976710656>=281474976710656;
const TP2_2:UnitInt<9223372036854775808>=9223372036854775808;
const TP3_2:UnitInt<4611686018427387904>=4611686018427387904;
const TP1_3:UnitInt<9223653511831486464>=9223653511831486464;
const TP2_3:UnitInt<13835058055282163712>=13835058055282163712;
const TP3_3:UnitInt<6917529027641081856>=6917529027641081856;
const TP1_4:UnitInt<562949953421312>=562949953421312;
const TP2_4:UnitInt<281474976710656>=281474976710656;
const TP3_4:UnitInt<9223372036854775808>=9223372036854775808;
const TP1_5:UnitInt<9223934986808197120>=9223934986808197120;
const TP2_5:UnitInt<4611967493404098560>=4611967493404098560;
const TP3_5:UnitInt<11529215046068469760>=11529215046068469760;
const TP1_6:UnitInt<844424930131968>=844424930131968;
const TP2_6:UnitInt<9223653511831486464>=9223653511831486464;
const TP3_6:UnitInt<13835058055282163712>=13835058055282163712;
const TP1_7:UnitInt<9224216461784907776>=9224216461784907776;
const TP2_7:UnitInt<13835339530258874368>=13835339530258874368;
const TP3_7:UnitInt<16140901064495857664>=16140901064495857664;
const TP1_8:UnitInt<1125899906842624>=1125899906842624;
const TP2_8:UnitInt<562949953421312>=562949953421312;
const TP3_8:UnitInt<281474976710656>=281474976710656;
const TP1_9:UnitInt<9224497936761618432>=9224497936761618432;
const TP2_9:UnitInt<4612248968380809216>=4612248968380809216;
const TP3_9:UnitInt<2306124484190404608>=2306124484190404608;
const TP1_10:UnitInt<1407374883553280>=1407374883553280;
const TP2_10:UnitInt<9223934986808197120>=9223934986808197120;
const TP3_10:UnitInt<4611967493404098560>=4611967493404098560;
const TP1_11:UnitInt<9224779411738329088>=9224779411738329088;
const TP2_11:UnitInt<13835621005235585024>=13835621005235585024;
const TP3_11:UnitInt<6917810502617792512>=6917810502617792512;
const TP1_12:UnitInt<1688849860263936>=1688849860263936;
const TP2_12:UnitInt<844424930131968>=844424930131968;
const TP3_12:UnitInt<9223653511831486464>=9223653511831486464;
const TP1_13:UnitInt<9225060886715039744>=9225060886715039744;
const TP2_13:UnitInt<4612530443357519872>=4612530443357519872;
const TP3_13:UnitInt<11529496521045180416>=11529496521045180416;
const TP1_14:UnitInt<1970324836974592>=1970324836974592;
const TP2_14:UnitInt<9224216461784907776>=9224216461784907776;
const TP3_14:UnitInt<13835339530258874368>=13835339530258874368;
const TP1_15:UnitInt<9225342361691750400>=9225342361691750400;
const TP2_15:UnitInt<13835902480212295680>=13835902480212295680;
const TP3_15:UnitInt<16141182539472568320>=16141182539472568320;
const FX60:UnitInt<0x1000000000000000>=0x1000000000000000;
const FX51:UnitInt<0x8000000000000>=0x8000000000000;
const FX50:UnitInt<0x4000000000000>=0x4000000000000;
const FX49:UnitInt<0x2000000000000>=0x2000000000000;
const CK256:UnitInt<256>=256;
const TQ5_0:UnitInt<0>=0;
const TQ6_0:UnitInt<0>=0;
const TQ7_0:UnitInt<0>=0;
const TQ8_0:UnitInt<0>=0;
const TQ5_1:UnitInt<576460752303423488>=576460752303423488;
const TQ6_1:UnitInt<288230376151711744>=288230376151711744;
const TQ7_1:UnitInt<144115188075855872>=144115188075855872;
const TQ8_1:UnitInt<72057594037927936>=72057594037927936;
const TQ5_2:UnitInt<1152921504606846976>=1152921504606846976;
const TQ6_2:UnitInt<576460752303423488>=576460752303423488;
const TQ7_2:UnitInt<288230376151711744>=288230376151711744;
const TQ8_2:UnitInt<144115188075855872>=144115188075855872;
const TQ5_3:UnitInt<1729382256910270464>=1729382256910270464;
const TQ6_3:UnitInt<864691128455135232>=864691128455135232;
const TQ7_3:UnitInt<432345564227567616>=432345564227567616;
const TQ8_3:UnitInt<216172782113783808>=216172782113783808;
const TQ5_4:UnitInt<2305843009213693952>=2305843009213693952;
const TQ6_4:UnitInt<1152921504606846976>=1152921504606846976;
const TQ7_4:UnitInt<576460752303423488>=576460752303423488;
const TQ8_4:UnitInt<288230376151711744>=288230376151711744;
const TQ5_5:UnitInt<2882303761517117440>=2882303761517117440;
const TQ6_5:UnitInt<1441151880758558720>=1441151880758558720;
const TQ7_5:UnitInt<720575940379279360>=720575940379279360;
const TQ8_5:UnitInt<360287970189639680>=360287970189639680;
const TQ5_6:UnitInt<3458764513820540928>=3458764513820540928;
const TQ6_6:UnitInt<1729382256910270464>=1729382256910270464;
const TQ7_6:UnitInt<864691128455135232>=864691128455135232;
const TQ8_6:UnitInt<432345564227567616>=432345564227567616;
const TQ5_7:UnitInt<4035225266123964416>=4035225266123964416;
const TQ6_7:UnitInt<2017612633061982208>=2017612633061982208;
const TQ7_7:UnitInt<1008806316530991104>=1008806316530991104;
const TQ8_7:UnitInt<504403158265495552>=504403158265495552;
const TQ5_8:UnitInt<4611686018427387904>=4611686018427387904;
const TQ6_8:UnitInt<2305843009213693952>=2305843009213693952;
const TQ7_8:UnitInt<1152921504606846976>=1152921504606846976;
const TQ8_8:UnitInt<576460752303423488>=576460752303423488;
const TQ5_9:UnitInt<5188146770730811392>=5188146770730811392;
const TQ6_9:UnitInt<2594073385365405696>=2594073385365405696;
const TQ7_9:UnitInt<1297036692682702848>=1297036692682702848;
const TQ8_9:UnitInt<648518346341351424>=648518346341351424;
const TQ5_10:UnitInt<5764607523034234880>=5764607523034234880;
const TQ6_10:UnitInt<2882303761517117440>=2882303761517117440;
const TQ7_10:UnitInt<1441151880758558720>=1441151880758558720;
const TQ8_10:UnitInt<720575940379279360>=720575940379279360;
const TQ5_11:UnitInt<6341068275337658368>=6341068275337658368;
const TQ6_11:UnitInt<3170534137668829184>=3170534137668829184;
const TQ7_11:UnitInt<1585267068834414592>=1585267068834414592;
const TQ8_11:UnitInt<792633534417207296>=792633534417207296;
const TQ5_12:UnitInt<6917529027641081856>=6917529027641081856;
const TQ6_12:UnitInt<3458764513820540928>=3458764513820540928;
const TQ7_12:UnitInt<1729382256910270464>=1729382256910270464;
const TQ8_12:UnitInt<864691128455135232>=864691128455135232;
const TQ5_13:UnitInt<7493989779944505344>=7493989779944505344;
const TQ6_13:UnitInt<3746994889972252672>=3746994889972252672;
const TQ7_13:UnitInt<1873497444986126336>=1873497444986126336;
const TQ8_13:UnitInt<936748722493063168>=936748722493063168;
const TQ5_14:UnitInt<8070450532247928832>=8070450532247928832;
const TQ6_14:UnitInt<4035225266123964416>=4035225266123964416;
const TQ7_14:UnitInt<2017612633061982208>=2017612633061982208;
const TQ8_14:UnitInt<1008806316530991104>=1008806316530991104;
const TQ5_15:UnitInt<8646911284551352320>=8646911284551352320;
const TQ6_15:UnitInt<4323455642275676160>=4323455642275676160;
const TQ7_15:UnitInt<2161727821137838080>=2161727821137838080;
const TQ8_15:UnitInt<1080863910568919040>=1080863910568919040;
const TQK8_0:UnitInt<0>=0;
const TQK8_1:UnitInt<1152921504606846976>=1152921504606846976;
const TQK8_2:UnitInt<2305843009213693952>=2305843009213693952;
const TQK8_3:UnitInt<3458764513820540928>=3458764513820540928;
const TQK8_4:UnitInt<4611686018427387904>=4611686018427387904;
const TQK8_5:UnitInt<5764607523034234880>=5764607523034234880;
const TQK8_6:UnitInt<6917529027641081856>=6917529027641081856;
const TQK8_7:UnitInt<8070450532247928832>=8070450532247928832;
const TQK8_8:UnitInt<9223372036854775808>=9223372036854775808;
const TQK8_9:UnitInt<10376293541461622784>=10376293541461622784;
const TQK8_10:UnitInt<11529215046068469760>=11529215046068469760;
const TQK8_11:UnitInt<12682136550675316736>=12682136550675316736;
const TQK8_12:UnitInt<13835058055282163712>=13835058055282163712;
const TQK8_13:UnitInt<14987979559889010688>=14987979559889010688;
#[inline(always)]
fn climb8i(
ix:(E16,E16,E16,BoundedInt<0,1080863910568919040>),k0:u64,k1:u64,w0:u64,w1:u64,w2:u64,w3:u64,w4:u64,w5:u64,w6:u64,w7:u64,w8:u64,w9:u64,w10:u64,w11:u64,w12:u64,w13:u64,w14:u64,w15:u64,w16:u64,w17:u64,w18:u64,w19:u64,w20:u64,w21:u64,w22:u64,w23:u64,s:SL,a1:u64,a2:u64,k:FK,
)->Option<u128> {
let a0=s.z;

let (d0,d1,d2,scaled)=ix;
let ed2=d2;
let y4=k.y4;
let y3=ga::<_,_,0,2169046170532315136>(y4,y4);
let y2=ga::<_,_,0,4338092341064630272>(y3,y3);
let y1=ga::<_,_,0,8676184682129260544>(y2,y2);
let y0=ga::<_,_,0,17352369364258521088>(y1,y1);
// e1 through e4 include the height byte and the high nibble contribution.
let (lp,e1,e2,e3,e4,e5,e6,e7,e8):(BoundedInt<0,17356591488909180928>,BoundedInt<0,17901527043837788160>,BoundedInt<0,18173994821310480384>,BoundedInt<0,18310228710055215104>,BoundedInt<0,18378345654435971072>,BoundedInt<0,17871972171350278144>,BoundedInt<0,18159076647611924480>,BoundedInt<0,18302628885751136256>,BoundedInt<0,16068843470592147456>)=match ed2 {
E16::V0=>(upcast(y0),upcast(ga::<_,UnitInt<0x1000000>,16777216,8676184682146037760>(y1,0x1000000)),upcast(ga::<_,UnitInt<0x2000000>,33554432,4338092341098184704>(y2,0x2000000)),upcast(ga::<_,UnitInt<0x3000000>,50331648,2169046170582646784>(y3,0x3000000)),upcast(ga::<_,UnitInt<0x4000000>,67108864,1084523085333266432>(y4,0x4000000)),upcast(k.k5),upcast(k.k6),upcast(k.k7),upcast(k.k8)),
E16::V1=>(upcast(ga::<_,_,281474976710656,17352650839235231744>(y0,TL_1)),upcast(ga::<_,UnitInt<0x8000000001000000>,9223372036871553024,17899556719000813568>(y1,0x8000000001000000)),upcast(ga::<_,UnitInt<0x4000000002000000>,4611686018460942336,8949778359525572608>(y2,0x4000000002000000)),upcast(ga::<_,UnitInt<0x2000000003000000>,2305843009264025600,4474889179796340736>(y3,0x2000000003000000)),upcast(ga::<_,UnitInt<0x1000000004000000>,1152921504673955840,2237444589940113408>(y4,0x1000000004000000)),upcast(ga::<_,_,576460752303423488,9801521639102349312>(k.k5,TQ5_1)),upcast(ga::<_,_,288230376151711744,14123851381487960064>(k.k6,TQ6_1)),upcast(ga::<_,_,144115188075855872,16285016252689154048>(k.k7,TQ7_1)),upcast(ga::<_,_,72057594037927936,15060037154061156352>(k.k8,TQ8_1))),
E16::V2=>(upcast(ga::<_,_,562949953421312,17352932314211942400>(y0,TL_2)),upcast(ga::<_,UnitInt<0x1000001000000>,281474993487872,8676466157122748416>(y1,0x1000001000000)),upcast(ga::<_,UnitInt<0x8000000002000000>,9223372036888330240,13561464377952960512>(y2,0x8000000002000000)),upcast(ga::<_,UnitInt<0x4000000003000000>,4611686018477719552,6780732189010034688>(y3,0x4000000003000000)),upcast(ga::<_,UnitInt<0x2000000004000000>,2305843009280802816,3390366094546960384>(y4,0x2000000004000000)),upcast(ga::<_,_,1152921504606846976,10377982391405772800>(k.k5,TQ5_2)),upcast(ga::<_,_,576460752303423488,14412081757639671808>(k.k6,TQ6_2)),upcast(ga::<_,_,288230376151711744,16429131440765009920>(k.k7,TQ7_2)),upcast(ga::<_,_,144115188075855872,15132094748099084288>(k.k8,TQ8_2))),
E16::V3=>(upcast(ga::<_,_,844424930131968,17353213789188653056>(y0,TL_3)),upcast(ga::<_,UnitInt<0x8001000001000000>,9223653511848263680,17899838193977524224>(y1,0x8001000001000000)),upcast(ga::<_,UnitInt<0xc000000002000000>,13835058055315718144,18173150396380348416>(y2,0xc000000002000000)),upcast(ga::<_,UnitInt<0x6000000003000000>,6917529027691413504,9086575198223728640>(y3,0x6000000003000000)),upcast(ga::<_,UnitInt<0x3000000004000000>,3458764513887649792,4543287599153807360>(y4,0x3000000004000000)),upcast(ga::<_,_,1729382256910270464,10954443143709196288>(k.k5,TQ5_3)),upcast(ga::<_,_,864691128455135232,14700312133791383552>(k.k6,TQ6_3)),upcast(ga::<_,_,432345564227567616,16573246628840865792>(k.k7,TQ7_3)),upcast(ga::<_,_,216172782113783808,15204152342137012224>(k.k8,TQ8_3))),
E16::V4=>(upcast(ga::<_,_,1125899906842624,17353495264165363712>(y0,TL_4)),upcast(ga::<_,UnitInt<0x2000001000000>,562949970198528,8676747632099459072>(y1,0x2000001000000)),upcast(ga::<_,UnitInt<0x1000002000000>,281475010265088,4338373816074895360>(y2,0x1000002000000)),upcast(ga::<_,UnitInt<0x8000000003000000>,9223372036905107456,11392418207437422592>(y3,0x8000000003000000)),upcast(ga::<_,UnitInt<0x4000000004000000>,4611686018494496768,5696209103760654336>(y4,0x4000000004000000)),upcast(ga::<_,_,2305843009213693952,11530903896012619776>(k.k5,TQ5_4)),upcast(ga::<_,_,1152921504606846976,14988542509943095296>(k.k6,TQ6_4)),upcast(ga::<_,_,576460752303423488,16717361816916721664>(k.k7,TQ7_4)),upcast(ga::<_,_,288230376151711744,15276209936174940160>(k.k8,TQ8_4))),
E16::V5=>(upcast(ga::<_,_,1407374883553280,17353776739142074368>(y0,TL_5)),upcast(ga::<_,UnitInt<0x8002000001000000>,9223934986824974336,17900119668954234880>(y1,0x8002000001000000)),upcast(ga::<_,UnitInt<0x4001000002000000>,4611967493437652992,8950059834502283264>(y2,0x4001000002000000)),upcast(ga::<_,UnitInt<0xa000000003000000>,11529215046118801408,13698261216651116544>(y3,0xa000000003000000)),upcast(ga::<_,UnitInt<0x5000000004000000>,5764607523101343744,6849130608367501312>(y4,0x5000000004000000)),upcast(ga::<_,_,2882303761517117440,12107364648316043264>(k.k5,TQ5_5)),upcast(ga::<_,_,1441151880758558720,15276772886094807040>(k.k6,TQ6_5)),upcast(ga::<_,_,720575940379279360,16861477004992577536>(k.k7,TQ7_5)),upcast(ga::<_,_,360287970189639680,15348267530212868096>(k.k8,TQ8_5))),
E16::V6=>(upcast(ga::<_,_,1688849860263936,17354058214118785024>(y0,TL_6)),upcast(ga::<_,UnitInt<0x3000001000000>,844424946909184,8677029107076169728>(y1,0x3000001000000)),upcast(ga::<_,UnitInt<0x8001000002000000>,9223653511865040896,13561745852929671168>(y2,0x8001000002000000)),upcast(ga::<_,UnitInt<0xc000000003000000>,13835058055332495360,16004104225864810496>(y3,0xc000000003000000)),upcast(ga::<_,UnitInt<0x6000000004000000>,6917529027708190720,8002052112974348288>(y4,0x6000000004000000)),upcast(ga::<_,_,3458764513820540928,12683825400619466752>(k.k5,TQ5_6)),upcast(ga::<_,_,1729382256910270464,15565003262246518784>(k.k6,TQ6_6)),upcast(ga::<_,_,864691128455135232,17005592193068433408>(k.k7,TQ7_6)),upcast(ga::<_,_,432345564227567616,15420325124250796032>(k.k8,TQ8_6))),
E16::V7=>(upcast(ga::<_,_,1970324836974592,17354339689095495680>(y0,TL_7)),upcast(ga::<_,UnitInt<0x8003000001000000>,9224216461801684992,17900401143930945536>(y1,0x8003000001000000)),upcast(ga::<_,UnitInt<0xc001000002000000>,13835339530292428800,18173431871357059072>(y2,0xc001000002000000)),upcast(ga::<_,UnitInt<0xe000000003000000>,16140901064546189312,18309947235078504448>(y3,0xe000000003000000)),upcast(ga::<_,UnitInt<0x7000000004000000>,8070450532315037696,9154973617581195264>(y4,0x7000000004000000)),upcast(ga::<_,_,4035225266123964416,13260286152922890240>(k.k5,TQ5_7)),upcast(ga::<_,_,2017612633061982208,15853233638398230528>(k.k6,TQ6_7)),upcast(ga::<_,_,1008806316530991104,17149707381144289280>(k.k7,TQ7_7)),upcast(ga::<_,_,504403158265495552,15492382718288723968>(k.k8,TQ8_7))),
E16::V8=>(upcast(ga::<_,_,2251799813685248,17354621164072206336>(y0,TL_8)),upcast(ga::<_,UnitInt<0x4000001000000>,1125899923619840,8677310582052880384>(y1,0x4000001000000)),upcast(ga::<_,UnitInt<0x2000002000000>,562949986975744,4338655291051606016>(y2,0x2000002000000)),upcast(ga::<_,UnitInt<0x1000003000000>,281475027042304,2169327645559357440>(y3,0x1000003000000)),upcast(ga::<_,UnitInt<0x8000000004000000>,9223372036921884672,10307895122188042240>(y4,0x8000000004000000)),upcast(ga::<_,_,4611686018427387904,13836746905226313728>(k.k5,TQ5_8)),upcast(ga::<_,_,2305843009213693952,16141464014549942272>(k.k6,TQ6_8)),upcast(ga::<_,_,1152921504606846976,17293822569220145152>(k.k7,TQ7_8)),upcast(ga::<_,_,576460752303423488,15564440312326651904>(k.k8,TQ8_8))),
E16::V9=>(upcast(ga::<_,_,2533274790395904,17354902639048916992>(y0,TL_9)),upcast(ga::<_,UnitInt<0x8004000001000000>,9224497936778395648,17900682618907656192>(y1,0x8004000001000000)),upcast(ga::<_,UnitInt<0x4002000002000000>,4612248968414363648,8950341309478993920>(y2,0x4002000002000000)),upcast(ga::<_,UnitInt<0x2001000003000000>,2306124484240736256,4475170654773051392>(y3,0x2001000003000000)),upcast(ga::<_,UnitInt<0x9000000004000000>,10376293541528731648,11460816626794889216>(y4,0x9000000004000000)),upcast(ga::<_,_,5188146770730811392,14413207657529737216>(k.k5,TQ5_9)),upcast(ga::<_,_,2594073385365405696,16429694390701654016>(k.k6,TQ6_9)),upcast(ga::<_,_,1297036692682702848,17437937757296001024>(k.k7,TQ7_9)),upcast(ga::<_,_,648518346341351424,15636497906364579840>(k.k8,TQ8_9))),
E16::V10=>(upcast(ga::<_,_,2814749767106560,17355184114025627648>(y0,TL_10)),upcast(ga::<_,UnitInt<0x5000001000000>,1407374900330496,8677592057029591040>(y1,0x5000001000000)),upcast(ga::<_,UnitInt<0x8002000002000000>,9223934986841751552,13562027327906381824>(y2,0x8002000002000000)),upcast(ga::<_,UnitInt<0x4001000003000000>,4611967493454430208,6781013663986745344>(y3,0x4001000003000000)),upcast(ga::<_,UnitInt<0xa000000004000000>,11529215046135578624,12613738131401736192>(y4,0xa000000004000000)),upcast(ga::<_,_,5764607523034234880,14989668409833160704>(k.k5,TQ5_10)),upcast(ga::<_,_,2882303761517117440,16717924766853365760>(k.k6,TQ6_10)),upcast(ga::<_,_,1441151880758558720,17582052945371856896>(k.k7,TQ7_10)),upcast(ga::<_,_,720575940379279360,15708555500402507776>(k.k8,TQ8_10))),
E16::V11=>(upcast(ga::<_,_,3096224743817216,17355465589002338304>(y0,TL_11)),upcast(ga::<_,UnitInt<0x8005000001000000>,9224779411755106304,17900964093884366848>(y1,0x8005000001000000)),upcast(ga::<_,UnitInt<0xc002000002000000>,13835621005269139456,18173713346333769728>(y2,0xc002000002000000)),upcast(ga::<_,UnitInt<0x6001000003000000>,6917810502668124160,9086856673200439296>(y3,0x6001000003000000)),upcast(ga::<_,UnitInt<0xb000000004000000>,12682136550742425600,13766659636008583168>(y4,0xb000000004000000)),upcast(ga::<_,_,6341068275337658368,15566129162136584192>(k.k5,TQ5_11)),upcast(ga::<_,_,3170534137668829184,17006155143005077504>(k.k6,TQ6_11)),upcast(ga::<_,_,1585267068834414592,17726168133447712768>(k.k7,TQ7_11)),upcast(ga::<_,_,792633534417207296,15780613094440435712>(k.k8,TQ8_11))),
E16::V12=>(upcast(ga::<_,_,3377699720527872,17355747063979048960>(y0,TL_12)),upcast(ga::<_,UnitInt<0x6000001000000>,1688849877041152,8677873532006301696>(y1,0x6000001000000)),upcast(ga::<_,UnitInt<0x3000002000000>,844424963686400,4338936766028316672>(y2,0x3000002000000)),upcast(ga::<_,UnitInt<0x8001000003000000>,9223653511881818112,11392699682414133248>(y3,0x8001000003000000)),upcast(ga::<_,UnitInt<0xc000000004000000>,13835058055349272576,14919581140615430144>(y4,0xc000000004000000)),upcast(ga::<_,_,6917529027641081856,16142589914440007680>(k.k5,TQ5_12)),upcast(ga::<_,_,3458764513820540928,17294385519156789248>(k.k6,TQ6_12)),upcast(ga::<_,_,1729382256910270464,17870283321523568640>(k.k7,TQ7_12)),upcast(ga::<_,_,864691128455135232,15852670688478363648>(k.k8,TQ8_12))),
E16::V13=>(upcast(ga::<_,_,3659174697238528,17356028538955759616>(y0,TL_13)),upcast(ga::<_,UnitInt<0x8006000001000000>,9225060886731816960,17901245568861077504>(y1,0x8006000001000000)),upcast(ga::<_,UnitInt<0x4003000002000000>,4612530443391074304,8950622784455704576>(y2,0x4003000002000000)),upcast(ga::<_,UnitInt<0xa001000003000000>,11529496521095512064,13698542691627827200>(y3,0xa001000003000000)),upcast(ga::<_,UnitInt<0xd000000004000000>,14987979559956119552,16072502645222277120>(y4,0xd000000004000000)),upcast(ga::<_,_,7493989779944505344,16719050666743431168>(k.k5,TQ5_13)),upcast(ga::<_,_,3746994889972252672,17582615895308500992>(k.k6,TQ6_13)),upcast(ga::<_,_,1873497444986126336,18014398509599424512>(k.k7,TQ7_13)),upcast(ga::<_,_,936748722493063168,15924728282516291584>(k.k8,TQ8_13))),
E16::V14=>(upcast(ga::<_,_,3940649673949184,17356310013932470272>(y0,TL_14)),upcast(ga::<_,UnitInt<0x7000001000000>,1970324853751808,8678155006983012352>(y1,0x7000001000000)),upcast(ga::<_,UnitInt<0x8003000002000000>,9224216461818462208,13562308802883092480>(y2,0x8003000002000000)),upcast(ga::<_,UnitInt<0xc001000003000000>,13835339530309206016,16004385700841521152>(y3,0xc001000003000000)),upcast(ga::<_,UnitInt<0xe000000004000000>,16140901064562966528,17225424149829124096>(y4,0xe000000004000000)),upcast(ga::<_,_,8070450532247928832,17295511419046854656>(k.k5,TQ5_14)),upcast(ga::<_,_,4035225266123964416,17870846271460212736>(k.k6,TQ6_14)),upcast(ga::<_,_,2017612633061982208,18158513697675280384>(k.k7,TQ7_14)),upcast(ga::<_,_,1008806316530991104,15996785876554219520>(k.k8,TQ8_14))),
E16::V15=>(upcast(ga::<_,_,4222124650659840,17356591488909180928>(y0,TL_15)),upcast(ga::<_,UnitInt<0x8007000001000000>,9225342361708527616,17901527043837788160>(y1,0x8007000001000000)),upcast(ga::<_,UnitInt<0xc003000002000000>,13835902480245850112,18173994821310480384>(y2,0xc003000002000000)),upcast(ga::<_,UnitInt<0xe001000003000000>,16141182539522899968,18310228710055215104>(y3,0xe001000003000000)),upcast(ga::<_,UnitInt<0xf000000004000000>,17293822569169813504,18378345654435971072>(y4,0xf000000004000000)),upcast(ga::<_,_,8646911284551352320,17871972171350278144>(k.k5,TQ5_15)),upcast(ga::<_,_,4323455642275676160,18159076647611924480>(k.k6,TQ6_15)),upcast(ga::<_,_,2161727821137838080,18302628885751136256>(k.k7,TQ7_15)),upcast(ga::<_,_,1080863910568919040,16068843470592147456>(k.k8,TQ8_15))),
};
let a3:u64=upcast(ga::<_,_,0,0xffdf000000000000>(scaled,lp));
let (n0,n1)=fo(s,a0,a1,a2,a3,k0,k1)?;
let mut x0=n0;
let mut x1=n1;
let (y0,y1)=split_by(match d0 {
E16::V0=>{
let a3:u64=upcast(e1);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e2);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V1=>{
let a3:u64=upcast(e1);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e2);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V2=>{
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,17973584637875716096>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e2);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V3=>{
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,17973584637875716096>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e2);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V4=>{
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18045642231913644032>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18246052415348408320>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V5=>{
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18045642231913644032>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18246052415348408320>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V6=>{
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18117699825951571968>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18246052415348408320>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V7=>{
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18117699825951571968>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18246052415348408320>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e3);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,x0,x1,w6,w7)?
},
E16::V8=>{
let c:UnitInt<0x400000000000000>=0x400000000000000;
let a3:u64=upcast(ga::<_,_,288230376151711744,18189757419989499904>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18318110009386336256>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V9=>{
let c:UnitInt<0x400000000000000>=0x400000000000000;
let a3:u64=upcast(ga::<_,_,288230376151711744,18189757419989499904>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18318110009386336256>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V10=>{
let c:UnitInt<0x500000000000000>=0x500000000000000;
let a3:u64=upcast(ga::<_,_,360287970189639680,18261815014027427840>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18318110009386336256>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V11=>{
let c:UnitInt<0x500000000000000>=0x500000000000000;
let a3:u64=upcast(ga::<_,_,360287970189639680,18261815014027427840>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18318110009386336256>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w4,w5)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V12=>{
let c:UnitInt<0x600000000000000>=0x600000000000000;
let a3:u64=upcast(ga::<_,_,432345564227567616,18333872608065355776>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18390167603424264192>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V13=>{
let c:UnitInt<0x600000000000000>=0x600000000000000;
let a3:u64=upcast(ga::<_,_,432345564227567616,18333872608065355776>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18390167603424264192>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V14=>{
let c:UnitInt<0x700000000000000>=0x700000000000000;
let a3:u64=upcast(ga::<_,_,504403158265495552,18405930202103283712>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18390167603424264192>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
E16::V15=>{
let c:UnitInt<0x700000000000000>=0x700000000000000;
let a3:u64=upcast(ga::<_,_,504403158265495552,18405930202103283712>(e1,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18390167603424264192>(e2,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18382286304093143040>(e3,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w4,w5,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e4);
hlor(s,a0,a1,a2,a3,w6,w7,x0,x1)?
},
},s.d);
x0=y0;
x1=y1;
let (y0,y1)=split_by(match d1 {
E16::V0=>{
let a3:u64=upcast(e5);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e6);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V1=>{
let a3:u64=upcast(e5);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e6);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V2=>{
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,17944029765388206080>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e6);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V3=>{
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,17944029765388206080>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e6);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V4=>{
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18016087359426134016>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18231134241649852416>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V5=>{
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18016087359426134016>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18231134241649852416>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V6=>{
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18088144953464061952>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18231134241649852416>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V7=>{
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18088144953464061952>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18231134241649852416>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e7);
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,x0,x1,w14,w15)?
},
E16::V8=>{
let c:UnitInt<0x400000000000000>=0x400000000000000;
let a3:u64=upcast(ga::<_,_,288230376151711744,18160202547501989888>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18303191835687780352>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V9=>{
let c:UnitInt<0x400000000000000>=0x400000000000000;
let a3:u64=upcast(ga::<_,_,288230376151711744,18160202547501989888>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18303191835687780352>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V10=>{
let c:UnitInt<0x500000000000000>=0x500000000000000;
let a3:u64=upcast(ga::<_,_,360287970189639680,18232260141539917824>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18303191835687780352>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V11=>{
let c:UnitInt<0x500000000000000>=0x500000000000000;
let a3:u64=upcast(ga::<_,_,360287970189639680,18232260141539917824>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x200000000000000>=0x200000000000000;
let a3:u64=upcast(ga::<_,_,144115188075855872,18303191835687780352>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V12=>{
let c:UnitInt<0x600000000000000>=0x600000000000000;
let a3:u64=upcast(ga::<_,_,432345564227567616,18304317735577845760>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18375249429725708288>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V13=>{
let c:UnitInt<0x600000000000000>=0x600000000000000;
let a3:u64=upcast(ga::<_,_,432345564227567616,18304317735577845760>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18375249429725708288>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w10,w11)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V14=>{
let c:UnitInt<0x700000000000000>=0x700000000000000;
let a3:u64=upcast(ga::<_,_,504403158265495552,18376375329615773696>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18375249429725708288>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
E16::V15=>{
let c:UnitInt<0x700000000000000>=0x700000000000000;
let a3:u64=upcast(ga::<_,_,504403158265495552,18376375329615773696>(e5,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x300000000000000>=0x300000000000000;
let a3:u64=upcast(ga::<_,_,216172782113783808,18375249429725708288>(e6,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w10,w11,x0,x1)?;
x0=y0;
x1=y1;
let c:UnitInt<0x100000000000000>=0x100000000000000;
let a3:u64=upcast(ga::<_,_,72057594037927936,18374686479789064192>(e7,c));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(e8);
hlor(s,a0,a1,a2,a3,w14,w15,x0,x1)?
},
},s.d);
x0=y0;
x1=y1;
let e9=k.k9;
let e10=k.k10;
let e11=k.k11;
let e12=k.k12;
match ed2 {
E16::V0=>{
let g0:u64=upcast(e9);
let g1:u64=upcast(e10);
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
hlor(s,a0,a1,a2,g3,p20,p21,w22,w23)
},
E16::V1=>{
let g0:u64=upcast(e9);
let g1:u64=upcast(e10);
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<u128,u128>(v)), None=>None }
},
E16::V2=>{
let c0:UnitInt<0x100000000000000>=0x100000000000000;
let g0:u64=upcast(ga::<_,_,72057594037927936,7566047374133428224>(e9,c0));
let g1:u64=upcast(e10);
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v))), None=>None }
},
E16::V3=>{
let c0:UnitInt<0x100000000000000>=0x100000000000000;
let g0:u64=upcast(ga::<_,_,72057594037927936,7566047374133428224>(e9,c0));
let g1:u64=upcast(e10);
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(v))), None=>None }
},
E16::V4=>{
let c0:UnitInt<0x200000000000000>=0x200000000000000;
let g0:u64=upcast(ga::<_,_,144115188075855872,7638104968171356160>(e9,c0));
let c1:UnitInt<0x100000000000000>=0x100000000000000;
let g1:u64=upcast(ga::<_,_,72057594037927936,3819052484177952768>(e10,c1));
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(v)))), None=>None }
},
E16::V5=>{
let c0:UnitInt<0x200000000000000>=0x200000000000000;
let g0:u64=upcast(ga::<_,_,144115188075855872,7638104968171356160>(e9,c0));
let c1:UnitInt<0x100000000000000>=0x100000000000000;
let g1:u64=upcast(ga::<_,_,72057594037927936,3819052484177952768>(e10,c1));
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v)))), None=>None }
},
E16::V6=>{
let c0:UnitInt<0x300000000000000>=0x300000000000000;
let g0:u64=upcast(ga::<_,_,216172782113783808,7710162562209284096>(e9,c0));
let c1:UnitInt<0x100000000000000>=0x100000000000000;
let g1:u64=upcast(ga::<_,_,72057594037927936,3819052484177952768>(e10,c1));
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<u128,u128>(v)))), None=>None }
},
E16::V7=>{
let c0:UnitInt<0x300000000000000>=0x300000000000000;
let g0:u64=upcast(ga::<_,_,216172782113783808,7710162562209284096>(e9,c0));
let c1:UnitInt<0x100000000000000>=0x100000000000000;
let g1:u64=upcast(ga::<_,_,72057594037927936,3819052484177952768>(e10,c1));
let g2:u64=upcast(e11);
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,p20,p21,w22,w23) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v))))), None=>None }
},
E16::V8=>{
let c0:UnitInt<0x400000000000000>=0x400000000000000;
let g0:u64=upcast(ga::<_,_,288230376151711744,7782220156247212032>(e9,c0));
let c1:UnitInt<0x200000000000000>=0x200000000000000;
let g1:u64=upcast(ga::<_,_,144115188075855872,3891110078215880704>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(upcast::<u128,u128>(v))))), None=>None }
},
E16::V9=>{
let c0:UnitInt<0x400000000000000>=0x400000000000000;
let g0:u64=upcast(ga::<_,_,288230376151711744,7782220156247212032>(e9,c0));
let c1:UnitInt<0x200000000000000>=0x200000000000000;
let g1:u64=upcast(ga::<_,_,144115188075855872,3891110078215880704>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(v))))), None=>None }
},
E16::V10=>{
let c0:UnitInt<0x500000000000000>=0x500000000000000;
let g0:u64=upcast(ga::<_,_,360287970189639680,7854277750285139968>(e9,c0));
let c1:UnitInt<0x200000000000000>=0x200000000000000;
let g1:u64=upcast(ga::<_,_,144115188075855872,3891110078215880704>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v))))), None=>None }
},
E16::V11=>{
let c0:UnitInt<0x500000000000000>=0x500000000000000;
let g0:u64=upcast(ga::<_,_,360287970189639680,7854277750285139968>(e9,c0));
let c1:UnitInt<0x200000000000000>=0x200000000000000;
let g1:u64=upcast(ga::<_,_,144115188075855872,3891110078215880704>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,p10,p11,w20,w21)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<u128,u128>(v))))), None=>None }
},
E16::V12=>{
let c0:UnitInt<0x600000000000000>=0x600000000000000;
let g0:u64=upcast(ga::<_,_,432345564227567616,7926335344323067904>(e9,c0));
let c1:UnitInt<0x300000000000000>=0x300000000000000;
let g1:u64=upcast(ga::<_,_,216172782113783808,3963167672253808640>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(v)))))), None=>None }
},
E16::V13=>{
let c0:UnitInt<0x600000000000000>=0x600000000000000;
let g0:u64=upcast(ga::<_,_,432345564227567616,7926335344323067904>(e9,c0));
let c1:UnitInt<0x300000000000000>=0x300000000000000;
let g1:u64=upcast(ga::<_,_,216172782113783808,3963167672253808640>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,p00,p01,w18,w19)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v)))))), None=>None }
},
E16::V14=>{
let c0:UnitInt<0x700000000000000>=0x700000000000000;
let g0:u64=upcast(ga::<_,_,504403158265495552,7998392938360995840>(e9,c0));
let c1:UnitInt<0x300000000000000>=0x300000000000000;
let g1:u64=upcast(ga::<_,_,216172782113783808,3963167672253808640>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,x0,x1,w16,w17)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v)))))), None=>None }
},
E16::V15=>{
let c0:UnitInt<0x700000000000000>=0x700000000000000;
let g0:u64=upcast(ga::<_,_,504403158265495552,7998392938360995840>(e9,c0));
let c1:UnitInt<0x300000000000000>=0x300000000000000;
let g1:u64=upcast(ga::<_,_,216172782113783808,3963167672253808640>(e10,c1));
let c2:UnitInt<0x100000000000000>=0x100000000000000;
let g2:u64=upcast(ga::<_,_,72057594037927936,1945555039208603648>(e11,c2));
let g3:u64=upcast(e12);
let (p00,p01)=hlo(s,a0,a1,a2,g0,w16,w17,x0,x1)?;
let (p10,p11)=hlo(s,a0,a1,a2,g1,w18,w19,p00,p01)?;
let (p20,p21)=hlo(s,a0,a1,a2,g2,w20,w21,p10,p11)?;
match hlor(s,a0,a1,a2,g3,w22,w23,p20,p21) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<u128,u128>(v)))))), None=>None }
},
}
}
const TL_0:UnitInt<0>=0;
const TE4_0:UnitInt<0>=0;
const TL_1:UnitInt<281474976710656>=281474976710656;
const TE4_1:UnitInt<1152921504606846976>=1152921504606846976;
const TL_2:UnitInt<562949953421312>=562949953421312;
const TE4_2:UnitInt<2305843009213693952>=2305843009213693952;
const TL_3:UnitInt<844424930131968>=844424930131968;
const TE4_3:UnitInt<3458764513820540928>=3458764513820540928;
const TL_4:UnitInt<1125899906842624>=1125899906842624;
const TE4_4:UnitInt<4611686018427387904>=4611686018427387904;
const TL_5:UnitInt<1407374883553280>=1407374883553280;
const TE4_5:UnitInt<5764607523034234880>=5764607523034234880;
const TL_6:UnitInt<1688849860263936>=1688849860263936;
const TE4_6:UnitInt<6917529027641081856>=6917529027641081856;
const TL_7:UnitInt<1970324836974592>=1970324836974592;
const TE4_7:UnitInt<8070450532247928832>=8070450532247928832;
const TL_8:UnitInt<2251799813685248>=2251799813685248;
const TE4_8:UnitInt<9223372036854775808>=9223372036854775808;
const TL_9:UnitInt<2533274790395904>=2533274790395904;
const TE4_9:UnitInt<10376293541461622784>=10376293541461622784;
const TL_10:UnitInt<2814749767106560>=2814749767106560;
const TE4_10:UnitInt<11529215046068469760>=11529215046068469760;
const TL_11:UnitInt<3096224743817216>=3096224743817216;
const TE4_11:UnitInt<12682136550675316736>=12682136550675316736;
const TL_12:UnitInt<3377699720527872>=3377699720527872;
const TE4_12:UnitInt<13835058055282163712>=13835058055282163712;
const TL_13:UnitInt<3659174697238528>=3659174697238528;
const TE4_13:UnitInt<14987979559889010688>=14987979559889010688;
const TL_14:UnitInt<3940649673949184>=3940649673949184;
const TE4_14:UnitInt<16140901064495857664>=16140901064495857664;
const TL_15:UnitInt<4222124650659840>=4222124650659840;
const TE4_15:UnitInt<17293822569102704640>=17293822569102704640;
#[inline(never)]
fn climb8(
ix:(E16,E16,E16,BoundedInt<0,1080863910568919040>),k0:u64,k1:u64,w0:u64,w1:u64,w2:u64,w3:u64,w4:u64,w5:u64,w6:u64,w7:u64,w8:u64,w9:u64,w10:u64,w11:u64,w12:u64,w13:u64,w14:u64,w15:u64,w16:u64,w17:u64,w18:u64,w19:u64,w20:u64,w21:u64,w22:u64,w23:u64,s:SL,a1:u64,a2:u64,k:FK,
)->u128 {
match climb8i(ix,k0,k1,w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,w18,w19,w20,w21,w22,w23,s,a1,a2,k) { Some(v)=>v, None=>0 }
}
pub fn verify_lanes(m:Span<u8>,sig:Span<u64>,pk:Span<u64>)->bool {
if sig.len() != 982 || pk.len() != 4 {
return false;
}
let (head,rest)=match signature_head(sig) { Some(v)=>v, None=>{ return false; } };
verify_digest(h_msg(sig,pk,m),head,rest,*pk.at(0),*pk.at(1),*pk.at(2),*pk.at(3),0x10000000000000000,hash_operands())
}
// The randomizer and fourteen FORS trees occupy the first 366 signature lanes.
#[derive(Copy,Drop)]
struct SignatureHead {
    r0:u64, r1:u64,
    q0:u64, q1:u64, q2:u64, q3:u64, q4:u64, q5:u64, q6:u64, q7:u64,
    q8:u64, q9:u64, q10:u64, q11:u64, q12:u64, q13:u64, q14:u64, q15:u64,
    q16:u64, q17:u64, q18:u64, q19:u64, q20:u64, q21:u64, q22:u64, q23:u64,
    q24:u64, q25:u64, q26:u64, q27:u64, q28:u64, q29:u64, q30:u64, q31:u64,
    q32:u64, q33:u64, q34:u64, q35:u64, q36:u64, q37:u64, q38:u64, q39:u64,
    q40:u64, q41:u64, q42:u64, q43:u64, q44:u64, q45:u64, q46:u64, q47:u64,
    q48:u64, q49:u64, q50:u64, q51:u64, q52:u64, q53:u64, q54:u64, q55:u64,
    q56:u64, q57:u64, q58:u64, q59:u64, q60:u64, q61:u64, q62:u64, q63:u64,
    q64:u64, q65:u64, q66:u64, q67:u64, q68:u64, q69:u64, q70:u64, q71:u64,
    q72:u64, q73:u64, q74:u64, q75:u64, q76:u64, q77:u64, q78:u64, q79:u64,
    q80:u64, q81:u64, q82:u64, q83:u64, q84:u64, q85:u64, q86:u64, q87:u64,
    q88:u64, q89:u64, q90:u64, q91:u64, q92:u64, q93:u64, q94:u64, q95:u64,
    q96:u64, q97:u64, q98:u64, q99:u64, q100:u64, q101:u64, q102:u64, q103:u64,
    q104:u64, q105:u64, q106:u64, q107:u64, q108:u64, q109:u64, q110:u64, q111:u64,
    q112:u64, q113:u64, q114:u64, q115:u64, q116:u64, q117:u64, q118:u64, q119:u64,
    q120:u64, q121:u64, q122:u64, q123:u64, q124:u64, q125:u64, q126:u64, q127:u64,
    q128:u64, q129:u64, q130:u64, q131:u64, q132:u64, q133:u64, q134:u64, q135:u64,
    q136:u64, q137:u64, q138:u64, q139:u64, q140:u64, q141:u64, q142:u64, q143:u64,
    q144:u64, q145:u64, q146:u64, q147:u64, q148:u64, q149:u64, q150:u64, q151:u64,
    q152:u64, q153:u64, q154:u64, q155:u64, q156:u64, q157:u64, q158:u64, q159:u64,
    q160:u64, q161:u64, q162:u64, q163:u64, q164:u64, q165:u64, q166:u64, q167:u64,
    q168:u64, q169:u64, q170:u64, q171:u64, q172:u64, q173:u64, q174:u64, q175:u64,
    q176:u64, q177:u64, q178:u64, q179:u64, q180:u64, q181:u64, q182:u64, q183:u64,
    q184:u64, q185:u64, q186:u64, q187:u64, q188:u64, q189:u64, q190:u64, q191:u64,
    q192:u64, q193:u64, q194:u64, q195:u64, q196:u64, q197:u64, q198:u64, q199:u64,
    q200:u64, q201:u64, q202:u64, q203:u64, q204:u64, q205:u64, q206:u64, q207:u64,
    q208:u64, q209:u64, q210:u64, q211:u64, q212:u64, q213:u64, q214:u64, q215:u64,
    q216:u64, q217:u64, q218:u64, q219:u64, q220:u64, q221:u64, q222:u64, q223:u64,
    q224:u64, q225:u64, q226:u64, q227:u64, q228:u64, q229:u64, q230:u64, q231:u64,
    q232:u64, q233:u64, q234:u64, q235:u64, q236:u64, q237:u64, q238:u64, q239:u64,
    q240:u64, q241:u64, q242:u64, q243:u64, q244:u64, q245:u64, q246:u64, q247:u64,
    q248:u64, q249:u64, q250:u64, q251:u64, q252:u64, q253:u64, q254:u64, q255:u64,
    q256:u64, q257:u64, q258:u64, q259:u64, q260:u64, q261:u64, q262:u64, q263:u64,
    q264:u64, q265:u64, q266:u64, q267:u64, q268:u64, q269:u64, q270:u64, q271:u64,
    q272:u64, q273:u64, q274:u64, q275:u64, q276:u64, q277:u64, q278:u64, q279:u64,
    q280:u64, q281:u64, q282:u64, q283:u64, q284:u64, q285:u64, q286:u64, q287:u64,
    q288:u64, q289:u64, q290:u64, q291:u64, q292:u64, q293:u64, q294:u64, q295:u64,
    q296:u64, q297:u64, q298:u64, q299:u64, q300:u64, q301:u64, q302:u64, q303:u64,
    q304:u64, q305:u64, q306:u64, q307:u64, q308:u64, q309:u64, q310:u64, q311:u64,
    q312:u64, q313:u64, q314:u64, q315:u64, q316:u64, q317:u64, q318:u64, q319:u64,
    q320:u64, q321:u64, q322:u64, q323:u64, q324:u64, q325:u64, q326:u64, q327:u64,
    q328:u64, q329:u64, q330:u64, q331:u64, q332:u64, q333:u64, q334:u64, q335:u64,
    q336:u64, q337:u64, q338:u64, q339:u64, q340:u64, q341:u64, q342:u64, q343:u64,
    q344:u64, q345:u64, q346:u64, q347:u64, q348:u64, q349:u64, q350:u64, q351:u64,
    q352:u64, q353:u64, q354:u64, q355:u64, q356:u64, q357:u64, q358:u64, q359:u64,
    q360:u64, q361:u64, q362:u64, q363:u64,
}
extern fn array_snapshot_multi_pop_front<T>(ref arr:@Array<u64>)->Option<@Box<T>> implicits(core::RangeCheck) nopanic;
fn signature_head(lanes:Span<u64>)->Option<(@Box<SignatureHead>, Span<u64>)> {
let mut rest:@Array<u64>=lanes.into();
let head=array_snapshot_multi_pop_front::<SignatureHead>(ref rest)?;
Some((head,rest.span()))
}
extern fn span_from_tuple<T>(value:Box<@T>)->@Array<u64> nopanic;
#[inline(always)]
fn verify_digest(hm:u256,head:@Box<SignatureHead>,fs:Span<u64>,pk0:u64,pk1:u64,pk2:u64,pk3:u64,d:NonZero<UnitInt<0x10000000000000000>>,ops:HashOperands)->bool {
let s=SL { s0:pk0,s1:pk1,d,c1f: ops.c1f,z: ops.z,pad: ops.pad };
let (indices,tree,mut leaf_idx,mut leaf_lane,tree_lane)=match digest_fields(hm,ops.byte_radix,ops.nibble_radix) { Some(fields)=>fields, None=>{ return false; } };
let mut tree_address_lane=tree_lane;
let a1=tree_address_lane;
let a2:u64=upcast(ga::<_,_,0x3000000,0xffff000003000000>(leaf_lane,BFT));
let [ix0,ix1,ix2,ix3,ix4,ix5,ix6,ix7,ix8,ix9,ix10,ix11,ix12,ix13]=indices;
let SignatureHead {
q0,q1,q2,q3,q4,q5,q6,q7,q8,q9,q10,q11,q12,q13,q14,q15,q16,q17,q18,q19,q20,q21,q22,q23,q24,q25,
q26,q27,q28,q29,q30,q31,q32,q33,q34,q35,q36,q37,q38,q39,q40,q41,q42,q43,q44,q45,q46,q47,q48,q49,q50,q51,
q52,q53,q54,q55,q56,q57,q58,q59,q60,q61,q62,q63,q64,q65,q66,q67,q68,q69,q70,q71,q72,q73,q74,q75,q76,q77,
q78,q79,q80,q81,q82,q83,q84,q85,q86,q87,q88,q89,q90,q91,q92,q93,q94,q95,q96,q97,q98,q99,q100,q101,q102,q103,
q104,q105,q106,q107,q108,q109,q110,q111,q112,q113,q114,q115,q116,q117,q118,q119,q120,q121,q122,q123,q124,q125,q126,q127,q128,q129,
q130,q131,q132,q133,q134,q135,q136,q137,q138,q139,q140,q141,q142,q143,q144,q145,q146,q147,q148,q149,q150,q151,q152,q153,q154,q155,
q156,q157,q158,q159,q160,q161,q162,q163,q164,q165,q166,q167,q168,q169,q170,q171,q172,q173,q174,q175,q176,q177,q178,q179,q180,q181,
q182,q183,q184,q185,q186,q187,q188,q189,q190,q191,q192,q193,q194,q195,q196,q197,q198,q199,q200,q201,q202,q203,q204,q205,q206,q207,
q208,q209,q210,q211,q212,q213,q214,q215,q216,q217,q218,q219,q220,q221,q222,q223,q224,q225,q226,q227,q228,q229,q230,q231,q232,q233,
q234,q235,q236,q237,q238,q239,q240,q241,q242,q243,q244,q245,q246,q247,q248,q249,q250,q251,q252,q253,q254,q255,q256,q257,q258,q259,
q260,q261,q262,q263,q264,q265,q266,q267,q268,q269,q270,q271,q272,q273,q274,q275,q276,q277,q278,q279,q280,q281,q282,q283,q284,q285,
q286,q287,q288,q289,q290,q291,q292,q293,q294,q295,q296,q297,q298,q299,q300,q301,q302,q303,q304,q305,q306,q307,q308,q309,q310,q311,
q312,q313,q314,q315,q316,q317,q318,q319,q320,q321,q322,q323,q324,q325,q326,q327,q328,q329,q330,q331,q332,q333,q334,q335,q336,q337,
q338,q339,q340,q341,q342,q343,q344,q345,q346,q347,q348,q349,q350,q351,q352,q353,q354,q355,q356,q357,q358,q359,q360,q361,q362,q363,
..
}=(*head).unbox();
let mut rb:Array<u64>=array![s.s0,s.s1,s.z,a1,upcast(ga::<_,_,0x4000000,0xffff000004000000>(leaf_lane,BFR)),s.z];
// Extends binharold's SLH-DSA record on odinfree's verifier (MIT).
// Prepare all three FORS nibble selectors in the caller. Each tree number
// is constant here, and the low nibble also supplies bits 56..59 of ADRS.
let (q,digit,u)=ix0;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r0a,r0b)=fors_tree([
q0,q1,q2,q3,q4,q5,q6,q7,q8,q9,q10,q11,q12,
q13,q14,q15,q16,q17,q18,q19,q20,q21,q22,q23,q24,q25
],s,a1,a2,prep,FK { y4:upcast(gm::<_,_,0,1080863910568919040>(digit,BX56)),k5:upcast::<UnitInt<0x5000000>,_>(0x5000000),k6:upcast::<UnitInt<0x6000000>,_>(0x6000000),k7:upcast::<UnitInt<0x7000000>,_>(0x7000000),k8:upcast::<UnitInt<0x8000000>,_>(0x8000000),k9:upcast::<UnitInt<0x9000000>,_>(0x9000000),k10:upcast::<UnitInt<0xa000000>,_>(0xa000000),k11:upcast::<UnitInt<0xb000000>,_>(0xb000000),k12:upcast::<UnitInt<0xc000000>,_>(0xc000000) }); rb.append(r0a); rb.append(r0b);
let (q,digit,u)=ix1;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r1a,r1b)=fors_tree([
q26,q27,q28,q29,q30,q31,q32,q33,q34,q35,q36,q37,q38,
q39,q40,q41,q42,q43,q44,q45,q46,q47,q48,q49,q50,q51
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<281474976710656>,281474976710656,1081145385545629696>(gm::<_,_,0,1080863910568919040>(digit,BX56),281474976710656)),k5:upcast::<UnitInt<0x8000000005000000>,_>(0x8000000005000000),k6:upcast::<UnitInt<0x4000000006000000>,_>(0x4000000006000000),k7:upcast::<UnitInt<0x2000000007000000>,_>(0x2000000007000000),k8:upcast::<UnitInt<0x1000000008000000>,_>(0x1000000008000000),k9:upcast::<UnitInt<0x800000009000000>,_>(0x800000009000000),k10:upcast::<UnitInt<0x40000000a000000>,_>(0x40000000a000000),k11:upcast::<UnitInt<0x20000000b000000>,_>(0x20000000b000000),k12:upcast::<UnitInt<0x10000000c000000>,_>(0x10000000c000000) }); rb.append(r1a); rb.append(r1b);
let (q,digit,u)=ix2;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r2a,r2b)=fors_tree([
q52,q53,q54,q55,q56,q57,q58,q59,q60,q61,q62,q63,q64,
q65,q66,q67,q68,q69,q70,q71,q72,q73,q74,q75,q76,q77
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<562949953421312>,562949953421312,1081426860522340352>(gm::<_,_,0,1080863910568919040>(digit,BX56),562949953421312)),k5:upcast::<UnitInt<0x1000005000000>,_>(0x1000005000000),k6:upcast::<UnitInt<0x8000000006000000>,_>(0x8000000006000000),k7:upcast::<UnitInt<0x4000000007000000>,_>(0x4000000007000000),k8:upcast::<UnitInt<0x2000000008000000>,_>(0x2000000008000000),k9:upcast::<UnitInt<0x1000000009000000>,_>(0x1000000009000000),k10:upcast::<UnitInt<0x80000000a000000>,_>(0x80000000a000000),k11:upcast::<UnitInt<0x40000000b000000>,_>(0x40000000b000000),k12:upcast::<UnitInt<0x20000000c000000>,_>(0x20000000c000000) }); rb.append(r2a); rb.append(r2b);
let (q,digit,u)=ix3;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r3a,r3b)=fors_tree([
q78,q79,q80,q81,q82,q83,q84,q85,q86,q87,q88,q89,q90,
q91,q92,q93,q94,q95,q96,q97,q98,q99,q100,q101,q102,q103
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<844424930131968>,844424930131968,1081708335499051008>(gm::<_,_,0,1080863910568919040>(digit,BX56),844424930131968)),k5:upcast::<UnitInt<0x8001000005000000>,_>(0x8001000005000000),k6:upcast::<UnitInt<0xc000000006000000>,_>(0xc000000006000000),k7:upcast::<UnitInt<0x6000000007000000>,_>(0x6000000007000000),k8:upcast::<UnitInt<0x3000000008000000>,_>(0x3000000008000000),k9:upcast::<UnitInt<0x1800000009000000>,_>(0x1800000009000000),k10:upcast::<UnitInt<0xc0000000a000000>,_>(0xc0000000a000000),k11:upcast::<UnitInt<0x60000000b000000>,_>(0x60000000b000000),k12:upcast::<UnitInt<0x30000000c000000>,_>(0x30000000c000000) }); rb.append(r3a); rb.append(r3b);
let (q,digit,u)=ix4;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r4a,r4b)=fors_tree([
q104,q105,q106,q107,q108,q109,q110,q111,q112,q113,q114,q115,q116,
q117,q118,q119,q120,q121,q122,q123,q124,q125,q126,q127,q128,q129
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<1125899906842624>,1125899906842624,1081989810475761664>(gm::<_,_,0,1080863910568919040>(digit,BX56),1125899906842624)),k5:upcast::<UnitInt<0x2000005000000>,_>(0x2000005000000),k6:upcast::<UnitInt<0x1000006000000>,_>(0x1000006000000),k7:upcast::<UnitInt<0x8000000007000000>,_>(0x8000000007000000),k8:upcast::<UnitInt<0x4000000008000000>,_>(0x4000000008000000),k9:upcast::<UnitInt<0x2000000009000000>,_>(0x2000000009000000),k10:upcast::<UnitInt<0x100000000a000000>,_>(0x100000000a000000),k11:upcast::<UnitInt<0x80000000b000000>,_>(0x80000000b000000),k12:upcast::<UnitInt<0x40000000c000000>,_>(0x40000000c000000) }); rb.append(r4a); rb.append(r4b);
let (q,digit,u)=ix5;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r5a,r5b)=fors_tree([
q130,q131,q132,q133,q134,q135,q136,q137,q138,q139,q140,q141,q142,
q143,q144,q145,q146,q147,q148,q149,q150,q151,q152,q153,q154,q155
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<1407374883553280>,1407374883553280,1082271285452472320>(gm::<_,_,0,1080863910568919040>(digit,BX56),1407374883553280)),k5:upcast::<UnitInt<0x8002000005000000>,_>(0x8002000005000000),k6:upcast::<UnitInt<0x4001000006000000>,_>(0x4001000006000000),k7:upcast::<UnitInt<0xa000000007000000>,_>(0xa000000007000000),k8:upcast::<UnitInt<0x5000000008000000>,_>(0x5000000008000000),k9:upcast::<UnitInt<0x2800000009000000>,_>(0x2800000009000000),k10:upcast::<UnitInt<0x140000000a000000>,_>(0x140000000a000000),k11:upcast::<UnitInt<0xa0000000b000000>,_>(0xa0000000b000000),k12:upcast::<UnitInt<0x50000000c000000>,_>(0x50000000c000000) }); rb.append(r5a); rb.append(r5b);
let (q,digit,u)=ix6;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r6a,r6b)=fors_tree([
q156,q157,q158,q159,q160,q161,q162,q163,q164,q165,q166,q167,q168,
q169,q170,q171,q172,q173,q174,q175,q176,q177,q178,q179,q180,q181
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<1688849860263936>,1688849860263936,1082552760429182976>(gm::<_,_,0,1080863910568919040>(digit,BX56),1688849860263936)),k5:upcast::<UnitInt<0x3000005000000>,_>(0x3000005000000),k6:upcast::<UnitInt<0x8001000006000000>,_>(0x8001000006000000),k7:upcast::<UnitInt<0xc000000007000000>,_>(0xc000000007000000),k8:upcast::<UnitInt<0x6000000008000000>,_>(0x6000000008000000),k9:upcast::<UnitInt<0x3000000009000000>,_>(0x3000000009000000),k10:upcast::<UnitInt<0x180000000a000000>,_>(0x180000000a000000),k11:upcast::<UnitInt<0xc0000000b000000>,_>(0xc0000000b000000),k12:upcast::<UnitInt<0x60000000c000000>,_>(0x60000000c000000) }); rb.append(r6a); rb.append(r6b);
let (q,digit,u)=ix7;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r7a,r7b)=fors_tree([
q182,q183,q184,q185,q186,q187,q188,q189,q190,q191,q192,q193,q194,
q195,q196,q197,q198,q199,q200,q201,q202,q203,q204,q205,q206,q207
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<1970324836974592>,1970324836974592,1082834235405893632>(gm::<_,_,0,1080863910568919040>(digit,BX56),1970324836974592)),k5:upcast::<UnitInt<0x8003000005000000>,_>(0x8003000005000000),k6:upcast::<UnitInt<0xc001000006000000>,_>(0xc001000006000000),k7:upcast::<UnitInt<0xe000000007000000>,_>(0xe000000007000000),k8:upcast::<UnitInt<0x7000000008000000>,_>(0x7000000008000000),k9:upcast::<UnitInt<0x3800000009000000>,_>(0x3800000009000000),k10:upcast::<UnitInt<0x1c0000000a000000>,_>(0x1c0000000a000000),k11:upcast::<UnitInt<0xe0000000b000000>,_>(0xe0000000b000000),k12:upcast::<UnitInt<0x70000000c000000>,_>(0x70000000c000000) }); rb.append(r7a); rb.append(r7b);
let (q,digit,u)=ix8;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r8a,r8b)=fors_tree([
q208,q209,q210,q211,q212,q213,q214,q215,q216,q217,q218,q219,q220,
q221,q222,q223,q224,q225,q226,q227,q228,q229,q230,q231,q232,q233
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<2251799813685248>,2251799813685248,1083115710382604288>(gm::<_,_,0,1080863910568919040>(digit,BX56),2251799813685248)),k5:upcast::<UnitInt<0x4000005000000>,_>(0x4000005000000),k6:upcast::<UnitInt<0x2000006000000>,_>(0x2000006000000),k7:upcast::<UnitInt<0x1000007000000>,_>(0x1000007000000),k8:upcast::<UnitInt<0x8000000008000000>,_>(0x8000000008000000),k9:upcast::<UnitInt<0x4000000009000000>,_>(0x4000000009000000),k10:upcast::<UnitInt<0x200000000a000000>,_>(0x200000000a000000),k11:upcast::<UnitInt<0x100000000b000000>,_>(0x100000000b000000),k12:upcast::<UnitInt<0x80000000c000000>,_>(0x80000000c000000) }); rb.append(r8a); rb.append(r8b);
let (q,digit,u)=ix9;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r9a,r9b)=fors_tree([
q234,q235,q236,q237,q238,q239,q240,q241,q242,q243,q244,q245,q246,
q247,q248,q249,q250,q251,q252,q253,q254,q255,q256,q257,q258,q259
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<2533274790395904>,2533274790395904,1083397185359314944>(gm::<_,_,0,1080863910568919040>(digit,BX56),2533274790395904)),k5:upcast::<UnitInt<0x8004000005000000>,_>(0x8004000005000000),k6:upcast::<UnitInt<0x4002000006000000>,_>(0x4002000006000000),k7:upcast::<UnitInt<0x2001000007000000>,_>(0x2001000007000000),k8:upcast::<UnitInt<0x9000000008000000>,_>(0x9000000008000000),k9:upcast::<UnitInt<0x4800000009000000>,_>(0x4800000009000000),k10:upcast::<UnitInt<0x240000000a000000>,_>(0x240000000a000000),k11:upcast::<UnitInt<0x120000000b000000>,_>(0x120000000b000000),k12:upcast::<UnitInt<0x90000000c000000>,_>(0x90000000c000000) }); rb.append(r9a); rb.append(r9b);
let (q,digit,u)=ix10;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r10a,r10b)=fors_tree([
q260,q261,q262,q263,q264,q265,q266,q267,q268,q269,q270,q271,q272,
q273,q274,q275,q276,q277,q278,q279,q280,q281,q282,q283,q284,q285
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<2814749767106560>,2814749767106560,1083678660336025600>(gm::<_,_,0,1080863910568919040>(digit,BX56),2814749767106560)),k5:upcast::<UnitInt<0x5000005000000>,_>(0x5000005000000),k6:upcast::<UnitInt<0x8002000006000000>,_>(0x8002000006000000),k7:upcast::<UnitInt<0x4001000007000000>,_>(0x4001000007000000),k8:upcast::<UnitInt<0xa000000008000000>,_>(0xa000000008000000),k9:upcast::<UnitInt<0x5000000009000000>,_>(0x5000000009000000),k10:upcast::<UnitInt<0x280000000a000000>,_>(0x280000000a000000),k11:upcast::<UnitInt<0x140000000b000000>,_>(0x140000000b000000),k12:upcast::<UnitInt<0xa0000000c000000>,_>(0xa0000000c000000) }); rb.append(r10a); rb.append(r10b);
let (q,digit,u)=ix11;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r11a,r11b)=fors_tree([
q286,q287,q288,q289,q290,q291,q292,q293,q294,q295,q296,q297,q298,
q299,q300,q301,q302,q303,q304,q305,q306,q307,q308,q309,q310,q311
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<3096224743817216>,3096224743817216,1083960135312736256>(gm::<_,_,0,1080863910568919040>(digit,BX56),3096224743817216)),k5:upcast::<UnitInt<0x8005000005000000>,_>(0x8005000005000000),k6:upcast::<UnitInt<0xc002000006000000>,_>(0xc002000006000000),k7:upcast::<UnitInt<0x6001000007000000>,_>(0x6001000007000000),k8:upcast::<UnitInt<0xb000000008000000>,_>(0xb000000008000000),k9:upcast::<UnitInt<0x5800000009000000>,_>(0x5800000009000000),k10:upcast::<UnitInt<0x2c0000000a000000>,_>(0x2c0000000a000000),k11:upcast::<UnitInt<0x160000000b000000>,_>(0x160000000b000000),k12:upcast::<UnitInt<0xb0000000c000000>,_>(0xb0000000c000000) }); rb.append(r11a); rb.append(r11b);
let (q,digit,u)=ix12;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r12a,r12b)=fors_tree([
q312,q313,q314,q315,q316,q317,q318,q319,q320,q321,q322,q323,q324,
q325,q326,q327,q328,q329,q330,q331,q332,q333,q334,q335,q336,q337
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<3377699720527872>,3377699720527872,1084241610289446912>(gm::<_,_,0,1080863910568919040>(digit,BX56),3377699720527872)),k5:upcast::<UnitInt<0x6000005000000>,_>(0x6000005000000),k6:upcast::<UnitInt<0x3000006000000>,_>(0x3000006000000),k7:upcast::<UnitInt<0x8001000007000000>,_>(0x8001000007000000),k8:upcast::<UnitInt<0xc000000008000000>,_>(0xc000000008000000),k9:upcast::<UnitInt<0x6000000009000000>,_>(0x6000000009000000),k10:upcast::<UnitInt<0x300000000a000000>,_>(0x300000000a000000),k11:upcast::<UnitInt<0x180000000b000000>,_>(0x180000000b000000),k12:upcast::<UnitInt<0xc0000000c000000>,_>(0xc0000000c000000) }); rb.append(r12a); rb.append(r12b);
let (q,digit,u)=ix13;
let prep=(e16(q),e16(digit),e16(u),gm::<_,_,0,1080863910568919040>(q,BX56));
let (r13a,r13b)=fors_tree([
q338,q339,q340,q341,q342,q343,q344,q345,q346,q347,q348,q349,q350,
q351,q352,q353,q354,q355,q356,q357,q358,q359,q360,q361,q362,q363
],s,a1,a2,prep,FK { y4:upcast(ga::<_,UnitInt<3659174697238528>,3659174697238528,1084523085266157568>(gm::<_,_,0,1080863910568919040>(digit,BX56),3659174697238528)),k5:upcast::<UnitInt<0x8006000005000000>,_>(0x8006000005000000),k6:upcast::<UnitInt<0x4003000006000000>,_>(0x4003000006000000),k7:upcast::<UnitInt<0xa001000007000000>,_>(0xa001000007000000),k8:upcast::<UnitInt<0xd000000008000000>,_>(0xd000000008000000),k9:upcast::<UnitInt<0x6800000009000000>,_>(0x6800000009000000),k10:upcast::<UnitInt<0x340000000a000000>,_>(0x340000000a000000),k11:upcast::<UnitInt<0x1a0000000b000000>,_>(0x1a0000000b000000),k12:upcast::<UnitInt<0xd0000000c000000>,_>(0xd0000000c000000) }); rb.append(r13a); rb.append(r13b);
rb.append(s.c1f);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.z);rb.append(s.pad);
let out=keccak_syscall(rb.span()).unwrap_syscall();
let mut xmss_lanes:@Array<u64>=fs.into();
let first=match array_snapshot_multi_pop_front::<XmssLanes>(ref xmss_lanes) { Option::Some(b)=>b, Option::None=>{ return false; } };
hypertree(
xmss_lanes,
first,
out.low,
tree,
leaf_idx,
tree_address_lane,
leaf_lane,
s,
pk2,
pk3,
ops,
ops.k8,
)
}
const RC0_0_0:UnitInt<16777216>=16777216;
const RC0_0_1:UnitInt<33554432>=33554432;
const RC0_0_2:UnitInt<50331648>=50331648;
const RC0_1_0:UnitInt<16777216>=16777216;
const RC0_1_1:UnitInt<33554432>=33554432;
const RC0_1_2:UnitInt<50331648>=50331648;
const RC0_2_0:UnitInt<72057594054705152>=72057594054705152;
const RC0_2_1:UnitInt<33554432>=33554432;
const RC0_2_2:UnitInt<50331648>=50331648;
const RC0_3_0:UnitInt<72057594054705152>=72057594054705152;
const RC0_3_1:UnitInt<33554432>=33554432;
const RC0_3_2:UnitInt<50331648>=50331648;
const RC0_4_0:UnitInt<144115188092633088>=144115188092633088;
const RC0_4_1:UnitInt<72057594071482368>=72057594071482368;
const RC0_4_2:UnitInt<50331648>=50331648;
const RC0_5_0:UnitInt<144115188092633088>=144115188092633088;
const RC0_5_1:UnitInt<72057594071482368>=72057594071482368;
const RC0_5_2:UnitInt<50331648>=50331648;
const RC0_6_0:UnitInt<216172782130561024>=216172782130561024;
const RC0_6_1:UnitInt<72057594071482368>=72057594071482368;
const RC0_6_2:UnitInt<50331648>=50331648;
const RC0_7_0:UnitInt<216172782130561024>=216172782130561024;
const RC0_7_1:UnitInt<72057594071482368>=72057594071482368;
const RC0_7_2:UnitInt<50331648>=50331648;
const RC1_0_0:UnitInt<67108864>=67108864;
const RC1_0_1:UnitInt<83886080>=83886080;
const RC1_0_2:UnitInt<100663296>=100663296;
const RC1_1_0:UnitInt<67108864>=67108864;
const RC1_1_1:UnitInt<83886080>=83886080;
const RC1_1_2:UnitInt<100663296>=100663296;
const RC1_2_0:UnitInt<72057594105036800>=72057594105036800;
const RC1_2_1:UnitInt<83886080>=83886080;
const RC1_2_2:UnitInt<100663296>=100663296;
const RC1_3_0:UnitInt<72057594105036800>=72057594105036800;
const RC1_3_1:UnitInt<83886080>=83886080;
const RC1_3_2:UnitInt<100663296>=100663296;
const RC1_4_0:UnitInt<144115188142964736>=144115188142964736;
const RC1_4_1:UnitInt<72057594121814016>=72057594121814016;
const RC1_4_2:UnitInt<100663296>=100663296;
const RC1_5_0:UnitInt<144115188142964736>=144115188142964736;
const RC1_5_1:UnitInt<72057594121814016>=72057594121814016;
const RC1_5_2:UnitInt<100663296>=100663296;
const RC1_6_0:UnitInt<216172782180892672>=216172782180892672;
const RC1_6_1:UnitInt<72057594121814016>=72057594121814016;
const RC1_6_2:UnitInt<100663296>=100663296;
const RC1_7_0:UnitInt<216172782180892672>=216172782180892672;
const RC1_7_1:UnitInt<72057594121814016>=72057594121814016;
const RC1_7_2:UnitInt<100663296>=100663296;
const RX2:UnitInt<0x400000000000000>=0x400000000000000;
const RX1:UnitInt<0x200000000000000>=0x200000000000000;
const RX0:UnitInt<0x100000000000000>=0x100000000000000;
#[derive(Copy,Drop)]
struct XmssMiddle { mid:E8,top:E8,a3:u64,a4:u64,a5:u64,a6:u64 }
#[derive(Copy,Drop)]
enum LeafSix { V0,V1,V2,V3,V4,V5,V6,V7,V8,V9,V10,V11,V12,V13,V14,V15,V16,V17,V18,V19,V20,V21,V22,V23,V24,V25,V26,V27,V28,V29,V30,V31,V32,V33,V34,V35,V36,V37,V38,V39,V40,V41,V42,V43,V44,V45,V46,V47,V48,V49,V50,V51,V52,V53,V54,V55,V56,V57,V58,V59,V60,V61,V62,V63 }
mod leaf_six { pub extern fn enum_from_bounded_int<E>(v:super::BoundedInt<0,63>)->(E,) nopanic; }
#[inline(always)]
fn climbx(n0:u64,n1:u64,index:BoundedInt<0,0x1ff>,bx:@Box<XmssLanes>,s:SL,a0:u64,a1:u64,a2:u64,k8:NonZero<UnitInt<8>>)->Option<u128> {
let mut x0=n0;
let mut x1=n1;
let XmssLanes { w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,.. }=(*bx).unbox();
let (q1,r1)=bd::<_,8,0x3f,7>(index,k8);
let (key,):(LeafSix,)=leaf_six::enum_from_bounded_int(q1);
let middle=match key {
LeafSix::V0=>XmssMiddle { mid:E8::V0,top:E8::V0,a3:0x3000000,a4:0x4000000,a5:0x5000000,a6:0x6000000 },
LeafSix::V1=>XmssMiddle { mid:E8::V1,top:E8::V0,a3:0x100000003000000,a4:0x4000000,a5:0x5000000,a6:0x6000000 },
LeafSix::V2=>XmssMiddle { mid:E8::V2,top:E8::V0,a3:0x200000003000000,a4:0x100000004000000,a5:0x5000000,a6:0x6000000 },
LeafSix::V3=>XmssMiddle { mid:E8::V3,top:E8::V0,a3:0x300000003000000,a4:0x100000004000000,a5:0x5000000,a6:0x6000000 },
LeafSix::V4=>XmssMiddle { mid:E8::V4,top:E8::V0,a3:0x400000003000000,a4:0x200000004000000,a5:0x100000005000000,a6:0x6000000 },
LeafSix::V5=>XmssMiddle { mid:E8::V5,top:E8::V0,a3:0x500000003000000,a4:0x200000004000000,a5:0x100000005000000,a6:0x6000000 },
LeafSix::V6=>XmssMiddle { mid:E8::V6,top:E8::V0,a3:0x600000003000000,a4:0x300000004000000,a5:0x100000005000000,a6:0x6000000 },
LeafSix::V7=>XmssMiddle { mid:E8::V7,top:E8::V0,a3:0x700000003000000,a4:0x300000004000000,a5:0x100000005000000,a6:0x6000000 },
LeafSix::V8=>XmssMiddle { mid:E8::V0,top:E8::V1,a3:0x800000003000000,a4:0x400000004000000,a5:0x200000005000000,a6:0x100000006000000 },
LeafSix::V9=>XmssMiddle { mid:E8::V1,top:E8::V1,a3:0x900000003000000,a4:0x400000004000000,a5:0x200000005000000,a6:0x100000006000000 },
LeafSix::V10=>XmssMiddle { mid:E8::V2,top:E8::V1,a3:0xa00000003000000,a4:0x500000004000000,a5:0x200000005000000,a6:0x100000006000000 },
LeafSix::V11=>XmssMiddle { mid:E8::V3,top:E8::V1,a3:0xb00000003000000,a4:0x500000004000000,a5:0x200000005000000,a6:0x100000006000000 },
LeafSix::V12=>XmssMiddle { mid:E8::V4,top:E8::V1,a3:0xc00000003000000,a4:0x600000004000000,a5:0x300000005000000,a6:0x100000006000000 },
LeafSix::V13=>XmssMiddle { mid:E8::V5,top:E8::V1,a3:0xd00000003000000,a4:0x600000004000000,a5:0x300000005000000,a6:0x100000006000000 },
LeafSix::V14=>XmssMiddle { mid:E8::V6,top:E8::V1,a3:0xe00000003000000,a4:0x700000004000000,a5:0x300000005000000,a6:0x100000006000000 },
LeafSix::V15=>XmssMiddle { mid:E8::V7,top:E8::V1,a3:0xf00000003000000,a4:0x700000004000000,a5:0x300000005000000,a6:0x100000006000000 },
LeafSix::V16=>XmssMiddle { mid:E8::V0,top:E8::V2,a3:0x1000000003000000,a4:0x800000004000000,a5:0x400000005000000,a6:0x200000006000000 },
LeafSix::V17=>XmssMiddle { mid:E8::V1,top:E8::V2,a3:0x1100000003000000,a4:0x800000004000000,a5:0x400000005000000,a6:0x200000006000000 },
LeafSix::V18=>XmssMiddle { mid:E8::V2,top:E8::V2,a3:0x1200000003000000,a4:0x900000004000000,a5:0x400000005000000,a6:0x200000006000000 },
LeafSix::V19=>XmssMiddle { mid:E8::V3,top:E8::V2,a3:0x1300000003000000,a4:0x900000004000000,a5:0x400000005000000,a6:0x200000006000000 },
LeafSix::V20=>XmssMiddle { mid:E8::V4,top:E8::V2,a3:0x1400000003000000,a4:0xa00000004000000,a5:0x500000005000000,a6:0x200000006000000 },
LeafSix::V21=>XmssMiddle { mid:E8::V5,top:E8::V2,a3:0x1500000003000000,a4:0xa00000004000000,a5:0x500000005000000,a6:0x200000006000000 },
LeafSix::V22=>XmssMiddle { mid:E8::V6,top:E8::V2,a3:0x1600000003000000,a4:0xb00000004000000,a5:0x500000005000000,a6:0x200000006000000 },
LeafSix::V23=>XmssMiddle { mid:E8::V7,top:E8::V2,a3:0x1700000003000000,a4:0xb00000004000000,a5:0x500000005000000,a6:0x200000006000000 },
LeafSix::V24=>XmssMiddle { mid:E8::V0,top:E8::V3,a3:0x1800000003000000,a4:0xc00000004000000,a5:0x600000005000000,a6:0x300000006000000 },
LeafSix::V25=>XmssMiddle { mid:E8::V1,top:E8::V3,a3:0x1900000003000000,a4:0xc00000004000000,a5:0x600000005000000,a6:0x300000006000000 },
LeafSix::V26=>XmssMiddle { mid:E8::V2,top:E8::V3,a3:0x1a00000003000000,a4:0xd00000004000000,a5:0x600000005000000,a6:0x300000006000000 },
LeafSix::V27=>XmssMiddle { mid:E8::V3,top:E8::V3,a3:0x1b00000003000000,a4:0xd00000004000000,a5:0x600000005000000,a6:0x300000006000000 },
LeafSix::V28=>XmssMiddle { mid:E8::V4,top:E8::V3,a3:0x1c00000003000000,a4:0xe00000004000000,a5:0x700000005000000,a6:0x300000006000000 },
LeafSix::V29=>XmssMiddle { mid:E8::V5,top:E8::V3,a3:0x1d00000003000000,a4:0xe00000004000000,a5:0x700000005000000,a6:0x300000006000000 },
LeafSix::V30=>XmssMiddle { mid:E8::V6,top:E8::V3,a3:0x1e00000003000000,a4:0xf00000004000000,a5:0x700000005000000,a6:0x300000006000000 },
LeafSix::V31=>XmssMiddle { mid:E8::V7,top:E8::V3,a3:0x1f00000003000000,a4:0xf00000004000000,a5:0x700000005000000,a6:0x300000006000000 },
LeafSix::V32=>XmssMiddle { mid:E8::V0,top:E8::V4,a3:0x2000000003000000,a4:0x1000000004000000,a5:0x800000005000000,a6:0x400000006000000 },
LeafSix::V33=>XmssMiddle { mid:E8::V1,top:E8::V4,a3:0x2100000003000000,a4:0x1000000004000000,a5:0x800000005000000,a6:0x400000006000000 },
LeafSix::V34=>XmssMiddle { mid:E8::V2,top:E8::V4,a3:0x2200000003000000,a4:0x1100000004000000,a5:0x800000005000000,a6:0x400000006000000 },
LeafSix::V35=>XmssMiddle { mid:E8::V3,top:E8::V4,a3:0x2300000003000000,a4:0x1100000004000000,a5:0x800000005000000,a6:0x400000006000000 },
LeafSix::V36=>XmssMiddle { mid:E8::V4,top:E8::V4,a3:0x2400000003000000,a4:0x1200000004000000,a5:0x900000005000000,a6:0x400000006000000 },
LeafSix::V37=>XmssMiddle { mid:E8::V5,top:E8::V4,a3:0x2500000003000000,a4:0x1200000004000000,a5:0x900000005000000,a6:0x400000006000000 },
LeafSix::V38=>XmssMiddle { mid:E8::V6,top:E8::V4,a3:0x2600000003000000,a4:0x1300000004000000,a5:0x900000005000000,a6:0x400000006000000 },
LeafSix::V39=>XmssMiddle { mid:E8::V7,top:E8::V4,a3:0x2700000003000000,a4:0x1300000004000000,a5:0x900000005000000,a6:0x400000006000000 },
LeafSix::V40=>XmssMiddle { mid:E8::V0,top:E8::V5,a3:0x2800000003000000,a4:0x1400000004000000,a5:0xa00000005000000,a6:0x500000006000000 },
LeafSix::V41=>XmssMiddle { mid:E8::V1,top:E8::V5,a3:0x2900000003000000,a4:0x1400000004000000,a5:0xa00000005000000,a6:0x500000006000000 },
LeafSix::V42=>XmssMiddle { mid:E8::V2,top:E8::V5,a3:0x2a00000003000000,a4:0x1500000004000000,a5:0xa00000005000000,a6:0x500000006000000 },
LeafSix::V43=>XmssMiddle { mid:E8::V3,top:E8::V5,a3:0x2b00000003000000,a4:0x1500000004000000,a5:0xa00000005000000,a6:0x500000006000000 },
LeafSix::V44=>XmssMiddle { mid:E8::V4,top:E8::V5,a3:0x2c00000003000000,a4:0x1600000004000000,a5:0xb00000005000000,a6:0x500000006000000 },
LeafSix::V45=>XmssMiddle { mid:E8::V5,top:E8::V5,a3:0x2d00000003000000,a4:0x1600000004000000,a5:0xb00000005000000,a6:0x500000006000000 },
LeafSix::V46=>XmssMiddle { mid:E8::V6,top:E8::V5,a3:0x2e00000003000000,a4:0x1700000004000000,a5:0xb00000005000000,a6:0x500000006000000 },
LeafSix::V47=>XmssMiddle { mid:E8::V7,top:E8::V5,a3:0x2f00000003000000,a4:0x1700000004000000,a5:0xb00000005000000,a6:0x500000006000000 },
LeafSix::V48=>XmssMiddle { mid:E8::V0,top:E8::V6,a3:0x3000000003000000,a4:0x1800000004000000,a5:0xc00000005000000,a6:0x600000006000000 },
LeafSix::V49=>XmssMiddle { mid:E8::V1,top:E8::V6,a3:0x3100000003000000,a4:0x1800000004000000,a5:0xc00000005000000,a6:0x600000006000000 },
LeafSix::V50=>XmssMiddle { mid:E8::V2,top:E8::V6,a3:0x3200000003000000,a4:0x1900000004000000,a5:0xc00000005000000,a6:0x600000006000000 },
LeafSix::V51=>XmssMiddle { mid:E8::V3,top:E8::V6,a3:0x3300000003000000,a4:0x1900000004000000,a5:0xc00000005000000,a6:0x600000006000000 },
LeafSix::V52=>XmssMiddle { mid:E8::V4,top:E8::V6,a3:0x3400000003000000,a4:0x1a00000004000000,a5:0xd00000005000000,a6:0x600000006000000 },
LeafSix::V53=>XmssMiddle { mid:E8::V5,top:E8::V6,a3:0x3500000003000000,a4:0x1a00000004000000,a5:0xd00000005000000,a6:0x600000006000000 },
LeafSix::V54=>XmssMiddle { mid:E8::V6,top:E8::V6,a3:0x3600000003000000,a4:0x1b00000004000000,a5:0xd00000005000000,a6:0x600000006000000 },
LeafSix::V55=>XmssMiddle { mid:E8::V7,top:E8::V6,a3:0x3700000003000000,a4:0x1b00000004000000,a5:0xd00000005000000,a6:0x600000006000000 },
LeafSix::V56=>XmssMiddle { mid:E8::V0,top:E8::V7,a3:0x3800000003000000,a4:0x1c00000004000000,a5:0xe00000005000000,a6:0x700000006000000 },
LeafSix::V57=>XmssMiddle { mid:E8::V1,top:E8::V7,a3:0x3900000003000000,a4:0x1c00000004000000,a5:0xe00000005000000,a6:0x700000006000000 },
LeafSix::V58=>XmssMiddle { mid:E8::V2,top:E8::V7,a3:0x3a00000003000000,a4:0x1d00000004000000,a5:0xe00000005000000,a6:0x700000006000000 },
LeafSix::V59=>XmssMiddle { mid:E8::V3,top:E8::V7,a3:0x3b00000003000000,a4:0x1d00000004000000,a5:0xe00000005000000,a6:0x700000006000000 },
LeafSix::V60=>XmssMiddle { mid:E8::V4,top:E8::V7,a3:0x3c00000003000000,a4:0x1e00000004000000,a5:0xf00000005000000,a6:0x700000006000000 },
LeafSix::V61=>XmssMiddle { mid:E8::V5,top:E8::V7,a3:0x3d00000003000000,a4:0x1e00000004000000,a5:0xf00000005000000,a6:0x700000006000000 },
LeafSix::V62=>XmssMiddle { mid:E8::V6,top:E8::V7,a3:0x3e00000003000000,a4:0x1f00000004000000,a5:0xf00000005000000,a6:0x700000006000000 },
LeafSix::V63=>XmssMiddle { mid:E8::V7,top:E8::V7,a3:0x3f00000003000000,a4:0x1f00000004000000,a5:0xf00000005000000,a6:0x700000006000000 },
};
let (y0,y1)=split_by(match e8(r1) {
E8::V0=>{
let a3:u64=upcast(ga::<_,_,16777216,18158513697574617088>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_0_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,33554432,9079256848812474368>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_0_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,x0,x1,w4,w5)?
},
E8::V1=>{
let a3:u64=upcast(ga::<_,_,16777216,18158513697574617088>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_1_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,33554432,9079256848812474368>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_1_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,x0,x1,w4,w5)?
},
E8::V2=>{
let a3:u64=upcast(ga::<_,_,72057594054705152,18230571291612545024>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_2_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,33554432,9079256848812474368>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_2_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,x0,x1,w4,w5)?
},
E8::V3=>{
let a3:u64=upcast(ga::<_,_,72057594054705152,18230571291612545024>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_3_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,33554432,9079256848812474368>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_3_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,x0,x1,w4,w5)?
},
E8::V4=>{
let a3:u64=upcast(ga::<_,_,144115188092633088,18302628885650472960>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_4_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,72057594071482368,9151314442850402304>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_4_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,w4,w5,x0,x1)?
},
E8::V5=>{
let a3:u64=upcast(ga::<_,_,144115188092633088,18302628885650472960>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_5_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,72057594071482368,9151314442850402304>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_5_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w2,w3)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,w4,w5,x0,x1)?
},
E8::V6=>{
let a3:u64=upcast(ga::<_,_,216172782130561024,18374686479688400896>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_6_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w0,w1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,72057594071482368,9151314442850402304>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_6_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,w4,w5,x0,x1)?
},
E8::V7=>{
let a3:u64=upcast(ga::<_,_,216172782130561024,18374686479688400896>(gm::<_,_,0,18158513697557839872>(q1,RX2),RC0_7_0));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w0,w1,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=upcast(ga::<_,_,72057594071482368,9151314442850402304>(gm::<_,_,0,9079256848778919936>(q1,RX1),RC0_7_1));
let (y0,y1)=hlo(s,a0,a1,a2,a3,w2,w3,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a3;
hlor(s,a0,a1,a2,a3,w4,w5,x0,x1)?
},
},s.d);
x0=y0;
x1=y1;
let (y0,y1)=split_by(match middle.mid {
E8::V0=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w6,w7)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,x0,x1,w10,w11)?
},
E8::V1=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w6,w7,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,x0,x1,w10,w11)?
},
E8::V2=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w6,w7)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,x0,x1,w10,w11)?
},
E8::V3=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w6,w7,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,x0,x1,w10,w11)?
},
E8::V4=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w6,w7)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,w10,w11,x0,x1)?
},
E8::V5=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w6,w7,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w8,w9)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,w10,w11,x0,x1)?
},
E8::V6=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w6,w7)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,w10,w11,x0,x1)?
},
E8::V7=>{
let a3:u64=middle.a4;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w6,w7,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a5;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w8,w9,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=middle.a6;
hlor(s,a0,a1,a2,a3,w10,w11,x0,x1)?
},
},s.d);
x0=y0;
x1=y1;
let rr=match middle.top {
E8::V0=>{
let a3:u64=117440512;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=134217728;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w14,w15)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
hlor(s,a0,a1,a2,a3,x0,x1,w16,w17)
},
E8::V1=>{
let a3:u64=117440512;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=134217728;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w14,w15)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,x0,x1,w16,w17) { Some(v)=>Some(upcast::<u128,u128>(v)), None=>None }
},
E8::V2=>{
let a3:u64=72057594155368448;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=134217728;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w14,w15,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,x0,x1,w16,w17) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v))), None=>None }
},
E8::V3=>{
let a3:u64=72057594155368448;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=134217728;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w14,w15,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,x0,x1,w16,w17) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(v))), None=>None }
},
E8::V4=>{
let a3:u64=144115188193296384;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=72057594172145664;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w14,w15)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,w16,w17,x0,x1) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<u128,u128>(v)))), None=>None }
},
E8::V5=>{
let a3:u64=144115188193296384;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=72057594172145664;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w14,w15)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,w16,w17,x0,x1) { Some(v)=>Some(upcast::<u128,u128>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v)))), None=>None }
},
E8::V6=>{
let a3:u64=216172782231224320;
let (y0,y1)=hlo(s,a0,a1,a2,a3,x0,x1,w12,w13)?;
x0=y0;
x1=y1;
let a3:u64=72057594172145664;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w14,w15,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,w16,w17,x0,x1) { Some(v)=>Some(upcast::<u128,u128>(upcast::<u128,u128>(upcast::<u128,u128>(v)))), None=>None }
},
E8::V7=>{
let a3:u64=216172782231224320;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w12,w13,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=72057594172145664;
let (y0,y1)=hlo(s,a0,a1,a2,a3,w14,w15,x0,x1)?;
x0=y0;
x1=y1;
let a3:u64=150994944;
match hlor(s,a0,a1,a2,a3,w16,w17,x0,x1) { Some(v)=>Some(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(upcast::<BoundedInt<0,0xffffffffffffffffffffffffffffffff>,u128>(upcast::<u128,BoundedInt<0,0xffffffffffffffffffffffffffffffff>>(v))))), None=>None }
},
};
rr
}
const B2P24:UnitInt<0x1000000>=0x1000000;
const B2P32:UnitInt<0x100000000>=0x100000000;
const B2P40:UnitInt<0x10000000000>=0x10000000000;
const B2P48:UnitInt<0x1000000000000>=0x1000000000000;
const B2P56:UnitInt<0x100000000000000>=0x100000000000000;
#[inline(always)]
fn ht_layer_o(
bx:@Box<XmssLanes>,root:u128,leaf_idx:BoundedInt<0,0x1ff>,
leaf_lane:BoundedInt<0,0xffff000000000000>,a1:u64,s:SL,k256:NonZero<UnitInt<0x100>>,t2:u64,a0:u64,k8:NonZero<UnitInt<8>>,cs:WotsCheck,
)->Option<u128> {
let (low,high,check)=digits_prepared(root,k256,cs);
let (w0,w1)=wots_pk(bx,low,high,check,s,a0,a1,leaf_lane)?;
climbx(w0,w1,leaf_idx,bx,s,a0,a1,t2,k8)
}
const LEAF_CORRECTION:UnitInt<0xffff000000000000>=0xffff000000000000;
impl LeafCorrection of BSub<BoundedInt<0x10000000000000000,0x1ff00000000000000>,UnitInt<0xffff000000000000>> { type Result=BoundedInt<0x1000000000000,0xff01000000000000>; }
#[cfg(test)]
#[inline(always)]
fn ht_layer(
root:u128,bx:@Box<XmssLanes>,leaf_idx:BoundedInt<0,0x1ff>,
a1:u64,s:SL,k256:NonZero<UnitInt<0x100>>,t2:u64,a0:u64,k8:NonZero<UnitInt<8>>,k4096:NonZero<UnitInt<4096>>,
)->u128 {
ht_layer_prepared(root,bx,leaf_idx,a1,s,k256,t2,a0,k8,wots_check(root,hash_operands()),pack_leaf(leaf_idx))
}

#[inline(always)]
fn pack_leaf(leaf_idx:BoundedInt<0,0x1ff>)->BoundedInt<0,0xffff000000000000> {
match core::internal::bounded_int::constrain::<_,256,bg::C<BoundedInt<0,511>,256,0,255,256,511>>(leaf_idx) {
Result::Ok(low)=>upcast(gm::<_,_,0,0xff00000000000000>(low,BX56)),
Result::Err(high)=>{
let shifted=gm::<_,_,0x10000000000000000,0x1ff00000000000000>(high,BX56);
upcast(bounded_int_sub::<_,_,LeafCorrection>(shifted,LEAF_CORRECTION))
},
}
}
#[inline(never)]
fn ht_layer_prepared(
root:u128,bx:@Box<XmssLanes>,leaf_idx:BoundedInt<0,0x1ff>,
a1:u64,s:SL,k256:NonZero<UnitInt<0x100>>,t2:u64,a0:u64,k8:NonZero<UnitInt<8>>,cs:WotsCheck,leaf_lane:BoundedInt<0,0xffff000000000000>,
)->u128 {
// The upper byte of a nine-bit index is either zero or one.
match ht_layer_o(bx,root,leaf_idx,leaf_lane,a1,s,k256,t2,a0,k8,cs) { Some(v)=>v, None=>0 }
}
#[inline(always)]
fn hypertree(
mut hs:@Array<u64>,
bx0:@Box<XmssLanes>,
r0:u128,
tree:BoundedInt<0,0x3fffffffffffff>,
leaf_idx:BoundedInt<0,0x1ff>,
tree_address_lane:u64,
initial_leaf:BoundedInt<0,0xffff000000000000>,
s:SL,
pk2:u64,
pk3:u64,
ops:HashOperands,
k8:NonZero<UnitInt<8>>,
)->bool {
let cs=wots_check(r0,ops);
let rt=ht_layer_prepared(r0,bx0,leaf_idx,tree_address_lane,s,ops.byte_radix,ops.t2,s.z,k8,cs,initial_leaf);
let (t1,l1)=bd::<_,0x200,0x1fffffffffff,0x1ff>(tree,ops.tree_radix);
let (t2,l2)=bd::<_,0x200,0xfffffffff,0x1ff>(t1,ops.tree_radix);
let shift88:UnitInt<0x10000000000000000000000>=0x10000000000000000000000;
let (t3,l3)=bd::<_,0x200,0x7ffffff,0x1ff>(t2,ops.tree_radix);
// Store the 45-, 36- and 27-bit addresses in six, five and four bytes.
let pair=ga::<_,_,0,0xfffffffff1fffffffffff>(t1,gm::<_,_,0,0xfffffffff000000000000>(t2,BX48));
let packed=ga::<_,_,0,0x7ffffff0fffffffff1fffffffffff>(pair,gm::<_,_,0,0x7ffffff0000000000000000000000>(t3,shift88));
let reversed=u128_byte_reverse(upcast(packed));
let (head,last)=bd::<_,0x10000000000,0xffffffffffffffffffffff,0xffffffffff>(reversed,ops.d40);
let (first,middle)=bd::<_,0x10000000000,0xffffffffffff,0xffffffffff>(head,ops.d40);
let lane1:u64=upcast(gm::<_,_,0,0xffffffffffff0000>(first,BU16));
let lane2:u64=upcast(gm::<_,_,0,0xffffffffff000000>(middle,BU24));
let lane3:u64=upcast(gm::<_,_,0,0xffffffffff000000>(last,BU24));
let (t4,l4)=bd::<_,0x200,0x3ffff,0x1ff>(t3,ops.tree_radix);
let (q4,b0)=bd::<_,0x100,0x3ff,0xff>(t4,ops.byte_radix);
let scaled4=gm::<_,_,0,0x3ff000000000000>(q4,BU48);
let (_,upper4)=bd::<_,0xffff0000000000,3,0xfffeffffffffff>(scaled4,0xffff0000000000);
let lane4:u64=upcast(ga::<_,_,0,0xfffffeffffffffff>(gm::<_,_,0,0xff00000000000000>(b0,BU56),upper4));
let (t5,l5)=bd::<_,0x200,0x1ff,0x1ff>(t4,ops.tree_radix);
let lane5_bits=pack_leaf(t5);
let lane5:u64=upcast(lane5_bits);
let bx1=match array_snapshot_multi_pop_front::<XmssLanes>(ref hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let bx2=match array_snapshot_multi_pop_front::<XmssLanes>(ref hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let bx3=match array_snapshot_multi_pop_front::<XmssLanes>(ref hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let bx4=match array_snapshot_multi_pop_front::<XmssLanes>(ref hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let bx5=match array_snapshot_multi_pop_front::<XmssLanes>(ref hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let bx6:@Box<XmssLanes>=match xmss_block::tuple_from_span::<XmssLanes>(hs) { Option::Some(b)=>b, Option::None=>{ return false; } };
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx1,l1,lane1,s,ops.byte_radix,ops.t2,0x1000000,k8,cs,pack_leaf(l1));
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx2,l2,lane2,s,ops.byte_radix,ops.t2,0x2000000,k8,cs,pack_leaf(l2));
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx3,l3,lane3,s,ops.byte_radix,ops.t2,0x3000000,k8,cs,pack_leaf(l3));
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx4,l4,lane4,s,ops.byte_radix,ops.t2,0x4000000,k8,cs,pack_leaf(l4));
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx5,l5,lane5,s,ops.byte_radix,ops.t2,0x5000000,k8,cs,pack_leaf(l5));
let cs=wots_check(rt,ops);
let rt=ht_layer_prepared(rt,bx6,t5,s.z,s,ops.byte_radix,ops.t2,0x6000000,k8,cs,lane5_bits);
rt == upcast(ga::<_,_,0,340282366920938463463374607431768211455>(pk2,gm::<_,_,0,340282366920938463444927863358058659840>(pk3,BX64)))
}
#[cfg(test)]
mod digest_tests {
use super::{digest_fields,out_bytes};
fn byte_path_fields(hm:u256)->(Array<u64>,u64,u64) {
let digest=out_bytes(hm);
let dg=digest.span();
let mut indices:Array<u64>=array![];
let mut at=0;
while at != 21 {
let b0:u64=(*dg.at(at)).into();
let b1:u64=(*dg.at(at + 1)).into();
let b2:u64=(*dg.at(at + 2)).into();
indices.append(b0 * 16 + b1 / 16);
indices.append((b1 % 16) * 256 + b2);
at += 3;
}
let mut tree:u64=(*dg.at(21)).into();
at=22;
while at != 28 {
tree=tree * 256 + (*dg.at(at)).into();
at += 1;
}
tree=tree % 0x40000000000000;
let leaf=((*dg.at(28)).into() * 256 + (*dg.at(29)).into()) % 512;
(indices,tree,leaf)
}
fn nib_ix(n:[super::Nb; 14])->[u64; 14] {
let mut out:Array<u64>=array![];
for (d0,d1,d2) in n.span() {
out.append(super::upcast::<_,u64>(*d2) * 256 + super::upcast::<_,u64>(*d1) * 16 + super::upcast::<_,u64>(*d0));
}
let [i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,i10,i11,i12,i13]=(*out.span().multi_pop_front::<14>().unwrap()).unbox();
[i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,i10,i11,i12,i13]
}
fn assert_digest_fields(hm:u256) {
let (expected_indices,expected_tree,expected_leaf)=byte_path_fields(hm);
let (nibbles,tree,leaf,leaf_lane,tree_lane)=digest_fields(hm,256,16).unwrap();
let indices=nib_ix(nibbles);
let [i0,i1,i2,i3,i4,i5,i6,i7,i8,i9,i10,i11,i12,i13]=indices;
assert!((i0) == *expected_indices.at(0));
assert!((i1) == *expected_indices.at(1));
assert!((i2) == *expected_indices.at(2));
assert!((i3) == *expected_indices.at(3));
assert!((i4) == *expected_indices.at(4));
assert!((i5) == *expected_indices.at(5));
assert!((i6) == *expected_indices.at(6));
assert!((i7) == *expected_indices.at(7));
assert!((i8) == *expected_indices.at(8));
assert!((i9) == *expected_indices.at(9));
assert!((i10) == *expected_indices.at(10));
assert!((i11) == *expected_indices.at(11));
assert!((i12) == *expected_indices.at(12));
assert!((i13) == *expected_indices.at(13));
assert!(super::upcast::<_,u64>(tree) == expected_tree);
assert!(super::upcast::<_,u64>(leaf) == expected_leaf);
assert!(
super::upcast::<_,u64>(leaf_lane)
== super::upcast::<_,u64>(super::bs32b(super::upcast(leaf),0x100))
);
assert!(tree_lane == super::bs64(super::upcast(tree)));
}
#[test]
fn direct_digest_fields_match_current_semantics() {
assert_digest_fields(u256 { low: 0,high: 0 });
assert_digest_fields(u256 {
low: 0xffffffffffffffffffffffffffffffff,
high: 0xffffffffffffffffffffffffffffffff,
});
assert_digest_fields(u256 {
low: 0x0f0e0d0c0b0a09080706050403020100,
high: 0x001d1c1b1a19181716151413121110,
});
assert_digest_fields(u256 { low: 0,high: 0xc00000000000 });
assert_digest_fields(u256 { low: 0,high: 0xff01000000000000000000000000 });
}
}
const FH0:felt252=0xffffff;
const FH1:felt252=0x1000000;
const FH2:felt252=0xffffffff;
const FH3:felt252=0x100000000;
const FH4:felt252=0xffffffffff;
const FH5:felt252=0x10000000000;
const FH6:felt252=0xffffffffffff;
const FH7:felt252=0x1000000000000;
const FH8:felt252=0xffffffffffffff;
const FH9:felt252=0x100000000000000;
const FH10:felt252=0xff00000000000000;
const FH11:felt252=0xffff000000000000;
const FH12:felt252=0xffffff0000000000;
const FH13:felt252=0xffffffff00000000;
const FH14:felt252=0xffffffffff000000;
const FH15:felt252=0xffffffffffff0000;
const FH16:felt252=0xffffffffffffff00;
const FH17:felt252=0xffffffffffffffff;
const FH18:felt252=0x10000000000000000;
const FH19:felt252=0xffffffffffffffffff;
const FH20:felt252=0xffffffffffffffffffff;
const FH21:felt252=0xffffffffffffffffffffff;
const FH22:felt252=0xffffffffffffffffffffffff;
const FH23:felt252=0xffffffffffffffffffffffffff;
const FH24:felt252=0xffffffffffffffffffffffffffff;
const FH25:felt252=0xffffffffffffffffffffffffffffff;
const FH26:felt252=0x1000000000000000000000000000000;
const FH27:felt252=0xffffffffffffffffffffffffffffffff;
const FH28:felt252=0x100000000000000000000000000000000;
// A named homogeneous struct keeps the DEV class from repeating a 254-member tuple name.
#[derive(Copy,Drop)]
struct SignatureFelts {
    f0:felt252, f1:felt252, f2:felt252, f3:felt252, f4:felt252, f5:felt252,
    f6:felt252, f7:felt252, f8:felt252, f9:felt252, f10:felt252, f11:felt252,
    f12:felt252, f13:felt252, f14:felt252, f15:felt252, f16:felt252, f17:felt252,
    f18:felt252, f19:felt252, f20:felt252, f21:felt252, f22:felt252, f23:felt252,
    f24:felt252, f25:felt252, f26:felt252, f27:felt252, f28:felt252, f29:felt252,
    f30:felt252, f31:felt252, f32:felt252, f33:felt252, f34:felt252, f35:felt252,
    f36:felt252, f37:felt252, f38:felt252, f39:felt252, f40:felt252, f41:felt252,
    f42:felt252, f43:felt252, f44:felt252, f45:felt252, f46:felt252, f47:felt252,
    f48:felt252, f49:felt252, f50:felt252, f51:felt252, f52:felt252, f53:felt252,
    f54:felt252, f55:felt252, f56:felt252, f57:felt252, f58:felt252, f59:felt252,
    f60:felt252, f61:felt252, f62:felt252, f63:felt252, f64:felt252, f65:felt252,
    f66:felt252, f67:felt252, f68:felt252, f69:felt252, f70:felt252, f71:felt252,
    f72:felt252, f73:felt252, f74:felt252, f75:felt252, f76:felt252, f77:felt252,
    f78:felt252, f79:felt252, f80:felt252, f81:felt252, f82:felt252, f83:felt252,
    f84:felt252, f85:felt252, f86:felt252, f87:felt252, f88:felt252, f89:felt252,
    f90:felt252, f91:felt252, f92:felt252, f93:felt252, f94:felt252, f95:felt252,
    f96:felt252, f97:felt252, f98:felt252, f99:felt252, f100:felt252, f101:felt252,
    f102:felt252, f103:felt252, f104:felt252, f105:felt252, f106:felt252, f107:felt252,
    f108:felt252, f109:felt252, f110:felt252, f111:felt252, f112:felt252, f113:felt252,
    f114:felt252, f115:felt252, f116:felt252, f117:felt252, f118:felt252, f119:felt252,
    f120:felt252, f121:felt252, f122:felt252, f123:felt252, f124:felt252, f125:felt252,
    f126:felt252, f127:felt252, f128:felt252, f129:felt252, f130:felt252, f131:felt252,
    f132:felt252, f133:felt252, f134:felt252, f135:felt252, f136:felt252, f137:felt252,
    f138:felt252, f139:felt252, f140:felt252, f141:felt252, f142:felt252, f143:felt252,
    f144:felt252, f145:felt252, f146:felt252, f147:felt252, f148:felt252, f149:felt252,
    f150:felt252, f151:felt252, f152:felt252, f153:felt252, f154:felt252, f155:felt252,
    f156:felt252, f157:felt252, f158:felt252, f159:felt252, f160:felt252, f161:felt252,
    f162:felt252, f163:felt252, f164:felt252, f165:felt252, f166:felt252, f167:felt252,
    f168:felt252, f169:felt252, f170:felt252, f171:felt252, f172:felt252, f173:felt252,
    f174:felt252, f175:felt252, f176:felt252, f177:felt252, f178:felt252, f179:felt252,
    f180:felt252, f181:felt252, f182:felt252, f183:felt252, f184:felt252, f185:felt252,
    f186:felt252, f187:felt252, f188:felt252, f189:felt252, f190:felt252, f191:felt252,
    f192:felt252, f193:felt252, f194:felt252, f195:felt252, f196:felt252, f197:felt252,
    f198:felt252, f199:felt252, f200:felt252, f201:felt252, f202:felt252, f203:felt252,
    f204:felt252, f205:felt252, f206:felt252, f207:felt252, f208:felt252, f209:felt252,
    f210:felt252, f211:felt252, f212:felt252, f213:felt252, f214:felt252, f215:felt252,
    f216:felt252, f217:felt252, f218:felt252, f219:felt252, f220:felt252, f221:felt252,
    f222:felt252, f223:felt252, f224:felt252, f225:felt252, f226:felt252, f227:felt252,
    f228:felt252, f229:felt252, f230:felt252, f231:felt252, f232:felt252, f233:felt252,
    f234:felt252, f235:felt252, f236:felt252, f237:felt252, f238:felt252, f239:felt252,
    f240:felt252, f241:felt252, f242:felt252, f243:felt252, f244:felt252, f245:felt252,
    f246:felt252, f247:felt252, f248:felt252, f249:felt252, f250:felt252, f251:felt252,
    f252:felt252, f253:felt252,
}
extern fn tuple_from_span<T>(span:@Array<felt252>)->Option<@Box<T>> nopanic;
#[inline(never)]
fn verify_felts(message_hash:felt252,sig:Span<felt252>,pk0:u64,pk1:u64,pk2:u64,pk3:u64,d:NonZero<UnitInt<0x10000000000000000>>,ops:HashOperands)->bool {
let packed:@Box<SignatureFelts>=match tuple_from_span::<SignatureFelts>(sig.into()) { Some(block)=>block, None=>{ return false; } };
let v=Dv { d64: d,d120: ops.d120 };
let mut ws:Array<u64>=array![];
let SignatureFelts {
f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,
f12,f13,f14,f15,f16,f17,f18,f19,f20,f21,f22,f23,
f24,f25,f26,f27,f28,f29,f30,f31,f32,f33,f34,f35,
f36,f37,f38,f39,f40,f41,f42,f43,f44,f45,f46,f47,
f48,f49,f50,f51,f52,f53,f54,f55,f56,f57,f58,f59,
f60,f61,f62,f63,f64,f65,f66,f67,f68,f69,f70,f71,
f72,f73,f74,f75,f76,f77,f78,f79,f80,f81,f82,f83,
f84,f85,f86,f87,f88,f89,f90,f91,f92,f93,f94,f95,
f96,f97,f98,f99,f100,f101,f102,f103,f104,f105,f106,f107,
f108,f109,f110,f111,f112,f113,f114,f115,f116,f117,f118,f119,
f120,f121,f122,f123,f124,f125,f126,f127,f128,f129,f130,f131,
f132,f133,f134,f135,f136,f137,f138,f139,f140,f141,f142,f143,
f144,f145,f146,f147,f148,f149,f150,f151,f152,f153,f154,f155,
f156,f157,f158,f159,f160,f161,f162,f163,f164,f165,f166,f167,
f168,f169,f170,f171,f172,f173,f174,f175,f176,f177,f178,f179,
f180,f181,f182,f183,f184,f185,f186,f187,f188,f189,f190,f191,
f192,f193,f194,f195,f196,f197,f198,f199,f200,f201,f202,f203,
f204,f205,f206,f207,f208,f209,f210,f211,f212,f213,f214,f215,
f216,f217,f218,f219,f220,f221,f222,f223,f224,f225,f226,f227,
f228,f229,f230,f231,f232,f233,f234,f235,f236,f237,f238,f239,
f240,f241,f242,f243,f244,f245,f246,f247,f248,f249,f250,f251,
f252,f253
}=(*packed).unbox();
group48(ref ws,v,FeltGroup {
x0:[f0,f1,f2,f3,f4,f5,f6,f7],
x1:[f8,f9,f10,f11,f12,f13,f14,f15],
x2:[f16,f17,f18,f19,f20,f21,f22,f23],
x3:[f24,f25,f26,f27,f28,f29,f30,f31],
x4:[f32,f33,f34,f35,f36,f37,f38,f39],
x5:[f40,f41,f42,f43,f44,f45,f46,f47]
});
group48(ref ws,v,FeltGroup {
x0:[f48,f49,f50,f51,f52,f53,f54,f55],
x1:[f56,f57,f58,f59,f60,f61,f62,f63],
x2:[f64,f65,f66,f67,f68,f69,f70,f71],
x3:[f72,f73,f74,f75,f76,f77,f78,f79],
x4:[f80,f81,f82,f83,f84,f85,f86,f87],
x5:[f88,f89,f90,f91,f92,f93,f94,f95]
});
group48(ref ws,v,FeltGroup {
x0:[f96,f97,f98,f99,f100,f101,f102,f103],
x1:[f104,f105,f106,f107,f108,f109,f110,f111],
x2:[f112,f113,f114,f115,f116,f117,f118,f119],
x3:[f120,f121,f122,f123,f124,f125,f126,f127],
x4:[f128,f129,f130,f131,f132,f133,f134,f135],
x5:[f136,f137,f138,f139,f140,f141,f142,f143]
});
group48(ref ws,v,FeltGroup {
x0:[f144,f145,f146,f147,f148,f149,f150,f151],
x1:[f152,f153,f154,f155,f156,f157,f158,f159],
x2:[f160,f161,f162,f163,f164,f165,f166,f167],
x3:[f168,f169,f170,f171,f172,f173,f174,f175],
x4:[f176,f177,f178,f179,f180,f181,f182,f183],
x5:[f184,f185,f186,f187,f188,f189,f190,f191]
});
group48(ref ws,v,FeltGroup {
x0:[f192,f193,f194,f195,f196,f197,f198,f199],
x1:[f200,f201,f202,f203,f204,f205,f206,f207],
x2:[f208,f209,f210,f211,f212,f213,f214,f215],
x3:[f216,f217,f218,f219,f220,f221,f222,f223],
x4:[f224,f225,f226,f227,f228,f229,f230,f231],
x5:[f232,f233,f234,f235,f236,f237,f238,f239]
});
let _k5=group8([
f240,f241,f242,f243,f244,f245,f246,f247
],ref ws,v);
let _k6=tail6([
f248,f249,f250,f251,f252,f253
],ref ws,v);
let ws=if ws.len() == 982 { ws } else { match decode_sig_cold(sig) { Some(a)=>a, None=>{ return false; } } };
let (head,lanes)=match signature_head(ws.span()) { Some(v)=>v, None=>{ return false; } };
let SignatureHead { r0,r1,.. }=(*head).unbox();
let v:u256=message_hash.into();
let rh=u128_byte_reverse(v.high);
let rl=u128_byte_reverse(v.low);
let (qh,h6)=bd::<_,0x1000000000000,0xffffffffffffffffffff,0xffffffffffff>(rh,ops.d48);
let (h14,h7)=bd::<_,0x10000000000000000,0xffff,0xffffffffffffffff>(qh,d);
let (ql,l6)=bd::<_,0x1000000000000,0xffffffffffffffffffff,0xffffffffffff>(rl,ops.d48);
let (l14,l7)=bd::<_,0x10000000000000000,0xffff,0xffffffffffffffff>(ql,d);
let z:u64=ops.z;
let block:[u64; 17]=[
r0,r1,pk0,pk1,pk2,pk3,
upcast(gm::<_,_,0,0xffffffffffff0000>(h6,BU16)),upcast(h7),
upcast(ga::<_,_,0,0xffffffffffffffff>(h14,gm::<_,_,0,0xffffffffffff0000>(l6,BU16))),upcast(l7),
upcast(ga::<_,_,0x1f0000,0x1fffff>(l14,BF0)),z,z,z,z,z,ops.pad,
];
let hm=match keccak_syscall(block.span()) { Result::Ok(o)=>o, Result::Err(_)=>{ return false; } };
verify_digest(hm,head,lanes,pk0,pk1,pk2,pk3,d,ops)
}
pub(crate) fn verify_felts4(message_hash:felt252,sig:Span<felt252>,pk0:u64,pk1:u64,pk2:u64,pk3:u64)->bool {
verify_felts(message_hash,sig,pk0,pk1,pk2,pk3,0x10000000000000000,hash_operands())
}
#[inline(always)]
pub(crate) fn verify_account(message_hash:felt252,public_key:Span<felt252>,sig:Span<felt252>)->bool {
let d:NonZero<UnitInt<0x10000000000000000>>=0x10000000000000000;
let (pk0,pk1,pk2,pk3)=match pk_lanes_by(public_key,d) {
Some(l)=>l,
None=>{ return false; },
};
verify_felts(message_hash,sig,pk0,pk1,pk2,pk3,d,hash_operands())
}
