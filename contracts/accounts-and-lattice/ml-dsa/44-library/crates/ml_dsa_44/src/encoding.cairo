const FELT_BYTES:u32=31;
pub fn felts_to_bytes(felts:Span<felt252>,total:u32)->Option<Array<u8>>{
if felts.len()!=(total+FELT_BYTES-1)/ FELT_BYTES{
return None;
}
let mut out:Array<u8>=array![];
let mut remaining=total;
let mut canonical=true;
for felt in felts{
let size=if remaining<FELT_BYTES{
remaining
}else{
FELT_BYTES
};
let value:u256=(*felt).into();
let low_size=if size<16{
size
}else{
16
};
let low_rest=if low_size==16{
take16(value.low,ref out);
0
}else{
take_le(value.low,low_size,ref out)
};
let high_rest=if size-low_size==15{
take15(value.high,ref out)
}else{
take_le(value.high,size-low_size,ref out)
};
if low_rest !=0||high_rest !=0{
canonical=false;
break;
}
remaining-=size;
}
if canonical{
Some(out)
}else{
None
}
}
fn take_le(x:u128,count:u32,ref out:Array<u8>)->u128{
let byte:NonZero<u128>=256_u128.try_into().unwrap();
let mut rest=x;
let mut k=0;
while k !=count{
let(above,low)=DivRem::div_rem(rest,byte);
out.append(low.try_into().unwrap());
rest=above;
k+=1;
}
rest
}
pub fn message_prime(message_hash:felt252)->Array<u8>{
let value:u256=message_hash.into();
let mut le:Array<u8>=array![];
take_le(value.low,16,ref le);
take_le(value.high,16,ref le);
let mut out:Array<u8>=array![0,0];
let mut bytes=le.span();
while let Some(byte)=bytes.pop_back(){
out.append(*byte);
}
out
}
use corelib_imports::bounded_int::{BoundedInt,DivRemHelper,UnitInt,bounded_int,upcast};
type B8=BoundedInt<0,0xff>;
const N256:NonZero<UnitInt<0x100>>=0x100;
impl E0 of DivRemHelper<u128,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffffffffffffff>;type RemT=B8;}
impl E1 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffffffffffff>;type RemT=B8;}
impl E2 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffffffffff>;type RemT=B8;}
impl E3 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffffffff>;type RemT=B8;}
impl E4 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffffff>;type RemT=B8;}
impl E5 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffffff>;type RemT=B8;}
impl E6 of DivRemHelper<BoundedInt<0,0xffffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffffff>;type RemT=B8;}
impl E7 of DivRemHelper<BoundedInt<0,0xffffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffffff>;type RemT=B8;}
impl E8 of DivRemHelper<BoundedInt<0,0xffffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffffff>;type RemT=B8;}
impl E9 of DivRemHelper<BoundedInt<0,0xffffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffffff>;type RemT=B8;}
impl E10 of DivRemHelper<BoundedInt<0,0xffffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffffff>;type RemT=B8;}
impl E11 of DivRemHelper<BoundedInt<0,0xffffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffffff>;type RemT=B8;}
impl E12 of DivRemHelper<BoundedInt<0,0xffffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffffff>;type RemT=B8;}
impl E13 of DivRemHelper<BoundedInt<0,0xffffff>,UnitInt<0x100>>{type DivT=BoundedInt<0,0xffff>;type RemT=B8;}
impl E14 of DivRemHelper<BoundedInt<0,0xffff>,UnitInt<0x100>>{type DivT=B8;type RemT=B8;}
#[inline(always)]
fn take16(x:u128,ref out:Array<u8>){
let(x,b0)=bounded_int::div_rem(x,N256);
let(x,b1)=bounded_int::div_rem(x,N256);
let(x,b2)=bounded_int::div_rem(x,N256);
let(x,b3)=bounded_int::div_rem(x,N256);
let(x,b4)=bounded_int::div_rem(x,N256);
let(x,b5)=bounded_int::div_rem(x,N256);
let(x,b6)=bounded_int::div_rem(x,N256);
let(x,b7)=bounded_int::div_rem(x,N256);
let(x,b8)=bounded_int::div_rem(x,N256);
let(x,b9)=bounded_int::div_rem(x,N256);
let(x,b10)=bounded_int::div_rem(x,N256);
let(x,b11)=bounded_int::div_rem(x,N256);
let(x,b12)=bounded_int::div_rem(x,N256);
let(x,b13)=bounded_int::div_rem(x,N256);
let(b15,b14)=bounded_int::div_rem(x,N256);
out.append_span([upcast(b0),upcast(b1),upcast(b2),upcast(b3),upcast(b4),upcast(b5),upcast(b6),upcast(b7),upcast(b8),upcast(b9),upcast(b10),upcast(b11),upcast(b12),upcast(b13),upcast(b14),upcast(b15)].span());
}
#[inline(always)]
fn take15(x:u128,ref out:Array<u8>)->u128{
let(x,b0)=bounded_int::div_rem(x,N256);
let(x,b1)=bounded_int::div_rem(x,N256);
let(x,b2)=bounded_int::div_rem(x,N256);
let(x,b3)=bounded_int::div_rem(x,N256);
let(x,b4)=bounded_int::div_rem(x,N256);
let(x,b5)=bounded_int::div_rem(x,N256);
let(x,b6)=bounded_int::div_rem(x,N256);
let(x,b7)=bounded_int::div_rem(x,N256);
let(x,b8)=bounded_int::div_rem(x,N256);
let(x,b9)=bounded_int::div_rem(x,N256);
let(x,b10)=bounded_int::div_rem(x,N256);
let(x,b11)=bounded_int::div_rem(x,N256);
let(x,b12)=bounded_int::div_rem(x,N256);
let(x,b13)=bounded_int::div_rem(x,N256);
let(rest,b14)=bounded_int::div_rem(x,N256);
out.append_span([upcast(b0),upcast(b1),upcast(b2),upcast(b3),upcast(b4),upcast(b5),upcast(b6),upcast(b7),upcast(b8),upcast(b9),upcast(b10),upcast(b11),upcast(b12),upcast(b13),upcast(b14)].span());
upcast(rest)
}
