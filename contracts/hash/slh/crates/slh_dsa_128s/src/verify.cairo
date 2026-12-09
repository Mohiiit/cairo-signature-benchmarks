pub const N:u32=16;
pub const H:u32=63;
pub const D:u32=7;
pub const HP:u32=9;
pub const A:u32=12;
pub const K:u32=14;
pub const M:u32=30;
pub const PK_BYTES:u32=32;
pub const SIG_BYTES:u32=7856;
const MD_BYTES:u32=21;
const TREE_BYTES:u32=7;
const LEAF_BYTES:u32=2;
pub fn pow2(n:u32)->u64 {
let mut out:u64=1;
let mut k=0;
while k != n {
out *= 2;
k += 1;
}
out
}
pub fn base_2b(x:Span<u8>,b:u32,out_len:u32)->Array<u32> {
let mut out:Array<u32>=array![];
let mut index=0;
let mut bits:u32=0;
let mut total:u64=0;
let mut produced=0;
while produced != out_len {
while bits < b {
total=total * 256 + (*x.at(index)).into();
index += 1;
bits += 8;
}
bits -= b;
let unread=pow2(bits);
out.append((total / unread).try_into().unwrap());
total=total % unread;
produced += 1;
}
out
}
fn be_int(bytes:Span<u8>)->u64 {
let mut value:u64=0;
for byte in bytes {
value=value * 256 + (*byte).into();
}
value
}
pub fn verify_internal(m:Span<u8>,sig:Span<u8>,pk:Span<u8>)->bool {
if sig.len() != SIG_BYTES || pk.len() != PK_BYTES {
return false;
}
let sig_lanes=crate::lanes::bytes_to_lanes(sig);
let pk_lanes=crate::lanes::bytes_to_lanes(pk);
crate::lanes::verify_lanes(m,sig_lanes.span(),pk_lanes.span())
}
