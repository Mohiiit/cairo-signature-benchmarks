use corelib_imports::bounded_int::{AddHelper,BoundedInt as ZB,DivRemHelper as ZD,MulHelper,UnitInt as ZU,bounded_int as zq,upcast as zu};
use core::internal::bounded_int::{ConstrainHelper,constrain};
type U64=ZB<0,0xffffffffffffffff>;
const N64:NonZero<ZU<0x10000000000000000>>=0x10000000000000000;
const N8:NonZero<ZU<0x100>>=0x100;
const N24:NonZero<ZU<0x1000000>>=0x1000000;
const N18:NonZero<ZU<0x40000>>=0x40000;
impl Z64 of ZD<u128,ZU<0x10000000000000000>>{type DivT=U64;type RemT=U64;}
impl Z8 of ZD<U64,ZU<0x100>>{type DivT=ZB<0,0xffffffffffffff>;type RemT=ZB<0,0xff>;}
impl Z8w of ZD<u128,ZU<0x100>>{type DivT=ZB<0,0xffffffffffffffffffffffffffffff>;type RemT=ZB<0,0xff>;}
impl Z24 of ZD<U64,ZU<0x1000000>>{type DivT=ZB<0,0xffffffffff>;type RemT=ZB<0,0xffffff>;}
impl C56 of ConstrainHelper<U64,0x100000000000000>{type LowT=ZB<0,0xffffffffffffff>;type HighT=ZB<0x100000000000000,0xffffffffffffffff>;}
impl Za0 of AddHelper<ZB<0,0x3ff>,ZB<0,0x3fffffffffffffc00>>{type Result=ZB<0,0x3ffffffffffffffff>;}
impl Za1 of AddHelper<ZB<0,0x3ff>,ZB<0,0x3fffffffffffffffc00>>{type Result=ZB<0,0x3ffffffffffffffffff>;}
impl Za2 of AddHelper<ZB<0,0x3ff>,ZB<0,0x3fc00>>{type Result=ZB<0,0x3ffff>;}
impl Za3 of AddHelper<ZB<0,0xfff>,ZB<0,0xffffff000>>{type Result=ZB<0,0xfffffffff>;}
impl Za4 of AddHelper<ZB<0,0xfff>,ZB<0,0xffffffffffffff000>>{type Result=ZB<0,0xfffffffffffffffff>;}
impl Za5 of AddHelper<ZB<0,0xfff>,ZB<0,0xffffffffffffffff000>>{type Result=ZB<0,0xfffffffffffffffffff>;}
impl Za6 of AddHelper<ZB<0,0x3fff>,ZB<0,0x3fffffffffffffc000>>{type Result=ZB<0,0x3fffffffffffffffff>;}
impl Za7 of AddHelper<ZB<0,0x3fff>,ZB<0,0x3fffffffffffffffc000>>{type Result=ZB<0,0x3fffffffffffffffffff>;}
impl Za8 of AddHelper<ZB<0,0xffff>,ZB<0,0xffffffffffffff0000>>{type Result=ZB<0,0xffffffffffffffffff>;}
impl Za9 of AddHelper<ZB<0,0xffff>,ZB<0,0xffffffffffffffff0000>>{type Result=ZB<0,0xffffffffffffffffffff>;}
impl Za10 of AddHelper<ZB<0,0x3>,ZB<0,0x3fffffffffffffc>>{type Result=ZB<0,0x3ffffffffffffff>;}
impl Za11 of AddHelper<ZB<0,0x3>,ZB<0,0x3fffffffffffffffc>>{type Result=ZB<0,0x3ffffffffffffffff>;}
impl Za12 of AddHelper<ZB<0,0xf>,ZB<0,0xffffffffffffff0>>{type Result=ZB<0,0xfffffffffffffff>;}
impl Za13 of AddHelper<ZB<0,0xf>,ZB<0,0xffffffffffffffff0>>{type Result=ZB<0,0xfffffffffffffffff>;}
impl Za14 of AddHelper<ZB<0,0x3f>,ZB<0,0x3fffffffffffffc0>>{type Result=ZB<0,0x3fffffffffffffff>;}
impl Za15 of AddHelper<ZB<0,0x3f>,ZB<0,0x3fffffffffffffffc0>>{type Result=ZB<0,0x3fffffffffffffffff>;}
impl Za16 of AddHelper<ZB<0,0xff>,ZB<0,0xffffffffffffff00>>{type Result=ZB<0,0xffffffffffffffff>;}
impl Za17 of AddHelper<ZB<0,0xff>,ZB<0,0xffffffffffffffff00>>{type Result=ZB<0,0xffffffffffffffffff>;}
impl Zm18 of MulHelper<ZB<0,0xffffff>,ZU<4096>>{type Result=ZB<0,0xffffff000>;}
impl Zm19 of MulHelper<ZB<0,0xffffffffffffff>,ZU<1024>>{type Result=ZB<0,0x3fffffffffffffc00>;}
impl Zm20 of MulHelper<ZB<0,0xffffffffffffff>,ZU<4096>>{type Result=ZB<0,0xffffffffffffff000>;}
impl Zm21 of MulHelper<ZB<0,0xffffffffffffff>,ZU<16384>>{type Result=ZB<0,0x3fffffffffffffc000>;}
impl Zm22 of MulHelper<ZB<0,0xffffffffffffff>,ZU<65536>>{type Result=ZB<0,0xffffffffffffff0000>;}
impl Zm23 of MulHelper<ZB<0,0xffffffffffffff>,ZU<4>>{type Result=ZB<0,0x3fffffffffffffc>;}
impl Zm24 of MulHelper<ZB<0,0xffffffffffffff>,ZU<16>>{type Result=ZB<0,0xffffffffffffff0>;}
impl Zm25 of MulHelper<ZB<0,0xffffffffffffff>,ZU<64>>{type Result=ZB<0,0x3fffffffffffffc0>;}
impl Zm26 of MulHelper<ZB<0,0xffffffffffffff>,ZU<256>>{type Result=ZB<0,0xffffffffffffff00>;}
impl Zm27 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<1024>>{type Result=ZB<0,0x3fffffffffffffffc00>;}
impl Zm28 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<4096>>{type Result=ZB<0,0xffffffffffffffff000>;}
impl Zm29 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<16384>>{type Result=ZB<0,0x3fffffffffffffffc000>;}
impl Zm30 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<65536>>{type Result=ZB<0,0xffffffffffffffff0000>;}
impl Zm31 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<4>>{type Result=ZB<0,0x3fffffffffffffffc>;}
impl Zm32 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<16>>{type Result=ZB<0,0xffffffffffffffff0>;}
impl Zm33 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<64>>{type Result=ZB<0,0x3fffffffffffffffc0>;}
impl Zm34 of MulHelper<ZB<0,0xffffffffffffffff>,ZU<256>>{type Result=ZB<0,0xffffffffffffffff00>;}
impl Zm35 of MulHelper<ZB<0,0xff>,ZU<1024>>{type Result=ZB<0,0x3fc00>;}
mod th{
pub impl D<L,R,const QH:felt252,const RH:felt252>of super::ZD<L,R>{type DivT=super::ZB<0,QH>;type RemT=super::ZB<0,RH>;}
}
type Digit18=ZB<0,262143>;
trait ZOut<O>{fn make(x:Digit18)->O;}
impl FeltZ of ZOut<felt252>{#[inline(always)]fn make(x:Digit18)->felt252{8511489-zu::<_,felt252>(x)}}
impl ZSub of zq::SubHelper<ZU<8511489>,Digit18>{type Result=crate::nttu::ZCoeff;}
impl TypedZ of ZOut<crate::nttu::ZCoeff>{#[inline(always)]fn make(x:Digit18)->crate::nttu::ZCoeff{let c:ZU<8511489>=8511489;zq::sub(c,x)}}
#[inline]
fn tk<T,const QH:felt252,O,+Drop<O>,impl A:ZOut<O>>(a:T,n18:NonZero<ZU<0x40000>>,ref out:Array<O>)->(ZB<0,QH>,Digit18){
let(q,c)=zq::div_rem::<T,ZU<0x40000>,th::D<T,ZU<0x40000>,QH,262143>>(a,n18);
out.append(A::make(c));
(q,c)
}
pub(crate)const RANGE_MASK:u128=0x800008000080000800008000080000;
type C18=ZB<0,262143>;
type DgPair=ZB<549674811312,824551407537>;
impl DgMul0 of MulHelper<C18,ZU<1048575>>{type Result=ZB<0,274876596225>;}
impl DgSub0 of zq::SubHelper<ZU<824551407537>,ZB<0,274876596225>>{type Result=DgPair;}
impl DgMul1 of MulHelper<DgPair,ZU<1099511627776>>{type Result=ZB<604373846533122778202112,906603860285998824947712>;}
impl DgMul2 of MulHelper<DgPair,ZU<1208925819614629174706176>>{type Result=ZB<664516071786876240161467575841062912,996821486171063848920282099206848512>;}
impl DgAdd0 of AddHelper<DgPair,ZB<604373846533122778202112,906603860285998824947712>>{type Result=ZB<604373846533672453013424,906603860286823376355249>;}
impl DgAdd1 of AddHelper<ZB<604373846533672453013424,906603860286823376355249>,ZB<664516071786876240161467575841062912,996821486171063848920282099206848512>>{type Result=ZB<664516071787480614008001248294076336,996821486171970452780568922583203761>;}
#[inline(always)]
fn dg_pair(x:C18,k:ZU<824551407537>)->DgPair{
const M:ZU<1048575>=1048575;
zq::sub(k,zq::mul(x,M))
}
#[inline(always)]
fn dg3(x0:C18,x1:C18,x2:C18,k:ZU<824551407537>)->u128{
const S1:ZU<1099511627776>=1099511627776;
const S2:ZU<1208925819614629174706176>=1208925819614629174706176;
zu(zq::add(zq::add(dg_pair(x0,k),zq::mul(dg_pair(x1,k),S1)),zq::mul(dg_pair(x2,k),S2)))
}
#[inline(never)]
fn period<O,+Drop<O>,impl A:ZOut<O>>(sig:Span<felt252>,base:u32,n18:NonZero<ZU<0x40000>>,n64:NonZero<ZU<0x10000000000000000>>,k:ZU<824551407537>,ref out:Array<O>)->u128{
let[w0,w1,w2,w3,w4,w5,w6,w7,w8,w9]=(*sig.slice(base,10).multi_pop_front::<10>().unwrap()).unbox();
let mut ok:u128=0xffffffffffffffffffffffffffffffff;
let x:u256=w0.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let(r,_)=zq::div_rem(ll,N8);
let a=r;
let(a,x0)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x1)=tk::<_,1048575,_>(a,n18,ref out);
let(a,x2)=tk::<_,3,_>(a,n18,ref out);
ok=ok&dg3(x0,x1,x2,k);
let a=zq::add(a,zq::mul(lh,P2));
let(a,x3)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x4)=tk::<_,1073741823,_>(a,n18,ref out);
let(a,x5)=tk::<_,4095,_>(a,n18,ref out);
ok=ok&dg3(x3,x4,x5,k);
let a=zq::add(a,zq::mul(hl,P12));
let(a,x6)=tk::<_,288230376151711743,_>(a,n18,ref out);
let(a,x7)=tk::<_,1099511627775,_>(a,n18,ref out);
let(a,x8)=tk::<_,4194303,_>(a,n18,ref out);
ok=ok&dg3(x6,x7,x8,k);
let(a,x9)=tk::<_,15,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P4));
let(a,x10)=tk::<_,4398046511103,_>(a,n18,ref out);
let(a,x11)=tk::<_,16777215,_>(a,n18,ref out);
ok=ok&dg3(x9,x10,x11,k);
let(a,x12)=tk::<_,63,_>(a,n18,ref out);
let x:u256=w1.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P6));
let(a,x13)=tk::<_,4503599627370495,_>(a,n18,ref out);
let(a,x14)=tk::<_,17179869183,_>(a,n18,ref out);
ok=ok&dg3(x12,x13,x14,k);
let(a,x15)=tk::<_,65535,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P16));
let(a,x16)=tk::<_,4611686018427387903,_>(a,n18,ref out);
let(a,x17)=tk::<_,17592186044415,_>(a,n18,ref out);
ok=ok&dg3(x15,x16,x17,k);
let(a,x18)=tk::<_,67108863,_>(a,n18,ref out);
let(a,x19)=tk::<_,255,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P8));
let(a,x20)=tk::<_,18014398509481983,_>(a,n18,ref out);
ok=ok&dg3(x18,x19,x20,k);
let(a,x21)=tk::<_,68719476735,_>(a,n18,ref out);
let(a,x22)=tk::<_,262143,_>(a,n18,ref out);
let(a,x23)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x21,x22,x23,k);
let a=hh;
let(a,x24)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x25)=tk::<_,1048575,_>(a,n18,ref out);
let(a,x26)=tk::<_,3,_>(a,n18,ref out);
ok=ok&dg3(x24,x25,x26,k);
let x:u256=w2.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P2));
let(a,x27)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x28)=tk::<_,1073741823,_>(a,n18,ref out);
let(a,x29)=tk::<_,4095,_>(a,n18,ref out);
ok=ok&dg3(x27,x28,x29,k);
let a=zq::add(a,zq::mul(lh,P12));
let(a,x30)=tk::<_,288230376151711743,_>(a,n18,ref out);
let(a,x31)=tk::<_,1099511627775,_>(a,n18,ref out);
let(a,x32)=tk::<_,4194303,_>(a,n18,ref out);
ok=ok&dg3(x30,x31,x32,k);
let(a,x33)=tk::<_,15,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P4));
let(a,x34)=tk::<_,1125899906842623,_>(a,n18,ref out);
let(a,x35)=tk::<_,4294967295,_>(a,n18,ref out);
ok=ok&dg3(x33,x34,x35,k);
let(a,x36)=tk::<_,16383,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P14));
let(a,x37)=tk::<_,4503599627370495,_>(a,n18,ref out);
let(a,x38)=tk::<_,17179869183,_>(a,n18,ref out);
ok=ok&dg3(x36,x37,x38,k);
let(a,x39)=tk::<_,65535,_>(a,n18,ref out);
let x:u256=w3.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P16));
let(a,x40)=tk::<_,4611686018427387903,_>(a,n18,ref out);
let(a,x41)=tk::<_,17592186044415,_>(a,n18,ref out);
ok=ok&dg3(x39,x40,x41,k);
let(a,x42)=tk::<_,67108863,_>(a,n18,ref out);
let(a,x43)=tk::<_,255,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P8));
let(a,x44)=tk::<_,18014398509481983,_>(a,n18,ref out);
ok=ok&dg3(x42,x43,x44,k);
let(a,x45)=tk::<_,68719476735,_>(a,n18,ref out);
let(a,x46)=tk::<_,262143,_>(a,n18,ref out);
let(a,x47)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x45,x46,x47,k);
let a=hl;
let(a,x48)=tk::<_,70368744177663,_>(a,n18,ref out);
let(a,x49)=tk::<_,268435455,_>(a,n18,ref out);
let(a,x50)=tk::<_,1023,_>(a,n18,ref out);
ok=ok&dg3(x48,x49,x50,k);
let a=zq::add(a,zq::mul(hh,P10));
let(a,x51)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x52)=tk::<_,1073741823,_>(a,n18,ref out);
let(a,x53)=tk::<_,4095,_>(a,n18,ref out);
ok=ok&dg3(x51,x52,x53,k);
let x:u256=w4.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P12));
let(a,x54)=tk::<_,288230376151711743,_>(a,n18,ref out);
let(a,x55)=tk::<_,1099511627775,_>(a,n18,ref out);
let(a,x56)=tk::<_,4194303,_>(a,n18,ref out);
ok=ok&dg3(x54,x55,x56,k);
let(a,x57)=tk::<_,15,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P4));
let(a,x58)=tk::<_,1125899906842623,_>(a,n18,ref out);
let(a,x59)=tk::<_,4294967295,_>(a,n18,ref out);
ok=ok&dg3(x57,x58,x59,k);
let(a,x60)=tk::<_,16383,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P14));
let(a,x61)=tk::<_,1152921504606846975,_>(a,n18,ref out);
let(a,x62)=tk::<_,4398046511103,_>(a,n18,ref out);
ok=ok&dg3(x60,x61,x62,k);
let(a,x63)=tk::<_,16777215,_>(a,n18,ref out);
let(a,x64)=tk::<_,63,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P6));
let(a,x65)=tk::<_,17592186044415,_>(a,n18,ref out);
ok=ok&dg3(x63,x64,x65,k);
let(a,x66)=tk::<_,67108863,_>(a,n18,ref out);
let(a,x67)=tk::<_,255,_>(a,n18,ref out);
let x:u256=w5.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P8));
let(a,x68)=tk::<_,18014398509481983,_>(a,n18,ref out);
ok=ok&dg3(x66,x67,x68,k);
let(a,x69)=tk::<_,68719476735,_>(a,n18,ref out);
let(a,x70)=tk::<_,262143,_>(a,n18,ref out);
let(a,x71)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x69,x70,x71,k);
let a=lh;
let(a,x72)=tk::<_,70368744177663,_>(a,n18,ref out);
let(a,x73)=tk::<_,268435455,_>(a,n18,ref out);
let(a,x74)=tk::<_,1023,_>(a,n18,ref out);
ok=ok&dg3(x72,x73,x74,k);
let a=zq::add(a,zq::mul(hl,P10));
let(a,x75)=tk::<_,72057594037927935,_>(a,n18,ref out);
let(a,x76)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x77)=tk::<_,1048575,_>(a,n18,ref out);
ok=ok&dg3(x75,x76,x77,k);
let(a,x78)=tk::<_,3,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P2));
let(a,x79)=tk::<_,1099511627775,_>(a,n18,ref out);
let(a,x80)=tk::<_,4194303,_>(a,n18,ref out);
ok=ok&dg3(x78,x79,x80,k);
let(a,x81)=tk::<_,15,_>(a,n18,ref out);
let x:u256=w6.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P4));
let(a,x82)=tk::<_,1125899906842623,_>(a,n18,ref out);
let(a,x83)=tk::<_,4294967295,_>(a,n18,ref out);
ok=ok&dg3(x81,x82,x83,k);
let(a,x84)=tk::<_,16383,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P14));
let(a,x85)=tk::<_,1152921504606846975,_>(a,n18,ref out);
let(a,x86)=tk::<_,4398046511103,_>(a,n18,ref out);
ok=ok&dg3(x84,x85,x86,k);
let(a,x87)=tk::<_,16777215,_>(a,n18,ref out);
let(a,x88)=tk::<_,63,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P6));
let(a,x89)=tk::<_,4503599627370495,_>(a,n18,ref out);
ok=ok&dg3(x87,x88,x89,k);
let(a,x90)=tk::<_,17179869183,_>(a,n18,ref out);
let(a,x91)=tk::<_,65535,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P16));
let(a,x92)=tk::<_,18014398509481983,_>(a,n18,ref out);
ok=ok&dg3(x90,x91,x92,k);
let(a,x93)=tk::<_,68719476735,_>(a,n18,ref out);
let(a,x94)=tk::<_,262143,_>(a,n18,ref out);
let(a,x95)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x93,x94,x95,k);
let x:u256=w7.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=ll;
let(a,x96)=tk::<_,70368744177663,_>(a,n18,ref out);
let(a,x97)=tk::<_,268435455,_>(a,n18,ref out);
let(a,x98)=tk::<_,1023,_>(a,n18,ref out);
ok=ok&dg3(x96,x97,x98,k);
let a=zq::add(a,zq::mul(lh,P10));
let(a,x99)=tk::<_,72057594037927935,_>(a,n18,ref out);
let(a,x100)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x101)=tk::<_,1048575,_>(a,n18,ref out);
ok=ok&dg3(x99,x100,x101,k);
let(a,x102)=tk::<_,3,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P2));
let(a,x103)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x104)=tk::<_,1073741823,_>(a,n18,ref out);
ok=ok&dg3(x102,x103,x104,k);
let(a,x105)=tk::<_,4095,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P12));
let(a,x106)=tk::<_,1125899906842623,_>(a,n18,ref out);
let(a,x107)=tk::<_,4294967295,_>(a,n18,ref out);
ok=ok&dg3(x105,x106,x107,k);
let(a,x108)=tk::<_,16383,_>(a,n18,ref out);
let x:u256=w8.into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return 0;}};
let a=zq::add(a,zq::mul(ll,P14));
let(a,x109)=tk::<_,1152921504606846975,_>(a,n18,ref out);
let(a,x110)=tk::<_,4398046511103,_>(a,n18,ref out);
ok=ok&dg3(x108,x109,x110,k);
let(a,x111)=tk::<_,16777215,_>(a,n18,ref out);
let(a,x112)=tk::<_,63,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P6));
let(a,x113)=tk::<_,4503599627370495,_>(a,n18,ref out);
ok=ok&dg3(x111,x112,x113,k);
let(a,x114)=tk::<_,17179869183,_>(a,n18,ref out);
let(a,x115)=tk::<_,65535,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P16));
let(a,x116)=tk::<_,4611686018427387903,_>(a,n18,ref out);
ok=ok&dg3(x114,x115,x116,k);
let(a,x117)=tk::<_,17592186044415,_>(a,n18,ref out);
let(a,x118)=tk::<_,67108863,_>(a,n18,ref out);
let(a,x119)=tk::<_,255,_>(a,n18,ref out);
ok=ok&dg3(x117,x118,x119,k);
let a=zq::add(a,zq::mul(hh,P8));
let(a,x120)=tk::<_,70368744177663,_>(a,n18,ref out);
let(a,x121)=tk::<_,268435455,_>(a,n18,ref out);
let(a,x122)=tk::<_,1023,_>(a,n18,ref out);
ok=ok&dg3(x120,x121,x122,k);
let x:u256=w9.into();
let(_,b)=zq::div_rem(x.low,N8);
let a=zq::add(a,zq::mul(b,P10));
let(a,x123)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x123,131072,131072,k);
ok
}
#[inline(always)]
pub fn z_from_felts(sig:Span<felt252>)->Option<Array<felt252>>{z_inner(sig)}
#[inline(always)]
pub(crate)fn z_from_felts_typed(sig:Span<felt252>)->Option<Array<crate::nttu::ZCoeff>>{z_inner(sig)}
fn z_inner<O,+Drop<O>,impl A:ZOut<O>>(sig:Span<felt252>)->Option<Array<O>>{
let n18:NonZero<ZU<0x40000>>=N18;
let n64:NonZero<ZU<0x10000000000000000>>=N64;
let mut out:Array<O>=array![];
let mut ok:u128=0xffffffffffffffffffffffffffffffff;
let k:ZU<824551407537>=824551407537;
ok=ok&period(sig,1,n18,n64,k,ref out);
ok=ok&period(sig,10,n18,n64,k,ref out);
ok=ok&period(sig,19,n18,n64,k,ref out);
ok=ok&period(sig,28,n18,n64,k,ref out);
ok=ok&period(sig,37,n18,n64,k,ref out);
ok=ok&period(sig,46,n18,n64,k,ref out);
ok=ok&period(sig,55,n18,n64,k,ref out);
ok=ok&period(sig,64,n18,n64,k,ref out);
let x:u256=(*sig.at(73)).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(r,_)=zq::div_rem(ll,N8);
let a=r;
let(a,x0)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x1)=tk::<_,1048575,_>(a,n18,ref out);
let(a,x2)=tk::<_,3,_>(a,n18,ref out);
ok=ok&dg3(x0,x1,x2,k);
let a=zq::add(a,zq::mul(lh,P2));
let(a,x3)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x4)=tk::<_,1073741823,_>(a,n18,ref out);
let(a,x5)=tk::<_,4095,_>(a,n18,ref out);
ok=ok&dg3(x3,x4,x5,k);
let a=zq::add(a,zq::mul(hl,P12));
let(a,x6)=tk::<_,288230376151711743,_>(a,n18,ref out);
let(a,x7)=tk::<_,1099511627775,_>(a,n18,ref out);
let(a,x8)=tk::<_,4194303,_>(a,n18,ref out);
ok=ok&dg3(x6,x7,x8,k);
let(a,x9)=tk::<_,15,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hh,P4));
let(a,x10)=tk::<_,4398046511103,_>(a,n18,ref out);
let(a,x11)=tk::<_,16777215,_>(a,n18,ref out);
ok=ok&dg3(x9,x10,x11,k);
let(a,x12)=tk::<_,63,_>(a,n18,ref out);
let x:u256=(*sig.at(74)).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let a=zq::add(a,zq::mul(ll,P6));
let(a,x13)=tk::<_,4503599627370495,_>(a,n18,ref out);
let(a,x14)=tk::<_,17179869183,_>(a,n18,ref out);
ok=ok&dg3(x12,x13,x14,k);
let(a,x15)=tk::<_,65535,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(lh,P16));
let(a,x16)=tk::<_,4611686018427387903,_>(a,n18,ref out);
let(a,x17)=tk::<_,17592186044415,_>(a,n18,ref out);
ok=ok&dg3(x15,x16,x17,k);
let(a,x18)=tk::<_,67108863,_>(a,n18,ref out);
let(a,x19)=tk::<_,255,_>(a,n18,ref out);
let a=zq::add(a,zq::mul(hl,P8));
let(a,x20)=tk::<_,18014398509481983,_>(a,n18,ref out);
ok=ok&dg3(x18,x19,x20,k);
let(a,x21)=tk::<_,68719476735,_>(a,n18,ref out);
let(a,x22)=tk::<_,262143,_>(a,n18,ref out);
let(a,x23)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x21,x22,x23,k);
let a=hh;
let(a,x24)=tk::<_,274877906943,_>(a,n18,ref out);
let(a,x25)=tk::<_,1048575,_>(a,n18,ref out);
let(a,x26)=tk::<_,3,_>(a,n18,ref out);
ok=ok&dg3(x24,x25,x26,k);
let x:u256=(*sig.at(75)).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(_,r)=zq::div_rem(lh,N24);
let a=zq::add(a,zq::mul(ll,P2));
let(a,x27)=tk::<_,281474976710655,_>(a,n18,ref out);
let(a,x28)=tk::<_,1073741823,_>(a,n18,ref out);
let(a,x29)=tk::<_,4095,_>(a,n18,ref out);
ok=ok&dg3(x27,x28,x29,k);
let a=zq::add(a,zq::mul(r,P12));
let(a,x30)=tk::<_,262143,_>(a,n18,ref out);
let(a,x31)=tk::<_,0,_>(a,n18,ref out);
ok=ok&dg3(x30,x31,131072,k);
if ok&RANGE_MASK !=RANGE_MASK{
return None;
}
Some(out)
}
const P0:ZU<1>=1;
const P2:ZU<4>=4;
const P4:ZU<16>=16;
const P6:ZU<64>=64;
const P8:ZU<256>=256;
const P10:ZU<1024>=1024;
const P12:ZU<4096>=4096;
const P14:ZU<16384>=16384;
const P16:ZU<65536>=65536;
// qalias
