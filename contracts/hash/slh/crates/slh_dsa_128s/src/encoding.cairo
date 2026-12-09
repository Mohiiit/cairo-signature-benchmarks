const FELT_BYTES:u32=31;
pub fn felts_to_bytes(felts:Span<felt252>,total:u32)->Option<Array<u8>> {
if felts.len() != (total + FELT_BYTES - 1) / FELT_BYTES {
return None;
}
let mut out:Array<u8>=array![];
let mut remaining=total;
let mut canonical=true;
for felt in felts {
let size=if remaining < FELT_BYTES {
remaining
} else {
FELT_BYTES
};
let value:u256=(*felt).into();
let low_size=if size < 16 {
size
} else {
16
};
if take_le(value.low,low_size,ref out) != 0
|| take_le(value.high,size - low_size,ref out) != 0 {
canonical=false;
break;
}
remaining -= size;
}
if canonical {
Some(out)
} else {
None
}
}
pub fn bytes_to_felts(bytes:Span<u8>)->Array<felt252> {
let mut out:Array<felt252>=array![];
let mut rest=bytes;
while !rest.is_empty() {
let size=if rest.len() < FELT_BYTES {
rest.len()
} else {
FELT_BYTES
};
let mut felt:felt252=0;
let mut scale:felt252=1;
for byte in rest.slice(0,size) {
felt += (*byte).into() * scale;
scale *= 256;
}
out.append(felt);
rest=rest.slice(size,rest.len() - size);
}
out
}
pub fn take_le(x:u128,count:u32,ref out:Array<u8>)->u128 {
let byte:NonZero<u128>=256_u128.try_into().unwrap();
let mut rest=x;
let mut k=0;
while k != count {
let (above,low)=DivRem::div_rem(rest,byte);
out.append(low.try_into().unwrap());
rest=above;
k += 1;
}
rest
}
pub fn message_prime(message_hash:felt252)->Array<u8> {
let value:u256=message_hash.into();
let mut le:Array<u8>=array![];
take_le(value.low,16,ref le);
take_le(value.high,16,ref le);
let mut out:Array<u8>=array![0,0];
let mut bytes=le.span();
while let Some(byte)=bytes.pop_back() {
out.append(*byte);
}
out
}
