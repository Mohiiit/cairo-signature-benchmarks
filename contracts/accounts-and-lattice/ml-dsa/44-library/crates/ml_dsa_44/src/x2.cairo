use corelib_imports::bounded_int::{AddHelper,BoundedInt as ZB,DivRemHelper as ZD,MulHelper,UnitInt as ZU,bounded_int as zq,upcast as zu};
use crate::k2::{keccak_f1600_x2,keccak_f1600_x2c,rd,nt};
use crate::sa0::{C24,keep};
use core::internal::bounded_int::{ConstrainHelper,constrain};
type U64=ZB<0,0xffffffffffffffff>;
impl H64 of ZD<u128,ZU<0x10000000000000000>>{
type DivT=U64;
type RemT=U64;
}
const N64:NonZero<ZU<0x10000000000000000>>=0x10000000000000000;
const HI:u128=0x10000000000000000;
#[inline(always)]
pub(crate)fn halves(w:u128)->(u128,u128){
let(h,l)=zq::div_rem(w,N64);
(zu(l),zu(h))
}
const MK0:u128=0xffff7fffff7fffffffff7fffff7fffff;
const MK1:u128=0xff7fffff7fffff7fff7fffff7fffff7f;
const MK2:u128=0x7fffff7fffff7fff7fffff7fffff7fff;
const K0:u128=0x1fff001fff0000001fff001fff;
const K1:u128=0x1fff001fff0100001fff001fff01;
const K2:u128=0x1fff001fff0020001fff001fff0020;
const T0:u128=0x8000008000000000800000800000;
const T1:u128=0x800000800000800080000080000080;
const T2:u128=0x80000080000080008000008000008000;
const K0H:u128=0x1fff001fff0000000000000000;
const K1H:u128=0x1fff001fff010000000000000000;
const K2H:u128=0x1fff001fff00200000000000000000;
const T0H:u128=0x8000008000000000000000000000;
const T1H:u128=0x800000800000800000000000000000;
const T2H:u128=0x80000080000080000000000000000000;
const T5:u128=0x800000800000800000800000800000;
const T3:u128=0x800000800000800000;
mod th{
pub impl A<L,R,const LO:felt252,const HI:felt252>of super::AddHelper<L,R>{
type Result=super::ZB<LO,HI>;
}
pub impl M<L,R,const LO:felt252,const HI:felt252>of super::MulHelper<L,R>{
type Result=super::ZB<LO,HI>;
}
}
#[inline(always)]
fn tadd<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->ZB<LO,HI>{
zq::add::<L,R,th::A<L,R,LO,HI>>(l,r)
}
#[inline(always)]
fn tmul<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->ZB<LO,HI>{
zq::mul::<L,R,th::M<L,R,LO,HI>>(l,r)
}
type D24=ZB<8191,16785406>;
impl Y24a of ZD<U64,ZU<0x1000000>>{type DivT=ZB<0,0xffffffffff>;type RemT=C24;}
impl Y24b of ZD<ZB<0,0xffffffffff>,ZU<0x1000000>>{type DivT=ZB<0,0xffff>;type RemT=C24;}
impl Y8a of ZD<U64,ZU<0x100>>{type DivT=ZB<0,0xffffffffffffff>;type RemT=ZB<0,0xff>;}
impl Y24c of ZD<ZB<0,0xffffffffffffff>,ZU<0x1000000>>{type DivT=ZB<0,0xffffffff>;type RemT=C24;}
impl Y24d of ZD<ZB<0,0xffffffff>,ZU<0x1000000>>{type DivT=ZB<0,0xff>;type RemT=C24;}
impl Y16a of ZD<U64,ZU<0x10000>>{type DivT=ZB<0,0xffffffffffff>;type RemT=ZB<0,0xffff>;}
impl Y24e of ZD<ZB<0,0xffffffffffff>,ZU<0x1000000>>{type DivT=C24;type RemT=C24;}
const N24:NonZero<ZU<0x1000000>>=0x1000000;
const N8:NonZero<ZU<0x100>>=0x100;
const N16:NonZero<ZU<0x10000>>=0x10000;
const U16:ZU<0x10000>=0x10000;
const U8:ZU<0x100>=0x100;
const U8191:ZU<8191>=8191;
#[inline(always)]
fn halves64(w:u128,n64:NonZero<ZU<0x10000000000000000>>)->(U64,U64){
let(h,l)=zq::div_rem(w,n64);
(l,h)
}
#[inline(always)]
fn cand8(l0:U64,l1:U64,l2:U64,n24:NonZero<ZU<0x1000000>>,n8:NonZero<ZU<0x100>>,n16:NonZero<ZU<0x10000>>)->(C24,C24,C24,C24,C24,C24,C24,C24){
let(x,c0)=zq::div_rem(l0,n24);
let(c2_low,c1)=zq::div_rem(x,n24);
let(x,c2_high)=zq::div_rem(l1,n8);
let(x,c3)=zq::div_rem(x,n24);
let(c5_low,c4)=zq::div_rem(x,n24);
let(x,c5_high)=zq::div_rem(l2,n16);
let(c7,c6)=zq::div_rem(x,n24);
let c2:C24=tadd::<_,_,0,16777215>(c2_low,tmul::<_,_,0,16711680>(c2_high,U16));
let c5:C24=tadd::<_,_,0,16777215>(c5_low,tmul::<_,_,0,16776960>(c5_high,U8));
(c0,c1,c2,c3,c4,c5,c6,c7)
}
#[inline(always)]
fn dg(c:C24)->D24{
tadd::<_,_,8191,16785406>(c,U8191)
}
#[inline(always)]
fn pt5(c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,t5:u128)->felt252{
const S1_5:ZU<16777216>=16777216;
const S2_5:ZU<281474976710656>=281474976710656;
const S3_5:ZU<4722366482869645213696>=4722366482869645213696;
const S4_5:ZU<79228162514264337593543950336>=79228162514264337593543950336;
const B_5:ZU<648957917835245355975654101753855>=648957917835245355975654101753855;
let acc=c0;
let t=tmul::<_,_,0,281474959933440>(c1,S1_5);
let acc=tadd::<_,_,0,281474976710655>(acc,t);
let t=tmul::<_,_,0,4722366201394668503040>(c2,S2_5);
let acc=tadd::<_,_,0,4722366482869645213695>(acc,t);
let t=tmul::<_,_,0,79228157791897854723898736640>(c3,S3_5);
let acc=tadd::<_,_,0,79228162514264337593543950335>(acc,t);
let t=tmul::<_,_,0,1329227916556753358639469466736394240>(c4,S4_5);
let acc=tadd::<_,_,0,1329227995784915872903807060280344575>(acc,t);
let acc=tadd::<_,_,648957917835245355975654101753855,1329876953702751118259782714382098430>(acc,B_5);
let p:u128=zu(acc);
(p&t5).into()
}
#[inline(always)]
fn pt3(c0:C24,c1:C24,c2:C24,t3:u128)->felt252{
const S1_3:ZU<16777216>=16777216;
const S2_3:ZU<281474976710656>=281474976710656;
const B_3:ZU<2305561671659167743>=2305561671659167743;
let acc=c0;
let t=tmul::<_,_,0,281474959933440>(c1,S1_3);
let acc=tadd::<_,_,0,281474976710655>(acc,t);
let t=tmul::<_,_,0,4722366201394668503040>(c2,S2_3);
let acc=tadd::<_,_,0,4722366482869645213695>(acc,t);
let acc=tadd::<_,_,2305561671659167743,4724672044541304381438>(acc,B_3);
let p:u128=zu(acc);
(p&t3).into()
}
#[inline(always)]
fn wt(w:u128,k:u128,t:u128)->felt252{
((w+k)&t).into()
}
#[inline(always)]
fn c24z()->C24{
0
}

/// True when all 56 candidates of one state are below q (used only on the rejection path).
#[inline(never)]
fn ok56(c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,c5:C24,c6:C24,c7:C24,c8:C24,c9:C24,c10:C24,c11:C24,c12:C24,c13:C24,c14:C24,c15:C24,c16:C24,c17:C24,c18:C24,c19:C24,c20:C24,c21:C24,c22:C24,c23:C24,c24:C24,c25:C24,c26:C24,c27:C24,c28:C24,c29:C24,c30:C24,c31:C24,c32:C24,c33:C24,c34:C24,c35:C24,c36:C24,c37:C24,c38:C24,c39:C24,c40:C24,c41:C24,c42:C24,c43:C24,c44:C24,c45:C24,c46:C24,c47:C24,c48:C24,c49:C24,c50:C24,c51:C24,c52:C24,c53:C24,c54:C24,c55:C24)->bool{
pt5(c0,c1,c2,c3,c4,T5)+pt5(c5,c6,c7,c8,c9,T5)+pt5(c10,c11,c12,c13,c14,T5)+pt5(c15,c16,c17,c18,c19,T5)+pt5(c20,c21,c22,c23,c24,T5)+pt5(c25,c26,c27,c28,c29,T5)+pt5(c30,c31,c32,c33,c34,T5)+pt5(c35,c36,c37,c38,c39,T5)+pt5(c40,c41,c42,c43,c44,T5)+pt5(c45,c46,c47,c48,c49,T5)+pt5(c50,c51,c52,c53,c54,T5)+pt3(c55,c24z(),c24z(),T3)==0
}
impl KC2 of ConstrainHelper<C24,0x7f0000>{type LowT=ZB<0,0x7effff>;type HighT=ZB<0x7f0000,0xffffff>;}
impl KC5 of ConstrainHelper<C24,0x7fe000>{type LowT=ZB<0,0x7fdfff>;type HighT=ZB<0x7fe000,0xffffff>;}
impl KQ2 of ConstrainHelper<ZB<0x7f0000,0xffffff>,8380417>{type LowT=ZB<0x7f0000,8380416>;type HighT=ZB<8380417,0xffffff>;}
impl KQ5 of ConstrainHelper<ZB<0x7fe000,0xffffff>,8380417>{type LowT=ZB<0x7fe000,8380416>;type HighT=ZB<8380417,0xffffff>;}
#[inline(always)]
fn sc2(c:C24,w:felt252,ref cons:felt252,ref bad:felt252){
match constrain::<C24,0x7f0000>(c){Ok(_)=>{},Err(h)=>{cons+=w;if let Err(_)=constrain::<ZB<0x7f0000,0xffffff>,8380417>(h){bad+=1;}}}
}
#[inline(always)]
fn sc5(c:C24,w:felt252,ref cons:felt252,ref bad:felt252){
match constrain::<C24,0x7fe000>(c){Ok(_)=>{},Err(h)=>{cons+=w;if let Err(_)=constrain::<ZB<0x7fe000,0xffffff>,8380417>(h){bad+=1;}}}
}
/// One state's fourteen straddlers: (sum of fired conservative flags as they appear in `bad`, number of real rejections).
#[inline(never)]
fn strad(x0:C24,x1:C24,x2:C24,x3:C24,x4:C24,x5:C24,x6:C24,y0:C24,y1:C24,y2:C24,y3:C24,y4:C24,y5:C24,y6:C24,w2:felt252,w5:felt252)->(felt252,felt252){
let mut cons:felt252=0;let mut bad:felt252=0;
sc2(x0,w2,ref cons,ref bad);sc2(x1,w2,ref cons,ref bad);sc2(x2,w2,ref cons,ref bad);sc2(x3,w2,ref cons,ref bad);sc2(x4,w2,ref cons,ref bad);sc2(x5,w2,ref cons,ref bad);sc2(x6,w2,ref cons,ref bad);
sc5(y0,w5,ref cons,ref bad);sc5(y1,w5,ref cons,ref bad);sc5(y2,w5,ref cons,ref bad);sc5(y3,w5,ref cons,ref bad);sc5(y4,w5,ref cons,ref bad);sc5(y5,w5,ref cons,ref bad);sc5(y6,w5,ref cons,ref bad);
(cons,bad)
}
#[inline(never)]
fn keep56(c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,c5:C24,c6:C24,c7:C24,c8:C24,c9:C24,c10:C24,c11:C24,c12:C24,c13:C24,c14:C24,c15:C24,c16:C24,c17:C24,c18:C24,c19:C24,c20:C24,c21:C24,c22:C24,c23:C24,c24:C24,c25:C24,c26:C24,c27:C24,c28:C24,c29:C24,c30:C24,c31:C24,c32:C24,c33:C24,c34:C24,c35:C24,c36:C24,c37:C24,c38:C24,c39:C24,c40:C24,c41:C24,c42:C24,c43:C24,c44:C24,c45:C24,c46:C24,c47:C24,c48:C24,c49:C24,c50:C24,c51:C24,c52:C24,c53:C24,c54:C24,c55:C24,ref a:Array<C24>){
keep(c0,ref a);
keep(c1,ref a);
keep(c2,ref a);
keep(c3,ref a);
keep(c4,ref a);
keep(c5,ref a);
keep(c6,ref a);
keep(c7,ref a);
keep(c8,ref a);
keep(c9,ref a);
keep(c10,ref a);
keep(c11,ref a);
keep(c12,ref a);
keep(c13,ref a);
keep(c14,ref a);
keep(c15,ref a);
keep(c16,ref a);
keep(c17,ref a);
keep(c18,ref a);
keep(c19,ref a);
keep(c20,ref a);
keep(c21,ref a);
keep(c22,ref a);
keep(c23,ref a);
keep(c24,ref a);
keep(c25,ref a);
keep(c26,ref a);
keep(c27,ref a);
keep(c28,ref a);
keep(c29,ref a);
keep(c30,ref a);
keep(c31,ref a);
keep(c32,ref a);
keep(c33,ref a);
keep(c34,ref a);
keep(c35,ref a);
keep(c36,ref a);
keep(c37,ref a);
keep(c38,ref a);
keep(c39,ref a);
keep(c40,ref a);
keep(c41,ref a);
keep(c42,ref a);
keep(c43,ref a);
keep(c44,ref a);
keep(c45,ref a);
keep(c46,ref a);
keep(c47,ref a);
keep(c48,ref a);
keep(c49,ref a);
keep(c50,ref a);
keep(c51,ref a);
keep(c52,ref a);
keep(c53,ref a);
keep(c54,ref a);
keep(c55,ref a);
}
/// Appends thirty-two accepted coefficients in their XOF order.
#[inline(always)]
fn append32(
ref a:Array<C24>,
c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,c5:C24,c6:C24,c7:C24,
c8:C24,c9:C24,c10:C24,c11:C24,c12:C24,c13:C24,c14:C24,c15:C24,
c16:C24,c17:C24,c18:C24,c19:C24,c20:C24,c21:C24,c22:C24,c23:C24,
c24:C24,c25:C24,c26:C24,c27:C24,c28:C24,c29:C24,c30:C24,c31:C24,
){
a.append(c0);a.append(c1);a.append(c2);a.append(c3);a.append(c4);a.append(c5);a.append(c6);a.append(c7);
a.append(c8);a.append(c9);a.append(c10);a.append(c11);a.append(c12);a.append(c13);a.append(c14);a.append(c15);
a.append(c16);a.append(c17);a.append(c18);a.append(c19);a.append(c20);a.append(c21);a.append(c22);a.append(c23);
a.append(c24);a.append(c25);a.append(c26);a.append(c27);a.append(c28);a.append(c29);a.append(c30);a.append(c31);
}
/// Appends forty accepted coefficients in their XOF order.
#[inline(always)]
fn append40(
ref a:Array<C24>,
c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,c5:C24,c6:C24,c7:C24,
c8:C24,c9:C24,c10:C24,c11:C24,c12:C24,c13:C24,c14:C24,c15:C24,
c16:C24,c17:C24,c18:C24,c19:C24,c20:C24,c21:C24,c22:C24,c23:C24,
c24:C24,c25:C24,c26:C24,c27:C24,c28:C24,c29:C24,c30:C24,c31:C24,
c32:C24,c33:C24,c34:C24,c35:C24,c36:C24,c37:C24,c38:C24,c39:C24,
){
a.append(c0);a.append(c1);a.append(c2);a.append(c3);a.append(c4);a.append(c5);a.append(c6);a.append(c7);
a.append(c8);a.append(c9);a.append(c10);a.append(c11);a.append(c12);a.append(c13);a.append(c14);a.append(c15);
a.append(c16);a.append(c17);a.append(c18);a.append(c19);a.append(c20);a.append(c21);a.append(c22);a.append(c23);
a.append(c24);a.append(c25);a.append(c26);a.append(c27);a.append(c28);a.append(c29);a.append(c30);a.append(c31);
a.append(c32);a.append(c33);a.append(c34);a.append(c35);a.append(c36);a.append(c37);a.append(c38);a.append(c39);
}
#[inline(always)]
fn append56(
ref a:Array<C24>,
c0:C24,c1:C24,c2:C24,c3:C24,c4:C24,c5:C24,c6:C24,c7:C24,
c8:C24,c9:C24,c10:C24,c11:C24,c12:C24,c13:C24,c14:C24,c15:C24,
c16:C24,c17:C24,c18:C24,c19:C24,c20:C24,c21:C24,c22:C24,c23:C24,
c24:C24,c25:C24,c26:C24,c27:C24,c28:C24,c29:C24,c30:C24,c31:C24,
c32:C24,c33:C24,c34:C24,c35:C24,c36:C24,c37:C24,c38:C24,c39:C24,
c40:C24,c41:C24,c42:C24,c43:C24,c44:C24,c45:C24,c46:C24,c47:C24,
c48:C24,c49:C24,c50:C24,c51:C24,c52:C24,c53:C24,c54:C24,c55:C24,
){
a.append(c0);a.append(c1);a.append(c2);a.append(c3);a.append(c4);a.append(c5);a.append(c6);a.append(c7);
a.append(c8);a.append(c9);a.append(c10);a.append(c11);a.append(c12);a.append(c13);a.append(c14);a.append(c15);
a.append(c16);a.append(c17);a.append(c18);a.append(c19);a.append(c20);a.append(c21);a.append(c22);a.append(c23);
a.append(c24);a.append(c25);a.append(c26);a.append(c27);a.append(c28);a.append(c29);a.append(c30);a.append(c31);
a.append(c32);a.append(c33);a.append(c34);a.append(c35);a.append(c36);a.append(c37);a.append(c38);a.append(c39);
a.append(c40);a.append(c41);a.append(c42);a.append(c43);a.append(c44);a.append(c45);a.append(c46);a.append(c47);
a.append(c48);a.append(c49);a.append(c50);a.append(c51);a.append(c52);a.append(c53);a.append(c54);a.append(c55);
}
#[inline(always)]
pub(crate)fn rej2(seed:[u128;25])->(Span<C24>,Span<C24>){
let mut st=keccak_f1600_x2c(seed);
let mut a:Array<C24>=array![];
let mut b:Array<C24>=array![];
let n64:NonZero<ZU<0x10000000000000000>>=N64;
let n24:NonZero<ZU<0x1000000>>=N24;
let n8:NonZero<ZU<0x100>>=N8;
let n16:NonZero<ZU<0x10000>>=N16;
let mk0:u128=MK0;let mk1:u128=MK1;let mk2:u128=MK2;let k0:u128=K0;let k1:u128=K1;let k2:u128=K2;let t0:u128=T0;let t1:u128=T1;let t2:u128=T2;let t5:u128=T5;let t3:u128=T3;
loop{
let[w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,w18,w19,w20,_,_,_,_]=rd(st);
let w0=w0&mk0;let w1=w1&mk1;let w2=w2&mk2;
let w3=w3&mk0;let w4=w4&mk1;let w5=w5&mk2;
let w6=w6&mk0;let w7=w7&mk1;let w8=w8&mk2;
let w9=w9&mk0;let w10=w10&mk1;let w11=w11&mk2;
let bad=wt(w0,k0,t0)+wt(w1,k1,t1)+wt(w2,k2,t2)+wt(w3,k0,t0)+wt(w4,k1,t1)+wt(w5,k2,t2)+wt(w6,k0,t0)+wt(w7,k1,t1)+wt(w8,k2,t2)+wt(w9,k0,t0)+wt(w10,k1,t1)+wt(w11,k2,t2);
let(x0,y0)=halves64(w0,n64);let(x1,y1)=halves64(w1,n64);let(x2,y2)=halves64(w2,n64);
let(x3,y3)=halves64(w3,n64);let(x4,y4)=halves64(w4,n64);let(x5,y5)=halves64(w5,n64);
let(x6,y6)=halves64(w6,n64);let(x7,y7)=halves64(w7,n64);let(x8,y8)=halves64(w8,n64);
let(x9,y9)=halves64(w9,n64);let(x10,y10)=halves64(w10,n64);let(x11,y11)=halves64(w11,n64);
let(a0,a1,a2,a3,a4,a5,a6,a7)=cand8(x0,x1,x2,n24,n8,n16);
let(a8,a9,a10,a11,a12,a13,a14,a15)=cand8(x3,x4,x5,n24,n8,n16);
let(a16,a17,a18,a19,a20,a21,a22,a23)=cand8(x6,x7,x8,n24,n8,n16);
let(a24,a25,a26,a27,a28,a29,a30,a31)=cand8(x9,x10,x11,n24,n8,n16);
let(b0,b1,b2,b3,b4,b5,b6,b7)=cand8(y0,y1,y2,n24,n8,n16);
let(b8,b9,b10,b11,b12,b13,b14,b15)=cand8(y3,y4,y5,n24,n8,n16);
let(b16,b17,b18,b19,b20,b21,b22,b23)=cand8(y6,y7,y8,n24,n8,n16);
let(b24,b25,b26,b27,b28,b29,b30,b31)=cand8(y9,y10,y11,n24,n8,n16);
if a.len()>=224&&b.len()>=224&&bad==0{
append32(ref a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31);
append32(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31);
return (a.span().slice(0,256),b.span().slice(0,256));
}
let w12=w12&mk0;let w13=w13&mk1;let w14=w14&mk2;
let(x12,y12)=halves64(w12,n64);let(x13,y13)=halves64(w13,n64);let(x14,y14)=halves64(w14,n64);
let(a32,a33,a34,a35,a36,a37,a38,a39)=cand8(x12,x13,x14,n24,n8,n16);
let(b32,b33,b34,b35,b36,b37,b38,b39)=cand8(y12,y13,y14,n24,n8,n16);
let bad=bad+wt(w12,k0,t0)+wt(w13,k1,t1)+wt(w14,k2,t2);
if a.len()>=216&&b.len()>=216&&bad==0{
append40(ref a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31,a32,a33,a34,a35,a36,a37,a38,a39);
append40(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39);
return (a.span().slice(0,256),b.span().slice(0,256));
}
let w15=w15&mk0;let w16=w16&mk1;let w17=w17&mk2;
let w18=w18&mk0;let w19=w19&mk1;let w20=w20&mk2;
let(x15,y15)=halves64(w15,n64);let(x16,y16)=halves64(w16,n64);let(x17,y17)=halves64(w17,n64);
let(x18,y18)=halves64(w18,n64);let(x19,y19)=halves64(w19,n64);let(x20,y20)=halves64(w20,n64);
let(a40,a41,a42,a43,a44,a45,a46,a47)=cand8(x15,x16,x17,n24,n8,n16);
let(a48,a49,a50,a51,a52,a53,a54,a55)=cand8(x18,x19,x20,n24,n8,n16);
let(b40,b41,b42,b43,b44,b45,b46,b47)=cand8(y15,y16,y17,n24,n8,n16);
let(b48,b49,b50,b51,b52,b53,b54,b55)=cand8(y18,y19,y20,n24,n8,n16);
let bad=bad+wt(w15,k0,t0)+wt(w16,k1,t1)+wt(w17,k2,t2)+wt(w18,k0,t0)+wt(w19,k1,t1)+wt(w20,k2,t2);
if bad==0{
append56(ref a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31,a32,a33,a34,a35,a36,a37,a38,a39,a40,a41,a42,a43,a44,a45,a46,a47,a48,a49,a50,a51,a52,a53,a54,a55);
append56(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55);
}else{
if ok56(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31,a32,a33,a34,a35,a36,a37,a38,a39,a40,a41,a42,a43,a44,a45,a46,a47,a48,a49,a50,a51,a52,a53,a54,a55){
append56(ref a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31,a32,a33,a34,a35,a36,a37,a38,a39,a40,a41,a42,a43,a44,a45,a46,a47,a48,a49,a50,a51,a52,a53,a54,a55);
}else{
keep56(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31,a32,a33,a34,a35,a36,a37,a38,a39,a40,a41,a42,a43,a44,a45,a46,a47,a48,a49,a50,a51,a52,a53,a54,a55,ref a);
}
if ok56(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55){
append56(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55);
}else{
keep56(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55,ref b);
}
}
if a.len()>=256&&b.len()>=256{
break;
}
st=keccak_f1600_x2c(st);
}
(a.span().slice(0,256),b.span().slice(0,256))
}
#[inline(never)]
fn read_o(st:@[u128;25],ref b:Array<C24>,n64:NonZero<ZU<0x10000000000000000>>,n24:NonZero<ZU<0x1000000>>,n8:NonZero<ZU<0x100>>,n16:NonZero<ZU<0x10000>>,mk0:u128,mk1:u128,mk2:u128,k0h:u128,k1h:u128,k2h:u128,t0h:u128,t1h:u128,t2h:u128,t5:u128,t3:u128,all:crate::k2::AllW){
core::gas::withdraw_gas().unwrap();
read_second(st,ref b,n64,n24,n8,n16,mk0,mk1,mk2,k0h,k1h,k2h,t0h,t1h,t2h,t5,t3,all);
}
#[inline(always)]
fn read_second(st:@[u128;25],ref b:Array<C24>,n64:NonZero<ZU<0x10000000000000000>>,n24:NonZero<ZU<0x1000000>>,n8:NonZero<ZU<0x100>>,n16:NonZero<ZU<0x10000>>,mk0:u128,mk1:u128,mk2:u128,k0h:u128,k1h:u128,k2h:u128,t0h:u128,t1h:u128,t2h:u128,t5:u128,t3:u128,all:crate::k2::AllW){
let[w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12,w13,w14,w15,w16,w17,w18,w19,w20,_,_,_,_]=crate::k2::rda(*st,all);
let w0=w0&mk0;let w1=w1&mk1;let w2=w2&mk2;
let w3=w3&mk0;let w4=w4&mk1;let w5=w5&mk2;
let w6=w6&mk0;let w7=w7&mk1;let w8=w8&mk2;
let w9=w9&mk0;let w10=w10&mk1;let w11=w11&mk2;
let bad=wt(w0,k0h,t0h)+wt(w1,k1h,t1h)+wt(w2,k2h,t2h)+wt(w3,k0h,t0h)+wt(w4,k1h,t1h)+wt(w5,k2h,t2h)+wt(w6,k0h,t0h)+wt(w7,k1h,t1h)+wt(w8,k2h,t2h)+wt(w9,k0h,t0h)+wt(w10,k1h,t1h)+wt(w11,k2h,t2h);
let(_,y0)=halves64(w0,n64);let(_,y1)=halves64(w1,n64);let(_,y2)=halves64(w2,n64);
let(_,y3)=halves64(w3,n64);let(_,y4)=halves64(w4,n64);let(_,y5)=halves64(w5,n64);
let(_,y6)=halves64(w6,n64);let(_,y7)=halves64(w7,n64);let(_,y8)=halves64(w8,n64);
let(_,y9)=halves64(w9,n64);let(_,y10)=halves64(w10,n64);let(_,y11)=halves64(w11,n64);
let(b0,b1,b2,b3,b4,b5,b6,b7)=cand8(y0,y1,y2,n24,n8,n16);
let(b8,b9,b10,b11,b12,b13,b14,b15)=cand8(y3,y4,y5,n24,n8,n16);
let(b16,b17,b18,b19,b20,b21,b22,b23)=cand8(y6,y7,y8,n24,n8,n16);
let(b24,b25,b26,b27,b28,b29,b30,b31)=cand8(y9,y10,y11,n24,n8,n16);
if b.len()>=224&&bad==0{
append32(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31);
return;
}
let w12=w12&mk0;let w13=w13&mk1;let w14=w14&mk2;
let(_,y12)=halves64(w12,n64);let(_,y13)=halves64(w13,n64);let(_,y14)=halves64(w14,n64);
let(b32,b33,b34,b35,b36,b37,b38,b39)=cand8(y12,y13,y14,n24,n8,n16);
let bad=bad+wt(w12,k0h,t0h)+wt(w13,k1h,t1h)+wt(w14,k2h,t2h);
if b.len()>=216&&bad==0{
append40(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39);
return;
}
let w15=w15&mk0;let w16=w16&mk1;let w17=w17&mk2;
let w18=w18&mk0;let w19=w19&mk1;let w20=w20&mk2;
let(_,y15)=halves64(w15,n64);let(_,y16)=halves64(w16,n64);let(_,y17)=halves64(w17,n64);
let(_,y18)=halves64(w18,n64);let(_,y19)=halves64(w19,n64);let(_,y20)=halves64(w20,n64);
let(b40,b41,b42,b43,b44,b45,b46,b47)=cand8(y15,y16,y17,n24,n8,n16);
let(b48,b49,b50,b51,b52,b53,b54,b55)=cand8(y18,y19,y20,n24,n8,n16);
let bad=bad+wt(w15,k0h,t0h)+wt(w16,k1h,t1h)+wt(w17,k2h,t2h)+wt(w18,k0h,t0h)+wt(w19,k1h,t1h)+wt(w20,k2h,t2h);
if bad==0{
append56(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55);
}else{
let(cb,eb)=strad(b2,b10,b18,b26,b34,b42,b50,b5,b13,b21,b29,b37,b45,b53,0x800000000000000000,0x80000000000000000000);
if bad-cb==0&&eb==0{
append56(ref b,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55);
}else{
keep56(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31,b32,b33,b34,b35,b36,b37,b38,b39,b40,b41,b42,b43,b44,b45,b46,b47,b48,b49,b50,b51,b52,b53,b54,b55,ref b);
}
}
}

fn rej_rest(st:[u128;25],ref b:Array<C24>){
let mut st=st;
let n64:NonZero<ZU<0x10000000000000000>>=N64;
let n24:NonZero<ZU<0x1000000>>=N24;
let n8:NonZero<ZU<0x100>>=N8;
let n16:NonZero<ZU<0x10000>>=N16;
while b.len()<256{
st=keccak_f1600_x2c(st);
read_o(@st,ref b,n64,n24,n8,n16,MK0,MK1,MK2,K0H,K1H,K2H,T0H,T1H,T2H,T5,T3,crate::k2::ALLW);
}
}
impl SP2 of ZD<u128,ZU<2>>{type DivT=ZB<0,0x7fffffffffffffffffffffffffffffff>;type RemT=ZB<0,1>;}
const N2:NonZero<ZU<2>>=2;
/// r*(2^64+1) for r<2^64 (both halves of a two-state lane); panics iff the product >= 2^128 (as the old checked mul).
#[inline(always)]
fn dup64(r:u128)->u128{
let v:felt252=r.into()*0x10000000000000001;
v.try_into().unwrap()
}
#[inline(always)]
pub(crate)fn seed2(q0:u128,q1:u128,q2:u128,q3:u128,p:u128)->[u128;25]{
let(r,s)=zq::div_rem(p,N2);
let l4:felt252=(zu::<_,felt252>(r)*0x100+zu::<_,felt252>(s)*2+0x1f0000)*0x10000000000000001+0x10000000000000000;
[
q0,q1,q2,q3,l4.try_into().unwrap(),0,0,0,0xffffffffffffffffffffffffffffffff,0,
0,0,0,0,0xffffffffffffffffffffffffffffffff,0,0xffffffffffffffffffffffffffffffff,0,0,0,0x80000000000000008000000000000000,0,0xffffffffffffffffffffffffffffffff,0,0,
]
}
pub(crate)fn expand_a_from(r0:u128,r1:u128,r2:u128,r3:u128,first:u128,ref out:Array<Span<C24>>){
let q0=dup64(r0);let q1=dup64(r1);let q2=dup64(r2);let q3=dup64(r3);
let mut p=first;
while p !=8{
let(a,b)=rej2(seed2(q0,q1,q2,q3,p));
out.append(a);
out.append(b);
p+=1;
}
}
#[inline(always)]
fn blk(mut st:[u128;25],ref b:Array<C24>,ref src:Span<U64>,ref t:u32,e:u32)->[u128;25]{
let n64:NonZero<ZU<0x10000000000000000>>=N64;
let n24:NonZero<ZU<0x1000000>>=N24;
let n8:NonZero<ZU<0x100>>=N8;
let n16:NonZero<ZU<0x10000>>=N16;
let mk0:u128=MK0;let mk1:u128=MK1;let mk2:u128=MK2;let k0h:u128=K0H;let k1h:u128=K1H;let k2h:u128=K2H;let t0h:u128=T0H;let t1h:u128=T1H;let t2h:u128=T2H;let t5:u128=T5;let t3:u128=T3;let all=crate::k2::ALLW;
while t!=e{
st=keccak_f1600_x2c(st);
read_second(@st,ref b,n64,n24,n8,n16,mk0,mk1,mk2,k0h,k1h,k2h,t0h,t1h,t2h,t5,t3,all);
st=absorb17(st,ref src);
t+=1;
}
st
}
/// x+y*2^64 for 64-bit halves; panics iff the value >= 2^128 (as the old checked u128 `x+y*HI`).
#[inline(always)]
fn lpk(x:u128,y:u128)->u128{
let v:felt252=x.into()+y.into()*0x10000000000000000;
v.try_into().unwrap()
}
/// k*(2^64+1) = k+k*2^64; panics iff the value >= 2^128.
#[inline(always)]
fn ldup(k:u128)->u128{
let v:felt252=k.into()*0x10000000000000001;
v.try_into().unwrap()
}
pub(crate)fn tr_a01(lanes:Span<U64>)->(Array<u128>,Span<C24>,Span<C24>){
let mut src=lanes;
let[k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,k10,k11,k12,k13,k14,k15,k16]=(*src.multi_pop_front::<17>().unwrap()).unbox();
let(k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,k10,k11,k12,k13,k14,k15,k16):(u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128,u128)=(zu(k0),zu(k1),zu(k2),zu(k3),zu(k4),zu(k5),zu(k6),zu(k7),zu(k8),zu(k9),zu(k10),zu(k11),zu(k12),zu(k13),zu(k14),zu(k15),zu(k16));
let mut st=[ldup(k0),ldup(k1),ldup(k2),ldup(k3),k4+0x1f00000000000000000000,k5,k6,k7,nt(k8),k9,k10,k11,k12,k13,nt(k14),k15,nt(k16),0,0,0,0x80000000000000000000000000000000,0,0xffffffffffffffffffffffffffffffff,0,0];
let n64:NonZero<ZU<0x10000000000000000>>=N64;
let n24:NonZero<ZU<0x1000000>>=N24;
let n8:NonZero<ZU<0x100>>=N8;
let n16:NonZero<ZU<0x10000>>=N16;
let mut b:Array<C24>=array![];
let mut t:u32=0;
st=blk(st,ref b,ref src,ref t,5);
if b.len()<256{
rej_rest(st,ref b);
}
let a0=b.span().slice(0,256);
st=restart2(st,k0,k1,k2,k3);
let mut b:Array<C24>=array![];
st=blk(st,ref b,ref src,ref t,8);
st=keccak_f1600_x2c(st);
read_o(@st,ref b,n64,n24,n8,n16,MK0,MK1,MK2,K0H,K1H,K2H,T0H,T1H,T2H,T5,T3,crate::k2::ALLW);
st=keccak_f1600_x2c(absorb_last(st,ref src));
read_o(@st,ref b,n64,n24,n8,n16,MK0,MK1,MK2,K0H,K1H,K2H,T0H,T1H,T2H,T5,T3,crate::k2::ALLW);
if b.len()<256{
rej_rest(st,ref b);
}
let[q0,q1,q2,q3,q4,q5,q6,q7,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_]=st;
let mut tr:Array<u128>=array![];
let(l0,_)=halves(q0);tr.append(l0);
let(l1,_)=halves(q1);tr.append(l1);
let(l2,_)=halves(q2);tr.append(l2);
let(l3,_)=halves(q3);tr.append(l3);
let(l4,_)=halves(q4);tr.append(l4);
let(l5,_)=halves(q5);tr.append(l5);
let(l6,_)=halves(q6);tr.append(l6);
let(l7,_)=halves(q7);tr.append(l7);
(tr,a0,b.span().slice(0,256))
}
#[inline(always)]
fn restart2(st:[u128;25],r0:u128,r1:u128,r2:u128,r3:u128)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=st;
let(x0,_)=halves(a0);let(x1,_)=halves(a1);let(x2,_)=halves(a2);let(x3,_)=halves(a3);let(x4,_)=halves(a4);let(x5,_)=halves(a5);let(x6,_)=halves(a6);let(x7,_)=halves(a7);let(x8,_)=halves(a8);let(x9,_)=halves(a9);let(x10,_)=halves(a10);let(x11,_)=halves(a11);let(x12,_)=halves(a12);let(x13,_)=halves(a13);let(x14,_)=halves(a14);let(x15,_)=halves(a15);let(x16,_)=halves(a16);let(x17,_)=halves(a17);let(x18,_)=halves(a18);let(x19,_)=halves(a19);let(x20,_)=halves(a20);let(x21,_)=halves(a21);let(x22,_)=halves(a22);let(x23,_)=halves(a23);let(x24,_)=halves(a24);
[lpk(x0,r0),lpk(x1,r1),lpk(x2,r2),lpk(x3,r3),x4+0x1f00010000000000000000,x5,x6,x7,x8+0xffffffffffffffff0000000000000000,x9,x10,x11,x12,x13,x14+0xffffffffffffffff0000000000000000,x15,x16+0xffffffffffffffff0000000000000000,x17,x18,x19,x20+0x80000000000000000000000000000000,x21,x22+0xffffffffffffffff0000000000000000,x23,x24]
}
#[inline(always)]
fn absorb17(st:[u128;25],ref src:Span<U64>)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=st;
let[k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,k10,k11,k12,k13,k14,k15,k16]=(*src.multi_pop_front::<17>().unwrap()).unbox();
[a0^zu(k0),a1^zu(k1),a2^zu(k2),a3^zu(k3),a4^zu(k4),a5^zu(k5),a6^zu(k6),a7^zu(k7),a8^zu(k8),a9^zu(k9),a10^zu(k10),a11^zu(k11),a12^zu(k12),a13^zu(k13),a14^zu(k14),a15^zu(k15),a16^zu(k16),a17,a18,a19,a20,a21,a22,a23,a24]
}
#[inline(always)]
fn absorb_last(st:[u128;25],ref src:Span<U64>)->[u128;25]{
let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24]=st;
let[k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,k10]=(*src.multi_pop_front::<11>().unwrap()).unbox();
[a0^zu(k0),a1^zu(k1),a2^zu(k2),a3^zu(k3),a4^zu(k4),a5^zu(k5),a6^zu(k6),a7^zu(k7),a8^zu(k8),a9^zu(k9),a10^zu(k10),a11^0x1f,a12,a13,a14,a15,a16^0x8000000000000000,a17,a18,a19,a20,a21,a22,a23,a24]
}
pub(crate)fn mu_ball(tr:Span<u128>,m:[u128;5],c:[u128;4])->(Array<u64>,Array<u32>){
let mut tr=tr;
let[t0,t1,t2,t3,t4,t5,t6,t7]=(*tr.multi_pop_front::<8>().unwrap()).unbox();
let[m8,m9,m10,m11,m12]=m;
let[c0,c1,c2,c3]=c;
let st=keccak_f1600_x2(
[
lpk(t0,c0),lpk(t1,c1),lpk(t2,c2),lpk(t3,c3),t4+0x1f0000000000000000,t5,t6,t7,m8,
m9,m10,m11,m12,0,0,0,0x80000000000000008000000000000000,0,0,0,0,0,0,0,0,
],
);
let[q0,q1,q2,q3,q4,q5,q6,q7,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_]=st;
let mut mu:Array<u64>=array![];
let(_,l0)=zq::div_rem(q0,N64);
mu.append(zu(l0));
let(_,l1)=zq::div_rem(q1,N64);
mu.append(zu(l1));
let(_,l2)=zq::div_rem(q2,N64);
mu.append(zu(l2));
let(_,l3)=zq::div_rem(q3,N64);
mu.append(zu(l3));
let(_,l4)=zq::div_rem(q4,N64);
mu.append(zu(l4));
let(_,l5)=zq::div_rem(q5,N64);
mu.append(zu(l5));
let(_,l6)=zq::div_rem(q6,N64);
mu.append(zu(l6));
let(_,l7)=zq::div_rem(q7,N64);
mu.append(zu(l7));
(mu,crate::sa0::ball_offsets(st))
}
// qalias
