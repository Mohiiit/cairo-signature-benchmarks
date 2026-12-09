use corelib_imports::bounded_int::{BoundedInt as ZB,bounded_int as zq,upcast as zu};
use corelib_imports::bounded_int::bounded_int::SubHelper;
#[inline(always)]
fn rt(w:u128,mask:u128,pow:felt252,_k:felt252)->u128{
let t:felt252=(w&mask).into();
let wf:felt252=w.into();
((wf-t*0x80000000000001100000000000000000000000000000001)*pow).try_into().unwrap()
}
#[inline(always)]
fn notw(w:u128,all:ALL)->u128{
zu(zq::sub::<ALL,u128,NotHelper>(all,w))
}
#[inline(always)]
fn flipc(s:[u128;25],all:ALL)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=s;
[a0,a1,a2,a3,a4,a5,a6,a7,notw(a8,all),a9,a10,a11,a12,a13,notw(a14,all),a15,notw(a16,all),a17,a18,a19,a20,a21,notw(a22,all),a23,a24]
}
type ALL=ZB<0xffffffffffffffffffffffffffffffff,0xffffffffffffffffffffffffffffffff>;
const ALL_ONES:ALL=0xffffffffffffffffffffffffffffffff;
impl NotHelper of SubHelper<ALL,u128>{
type Result=ZB<0,0xffffffffffffffffffffffffffffffff>;
}
#[inline(always)]
pub fn keccak_f1600_x2(s:[u128;25])->[u128;25]{
flipc(keccak_rounds(flipc(s,ALL_ONES),RCS.span()),ALL_ONES)
}
#[inline(always)]
pub fn keccak_f1600_x2c(s:[u128;25])->[u128;25]{
keccak_rounds(s,RCS.span())
}
#[inline(always)]
pub fn rd(s:[u128;25])->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=s;
[a0,a1,a2,a3,a4,a5,a6,a7,notw(a8,ALL_ONES),a9,a10,a11,a12,a13,notw(a14,ALL_ONES),a15,notw(a16,ALL_ONES),a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
pub fn nt(w:u128)->u128{
notw(w,ALL_ONES)
}
pub(crate) type AllW=ALL;
pub(crate) const ALLW:ALL=ALL_ONES;
/// rd() with the all-ones cell supplied by the caller (a loop-carried cell instead of 3 immediate stores per read).
#[inline(always)]
pub(crate) fn rda(s:[u128;25],all:ALL)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=s;
[a0,a1,a2,a3,a4,a5,a6,a7,notw(a8,all),a9,a10,a11,a12,a13,notw(a14,all),a15,notw(a16,all),a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn tp(s:[u128;25],mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=s;
let c0=a0^a5^a10^a15^a20;
let c1=a1^a6^a11^a16^a21;
let c2=a2^a7^a12^a17^a22;
let c3=a3^a8^a13^a18^a23;
let c4=a4^a9^a14^a19^a24;
let d0=c4^rt(c1,mk0,2,0x100000000000002200000000000000000000000000000002);
let d1=c0^rt(c2,mk0,2,0x100000000000002200000000000000000000000000000002);
let d2=c1^rt(c3,mk0,2,0x100000000000002200000000000000000000000000000002);
let d3=c2^rt(c4,mk0,2,0x100000000000002200000000000000000000000000000002);
let d4=c3^rt(c0,mk0,2,0x100000000000002200000000000000000000000000000002);
let e0=a0^d0;
let e1=a1^d1;
let e2=a2^d2;
let e3=a3^d3;
let e4=a4^d4;
let e5=a5^d0;
let e6=a6^d1;
let e7=a7^d2;
let e8=a8^d3;
let e9=a9^d4;
let e10=a10^d0;
let e11=a11^d1;
let e12=a12^d2;
let e13=a13^d3;
let e14=a14^d4;
let e15=a15^d0;
let e16=a16^d1;
let e17=a17^d2;
let e18=a18^d3;
let e19=a19^d4;
let e20=a20^d0;
let e21=a21^d1;
let e22=a22^d2;
let e23=a23^d3;
let e24=a24^d4;
let b0=e0;
let b16=rt(e5,mk1,68719476736,0x80000000000001100000000000000000000000000000001000000000);
let b7=rt(e10,mk2,8,0x400000000000008800000000000000000000000000000008);
let b23=rt(e15,mk3,2199023255552,0x1000000000000022000000000000000000000000000000020000000000);
let b14=rt(e20,mk4,262144,0x2000000000000044000000000000000000000000000000040000);
let b10=rt(e1,mk0,2,0x100000000000002200000000000000000000000000000002);
let b1=rt(e6,mk5,17592186044416,0x8000000000000110000000000000000000000000000000100000000000);
let b17=rt(e11,mk6,1024,0x20000000000000440000000000000000000000000000000400);
let b8=rt(e16,mk7,35184372088832,0x10000000000000220000000000000000000000000000000200000000000);
let b24=rt(e21,mk8,4,0x200000000000004400000000000000000000000000000004);
let b20=rt(e2,mk9,4611686018427387904,0x200000000000004400000000000000000000000000000004000000000000000);
let b11=rt(e7,mk10,64,0x2000000000000044000000000000000000000000000000040);
let b2=rt(e12,mk11,8796093022208,0x4000000000000088000000000000000000000000000000080000000000);
let b18=rt(e17,mk12,32768,0x400000000000008800000000000000000000000000000008000);
let b9=rt(e22,mk13,2305843009213693952,0x100000000000002200000000000000000000000000000002000000000000000);
let b5=rt(e3,mk14,268435456,0x800000000000011000000000000000000000000000000010000000);
let b21=rt(e8,mk15,36028797018963968,0x4000000000000088000000000000000000000000000000080000000000000);
let b12=rt(e13,mk16,33554432,0x100000000000002200000000000000000000000000000002000000);
let b3=rt(e18,mk17,2097152,0x10000000000000220000000000000000000000000000000200000);
let b19=rt(e23,mk18,72057594037927936,0x8000000000000110000000000000000000000000000000100000000000000);
let b15=rt(e4,mk19,134217728,0x400000000000008800000000000000000000000000000008000000);
let b6=rt(e9,mk20,1048576,0x8000000000000110000000000000000000000000000000100000);
let b22=rt(e14,mk21,549755813888,0x400000000000008800000000000000000000000000000008000000000);
let b13=rt(e19,mk22,256,0x8000000000000110000000000000000000000000000000100);
let b4=rt(e24,mk23,16384,0x200000000000004400000000000000000000000000000004000);
[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24]
}
#[inline(always)]
fn rnd0(s:[u128;25],rc:u128,all:ALL,mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24]=tp(s,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let n3=notw(b3,all);
let a0=b0^(b1&b2)^rc;
let a1=b1^(b2|n3);
let a2=b2^(b3|b4);
let a3=b3^(b4&b0);
let a4=b4^(b0|b1);
let n8=notw(b8,all);
let a5=b5^(b6&b7);
let a6=b6^(b7|n8);
let a7=b7^(b8|b9);
let a8=b8^(b9&b5);
let a9=b9^(b5|b6);
let n12=notw(b12,all);
let a10=b10^(b11|n12);
let a11=b11^(b12|b13);
let a12=n12^(b13&b14);
let a13=b13^(b14|b10);
let a14=b14^(b10&b11);
let n18=notw(b18,all);
let a15=b15^(b16|b17);
let a16=b16^(b17&b18);
let a17=b17^(n18&b19);
let a18=n18^(b19|b15);
let a19=b19^(b15&b16);
let n23=notw(b23,all);
let a20=b20^(b21&b22);
let a21=b21^(b22|n23);
let a22=b22^(b23|b24);
let a23=b23^(b24&b20);
let a24=b24^(b20|b21);
[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn rnd1(s:[u128;25],rc:u128,all:ALL,mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24]=tp(s,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let n1=notw(b1,all);
let a0=b0^(b1&b2)^rc;
let a1=b1^(b2|b3);
let a2=b2^(b3&b4);
let a3=b3^(b4|b0);
let a4=b4^(b0&n1);
let n7=notw(b7,all);
let a5=b5^(b6|b7);
let a6=b6^(n7|b8);
let a7=b7^(b8&b9);
let a8=b8^(b9|b5);
let a9=b9^(b5&b6);
let n14=notw(b14,all);
let a10=b10^(b11|b12);
let a11=b11^(b12&b13);
let a12=b12^(b13|b14);
let a13=b13^(n14|b10);
let a14=n14^(b10&b11);
let n18=notw(b18,all);
let a15=b15^(b16&b17);
let a16=b16^(b17|n18);
let a17=b17^(b18|b19);
let a18=b18^(b19&b15);
let a19=b19^(b15|b16);
let n23=notw(b23,all);
let a20=b20^(b21&b22);
let a21=b21^(b22|b23);
let a22=b22^(n23|b24);
let a23=n23^(b24&b20);
let a24=b24^(b20|b21);
[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn rnd2(s:[u128;25],rc:u128,all:ALL,mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24]=tp(s,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let n4=notw(b4,all);
let a0=b0^(b1&b2)^rc;
let a1=b1^(b2|b3);
let a2=b2^(b3&b4);
let a3=b3^(n4&b0);
let a4=n4^(b0|b1);
let n5=notw(b5,all);
let a5=n5^(b6|b7);
let a6=b6^(b7&b8);
let a7=b7^(b8|b9);
let a8=b8^(b9&n5);
let a9=b9^(b5&b6);
let n13=notw(b13,all);
let a10=b10^(b11&b12);
let a11=b11^(b12|n13);
let a12=b12^(b13|b14);
let a13=b13^(b14&b10);
let a14=b14^(b10|b11);
let n19=notw(b19,all);
let a15=b15^(b16&b17);
let a16=b16^(b17|b18);
let a17=b17^(b18&n19);
let a18=b18^(b19&b15);
let a19=b19^(b15|b16);
let n20=notw(b20,all);
let a20=n20^(b21&b22);
let a21=b21^(b22|b23);
let a22=b22^(b23&b24);
let a23=b23^(b24|n20);
let a24=b24^(b20|b21);
[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn rnd3(s:[u128;25],rc:u128,all:ALL,mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let[b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24]=tp(s,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let n1=notw(b1,all);
let a0=b0^(n1|b2)^rc;
let a1=n1^(b2&b3);
let a2=b2^(b3|b4);
let a3=b3^(b4&b0);
let a4=b4^(b0|b1);
let n9=notw(b9,all);
let a5=b5^(b6&b7);
let a6=b6^(b7|b8);
let a7=b7^(b8&b9);
let a8=b8^(n9&b5);
let a9=n9^(b5|b6);
let n10=notw(b10,all);
let a10=b10^(b11|b12);
let a11=b11^(b12&b13);
let a12=b12^(b13|b14);
let a13=b13^(b14&n10);
let a14=b14^(b10&b11);
let n17=notw(b17,all);
let a15=b15^(b16&n17);
let a16=b16^(b17&b18);
let a17=b17^(b18|b19);
let a18=b18^(b19&b15);
let a19=b19^(b15|b16);
let n23=notw(b23,all);
let a20=b20^(b21&b22);
let a21=b21^(b22|n23);
let a22=b22^(b23|b24);
let a23=b23^(b24&b20);
let a24=b24^(b20|b21);
[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn keccak_rounds(s:[u128;25],mut rcs:Span<u128>)->[u128;25]{
let all:ALL=ALL_ONES;
let mut st=s;
let mk0:u128=0x80000000000000008000000000000000;
let mk1:u128=0xfffffffff0000000fffffffff0000000;
let mk2:u128=0xe000000000000000e000000000000000;
let mk3:u128=0xffffffffff800000ffffffffff800000;
let mk4:u128=0xffffc00000000000ffffc00000000000;
let mk5:u128=0xfffffffffff00000fffffffffff00000;
let mk6:u128=0xffc0000000000000ffc0000000000000;
let mk7:u128=0xfffffffffff80000fffffffffff80000;
let mk8:u128=0xc000000000000000c000000000000000;
let mk9:u128=0xfffffffffffffffcfffffffffffffffc;
let mk10:u128=0xfc00000000000000fc00000000000000;
let mk11:u128=0xffffffffffe00000ffffffffffe00000;
let mk12:u128=0xfffe000000000000fffe000000000000;
let mk13:u128=0xfffffffffffffff8fffffffffffffff8;
let mk14:u128=0xfffffff000000000fffffff000000000;
let mk15:u128=0xfffffffffffffe00fffffffffffffe00;
let mk16:u128=0xffffff8000000000ffffff8000000000;
let mk17:u128=0xfffff80000000000fffff80000000000;
let mk18:u128=0xffffffffffffff00ffffffffffffff00;
let mk19:u128=0xffffffe000000000ffffffe000000000;
let mk20:u128=0xfffff00000000000fffff00000000000;
let mk21:u128=0xfffffffffe000000fffffffffe000000;
let mk22:u128=0xff00000000000000ff00000000000000;
let mk23:u128=0xfffc000000000000fffc000000000000;
let g=rcs.multi_pop_front::<12>().unwrap();
st=pass12(st,g,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let g=rcs.multi_pop_front::<12>().unwrap();
st=pass12(st,g,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
st
}
#[inline(always)]
pub fn keccak_f1600_x2_seed(s:[u128;25])->[u128;25]{
flipc(keccak_rounds(flipc(s,ALL_ONES),RCS.span()),ALL_ONES)
}
const RCS:[u128;24]=[0x10000000000000001,0x80820000000000008082,0x800000000000808a800000000000808a,0x7fffffff7fff7fff7fffffff7fff7fff,0x808b000000000000808b,0x800000010000000080000001,0x80000000800080818000000080008081,0x7fffffffffff7ff67fffffffffff7ff6,0x8a000000000000008a,0x880000000000000088,0x800080090000000080008009,0xffffffff7ffffff5ffffffff7ffffff5,0x8000808b000000008000808b,0x800000000000008b800000000000008b,0x80000000000080898000000000008089,0x7fffffffffff7ffc7fffffffffff7ffc,0x80000000000080028000000000008002,0x80000000000000808000000000000080,0x800a000000000000800a,0x7fffffff7ffffff57fffffff7ffffff5,0x80000000800080818000000080008081,0x80000000000080808000000000008080,0x800000010000000080000001,0x7fffffff7fff7ff77fffffff7fff7ff7];

/// Twelve rounds, called twice per permutation in place of a two-pass loop.
#[inline(never)]
fn pass12(s:[u128;25],g:@Box<[u128;12]>,all:ALL,mk0:u128,mk1:u128,mk2:u128,mk3:u128,mk4:u128,mk5:u128,mk6:u128,mk7:u128,mk8:u128,mk9:u128,mk10:u128,mk11:u128,mk12:u128,mk13:u128,mk14:u128,mk15:u128,mk16:u128,mk17:u128,mk18:u128,mk19:u128,mk20:u128,mk21:u128,mk22:u128,mk23:u128)->[u128;25]{
let mut st=s;
let[r0,_,_,_,_,_,_,_,_,_,_,_]=(*g).unbox();
st=rnd0(st,r0,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,r1,_,_,_,_,_,_,_,_,_,_]=(*g).unbox();
st=rnd1(st,r1,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,r2,_,_,_,_,_,_,_,_,_]=(*g).unbox();
st=rnd2(st,r2,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,r3,_,_,_,_,_,_,_,_]=(*g).unbox();
st=rnd3(st,r3,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,r4,_,_,_,_,_,_,_]=(*g).unbox();
st=rnd0(st,r4,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,r5,_,_,_,_,_,_]=(*g).unbox();
st=rnd1(st,r5,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,r6,_,_,_,_,_]=(*g).unbox();
st=rnd2(st,r6,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,_,r7,_,_,_,_]=(*g).unbox();
st=rnd3(st,r7,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,_,_,r8,_,_,_]=(*g).unbox();
st=rnd0(st,r8,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,_,_,_,r9,_,_]=(*g).unbox();
st=rnd1(st,r9,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,_,_,_,_,r10,_]=(*g).unbox();
st=rnd2(st,r10,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
let[_,_,_,_,_,_,_,_,_,_,_,r11]=(*g).unbox();
st=rnd3(st,r11,all,mk0,mk1,mk2,mk3,mk4,mk5,mk6,mk7,mk8,mk9,mk10,mk11,mk12,mk13,mk14,mk15,mk16,mk17,mk18,mk19,mk20,mk21,mk22,mk23);
st
}
// qalias
