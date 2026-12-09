const GAMMA1:u32=131072;
const GAMMA2:u32=95232;
const W1_MOD:u32=44;
const OMEGA:u32=80;
const TWO_POW_D:u32=8192;
use corelib_imports::bounded_int::{AddHelper,BoundedInt as ZB,DivRemHelper as ZD,MulHelper,UnitInt as ZU,bounded_int as zq,upcast as zu,downcast};
use core::internal::bounded_int::{ConstrainHelper,constrain};
impl P4 of ZD<u8,ZU<4>>{type DivT=ZB<0,63>;type RemT=ZB<0,3>;}
impl P16 of ZD<u8,ZU<16>>{type DivT=ZB<0,15>;type RemT=ZB<0,15>;}
impl P64 of ZD<u8,ZU<64>>{type DivT=ZB<0,3>;type RemT=ZB<0,63>;}
const N4:NonZero<ZU<4>>=4;
const N16:NonZero<ZU<16>>=16;
const N64:NonZero<ZU<64>>=64;
type Y=ZB<0,261986>;
impl CY of ConstrainHelper<Y,130994>{type LowT=ZB<0,130993>;type HighT=ZB<130994,261986>;}
#[inline(always)]
fn f(x:u8)->felt252{
x.into()
}
pub fn t1_scaled_by(bytes:Span<u8>,sc:felt252,ref out:Array<felt252>){
let mut b=bytes;
while let Some(g)=b.multi_pop_front::<5>(){
let[b0,b1,b2,b3,b4]=(*g).unbox();
let(b1h,b1l)=zq::div_rem(b1,N4);
let(b2h,b2l)=zq::div_rem(b2,N16);
let(b3h,b3l)=zq::div_rem(b3,N64);
let b0:felt252=b0.into();
let b4:felt252=b4.into();
out.append((b0+256*zu::<_,felt252>(b1l))*sc);
out.append((zu::<_,felt252>(b1h)+64*zu::<_,felt252>(b2l))*sc);
out.append((zu::<_,felt252>(b2h)+16*zu::<_,felt252>(b3l))*sc);
out.append((zu::<_,felt252>(b3h)+4*b4)*sc);
}
}
#[inline(always)]
fn zc(x:felt252,ref out:Array<felt252>)->bool{
match downcast::<felt252,Y>(x-79){
Some(y)=>{
match constrain::<Y,130994>(y){
Ok(lo)=>out.append(130993-zu::<_,felt252>(lo)),
Err(hi)=>out.append(8380417+130993-zu::<_,felt252>(hi)),
}
true
},
None=>false,
}
}
pub fn z_unpack(bytes:Span<u8>)->Option<Array<felt252>>{
let mut out:Array<felt252>=array![];
let mut b=bytes;
while let Some(g)=b.multi_pop_front::<9>(){
let[b0,b1,b2,b3,b4,b5,b6,b7,b8]=(*g).unbox();
let(b2h,b2l)=zq::div_rem(b2,N4);
let(b4h,b4l)=zq::div_rem(b4,N16);
let(b6h,b6l)=zq::div_rem(b6,N64);
let x0=f(b0)+256*f(b1)+65536*zu::<_,felt252>(b2l);
let x1=zu::<_,felt252>(b2h)+64*f(b3)+16384*zu::<_,felt252>(b4l);
let x2=zu::<_,felt252>(b4h)+16*f(b5)+4096*zu::<_,felt252>(b6l);
let x3=zu::<_,felt252>(b6h)+4*f(b7)+1024*f(b8);
if !(zc(x0,ref out)&&zc(x1,ref out)&&zc(x2,ref out)&&zc(x3,ref out)){
return None;
}
}
Some(out)
}
pub fn hint_valid(y:Span<u8>)->bool{
let mut y=y;
let[p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16,p17,p18,p19,p20,p21,p22,p23,p24,p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37,p38,p39,p40,p41,p42,p43,p44,p45,p46,p47,p48,p49,p50,p51,p52,p53,p54,p55,p56,p57,p58,p59,p60,p61,p62,p63,p64,p65,p66,p67,p68,p69,p70,p71,p72,p73,p74,p75,p76,p77,p78,p79,e0,e1,e2,e3]=(*y.multi_pop_front::<84>().unwrap()).unbox();
let e0:u32=e0.into();let e1:u32=e1.into();let e2:u32=e2.into();let n:u32=e3.into();
if e0>e1||e1>e2||e2>n||n>80||(n==0&&p0!=0){
return false;
}
let d0:u128=((f(p1)+255-f(p0))+(f(p2)+255-f(p1))*512+(f(p3)+255-f(p2))*262144+(f(p4)+255-f(p3))*134217728+(f(p5)+255-f(p4))*68719476736+(f(p6)+255-f(p5))*35184372088832+(f(p7)+255-f(p6))*18014398509481984+(f(p8)+255-f(p7))*9223372036854775808+(f(p9)+255-f(p8))*4722366482869645213696+(f(p10)+255-f(p9))*2417851639229258349412352+(f(p11)+255-f(p10))*1237940039285380274899124224+(f(p12)+255-f(p11))*633825300114114700748351602688+(f(p13)+255-f(p12))*324518553658426726783156020576256+(f(p14)+255-f(p13))*166153499473114484112975882535043072).try_into().unwrap();
let r0:u128=(f(p1)+f(p2)*512+f(p3)*262144+f(p4)*134217728+f(p5)*68719476736+f(p6)*35184372088832+f(p7)*18014398509481984+f(p8)*9223372036854775808+f(p9)*4722366482869645213696+f(p10)*2417851639229258349412352+f(p11)*1237940039285380274899124224+f(p12)*633825300114114700748351602688+f(p13)*324518553658426726783156020576256+f(p14)*166153499473114484112975882535043072).try_into().unwrap();
let d1:u128=((f(p15)+255-f(p14))+(f(p16)+255-f(p15))*512+(f(p17)+255-f(p16))*262144+(f(p18)+255-f(p17))*134217728+(f(p19)+255-f(p18))*68719476736+(f(p20)+255-f(p19))*35184372088832+(f(p21)+255-f(p20))*18014398509481984+(f(p22)+255-f(p21))*9223372036854775808+(f(p23)+255-f(p22))*4722366482869645213696+(f(p24)+255-f(p23))*2417851639229258349412352+(f(p25)+255-f(p24))*1237940039285380274899124224+(f(p26)+255-f(p25))*633825300114114700748351602688+(f(p27)+255-f(p26))*324518553658426726783156020576256+(f(p28)+255-f(p27))*166153499473114484112975882535043072).try_into().unwrap();
let r1:u128=(f(p15)+f(p16)*512+f(p17)*262144+f(p18)*134217728+f(p19)*68719476736+f(p20)*35184372088832+f(p21)*18014398509481984+f(p22)*9223372036854775808+f(p23)*4722366482869645213696+f(p24)*2417851639229258349412352+f(p25)*1237940039285380274899124224+f(p26)*633825300114114700748351602688+f(p27)*324518553658426726783156020576256+f(p28)*166153499473114484112975882535043072).try_into().unwrap();
let d2:u128=((f(p29)+255-f(p28))+(f(p30)+255-f(p29))*512+(f(p31)+255-f(p30))*262144+(f(p32)+255-f(p31))*134217728+(f(p33)+255-f(p32))*68719476736+(f(p34)+255-f(p33))*35184372088832+(f(p35)+255-f(p34))*18014398509481984+(f(p36)+255-f(p35))*9223372036854775808+(f(p37)+255-f(p36))*4722366482869645213696+(f(p38)+255-f(p37))*2417851639229258349412352+(f(p39)+255-f(p38))*1237940039285380274899124224+(f(p40)+255-f(p39))*633825300114114700748351602688+(f(p41)+255-f(p40))*324518553658426726783156020576256+(f(p42)+255-f(p41))*166153499473114484112975882535043072).try_into().unwrap();
let r2:u128=(f(p29)+f(p30)*512+f(p31)*262144+f(p32)*134217728+f(p33)*68719476736+f(p34)*35184372088832+f(p35)*18014398509481984+f(p36)*9223372036854775808+f(p37)*4722366482869645213696+f(p38)*2417851639229258349412352+f(p39)*1237940039285380274899124224+f(p40)*633825300114114700748351602688+f(p41)*324518553658426726783156020576256+f(p42)*166153499473114484112975882535043072).try_into().unwrap();
let d3:u128=((f(p43)+255-f(p42))+(f(p44)+255-f(p43))*512+(f(p45)+255-f(p44))*262144+(f(p46)+255-f(p45))*134217728+(f(p47)+255-f(p46))*68719476736+(f(p48)+255-f(p47))*35184372088832+(f(p49)+255-f(p48))*18014398509481984+(f(p50)+255-f(p49))*9223372036854775808+(f(p51)+255-f(p50))*4722366482869645213696+(f(p52)+255-f(p51))*2417851639229258349412352+(f(p53)+255-f(p52))*1237940039285380274899124224+(f(p54)+255-f(p53))*633825300114114700748351602688+(f(p55)+255-f(p54))*324518553658426726783156020576256+(f(p56)+255-f(p55))*166153499473114484112975882535043072).try_into().unwrap();
let r3:u128=(f(p43)+f(p44)*512+f(p45)*262144+f(p46)*134217728+f(p47)*68719476736+f(p48)*35184372088832+f(p49)*18014398509481984+f(p50)*9223372036854775808+f(p51)*4722366482869645213696+f(p52)*2417851639229258349412352+f(p53)*1237940039285380274899124224+f(p54)*633825300114114700748351602688+f(p55)*324518553658426726783156020576256+f(p56)*166153499473114484112975882535043072).try_into().unwrap();
let d4:u128=((f(p57)+255-f(p56))+(f(p58)+255-f(p57))*512+(f(p59)+255-f(p58))*262144+(f(p60)+255-f(p59))*134217728+(f(p61)+255-f(p60))*68719476736+(f(p62)+255-f(p61))*35184372088832+(f(p63)+255-f(p62))*18014398509481984+(f(p64)+255-f(p63))*9223372036854775808+(f(p65)+255-f(p64))*4722366482869645213696+(f(p66)+255-f(p65))*2417851639229258349412352+(f(p67)+255-f(p66))*1237940039285380274899124224+(f(p68)+255-f(p67))*633825300114114700748351602688+(f(p69)+255-f(p68))*324518553658426726783156020576256+(f(p70)+255-f(p69))*166153499473114484112975882535043072).try_into().unwrap();
let r4:u128=(f(p57)+f(p58)*512+f(p59)*262144+f(p60)*134217728+f(p61)*68719476736+f(p62)*35184372088832+f(p63)*18014398509481984+f(p64)*9223372036854775808+f(p65)*4722366482869645213696+f(p66)*2417851639229258349412352+f(p67)*1237940039285380274899124224+f(p68)*633825300114114700748351602688+f(p69)*324518553658426726783156020576256+f(p70)*166153499473114484112975882535043072).try_into().unwrap();
let d5:u128=((f(p71)+255-f(p70))+(f(p72)+255-f(p71))*512+(f(p73)+255-f(p72))*262144+(f(p74)+255-f(p73))*134217728+(f(p75)+255-f(p74))*68719476736+(f(p76)+255-f(p75))*35184372088832+(f(p77)+255-f(p76))*18014398509481984+(f(p78)+255-f(p77))*9223372036854775808+(f(p79)+255-f(p78))*4722366482869645213696).try_into().unwrap();
let r5:u128=(f(p71)+f(p72)*512+f(p73)*262144+f(p74)*134217728+f(p75)*68719476736+f(p76)*35184372088832+f(p77)*18014398509481984+f(p78)*9223372036854775808+f(p79)*4722366482869645213696).try_into().unwrap();
let pw=POW9.span();
let mut ok:felt252=0;
let mut bad:u128=0;
let c0:u32=if n<=1{0}else if n>=15{14}else{n-1};
let pre0:u128=*pw.at(c0)-1;
let req0:felt252=(pre0&T8).into();
let tail0:u128=r0&(LANES14-pre0);
bad=bad+tail0;
let c1:u32=if n<=15{0}else if n>=29{14}else{n-15};
let pre1:u128=*pw.at(c1)-1;
let req1:felt252=(pre1&T8).into();
let tail1:u128=r1&(LANES14-pre1);
bad=bad+tail1;
let c2:u32=if n<=29{0}else if n>=43{14}else{n-29};
let pre2:u128=*pw.at(c2)-1;
let req2:felt252=(pre2&T8).into();
let tail2:u128=r2&(LANES14-pre2);
bad=bad+tail2;
let c3:u32=if n<=43{0}else if n>=57{14}else{n-43};
let pre3:u128=*pw.at(c3)-1;
let req3:felt252=(pre3&T8).into();
let tail3:u128=r3&(LANES14-pre3);
bad=bad+tail3;
let c4:u32=if n<=57{0}else if n>=71{14}else{n-57};
let pre4:u128=*pw.at(c4)-1;
let req4:felt252=(pre4&T8).into();
let tail4:u128=r4&(LANES14-pre4);
bad=bad+tail4;
let c5:u32=if n<=71{0}else if n>=80{9}else{n-71};
let pre5:u128=*pw.at(c5)-1;
let req5:felt252=(pre5&T8).into();
let tail5:u128=r5&(LANES9-pre5);
bad=bad+tail5;
let mut req0:felt252=req0;let mut req1:felt252=req1;let mut req2:felt252=req2;let mut req3:felt252=req3;let mut req4:felt252=req4;let mut req5:felt252=req5;
if e0>=1&&e0<n{
let(w,m)=DivRem::div_rem(e0-1,14_u32.try_into().unwrap());
let bit:felt252=(*pw.at(m)).into()*256;
if w==0{req0-=bit;}else if w==1{req1-=bit;}else if w==2{req2-=bit;}else if w==3{req3-=bit;}else if w==4{req4-=bit;}else{req5-=bit;}
}
if e1>=1&&e1<n&&e1!=e0{
let(w,m)=DivRem::div_rem(e1-1,14_u32.try_into().unwrap());
let bit:felt252=(*pw.at(m)).into()*256;
if w==0{req0-=bit;}else if w==1{req1-=bit;}else if w==2{req2-=bit;}else if w==3{req3-=bit;}else if w==4{req4-=bit;}else{req5-=bit;}
}
if e2>=1&&e2<n&&e2!=e1{
let(w,m)=DivRem::div_rem(e2-1,14_u32.try_into().unwrap());
let bit:felt252=(*pw.at(m)).into()*256;
if w==0{req0-=bit;}else if w==1{req1-=bit;}else if w==2{req2-=bit;}else if w==3{req3-=bit;}else if w==4{req4-=bit;}else{req5-=bit;}
}
let m0:u128=req0.try_into().unwrap();
ok=ok+(req0-(d0&m0).into());
let m1:u128=req1.try_into().unwrap();
ok=ok+(req1-(d1&m1).into());
let m2:u128=req2.try_into().unwrap();
ok=ok+(req2-(d2&m2).into());
let m3:u128=req3.try_into().unwrap();
ok=ok+(req3-(d3&m3).into());
let m4:u128=req4.try_into().unwrap();
ok=ok+(req4-(d4&m4).into());
let m5:u128=req5.try_into().unwrap();
ok=ok+(req5-(d5&m5).into());
ok==0&&bad==0
}
const POW9:[u128;15]=[1,512,262144,134217728,68719476736,35184372088832,18014398509481984,9223372036854775808,4722366482869645213696,2417851639229258349412352,1237940039285380274899124224,633825300114114700748351602688,324518553658426726783156020576256,166153499473114484112975882535043072,85070591730234615865843651857942052864];
const T8:u128=42618535191663525756665312868166664448;
const LANES14:u128=85070591730234615865843651857942052863;
const LANES9:u128=2417851639229258349412351;
pub fn hint_bytes(sig:Span<felt252>)->Option<Array<u8>>{
let mut out:Array<u8>=array![];
let n8:NonZero<ZU<0x100>>=0x100;
let x:u256=(*sig.at(75)).into();
let(a,_)=zq::div_rem(x.low,N88);
let(a,b)=tdiv::<_,_,4294967295,255>(a,n8);out.append(zu(b));
let(a,b)=tdiv::<_,_,16777215,255>(a,n8);out.append(zu(b));
let(a,b)=tdiv::<_,_,65535,255>(a,n8);out.append(zu(b));
let(a,b)=tdiv::<_,_,255,255>(a,n8);out.append(zu(b));
out.append(zu(a));
if !hi15(x.high,n8,ref out){return None;}
let x:u256=(*sig.at(76)).into();
if !lo16(x.low,n8,ref out)||!hi15(x.high,n8,ref out){return None;}
let x:u256=(*sig.at(77)).into();
if !lo16(x.low,n8,ref out)||!hi15(x.high,n8,ref out){return None;}
let x:u256=(*sig.at(78)).into();
if x.high !=0{return None;}
let(q,b)=tdiv::<_,_,1329227995784915872903807060280344575,255>(x.low,n8);out.append(zu(b));
match constrain::<ZB<0,1329227995784915872903807060280344575>,0x100>(q){Ok(b)=>{out.append(zu(b));},Err(_)=>{return None;}}
Some(out)
}
const N88:NonZero<ZU<0x10000000000000000000000>>=0x10000000000000000000000;
impl D88 of ZD<u128,ZU<0x10000000000000000000000>>{type DivT=ZB<0,0xffffffffff>;type RemT=ZB<0,0xffffffffffffffffffffff>;}
impl CB of ConstrainHelper<ZB<0,1329227995784915872903807060280344575>,0x100>{type LowT=ZB<0,0xff>;type HighT=ZB<0x100,1329227995784915872903807060280344575>;}
#[inline(never)]
fn lo16(v:u128,n8:NonZero<ZU<0x100>>,ref out:Array<u8>)->bool{
let(v,b)=tdiv::<_,_,1329227995784915872903807060280344575,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,5192296858534827628530496329220095,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,20282409603651670423947251286015,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,79228162514264337593543950335,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,309485009821345068724781055,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,1208925819614629174706175,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,4722366482869645213695,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,18446744073709551615,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,72057594037927935,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,281474976710655,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,1099511627775,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,4294967295,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,16777215,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,65535,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,255,255>(v,n8);out.append(zu(b));
out.append(zu(v));
true
}
#[inline(never)]
fn hi15(v:u128,n8:NonZero<ZU<0x100>>,ref out:Array<u8>)->bool{
let(v,b)=tdiv::<_,_,1329227995784915872903807060280344575,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,5192296858534827628530496329220095,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,20282409603651670423947251286015,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,79228162514264337593543950335,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,309485009821345068724781055,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,1208925819614629174706175,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,4722366482869645213695,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,18446744073709551615,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,72057594037927935,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,281474976710655,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,1099511627775,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,4294967295,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,16777215,255>(v,n8);out.append(zu(b));
let(v,b)=tdiv::<_,_,65535,255>(v,n8);out.append(zu(b));
let(rest,b)=tdiv::<_,_,255,255>(v,n8);out.append(zu(b));
zu::<_,felt252>(rest)==0
}
impl HG of ZD<crate::nttu::Residue,ZU<190464>>{type DivT=ZB<0,44>;type RemT=ZB<0,190463>;}
const N2G:NonZero<ZU<190464>>=190464;
#[inline(always)]
fn hq(u:crate::nttu::Residue,n2g:NonZero<ZU<190464>>)->felt252{
let(quotient,_)=zq::div_rem(u,n2g);
zu(quotient)
}
#[inline(always)]
fn hb(u:crate::nttu::Residue,n2g:NonZero<ZU<190464>>)->felt252{
let q=hq(u,n2g);
if q==44{
0
}else{
q
}
}
impl D18 of ZD<u128,ZU<0x40000>>{
type DivT=ZB<0,0x3fffffffffffffffffffffffffff>;
type RemT=ZB<0,0x3ffff>;
}
const N18:NonZero<ZU<0x40000>>=0x40000;
type U64=ZB<0,0xffffffffffffffff>;
impl D64 of ZD<u128,ZU<0x10000000000000000>>{
type DivT=U64;
type RemT=U64;
}
const N64L:NonZero<ZU<0x10000000000000000>>=0x10000000000000000;
const N32L:NonZero<ZU<0x100000000>>=0x100000000;
const P32L:ZU<0x100000000>=0x100000000;
impl C56 of ConstrainHelper<U64,0x100000000000000>{
type LowT=ZB<0,0xffffffffffffff>;
type HighT=ZB<0x100000000000000,0xffffffffffffffff>;
}
impl C16 of ConstrainHelper<U64,0x10000>{
type LowT=ZB<0,0xffff>;
type HighT=ZB<0x10000,0xffffffffffffffff>;
}
pub fn pk_lanes(pk:Span<felt252>)->Option<Array<U64>>{
if pk.len()!=43{
return None;
}
let mut out:Array<U64>=array![];
let mut body=pk.slice(0,40);
let mut acc:ZB<0,0>=0;
let n64:NonZero<ZU<0x10000000000000000>>=N64L;
while let Some(g)=body.multi_pop_front::<8>(){
let[f0,f1,f2,f3,f4,f5,f6,f7]=(*g).unbox();
let x:u256=(f0).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
out.append(ll);out.append(lh);out.append(hl);
let acc=hh;
let x:u256=(f1).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(ll,PW7)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(lh,PW7)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(hl,PW7)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827556472902291292160>(hh,PW7)),n64);out.append(l);
let x:u256=(f2).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827628249021352509440>(ll,PW6)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827628249021352509440>(lh,PW6)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827628249021352509440>(hl,PW6)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,1099511627775,18446744073709551615>(tadd::<_,_,0,20282409603651670423947251286015>(acc,tmul::<_,_,0,20282409603651670142472274575360>(hh,PW6)),n64);out.append(l);
let x:u256=(f3).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,1099511627775,18446744073709551615>(tadd::<_,_,0,20282409603651670423947251286015>(acc,tmul::<_,_,0,20282409603651670422847739658240>(ll,PW5)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,1099511627775,18446744073709551615>(tadd::<_,_,0,20282409603651670423947251286015>(acc,tmul::<_,_,0,20282409603651670422847739658240>(lh,PW5)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,1099511627775,18446744073709551615>(tadd::<_,_,0,20282409603651670423947251286015>(acc,tmul::<_,_,0,20282409603651670422847739658240>(hl,PW5)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,4294967295,18446744073709551615>(tadd::<_,_,0,79228162514264337593543950335>(acc,tmul::<_,_,0,79228162514264336494032322560>(hh,PW5)),n64);out.append(l);
let x:u256=(f4).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,4294967295,18446744073709551615>(tadd::<_,_,0,79228162514264337593543950335>(acc,tmul::<_,_,0,79228162514264337589248983040>(ll,PW4)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,4294967295,18446744073709551615>(tadd::<_,_,0,79228162514264337593543950335>(acc,tmul::<_,_,0,79228162514264337589248983040>(lh,PW4)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,4294967295,18446744073709551615>(tadd::<_,_,0,79228162514264337593543950335>(acc,tmul::<_,_,0,79228162514264337589248983040>(hl,PW4)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,16777215,18446744073709551615>(tadd::<_,_,0,309485009821345068724781055>(acc,tmul::<_,_,0,309485009821345064429813760>(hh,PW4)),n64);out.append(l);
let x:u256=(f5).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,16777215,18446744073709551615>(tadd::<_,_,0,309485009821345068724781055>(acc,tmul::<_,_,0,309485009821345068708003840>(ll,PW3)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,16777215,18446744073709551615>(tadd::<_,_,0,309485009821345068724781055>(acc,tmul::<_,_,0,309485009821345068708003840>(lh,PW3)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,16777215,18446744073709551615>(tadd::<_,_,0,309485009821345068724781055>(acc,tmul::<_,_,0,309485009821345068708003840>(hl,PW3)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,65535,18446744073709551615>(tadd::<_,_,0,1208925819614629174706175>(acc,tmul::<_,_,0,1208925819614629157928960>(hh,PW3)),n64);out.append(l);
let x:u256=(f6).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,65535,18446744073709551615>(tadd::<_,_,0,1208925819614629174706175>(acc,tmul::<_,_,0,1208925819614629174640640>(ll,PW2)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,65535,18446744073709551615>(tadd::<_,_,0,1208925819614629174706175>(acc,tmul::<_,_,0,1208925819614629174640640>(lh,PW2)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,65535,18446744073709551615>(tadd::<_,_,0,1208925819614629174706175>(acc,tmul::<_,_,0,1208925819614629174640640>(hl,PW2)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,255,18446744073709551615>(tadd::<_,_,0,4722366482869645213695>(acc,tmul::<_,_,0,4722366482869645148160>(hh,PW2)),n64);out.append(l);
let x:u256=(f7).into();
let(lh,ll)=zq::div_rem(x.low,n64);
let(hh,hl)=zq::div_rem(x.high,n64);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,255,18446744073709551615>(tadd::<_,_,0,4722366482869645213695>(acc,tmul::<_,_,0,4722366482869645213440>(ll,PW1)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,255,18446744073709551615>(tadd::<_,_,0,4722366482869645213695>(acc,tmul::<_,_,0,4722366482869645213440>(lh,PW1)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,255,18446744073709551615>(tadd::<_,_,0,4722366482869645213695>(acc,tmul::<_,_,0,4722366482869645213440>(hl,PW1)),n64);out.append(l);
let(acc,l)=tdiv::<_,_,0,18446744073709551615>(tadd::<_,_,0,18446744073709551615>(acc,tmul::<_,_,0,18446744073709551360>(hh,PW1)),n64);out.append(l);
}
let x:u256=(*pk.at(40)).into();
let(lh,ll)=zq::div_rem(x.low,N64L);
let(hh,hl)=zq::div_rem(x.high,N64L);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
out.append(ll);out.append(lh);out.append(hl);
let acc=hh;
let x:u256=(*pk.at(41)).into();
let(lh,ll)=zq::div_rem(x.low,N64L);
let(hh,hl)=zq::div_rem(x.high,N64L);
let hh=match constrain::<U64,0x100000000000000>(hh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(ll,PW7)),N64L);out.append(l);
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(lh,PW7)),N64L);out.append(l);
let(acc,l)=tdiv::<_,_,72057594037927935,18446744073709551615>(tadd::<_,_,0,1329227995784915872903807060280344575>(acc,tmul::<_,_,0,1329227995784915872831749466242416640>(hl,PW7)),N64L);out.append(l);
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827556472902291292160>(hh,PW7)),N64L);out.append(l);
let x:u256=(*pk.at(42)).into();
if x.high !=0{
return None;
}
let(lh,ll)=zq::div_rem(x.low,N64L);
let lh=match constrain::<U64,0x10000>(lh){Ok(v)=>v,Err(_)=>{return None;}};
let(acc,l)=tdiv::<_,_,281474976710655,18446744073709551615>(tadd::<_,_,0,5192296858534827628530496329220095>(acc,tmul::<_,_,0,5192296858534827628249021352509440>(ll,PW6)),N64L);out.append(l);
let l:ZB<0,18446744073709551615>=tadd::<_,_,0,18446744073709551615>(acc,tmul::<_,_,0,18446462598732840960>(lh,PW6));out.append(zu(l));
Some(out)
}
mod th{
pub impl A<L,R,const LO:felt252,const HI:felt252>of super::AddHelper<L,R>{
type Result=super::ZB<LO,HI>;
}
pub impl M<L,R,const LO:felt252,const HI:felt252>of super::MulHelper<L,R>{
type Result=super::ZB<LO,HI>;
}
pub impl D<L,R,const QH:felt252,const RH:felt252>of super::ZD<L,R>{
type DivT=super::ZB<0,QH>;
type RemT=super::ZB<0,RH>;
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
#[inline(always)]
fn tdiv<L,R,const QH:felt252,const RH:felt252>(l:L,r:NonZero<R>)->(ZB<0,QH>,ZB<0,RH>){
zq::div_rem::<L,R,th::D<L,R,QH,RH>>(l,r)
}
const PW1:ZU<256>=256;
const PW2:ZU<65536>=65536;
const PW3:ZU<16777216>=16777216;
const PW4:ZU<4294967296>=4294967296;
const PW5:ZU<1099511627776>=1099511627776;
const PW6:ZU<281474976710656>=281474976710656;
const PW7:ZU<72057594037927936>=72057594037927936;
#[inline(always)]
fn f32(ref s:Span<U64>,n10:NonZero<ZU<0x400>>)->(felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252,felt252){
let[x0,x1,x2,x3,x4]=(*s.multi_pop_front::<5>().unwrap()).unbox();
let a=x0;
let(a,c0)=tdiv::<_,_,18014398509481983,1023>(a,n10);
let(a,c1)=tdiv::<_,_,17592186044415,1023>(a,n10);
let(a,c2)=tdiv::<_,_,17179869183,1023>(a,n10);
let(a,c3)=tdiv::<_,_,16777215,1023>(a,n10);
let(a,c4)=tdiv::<_,_,16383,1023>(a,n10);
let(a,c5)=tdiv::<_,_,15,1023>(a,n10);
let a=tadd::<_,_,0,295147905179352825855>(a,tmul::<_,_,0,295147905179352825840>(x1,PT16));
let(a,c6)=tdiv::<_,_,288230376151711743,1023>(a,n10);
let(a,c7)=tdiv::<_,_,281474976710655,1023>(a,n10);
let(a,c8)=tdiv::<_,_,274877906943,1023>(a,n10);
let(a,c9)=tdiv::<_,_,268435455,1023>(a,n10);
let(a,c10)=tdiv::<_,_,262143,1023>(a,n10);
let(a,c11)=tdiv::<_,_,255,1023>(a,n10);
let a=tadd::<_,_,0,4722366482869645213695>(a,tmul::<_,_,0,4722366482869645213440>(x2,PT256));
let(a,c12)=tdiv::<_,_,4611686018427387903,1023>(a,n10);
let(a,c13)=tdiv::<_,_,4503599627370495,1023>(a,n10);
let(a,c14)=tdiv::<_,_,4398046511103,1023>(a,n10);
let(a,c15)=tdiv::<_,_,4294967295,1023>(a,n10);
let(a,c16)=tdiv::<_,_,4194303,1023>(a,n10);
let(a,c17)=tdiv::<_,_,4095,1023>(a,n10);
let(a,c18)=tdiv::<_,_,3,1023>(a,n10);
let a=tadd::<_,_,0,73786976294838206463>(a,tmul::<_,_,0,73786976294838206460>(x3,PT4));
let(a,c19)=tdiv::<_,_,72057594037927935,1023>(a,n10);
let(a,c20)=tdiv::<_,_,70368744177663,1023>(a,n10);
let(a,c21)=tdiv::<_,_,68719476735,1023>(a,n10);
let(a,c22)=tdiv::<_,_,67108863,1023>(a,n10);
let(a,c23)=tdiv::<_,_,65535,1023>(a,n10);
let(a,c24)=tdiv::<_,_,63,1023>(a,n10);
let a=tadd::<_,_,0,1180591620717411303423>(a,tmul::<_,_,0,1180591620717411303360>(x4,PT64));
let(a,c25)=tdiv::<_,_,1152921504606846975,1023>(a,n10);
let(a,c26)=tdiv::<_,_,1125899906842623,1023>(a,n10);
let(a,c27)=tdiv::<_,_,1099511627775,1023>(a,n10);
let(a,c28)=tdiv::<_,_,1073741823,1023>(a,n10);
let(a,c29)=tdiv::<_,_,1048575,1023>(a,n10);
let(a,c30)=tdiv::<_,_,1023,1023>(a,n10);
let(a,c31)=tdiv::<_,_,0,1023>(a,n10);
(zu(c0),zu(c1),zu(c2),zu(c3),zu(c4),zu(c5),zu(c6),zu(c7),zu(c8),zu(c9),zu(c10),zu(c11),zu(c12),zu(c13),zu(c14),zu(c15),zu(c16),zu(c17),zu(c18),zu(c19),zu(c20),zu(c21),zu(c22),zu(c23),zu(c24),zu(c25),zu(c26),zu(c27),zu(c28),zu(c29),zu(c30),zu(c31))
}
const N10:NonZero<ZU<0x400>>=0x400;
const PT16:ZU<16>=16;
const PT256:ZU<256>=256;
const PT4:ZU<4>=4;
const PT64:ZU<64>=64;
pub fn slices_from_lanes(lanes:Span<U64>)->Array<felt252>{
let mut s0=lanes.slice(4,20);
let mut s1=lanes.slice(24,20);
let mut s2=lanes.slice(44,20);
let mut s3=lanes.slice(64,20);
let mut s4=lanes.slice(84,20);
let mut s5=lanes.slice(104,20);
let mut s6=lanes.slice(124,20);
let mut s7=lanes.slice(144,20);
let mut f:Array<felt252>=array![];
let mut y:Array<felt252>=array![];
let n10:NonZero<ZU<0x400>>=N10;
let mut it:u32=0;
let two128:felt252=0x100000000000000000000000000000000;
let ntwo128:felt252=-0x100000000000000000000000000000000;
let p18:felt252=0x40000;
let p36:felt252=0x1000000000;
let p54:felt252=0x40000000000000;
while it !=4{
let(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11,a12,a13,a14,a15,a16,a17,a18,a19,a20,a21,a22,a23,a24,a25,a26,a27,a28,a29,a30,a31)=f32(ref s0,n10);
let(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15,b16,b17,b18,b19,b20,b21,b22,b23,b24,b25,b26,b27,b28,b29,b30,b31)=f32(ref s1,n10);
let(c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,c10,c11,c12,c13,c14,c15,c16,c17,c18,c19,c20,c21,c22,c23,c24,c25,c26,c27,c28,c29,c30,c31)=f32(ref s2,n10);
let(d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,d10,d11,d12,d13,d14,d15,d16,d17,d18,d19,d20,d21,d22,d23,d24,d25,d26,d27,d28,d29,d30,d31)=f32(ref s3,n10);
let(e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15,e16,e17,e18,e19,e20,e21,e22,e23,e24,e25,e26,e27,e28,e29,e30,e31)=f32(ref s4,n10);
let(f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16,f17,f18,f19,f20,f21,f22,f23,f24,f25,f26,f27,f28,f29,f30,f31)=f32(ref s5,n10);
let(g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,g10,g11,g12,g13,g14,g15,g16,g17,g18,g19,g20,g21,g22,g23,g24,g25,g26,g27,g28,g29,g30,g31)=f32(ref s6,n10);
let(h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,h10,h11,h12,h13,h14,h15,h16,h17,h18,h19,h20,h21,h22,h23,h24,h25,h26,h27,h28,h29,h30,h31)=f32(ref s7,n10);
let lo=a0+p18*c0+p36*e0+p54*g0;
let hi=b0+p18*d0+p36*f0+p54*h0;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a1+p18*c1+p36*e1+p54*g1;
let hi=b1+p18*d1+p36*f1+p54*h1;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a2+p18*c2+p36*e2+p54*g2;
let hi=b2+p18*d2+p36*f2+p54*h2;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a3+p18*c3+p36*e3+p54*g3;
let hi=b3+p18*d3+p36*f3+p54*h3;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a4+p18*c4+p36*e4+p54*g4;
let hi=b4+p18*d4+p36*f4+p54*h4;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a5+p18*c5+p36*e5+p54*g5;
let hi=b5+p18*d5+p36*f5+p54*h5;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a6+p18*c6+p36*e6+p54*g6;
let hi=b6+p18*d6+p36*f6+p54*h6;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a7+p18*c7+p36*e7+p54*g7;
let hi=b7+p18*d7+p36*f7+p54*h7;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a8+p18*c8+p36*e8+p54*g8;
let hi=b8+p18*d8+p36*f8+p54*h8;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a9+p18*c9+p36*e9+p54*g9;
let hi=b9+p18*d9+p36*f9+p54*h9;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a10+p18*c10+p36*e10+p54*g10;
let hi=b10+p18*d10+p36*f10+p54*h10;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a11+p18*c11+p36*e11+p54*g11;
let hi=b11+p18*d11+p36*f11+p54*h11;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a12+p18*c12+p36*e12+p54*g12;
let hi=b12+p18*d12+p36*f12+p54*h12;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a13+p18*c13+p36*e13+p54*g13;
let hi=b13+p18*d13+p36*f13+p54*h13;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a14+p18*c14+p36*e14+p54*g14;
let hi=b14+p18*d14+p36*f14+p54*h14;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a15+p18*c15+p36*e15+p54*g15;
let hi=b15+p18*d15+p36*f15+p54*h15;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a16+p18*c16+p36*e16+p54*g16;
let hi=b16+p18*d16+p36*f16+p54*h16;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a17+p18*c17+p36*e17+p54*g17;
let hi=b17+p18*d17+p36*f17+p54*h17;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a18+p18*c18+p36*e18+p54*g18;
let hi=b18+p18*d18+p36*f18+p54*h18;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a19+p18*c19+p36*e19+p54*g19;
let hi=b19+p18*d19+p36*f19+p54*h19;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a20+p18*c20+p36*e20+p54*g20;
let hi=b20+p18*d20+p36*f20+p54*h20;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a21+p18*c21+p36*e21+p54*g21;
let hi=b21+p18*d21+p36*f21+p54*h21;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a22+p18*c22+p36*e22+p54*g22;
let hi=b22+p18*d22+p36*f22+p54*h22;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a23+p18*c23+p36*e23+p54*g23;
let hi=b23+p18*d23+p36*f23+p54*h23;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a24+p18*c24+p36*e24+p54*g24;
let hi=b24+p18*d24+p36*f24+p54*h24;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a25+p18*c25+p36*e25+p54*g25;
let hi=b25+p18*d25+p36*f25+p54*h25;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a26+p18*c26+p36*e26+p54*g26;
let hi=b26+p18*d26+p36*f26+p54*h26;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a27+p18*c27+p36*e27+p54*g27;
let hi=b27+p18*d27+p36*f27+p54*h27;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a28+p18*c28+p36*e28+p54*g28;
let hi=b28+p18*d28+p36*f28+p54*h28;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a29+p18*c29+p36*e29+p54*g29;
let hi=b29+p18*d29+p36*f29+p54*h29;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a30+p18*c30+p36*e30+p54*g30;
let hi=b30+p18*d30+p36*f30+p54*h30;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
let lo=a31+p18*c31+p36*e31+p54*g31;
let hi=b31+p18*d31+p36*f31+p54*h31;
f.append(ntwo128*hi-lo);
y.append(hi-two128*lo);
it+=1;
}
crate::ct::copy16(ref f,y.span(),-1);
let fx=f.span().slice(0,128);
crate::ct::copy16(ref f,fx,-1);
crate::ct::copy16p(ref f,y.span());
crate::ct::copy16p(ref f,fx);
f
}
impl HintHalf of ConstrainHelper<ZB<0,190463>,95232>{
type LowT=ZB<0,95231>;
type HighT=ZB<95232,190463>;
}
#[inline(always)]
fn hint_delta(u:crate::nttu::Residue)->felt252{
let(quotient,rem)=zq::div_rem(u,N2G);
let q:felt252=zu(quotient);
match constrain::<ZB<0,190463>,95232>(rem){
Ok(_)=>{if q*(q-44)==0{43}else{-1}},
Err(_)=>{if q==43{-43}else{1}},
}
}
const SLOT:[felt252;16]=[
0x1,0x40,0x1000,0x40000,0x1000000,0x40000000,0x1000000000,0x40000000000,
0x1000000000000,0x40000000000000,0x1000000000000000,0x40000000000000000,
0x1000000000000000000,0x40000000000000000000,0x1000000000000000000000,
0x40000000000000000000000,
];
#[inline(never)]
fn words_exact(g:@Box<[crate::nttu::Residue;32]>)->(felt252,felt252){
let n2g:NonZero<ZU<190464>>=N2G;
let[u0,u1,u2,u3,u4,u5,u6,u7,u8,u9,u10,u11,u12,u13,u14,u15,u16,u17,u18,u19,u20,u21,u22,u23,u24,u25,u26,u27,u28,u29,u30,u31]=(*g).unbox();
let lower:felt252=hb(u0,n2g)
+0x40*hb(u1,n2g)
+0x1000*hb(u2,n2g)
+0x40000*hb(u3,n2g)
+0x1000000*hb(u4,n2g)
+0x40000000*hb(u5,n2g)
+0x1000000000*hb(u6,n2g)
+0x40000000000*hb(u7,n2g)
+0x1000000000000*hb(u8,n2g)
+0x40000000000000*hb(u9,n2g)
+0x1000000000000000*hb(u10,n2g)
+0x40000000000000000*hb(u11,n2g)
+0x1000000000000000000*hb(u12,n2g)
+0x40000000000000000000*hb(u13,n2g)
+0x1000000000000000000000*hb(u14,n2g)
+0x40000000000000000000000*hb(u15,n2g);
let upper:felt252=hb(u16,n2g)
+0x40*hb(u17,n2g)
+0x1000*hb(u18,n2g)
+0x40000*hb(u19,n2g)
+0x1000000*hb(u20,n2g)
+0x40000000*hb(u21,n2g)
+0x1000000000*hb(u22,n2g)
+0x40000000000*hb(u23,n2g)
+0x1000000000000*hb(u24,n2g)
+0x40000000000000*hb(u25,n2g)
+0x1000000000000000*hb(u26,n2g)
+0x40000000000000000*hb(u27,n2g)
+0x1000000000000000000*hb(u28,n2g)
+0x40000000000000000000*hb(u29,n2g)
+0x1000000000000000000000*hb(u30,n2g)
+0x40000000000000000000000*hb(u31,n2g);
(lower,upper)
}
pub(crate)fn use_hints_words_residue(w:Span<crate::nttu::Residue>,positions:Span<u8>,ref out:Array<u64>){
let mut rest=positions;
let mut next:u32=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
let mut n:u32=0;
let mut ws=w;

let sl=SLOT.span();
let n2g:NonZero<ZU<190464>>=N2G;
while let Some(g)=ws.multi_pop_front::<32>(){
let[u0,u1,u2,u3,u4,u5,u6,u7,u8,u9,u10,u11,u12,u13,u14,u15,u16,u17,u18,u19,u20,u21,u22,u23,u24,u25,u26,u27,u28,u29,u30,u31]=(*g).unbox();
let q0=hq(u0,n2g);let q1=hq(u1,n2g);let q2=hq(u2,n2g);let q3=hq(u3,n2g);
let q4=hq(u4,n2g);let q5=hq(u5,n2g);let q6=hq(u6,n2g);let q7=hq(u7,n2g);
let q8=hq(u8,n2g);let q9=hq(u9,n2g);let q10=hq(u10,n2g);let q11=hq(u11,n2g);
let q12=hq(u12,n2g);let q13=hq(u13,n2g);let q14=hq(u14,n2g);let q15=hq(u15,n2g);
let q16=hq(u16,n2g);let q17=hq(u17,n2g);let q18=hq(u18,n2g);let q19=hq(u19,n2g);
let q20=hq(u20,n2g);let q21=hq(u21,n2g);let q22=hq(u22,n2g);let q23=hq(u23,n2g);
let q24=hq(u24,n2g);let q25=hq(u25,n2g);let q26=hq(u26,n2g);let q27=hq(u27,n2g);
let q28=hq(u28,n2g);let q29=hq(u29,n2g);let q30=hq(u30,n2g);let q31=hq(u31,n2g);
let bad=(q0-44)*(q1-44)*(q2-44)*(q3-44)*(q4-44)*(q5-44)*(q6-44)*(q7-44)
*(q8-44)*(q9-44)*(q10-44)*(q11-44)*(q12-44)*(q13-44)*(q14-44)*(q15-44)
*(q16-44)*(q17-44)*(q18-44)*(q19-44)*(q20-44)*(q21-44)*(q22-44)*(q23-44)
*(q24-44)*(q25-44)*(q26-44)*(q27-44)*(q28-44)*(q29-44)*(q30-44)*(q31-44);
let(mut lower,mut upper)=if bad==0{
words_exact(g)
}else{
(
q0+0x40*q1+0x1000*q2+0x40000*q3+0x1000000*q4+0x40000000*q5
+0x1000000000*q6+0x40000000000*q7+0x1000000000000*q8
+0x40000000000000*q9+0x1000000000000000*q10+0x40000000000000000*q11
+0x1000000000000000000*q12+0x40000000000000000000*q13
+0x1000000000000000000000*q14+0x40000000000000000000000*q15,
q16+0x40*q17+0x1000*q18+0x40000*q19+0x1000000*q20+0x40000000*q21
+0x1000000000*q22+0x40000000000*q23+0x1000000000000*q24
+0x40000000000000*q25+0x1000000000000000*q26+0x40000000000000000*q27
+0x1000000000000000000*q28+0x40000000000000000000*q29
+0x1000000000000000000000*q30+0x40000000000000000000000*q31,
)
};
n+=32;
while next<n{
let k=next+32-n;
if k<16{
lower+=hint_delta(*w.at(next))**sl.at(k);
}else{
upper+=hint_delta(*w.at(next))**sl.at(k-16);
}
next=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
if next>=n{break;}
let k=next+32-n;
if k<16{
lower+=hint_delta(*w.at(next))**sl.at(k);
}else{
upper+=hint_delta(*w.at(next))**sl.at(k-16);
}
next=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
if next>=n{break;}
let k=next+32-n;
if k<16{
lower+=hint_delta(*w.at(next))**sl.at(k);
}else{
upper+=hint_delta(*w.at(next))**sl.at(k-16);
}
next=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
if next>=n{break;}
let k=next+32-n;
if k<16{
lower+=hint_delta(*w.at(next))**SLOT.span().at(k);
}else{
upper+=hint_delta(*w.at(next))**SLOT.span().at(k-16);
}
next=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
}
let l:ZB<0,0xffffffffffffffffffffffff>=downcast(lower).unwrap();
let u:ZB<0,0xffffffffffffffffffffffff>=downcast(upper).unwrap();
let(a,b)=tdiv::<_,_,0xffffffff,0xffffffffffffffff>(l,N64L);
let(c,d)=tdiv::<_,_,0xffffffffffffffff,0xffffffff>(u,N32L);
let mid=tadd::<_,_,0,0xffffffffffffffff>(a,tmul::<_,_,0,0xffffffff00000000>(d,P32L));
out.append(zu(b));out.append(zu(mid));out.append(zu(c));
}
}

impl ShiftedHintHalf of ConstrainHelper<ZB<0,190463>,95233>{
type LowT=ZB<0,95232>;
type HighT=ZB<95233,190463>;
}
#[inline(always)]
fn shifted_hint_delta(u:crate::nttu::Residue)->felt252{
let(quotient,rem)=zq::div_rem(u,N2G);
let q:felt252=zu(quotient);
match constrain::<ZB<0,190463>,95233>(rem){
Ok(r)=>{
if zu::<_,felt252>(r)==0{
if q==0{43}else if q==44{-43}else{1}
}else if q==0{43}else{-1}
},
Err(_)=>{if q==43{-43}else{1}},
}
}
const UM:ZU<11545610>=11545610;
const P48:ZU<281474976710656>=281474976710656;
const HMASK:u128=0x7e00000000007e0000000000;
const HC0:felt252=0x7fffffffffc0010fffffffff780000000000000000000000000000000000001;
const HC1:felt252=0x7ffffffff000010fffffffde000000000000000000000000000000000000001;
const HC2:felt252=0x7ffffffc0000010ffffff780000000000000000000000000000000000000001;
const HC3:felt252=0x7fffff000000010ffffde000000000000000000000000000000000000000001;
const HC4:felt252=0x7fffc0000000010fff780000000000000000000000000000000000000000001;
const HC5:felt252=0x7ff000000000010fde000000000000000000000000000000000000000000001;
const HC6:felt252=0x7c0000000000010780000000000000000000000000000000000000000000001;
const HC7:felt252=0x2;
#[inline(always)]
fn hpair(a:crate::nttu::Residue,b:crate::nttu::Residue,c:felt252)->felt252{
let pb=tmul::<_,_,0,2358877398425608912896>(b,P48);
let s=tadd::<_,_,0,2358877398425617293312>(a,pb);
let x=tmul::<_,_,0,27234678480036791277835960320>(s,UM);
let y:u128=zu(x)&HMASK;
let yf:felt252=y.into();
yf*c
}
const HU0:felt252=0x80000000000000;
const HU1:felt252=0x2000000000000000;
const HU2:felt252=0x80000000000000000;
const HU3:felt252=0x2000000000000000000;
const HU4:felt252=0x80000000000000000000;
const HU5:felt252=0x2000000000000000000000;
const HU6:felt252=0x80000000000000000000000;
const HU7:felt252=0x2000000000000000000000000;
const SLOT32:[felt252;32]=[
0x1,
0x40,
0x1000,
0x40000,
0x1000000,
0x40000000,
0x1000000000,
0x40000000000,
0x1000000000000,
0x40000000000000,
0x1000000000000000,
0x40000000000000000,
0x1000000000000000000,
0x40000000000000000000,
0x1000000000000000000000,
0x40000000000000000000000,
0x1000000000000000000000000,
0x40000000000000000000000000,
0x1000000000000000000000000000,
0x40000000000000000000000000000,
0x1000000000000000000000000000000,
0x40000000000000000000000000000000,
0x1000000000000000000000000000000000,
0x40000000000000000000000000000000000,
0x1000000000000000000000000000000000000,
0x40000000000000000000000000000000000000,
0x1000000000000000000000000000000000000000,
0x40000000000000000000000000000000000000000,
0x1000000000000000000000000000000000000000000,
0x40000000000000000000000000000000000000000000,
0x1000000000000000000000000000000000000000000000,
0x40000000000000000000000000000000000000000000000,
];
#[inline(never)]
fn shifted_hint_delta_nz(u:crate::nttu::Residue)->felt252{
shifted_hint_delta(u)
}
pub(crate)fn use_hints_words_shifted(w:Span<crate::nttu::Residue>,positions:Span<u8>,ref out:Array<u64>){
let mut rest=positions;
let mut next:u32=match rest.pop_front(){Some(p)=>(*p).into(),None=>256};
let mut base:u32=0;
let mut ws=w;
let sl=SLOT32.span();
let n64:NonZero<ZU<0x10000000000000000>>=N64L;
while let Some(g)=ws.multi_pop_front::<32>(){
let[u0,u1,u2,u3,u4,u5,u6,u7,u8,u9,u10,u11,u12,u13,u14,u15,u16,u17,u18,u19,u20,u21,u22,u23,u24,u25,u26,u27,u28,u29,u30,u31]=(*g).unbox();
let mut l=hpair(u0,u8,HC0)+hpair(u1,u9,HC1)+hpair(u2,u10,HC2)+hpair(u3,u11,HC3)+hpair(u4,u12,HC4)+hpair(u5,u13,HC5)+hpair(u6,u14,HC6)+hpair(u7,u15,HC7)
+hpair(u16,u24,HU0)+hpair(u17,u25,HU1)+hpair(u18,u26,HU2)+hpair(u19,u27,HU3)+hpair(u20,u28,HU4)+hpair(u21,u29,HU5)+hpair(u22,u30,HU6)+hpair(u23,u31,HU7);
let mut k=next-base;
if k<32{
loop{
l+=shifted_hint_delta_nz(*w.at(next))**sl.at(k);
match rest.pop_front(){
Some(p)=>{
next=(*p).into();
k=next-base;
if k>=32{break;}
},
None=>{
next=256;
break;
},
}
l+=shifted_hint_delta_nz(*w.at(next))**sl.at(k);
match rest.pop_front(){
Some(p)=>{
next=(*p).into();
k=next-base;
if k>=32{break;}
},
None=>{
next=256;
break;
},
}
};
}
base+=32;
let v:u256=l.into();
let(w1,w0)=zq::div_rem(v.low,n64);
let w2:u64=v.high.try_into().unwrap();
out.append(zu(w0));out.append(zu(w1));out.append(w2);
}
}
// qalias
