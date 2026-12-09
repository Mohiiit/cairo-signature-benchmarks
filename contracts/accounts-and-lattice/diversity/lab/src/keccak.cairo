// Keccak-f[1600], generated unrolled lane mapping.
// Needed for SHAKE256 outputs beyond the first 32 bytes and for the SHAKE128 rate.
use core::num::traits::DivRem;
use starknet::SyscallResultTrait;
fn rol_1(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,9223372036854775808);l*2+h }
fn rol_2(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,4611686018427387904);l*4+h }
fn rol_3(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,2305843009213693952);l*8+h }
fn rol_6(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,288230376151711744);l*64+h }
fn rol_8(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,72057594037927936);l*256+h }
fn rol_10(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,18014398509481984);l*1024+h }
fn rol_14(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,1125899906842624);l*16384+h }
fn rol_15(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,562949953421312);l*32768+h }
fn rol_18(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,70368744177664);l*262144+h }
fn rol_20(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,17592186044416);l*1048576+h }
fn rol_21(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,8796093022208);l*2097152+h }
fn rol_25(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,549755813888);l*33554432+h }
fn rol_27(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,137438953472);l*134217728+h }
fn rol_28(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,68719476736);l*268435456+h }
fn rol_36(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,268435456);l*68719476736+h }
fn rol_39(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,33554432);l*549755813888+h }
fn rol_41(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,8388608);l*2199023255552+h }
fn rol_43(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,2097152);l*8796093022208+h }
fn rol_44(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,1048576);l*17592186044416+h }
fn rol_45(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,524288);l*35184372088832+h }
fn rol_55(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,512);l*36028797018963968+h }
fn rol_56(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,256);l*72057594037927936+h }
fn rol_61(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,8);l*2305843009213693952+h }
fn rol_62(x:u64) -> u64 { let (h,l)=DivRem::div_rem(x,4);l*4611686018427387904+h }
fn rnd(a:Span<u64>, rc:u64) -> Array<u64> {
    let a0=*a.at(0);
    let a1=*a.at(1);
    let a2=*a.at(2);
    let a3=*a.at(3);
    let a4=*a.at(4);
    let a5=*a.at(5);
    let a6=*a.at(6);
    let a7=*a.at(7);
    let a8=*a.at(8);
    let a9=*a.at(9);
    let a10=*a.at(10);
    let a11=*a.at(11);
    let a12=*a.at(12);
    let a13=*a.at(13);
    let a14=*a.at(14);
    let a15=*a.at(15);
    let a16=*a.at(16);
    let a17=*a.at(17);
    let a18=*a.at(18);
    let a19=*a.at(19);
    let a20=*a.at(20);
    let a21=*a.at(21);
    let a22=*a.at(22);
    let a23=*a.at(23);
    let a24=*a.at(24);
    let c0=a0^a5^a10^a15^a20;
    let c1=a1^a6^a11^a16^a21;
    let c2=a2^a7^a12^a17^a22;
    let c3=a3^a8^a13^a18^a23;
    let c4=a4^a9^a14^a19^a24;
    let d0=c4^rol_1(c1);
    let d1=c0^rol_1(c2);
    let d2=c1^rol_1(c3);
    let d3=c2^rol_1(c4);
    let d4=c3^rol_1(c0);
    let b0=a0^d0;
    let b10=rol_1(a1^d1);
    let b20=rol_62(a2^d2);
    let b5=rol_28(a3^d3);
    let b15=rol_27(a4^d4);
    let b16=rol_36(a5^d0);
    let b1=rol_44(a6^d1);
    let b11=rol_6(a7^d2);
    let b21=rol_55(a8^d3);
    let b6=rol_20(a9^d4);
    let b7=rol_3(a10^d0);
    let b17=rol_10(a11^d1);
    let b2=rol_43(a12^d2);
    let b12=rol_25(a13^d3);
    let b22=rol_39(a14^d4);
    let b23=rol_41(a15^d0);
    let b8=rol_45(a16^d1);
    let b18=rol_15(a17^d2);
    let b3=rol_21(a18^d3);
    let b13=rol_8(a19^d4);
    let b14=rol_18(a20^d0);
    let b24=rol_2(a21^d1);
    let b9=rol_61(a22^d2);
    let b19=rol_56(a23^d3);
    let b4=rol_14(a24^d4);
    array![
        b0^((~b1)&b2)^rc,
        b1^((~b2)&b3),
        b2^((~b3)&b4),
        b3^((~b4)&b0),
        b4^((~b0)&b1),
        b5^((~b6)&b7),
        b6^((~b7)&b8),
        b7^((~b8)&b9),
        b8^((~b9)&b5),
        b9^((~b5)&b6),
        b10^((~b11)&b12),
        b11^((~b12)&b13),
        b12^((~b13)&b14),
        b13^((~b14)&b10),
        b14^((~b10)&b11),
        b15^((~b16)&b17),
        b16^((~b17)&b18),
        b17^((~b18)&b19),
        b18^((~b19)&b15),
        b19^((~b15)&b16),
        b20^((~b21)&b22),
        b21^((~b22)&b23),
        b22^((~b23)&b24),
        b23^((~b24)&b20),
        b24^((~b20)&b21),
    ]
}
pub fn permute(mut a:Array<u64>) -> Array<u64> {
    let constants:Array<u64> = array![0x1,0x8082,0x800000000000808a,0x8000000080008000,0x808b,0x80000001,0x8000000080008081,0x8000000000008009,0x8a,0x88,0x80008009,0x8000000a,0x8000808b,0x800000000000008b,0x8000000000008089,0x8000000000008003,0x8000000000008002,0x8000000000000080,0x800a,0x800000008000000a,0x8000000080008081,0x8000000000008080,0x80000001,0x8000000080008008];
    for rc in constants { a=rnd(a.span(),rc); }
    a
}

pub fn limbs(x:u128) -> (u64,u64) {
    let (hi,lo)=DivRem::div_rem(x,0x10000000000000000);
    (lo.try_into().unwrap(),hi.try_into().unwrap())
}
pub fn from_lanes(a:Span<u64>, i:u32) -> u128 {
    (*a.at(i)).into()+0x10000000000000000_u128*(*a.at(i+1)).into()
}
pub fn hash_words(hash:felt252) -> (u64,u64,u64,u64) {
    let m:u256=hash.into();
    let (m0,m1)=limbs(core::integer::u128_byte_reverse(m.high));
    let (m2,m3)=limbs(core::integer::u128_byte_reverse(m.low));
    (m0,m1,m2,m3)
}
pub fn mayo_challenge(hash:felt252,salt:(u64,u64,u64)) -> (u128,u128,u128,u128) {
    let (m0,m1,m2,m3)=hash_words(hash);
    let msg=array![m0,m1,m2,m3,0x1f,0,0,0,0,0,0,0,0,0,0,0,0x8000000000000000];
    let h=starknet::syscalls::keccak_syscall(msg.span()).unwrap_syscall();
    let (a,b)=limbs(h.low);
    let (c,d)=limbs(h.high);
    let (s0,s1,s2)=salt;
    let st=permute(array![a,b,c,d,s0,s1,s2,0x1f,0,0,0,0,0,0,0,0,0x8000000000000000,0,0,0,0,0,0,0,0]);
    let w=st.span();
    (from_lanes(w,0),from_lanes(w,2),from_lanes(w,4),from_lanes(w,6))
}
