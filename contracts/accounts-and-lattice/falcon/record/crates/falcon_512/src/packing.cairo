//! Base-Q packing of 512 Z_q coefficients into 29 felt252 slots.
//!
//! Each full slot carries two u128 halves; each half Horner-packs 9 coefficients in base
//! Q = 12289 (Q^9 < 2^128): `half = c0 + Q*(c1 + Q*(c2 + ...))`. 28 full slots hold 18
//! coefficients each; the last slot holds the remaining 8 in its low half.
//!
//! Unpacking is validating: every extracted base-Q digit is < Q by construction, and the
//! residual quotient after the last digit must be zero (each half < Q^9, the last slot
//! < Q^8). The accepted felt vectors are therefore in bijection with coefficient vectors
//! in [0, Q)^512 — no coefficient can be smuggled in a non-canonical encoding.

use corelib_imports::bounded_int::{
AddHelper as uI,BoundedInt,DivRemHelper,MulHelper as uL,UnitInt,bounded_int as ur,bounded_int_div_rem as qR,downcast,upcast,
};
#[feature("bounded-int-utils")]
use core::internal::bounded_int::{ConstrainHelper as uK,SubHelper as uJ,constrain as tW};use corelib_imports::bounded_int::{downcast as ra,BoundedInt as tX,UnitInt as us,DivRemHelper as uH};use corelib_imports::integer::{U128sFromFelt252Result as qS,u128s_from_felt252 as qT};use pqbench_ntt::J;use pqbench_ntt::typed_ntt::{Input,Word,RawWord,pack,typed_ntt_regs};use crate::hashing::hash_to_point::ae;
use crate::zq::Q;

/// Coefficients per full felt252 slot (two u128 halves of 9).
pub const VALS_PER_FELT: u32 = 18;
/// felt252 slots for 512 coefficients: 28 full slots + 1 slot with 8.
pub const PACKED_SLOTS: u32 = 29;
/// Coefficients in the last slot: 512 - 28*18.
const LAST_SLOT_VALS: u32 = 8;

const TWO_POW_128: felt252 = 0x100000000000000000000000000000000;

pub(crate)type PackingZq=tX<0,12288>;
type PackingQ = UnitInt<12289>;
type Acc1 = BoundedInt<0, 151019520>;
type Acc2 = BoundedInt<0, 1855878893568>;
type Acc3 = BoundedInt<0, 22806895723069440>;
type Acc4 = BoundedInt<0, 280273941540800360448>;
type Acc5 = BoundedInt<0, 3444286467594895629557760>;
type Acc6 = BoundedInt<0, 42326836400273672391635324928>;
type Acc7 = BoundedInt<0, 520154492522963160020806508052480>;
type Acc8 = BoundedInt<0, 6392178558614694273495691177456939008>;

const PACKING_Q_NZ: NonZero<PackingQ> = 12289;

#[inline(never)]fn cf()->NonZero<PackingQ>{PACKING_Q_NZ}
impl PackingDivRemAcc1Impl of DivRemHelper<Acc1, PackingQ> {
    type DivT = PackingZq;
    type RemT = PackingZq;
}

impl PackingDivRemAcc2Impl of DivRemHelper<Acc2, PackingQ> {
    type DivT = Acc1;
    type RemT = PackingZq;
}

impl PackingDivRemAcc3Impl of DivRemHelper<Acc3, PackingQ> {
    type DivT = Acc2;
    type RemT = PackingZq;
}

impl PackingDivRemAcc4Impl of DivRemHelper<Acc4, PackingQ> {
    type DivT = Acc3;
    type RemT = PackingZq;
}

impl PackingDivRemAcc5Impl of DivRemHelper<Acc5, PackingQ> {
    type DivT = Acc4;
    type RemT = PackingZq;
}

impl PackingDivRemAcc6Impl of DivRemHelper<Acc6, PackingQ> {
    type DivT = Acc5;
    type RemT = PackingZq;
}

impl PackingDivRemAcc7Impl of DivRemHelper<Acc7, PackingQ> {
    type DivT = Acc6;
    type RemT = PackingZq;
}

impl PackingDivRemAcc8Impl of DivRemHelper<Acc8, PackingQ> {
    type DivT = Acc7;
    type RemT = PackingZq;
}

/// Unpack 29 packed felts into 512 coefficients in [0, Q), as felts (each is a
/// base-Q digit, so the range holds by construction).
/// Returns `None` on wrong length or any non-canonical slot encoding.
pub fn unpack_512(packed: Span<felt252>) -> Option<Array<felt252>> {
    let coeffs_u16 = match unpack_512_u16(packed) {
        Some(v) => v,
        None => { return None; },
    };
    let mut coeffs_u16 = coeffs_u16.span();
    let mut coeffs: Array<felt252> = array![];
    while let Some(coeff) = coeffs_u16.pop_front() {
        coeffs.append((*coeff).into());
    }
    Some(coeffs)
}

/// Unpack the canonical 29-slot encoding directly into the verifier's `u16` form.
/// Returns `None` on wrong length or any non-canonical slot encoding.
pub(crate) fn unpack_512_u16(packed: Span<felt252>) -> Option<Array<u16>> {
    if packed.len() != PACKED_SLOTS {
        return None;
    }
    let mut coeffs: Array<u16> = array![];
let q=cf();
    let mut full_slots = packed.slice(0, PACKED_SLOTS - 1);
    while let Some(chunk) = full_slots.multi_pop_front::<7>() {
        let [f0, f1, f2, f3, f4, f5, f6] = (*chunk).unbox();
if!unpack_full_slot_u16(f0,ref coeffs,q)|| !unpack_full_slot_u16(f1,ref coeffs,q)|| !unpack_full_slot_u16(f2,ref coeffs,q)|| !unpack_full_slot_u16(f3,ref coeffs,q)|| !unpack_full_slot_u16(f4,ref coeffs,q)|| !unpack_full_slot_u16(f5,ref coeffs,q)|| !unpack_full_slot_u16(f6,ref coeffs,q){
            return None;
        }
    }
    let last: u256 = (*packed.at(PACKED_SLOTS - 1)).into();
if last.high!=0|| !unpack_half8_u16(last.low,ref coeffs,q){
        return None;
    }
    Some(coeffs)
}

#[inline(always)]
fn unpack_full_slot_u16(felt:felt252,ref coeffs:Array<u16>,q:NonZero<PackingQ>)->bool{
    let value: u256 = felt.into();
unpack_half9_u16(value.low,ref coeffs,q)&&unpack_half9_u16(value.high,ref coeffs,q)
}

/// Extract nine base-Q digits from a u128 half. Values below Q^9 are canonical;
/// after eight divisions the remaining quotient is the ninth digit.
#[inline(always)]
fn unpack_half9_u16(value:u128,ref coeffs:Array<u16>,q:NonZero<PackingQ>)->bool{
    let value: Acc8 = match downcast(value) {
        Some(v) => v,
        None => { return false; },
    };
let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);let(rest,d7)=qR(rest,q);
    coeffs.append(upcast(d0));
    coeffs.append(upcast(d1));
    coeffs.append(upcast(d2));
    coeffs.append(upcast(d3));
    coeffs.append(upcast(d4));
    coeffs.append(upcast(d5));
    coeffs.append(upcast(d6));
    coeffs.append(upcast(d7));
    coeffs.append(upcast(rest));
    true
}

/// Extract the final slot's eight digits after checking the value is below Q^8.
#[inline(always)]
fn unpack_half8_u16(value:u128,ref coeffs:Array<u16>,q:NonZero<PackingQ>)->bool{
    let value: Acc7 = match downcast(value) {
        Some(v) => v,
        None => { return false; },
    };
let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);
    coeffs.append(upcast(d0));
    coeffs.append(upcast(d1));
    coeffs.append(upcast(d2));
    coeffs.append(upcast(d3));
    coeffs.append(upcast(d4));
    coeffs.append(upcast(d5));
    coeffs.append(upcast(d6));
    coeffs.append(upcast(rest));
    true
}

/// Pack 512 coefficients (each < Q) into 29 felts. Inverse of [`unpack_512`];
/// used by tests and off-chain tooling mirrors. Panics on bad length or coefficient.
pub fn pack_512(coeffs: Span<u16>) -> Array<felt252> {
    assert(coeffs.len() == 512, 'pack: need 512 coeffs');
    let mut packed: Array<felt252> = array![];
    let mut slot: u32 = 0;
    while slot != PACKED_SLOTS - 1 {
        let low = pack_half(coeffs.slice(slot * VALS_PER_FELT, 9));
        let high = pack_half(coeffs.slice(slot * VALS_PER_FELT + 9, 9));
        packed.append(low.into() + high.into() * TWO_POW_128);
        slot += 1;
    }
    packed.append(pack_half(coeffs.slice(504, LAST_SLOT_VALS)).into());
    packed
}

/// Horner-encode up to 9 coefficients into a u128: c0 + Q*(c1 + Q*(c2 + ...)).
fn pack_half(coeffs: Span<u16>) -> u128 {
    let mut acc: u128 = 0;
    let mut i = coeffs.len();
    while i != 0 {
        i -= 1;
        let c = *coeffs.at(i);
        assert(c < Q, 'pack: coeff >= Q');
        acc = acc * 12289 + c.into();
    }
    acc
}

#[cfg(test)]
mod tests {
    use super::{PACKED_SLOTS, pack_512, unpack_512, unpack_512_u16};

    /// Q^9: the smallest non-canonical low-half value (all 9 digits zero, residue 1).
    const Q_POW_9: felt252 = 6392178558614694273495691177456939009;
    /// Q^8: the smallest non-canonical last-slot value.
    const Q_POW_8: felt252 = 520154492522963160020806508052481;
    const TWO_POW_128: felt252 = 0x100000000000000000000000000000000;

    fn pseudorandom_coeffs() -> Array<u16> {
        let mut f: Array<u16> = array![];
        let mut state: u64 = 7;
        for _ in 0_u32..512 {
            state = (state * 1664525 + 1013904223) % 0x100000000;
            f.append((state % 12289).try_into().unwrap());
        }
        f
    }

    fn as_felts(mut vals: Span<u16>) -> Array<felt252> {
        let mut out: Array<felt252> = array![];
        while let Some(v) = vals.pop_front() {
            out.append((*v).into());
        }
        out
    }

    #[test]
    fn test_pack_unpack_roundtrip() {
        let coeffs = pseudorandom_coeffs();
        let packed = pack_512(coeffs.span());
        assert_eq!(packed.len(), PACKED_SLOTS);
        let unpacked = unpack_512(packed.span()).unwrap();
        assert_eq!(unpacked.span(), as_felts(coeffs.span()).span());
        assert_eq!(unpack_512_u16(packed.span()).unwrap().span(), coeffs.span());
    }

    #[test]
    fn test_unpack_all_zero_and_max() {
        let mut zeros: Array<u16> = array![];
        let mut maxed: Array<u16> = array![];
        for _ in 0_u32..512 {
            zeros.append(0);
            maxed.append(12288);
        }
        let z = unpack_512(pack_512(zeros.span()).span()).unwrap();
        assert_eq!(z.span(), as_felts(zeros.span()).span());
        let m = unpack_512(pack_512(maxed.span()).span()).unwrap();
        assert_eq!(m.span(), as_felts(maxed.span()).span());
    }

    #[test]
    fn test_unpack_rejects_wrong_length() {
        let coeffs = pseudorandom_coeffs();
        let packed = pack_512(coeffs.span());
        assert!(unpack_512(packed.span().slice(0, 28)).is_none());
        assert!(unpack_512(array![].span()).is_none());
    }

    #[test]
    fn test_unpack_rejects_noncanonical_half() {
        // Q^9 in a low half: nine zero digits with a nonzero residue.
        let mut packed = pack_512(pseudorandom_coeffs().span());
        let mut tampered: Array<felt252> = array![Q_POW_9];
        let mut rest = packed.span().slice(1, 28);
        while let Some(f) = rest.pop_front() {
            tampered.append(*f);
        }
        assert!(unpack_512(tampered.span()).is_none());
        // Same overflow in a high half.
        let mut tampered2: Array<felt252> = array![Q_POW_9 * TWO_POW_128];
        let mut rest2 = packed.span().slice(1, 28);
        while let Some(f) = rest2.pop_front() {
            tampered2.append(*f);
        }
        assert!(unpack_512(tampered2.span()).is_none());
    }

    #[test]
    fn test_unpack_rejects_noncanonical_last_slot() {
        let packed = pack_512(pseudorandom_coeffs().span());
        // Non-zero high half in the last slot.
        let mut tampered: Array<felt252> = array![];
        let mut head = packed.span().slice(0, 28);
        while let Some(f) = head.pop_front() {
            tampered.append(*f);
        }
        tampered.append(TWO_POW_128);
        assert!(unpack_512(tampered.span()).is_none());
        // Q^8 in the last slot: eight zero digits with a nonzero residue.
        let mut tampered2: Array<felt252> = array![];
        let mut head2 = packed.span().slice(0, 28);
        while let Some(f) = head2.pop_front() {
            tampered2.append(*f);
        }
        tampered2.append(Q_POW_8);
        assert!(unpack_512(tampered2.span()).is_none());
    }
}
type cl=tX<6144,18432>;type cm=tX<-6144,6144>;impl jY of uI<PackingZq,us<6144>>{type Result=cl;}impl ey of uH<cl,PackingQ>{type DivT=tX<0,1>;type RemT=PackingZq;}impl kb of uJ<PackingZq,us<6144>>{type Result=cm;}impl hk of uL<cm,cm>{type Result=tX<-37748736,37748736>;}impl gQ of uK<PackingZq,6145>{type LowT=tX<0,6144>;type HighT=tX<6145,12288>;}type dc=tX<6145,192549956912>;impl fl of uI<ae,us<18433>>{type Result=tX<18433,192549956912>;}impl ka of uJ<tX<18433,192549956912>,PackingZq>{type Result=dc;}impl eR of uH<dc,PackingQ>{type DivT=tX<0,15668480>;type RemT=PackingZq;}

type hD1=tX<-12288,65535>;
impl hS1 of uJ<ae,PackingZq>{type Result=hD1;}
type hD2=tX<-0x2d011fd0000000002d011fd0,0xf004000000000000f004>;
impl hM1 of uL<hD1,us<0x10000000000000000>>{type Result=tX<-0x2d011fd00000000000000000,0xf0040000000000000000>;}
impl hA1 of uI<hD1,tX<-0x2d011fd00000000000000000,0xf0040000000000000000>>{type Result=hD2;}
type hX=tX<0x18310000000000001831,0x2d022805000000002d022805>;
impl hA2 of uI<hD2,us<0x2d013801000000002d013801>>{type Result=hX;}
impl hM2 of uL<hX,us<357884817>>{type Result=tX<0x2040a9526c1000002040a9526c1,0x3c019fff25919d503c019fff25919d5>;}
impl hDR of uH<u128,us<0x10000000000000000>>{type DivT=tX<0,0xffffffffffffffff>;type RemT=tX<0,0xffffffffffffffff>;}

#[inline(always)]fn bg2(d0:PackingZq,d1:PackingZq,nm:u128)->felt252{let p=ur::add(d0,ur::mul(d1,N4B));let t:u128=upcast(p);let flags=t & nm;let v:felt252=p.into()-flags.into()*N4QINV;v*v}#[inline(always)]fn ay(value:Acc8,ref norm:felt252,q:NonZero<PackingQ>,nm:u128)->(PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq){let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);let(rest,d7)=qR(rest,q);norm+=sg_fast(d0,d1,d2,nm);norm+=sg_fast(d3,d4,d5,nm);norm+=sg_fast(d6,d7,rest,nm);(d0,d1,d2,d3,d4,d5,d6,d7,rest)}#[inline(always)]fn aA(value:Acc8,q:NonZero<PackingQ>)->(PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq){let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);let(rest,d7)=qR(rest,q);(d0,d1,d2,d3,d4,d5,d6,d7,rest)}#[inline(always)]fn eE(value:Acc7,ref norm:felt252,q:NonZero<PackingQ>,nm:u128)->(PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq){let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);norm+=sg_fast(d0,d1,d2,nm);norm+=sg_fast(d3,d4,d5,nm);norm+=bg2(d6,rest,nm);(d0,d1,d2,d3,d4,d5,d6,rest)}#[inline(always)]fn eZ(value:Acc7,m:[ae;8],ref norm:felt252,q:NonZero<PackingQ>,hm:u128)->(PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq,PackingZq){let(rest,d0)=qR(value,q);let(rest,d1)=qR(rest,q);let(rest,d2)=qR(rest,q);let(rest,d3)=qR(rest,q);let(rest,d4)=qR(rest,q);let(rest,d5)=qR(rest,q);let(rest,d6)=qR(rest,q);let[m0,m1,m2,m3,m4,m5,m6,m7]=m;norm+=hq3(m0,d0,m1,d1,m2,d2,hm);norm+=hq3(m3,d3,m4,d4,m5,d5,hm);norm+=hq2(m6,d6,m7,rest,hm);(d0,d1,d2,d3,d4,d5,d6,rest)}#[inline(always)]fn gs4(x0:felt252,x1:felt252,x2:felt252,x3:felt252)->(u128,u128,u128,u128,u128,u128,u128,u128){let(h0,l0,h1,l1)=g2s(x0,x1);let(h2,l2,h3,l3)=g2s(x2,x3);(h0,l0,h1,l1,h2,l2,h3,l3)}
#[inline(never)]fn aKJbad()->(J,felt252){let z=pack(0,0);(J{a:z,b:z,c:z,d:z,e:z,f:z,g:z,h:z,i:z,j:z,k:z,l:z,m:z,n:z,o:z,p:z,q:z,r:z,s:z,t:z,u:z,v:z,w:z,x:z,y:z,z:z,A:z,B:z,C:z,D:z,E:z,F:z,G:z,H:z,I:z,J:z,K:z,L:z,M:z,N:z,O:z,P:z,Q:z,R:z,S:z,T:z,U:z,V:z,W:z,X:z,Y:z,Z:z,aa:z,ab:z,ac:z,ad:z,ae:z,af:z,ag:z,ah:z,ai:z,aj:z,ak:z,al:z,am:z,an:z,ao:z,ap:z,aq:z,ar:z,at:z,au:z,av:z,aw:z,ax:z,ay:z,az:z,aA:z,aB:z,aC:z,aD:z,aE:z,aF:z,aG:z,aH:z,aI:z,aJ:z,aK:z,aL:z,aM:z,aN:z,aO:z,aP:z,aQ:z,aR:z,aS:z,aT:z,aU:z,aV:z,aW:z,aX:z,aY:z,aZ:z,ba:z,bb:z,bc:z,bd:z,be:z,bf:z,bg:z,bh:z,bi:z,bj:z,bk:z,bl:z,bm:z,bn:z,bo:z,bp:z,bq:z,br:z,bs:z,bt:z,bu:z,bv:z,bw:z},0x400000000000000000000000000000000000000000000000000000000000000)}#[inline(never)]fn aKJ(f:[felt252;7],g:[felt252;7],nb:[ae;126],q:NonZero<PackingQ>,nm:u128,hm:u128)->(J,felt252){let mut ny:felt252=0;let[f0,f1,f2,f3,f4,f5,f6]=f;let[f0_t,f1_t,f2_t,f3_t,f4_t,f5_t,f6_t]=g;let(hif0,lof0,hif1,lof1,hif2,lof2,hif3,lof3,hif4,lof4)=gs5(f0,f1,f2,f3,f4);let(hif5,lof5,hif6,lof6,hig0,log0,hig1,log1,hig2,log2)=gs5(f5,f6,f0_t,f1_t,f2_t);let(hig3,log3,hig4,log4,hig5,log5,hig6,log6)=gs4(f3_t,f4_t,f5_t,f6_t);let h0:Acc8=match ra(lof0){Some(v)=>v,None=>{return aKJbad();},};let h1:Acc8=match ra(hif0){Some(v)=>v,None=>{return aKJbad();},};let h2:Acc8=match ra(lof1){Some(v)=>v,None=>{return aKJbad();},};let h3:Acc8=match ra(hif1){Some(v)=>v,None=>{return aKJbad();},};let h4:Acc8=match ra(lof2){Some(v)=>v,None=>{return aKJbad();},};let h5:Acc8=match ra(hif2){Some(v)=>v,None=>{return aKJbad();},};let h6:Acc8=match ra(lof3){Some(v)=>v,None=>{return aKJbad();},};let h7:Acc8=match ra(hif3){Some(v)=>v,None=>{return aKJbad();},};let h8:Acc8=match ra(lof4){Some(v)=>v,None=>{return aKJbad();},};let h9:Acc8=match ra(hif4){Some(v)=>v,None=>{return aKJbad();},};let h10:Acc8=match ra(lof5){Some(v)=>v,None=>{return aKJbad();},};let h11:Acc8=match ra(hif5){Some(v)=>v,None=>{return aKJbad();},};let h12:Acc8=match ra(lof6){Some(v)=>v,None=>{return aKJbad();},};let h13:Acc8=match ra(hif6){Some(v)=>v,None=>{return aKJbad();},};let h0_t:Acc8=match ra(log0){Some(v)=>v,None=>{return aKJbad();},};let h1_t:Acc8=match ra(hig0){Some(v)=>v,None=>{return aKJbad();},};let h2_t:Acc8=match ra(log1){Some(v)=>v,None=>{return aKJbad();},};let h3_t:Acc8=match ra(hig1){Some(v)=>v,None=>{return aKJbad();},};let h4_t:Acc8=match ra(log2){Some(v)=>v,None=>{return aKJbad();},};let h5_t:Acc8=match ra(hig2){Some(v)=>v,None=>{return aKJbad();},};let h6_t:Acc8=match ra(log3){Some(v)=>v,None=>{return aKJbad();},};let h7_t:Acc8=match ra(hig3){Some(v)=>v,None=>{return aKJbad();},};let h8_t:Acc8=match ra(log4){Some(v)=>v,None=>{return aKJbad();},};let h9_t:Acc8=match ra(hig4){Some(v)=>v,None=>{return aKJbad();},};let h10_t:Acc8=match ra(log5){Some(v)=>v,None=>{return aKJbad();},};let h11_t:Acc8=match ra(hig5){Some(v)=>v,None=>{return aKJbad();},};let h12_t:Acc8=match ra(log6){Some(v)=>v,None=>{return aKJbad();},};let h13_t:Acc8=match ra(hig6){Some(v)=>v,None=>{return aKJbad();},};let(x0,x1,x2,x3,x4,x5,x6,x7,jW)=ay(h0,ref ny,q,nm);let(x9,x10,x11,kN,kO,kP,kQ,kR,hL)=ay(h1,ref ny,q,nm);let x8:PackingZq=jW;let kS:PackingZq=hL;let(kT,kU,x20,x21,kV,kW,kX,kY,hM)=ay(h2,ref ny,q,nm);let(k8,k9,lc,x30,x31,ld,lf,lg,hN)=ay(h3,ref ny,q,nm);let kZ:PackingZq=hM;let lh:PackingZq=hN;let(lj,lk,ll,lm,ln,lp,lq,lr,hO)=ay(h4,ref ny,q,nm);let(lu,lv,lw,lx,ly,lz,lA,lB,hP)=ay(h5,ref ny,q,nm);let ls:PackingZq=hO;let lC:PackingZq=hP;let(lD,lE,lF,lG,lH,lI,lJ,lK,hQ)=ay(h6,ref ny,q,nm);let(lM,lN,lO,lP,lQ,lR,lS,lT,hR)=ay(h7,ref ny,q,nm);let lL:PackingZq=hQ;let lU:PackingZq=hR;let(lV,lW,lX,lY,lZ,ma,mb,mc,hS)=ay(h8,ref ny,q,nm);let(me,mf,mg,mi,mj,mk,ml,mm,hT)=ay(h9,ref ny,q,nm);let md:PackingZq=hS;let mn:PackingZq=hT;let(mo,mp,mq,mr,ms,mt,mu,mv,hU)=ay(h10,ref ny,q,nm);let(mx,hY,hZ,ia,ib,ic,ie,ig,gK)=ay(h11,ref ny,q,nm);let mw:PackingZq=hU;let ih:PackingZq=gK;let(ii,ij,ik,il,im,io,ip,iq,gL)=ay(h12,ref ny,q,nm);let(iu,iv,iw,ix,iy,iz,iA,iB,gM)=ay(h13,ref ny,q,nm);let ir:PackingZq=gL;let iC:PackingZq=gM;let[n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,n10,n11,n12,n13,n14,n15,n16,n17,n18,n19,n20,n21,n22,n23,n24,n25,n26,n27,n28,n29,n30,n31,n32,n33,n34,n35,n36,n37,n38,n39,n40,n41,n42,n43,n44,n45,n46,n47,n48,n49,n50,n51,n52,n53,n54,n55,n56,n57,n58,n59,n60,n61,n62,n63,n64,n65,n66,n67,n68,n69,n70,n71,n72,n73,n74,n75,n76,n77,n78,n79,n80,n81,n82,n83,n84,n85,n86,n87,n88,n89,n90,n91,n92,n93,n94,n95,n96,n97,n98,n99,n100,n101,n102,n103,n104,n105,n106,n107,n108,n109,n110,n111,n112,n113,n114,n115,n116,n117,n118,n119,n120,n121,n122,n123,n124,n125]=nb;let(t0,t1,t2,t3,t4,t5,t6,t7,t8)=aA(h0_t,q);let(t9,t10,t11,t12,t13,t14,t15,t16,t17)=aA(h1_t,q);let(t18,t19,t20,t21,t22,t23,t24,t25,t26)=aA(h2_t,q);let(t27,t28,t29,t30,t31,t32,t33,t34,t35)=aA(h3_t,q);let(t36,t37,t38,t39,t40,t41,t42,t43,t44)=aA(h4_t,q);let(t45,t46,t47,t48,t49,t50,t51,t52,t53)=aA(h5_t,q);let(t54,t55,t56,t57,t58,t59,t60,t61,t62)=aA(h6_t,q);let(t63,t64,t65,t66,t67,t68,t69,t70,t71)=aA(h7_t,q);let(t72,t73,t74,t75,t76,t77,t78,t79,t80)=aA(h8_t,q);let(t81,t82,t83,t84,t85,t86,t87,t88,t89)=aA(h9_t,q);let(t90,t91,t92,t93,t94,t95,t96,t97,t98)=aA(h10_t,q);let(t99,t100,t101,t102,t103,t104,t105,t106,t107)=aA(h11_t,q);let(t108,t109,t110,t111,t112,t113,t114,t115,t116)=aA(h12_t,q);let(t117,t118,t119,t120,t121,t122,t123,t124,t125)=aA(h13_t,q);ny+=hq3(n0,t0,n1,t1,n2,t2,hm);ny+=hq3(n3,t3,n4,t4,n5,t5,hm);ny+=hq3(n6,t6,n7,t7,n8,t8,hm);ny+=hq3(n9,t9,n10,t10,n11,t11,hm);ny+=hq3(n12,t12,n13,t13,n14,t14,hm);ny+=hq3(n15,t15,n16,t16,n17,t17,hm);ny+=hq3(n18,t18,n19,t19,n20,t20,hm);ny+=hq3(n21,t21,n22,t22,n23,t23,hm);ny+=hq3(n24,t24,n25,t25,n26,t26,hm);ny+=hq3(n27,t27,n28,t28,n29,t29,hm);ny+=hq3(n30,t30,n31,t31,n32,t32,hm);ny+=hq3(n33,t33,n34,t34,n35,t35,hm);ny+=hq3(n36,t36,n37,t37,n38,t38,hm);ny+=hq3(n39,t39,n40,t40,n41,t41,hm);ny+=hq3(n42,t42,n43,t43,n44,t44,hm);ny+=hq3(n45,t45,n46,t46,n47,t47,hm);ny+=hq3(n48,t48,n49,t49,n50,t50,hm);ny+=hq3(n51,t51,n52,t52,n53,t53,hm);ny+=hq3(n54,t54,n55,t55,n56,t56,hm);ny+=hq3(n57,t57,n58,t58,n59,t59,hm);ny+=hq3(n60,t60,n61,t61,n62,t62,hm);ny+=hq3(n63,t63,n64,t64,n65,t65,hm);ny+=hq3(n66,t66,n67,t67,n68,t68,hm);ny+=hq3(n69,t69,n70,t70,n71,t71,hm);ny+=hq3(n72,t72,n73,t73,n74,t74,hm);ny+=hq3(n75,t75,n76,t76,n77,t77,hm);ny+=hq3(n78,t78,n79,t79,n80,t80,hm);ny+=hq3(n81,t81,n82,t82,n83,t83,hm);ny+=hq3(n84,t84,n85,t85,n86,t86,hm);ny+=hq3(n87,t87,n88,t88,n89,t89,hm);ny+=hq3(n90,t90,n91,t91,n92,t92,hm);ny+=hq3(n93,t93,n94,t94,n95,t95,hm);ny+=hq3(n96,t96,n97,t97,n98,t98,hm);ny+=hq3(n99,t99,n100,t100,n101,t101,hm);ny+=hq3(n102,t102,n103,t103,n104,t104,hm);ny+=hq3(n105,t105,n106,t106,n107,t107,hm);ny+=hq3(n108,t108,n109,t109,n110,t110,hm);ny+=hq3(n111,t111,n112,t112,n113,t113,hm);ny+=hq3(n114,t114,n115,t115,n116,t116,hm);ny+=hq3(n117,t117,n118,t118,n119,t119,hm);ny+=hq3(n120,t120,n121,t121,n122,t122,hm);ny+=hq3(n123,t123,n124,t124,n125,t125,hm);(J{a:pack(x0,t0),b:pack(x1,t1),c:pack(x2,t2),d:pack(x3,t3),e:pack(x4,t4),f:pack(x5,t5),g:pack(x6,t6),h:pack(x7,t7),i:pack(x8,t8),j:pack(x9,t9),k:pack(x10,t10),l:pack(x11,t11),m:pack(kN,t12),n:pack(kO,t13),o:pack(kP,t14),p:pack(kQ,t15),q:pack(kR,t16),r:pack(kS,t17),s:pack(kT,t18),t:pack(kU,t19),u:pack(x20,t20),v:pack(x21,t21),w:pack(kV,t22),x:pack(kW,t23),y:pack(kX,t24),z:pack(kY,t25),A:pack(kZ,t26),B:pack(k8,t27),C:pack(k9,t28),D:pack(lc,t29),E:pack(x30,t30),F:pack(x31,t31),G:pack(ld,t32),H:pack(lf,t33),I:pack(lg,t34),J:pack(lh,t35),K:pack(lj,t36),L:pack(lk,t37),M:pack(ll,t38),N:pack(lm,t39),O:pack(ln,t40),P:pack(lp,t41),Q:pack(lq,t42),R:pack(lr,t43),S:pack(ls,t44),T:pack(lu,t45),U:pack(lv,t46),V:pack(lw,t47),W:pack(lx,t48),X:pack(ly,t49),Y:pack(lz,t50),Z:pack(lA,t51),aa:pack(lB,t52),ab:pack(lC,t53),ac:pack(lD,t54),ad:pack(lE,t55),ae:pack(lF,t56),af:pack(lG,t57),ag:pack(lH,t58),ah:pack(lI,t59),ai:pack(lJ,t60),aj:pack(lK,t61),ak:pack(lL,t62),al:pack(lM,t63),am:pack(lN,t64),an:pack(lO,t65),ao:pack(lP,t66),ap:pack(lQ,t67),aq:pack(lR,t68),ar:pack(lS,t69),at:pack(lT,t70),au:pack(lU,t71),av:pack(lV,t72),aw:pack(lW,t73),ax:pack(lX,t74),ay:pack(lY,t75),az:pack(lZ,t76),aA:pack(ma,t77),aB:pack(mb,t78),aC:pack(mc,t79),aD:pack(md,t80),aE:pack(me,t81),aF:pack(mf,t82),aG:pack(mg,t83),aH:pack(mi,t84),aI:pack(mj,t85),aJ:pack(mk,t86),aK:pack(ml,t87),aL:pack(mm,t88),aM:pack(mn,t89),aN:pack(mo,t90),aO:pack(mp,t91),aP:pack(mq,t92),aQ:pack(mr,t93),aR:pack(ms,t94),aS:pack(mt,t95),aT:pack(mu,t96),aU:pack(mv,t97),aV:pack(mw,t98),aW:pack(mx,t99),aX:pack(hY,t100),aY:pack(hZ,t101),aZ:pack(ia,t102),ba:pack(ib,t103),bb:pack(ic,t104),bc:pack(ie,t105),bd:pack(ig,t106),be:pack(ih,t107),bf:pack(ii,t108),bg:pack(ij,t109),bh:pack(ik,t110),bi:pack(il,t111),bj:pack(im,t112),bk:pack(io,t113),bl:pack(ip,t114),bm:pack(iq,t115),bn:pack(ir,t116),bo:pack(iu,t117),bp:pack(iv,t118),bq:pack(iw,t119),br:pack(ix,t120),bs:pack(iy,t121),bt:pack(iz,t122),bu:pack(iA,t123),bv:pack(iB,t124),bw:pack(iC,t125)},ny)}const aq:[felt252;126]=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
const ek:felt252=0x590625348ee7b13ed5063a897278482929cf2104a53c8ebd06ba86c7dbd6164;const eC:felt252=0x740d950ce510909e495e78b2d19ba2174a2e745d9362434943ce965cde10b51;const ej:felt252=0x7a781d7f62adf2b9e0cb5118fa25748d9262489e7cb2bc46be86b286f285bbb;const ag:felt252=0x20000000000000000000000000000000000000000000000000000000000000;const eA:felt252=0x31b1a1a1f74ad985138f97acd710da50c8fbd01654de3b5ec35bee15b4e190b;const dX:felt252=0x5053a8ec7b12c59becc066a88727d9d620df50ae51b3a1974cd910cfa657a98;const bF:felt252=0x1354ee3b096fcdd4cb9117a4d73b8417ea2b1f1a04ca911cfa101faa0474088;const cE:felt252=0x193ccebbb16c4df40295478e825d48b926cf31044fe9007aa81c7f68032ac4f;const dK:felt252=0x5280f2a59c8cbdc0b6fc301454e8e5d08ba7c1d6a0dca611dfa0aca711da4b8;type TypedLane=tX<0,0xffffffffffffffffffffffffffffff>;type TypedBase=us<0x1000000000000000000000000000000>;impl TypedSplit of uH<RawWord,TypedBase>{type DivT=tX<0x1c82723936a100a757fc47f9681b65,0xffe623ef5e2f6cfe9e0465395bc0fb65>;type RemT=TypedLane;}#[inline(always)]fn ak(w:Word,b:PackingZq,dv:NonZero<TypedBase>)->felt252{let(a,c)=qR(w.value,dv);let a:felt252=a.into();let c:felt252=c.into();let b:felt252=b.into();(a*b+c)*ek}
// Quotient bounds after peeling eight base-q digits from an unsigned limb.
type KeyQuot1=tX<0,0x55538e425e9e075fd8ab7c6d68632>;
type KeyQuot2=tX<0,0x1c7097bda0ebfd8aaaaaf094ca>;
type KeyQuot3=tX<0,0x97aaab0fc9ebbdfa43ae44>;
type KeyQuot4=tX<0,0x328d2b69b11ae419560>;
type KeyQuot5=tX<0,0x10d95f46943b3577>;
type KeyQuot6=tX<0,98796186125178>;
type KeyQuot7=tX<0,8039399961>;
type KeyQuot8=tX<0,654194>;
impl KeyDiv0 of uH<u128,PackingQ>{type DivT=KeyQuot1;type RemT=PackingZq;}
impl KeyDiv1 of uH<KeyQuot1,PackingQ>{type DivT=KeyQuot2;type RemT=PackingZq;}
impl KeyDiv2 of uH<KeyQuot2,PackingQ>{type DivT=KeyQuot3;type RemT=PackingZq;}
impl KeyDiv3 of uH<KeyQuot3,PackingQ>{type DivT=KeyQuot4;type RemT=PackingZq;}
impl KeyDiv4 of uH<KeyQuot4,PackingQ>{type DivT=KeyQuot5;type RemT=PackingZq;}
impl KeyDiv5 of uH<KeyQuot5,PackingQ>{type DivT=KeyQuot6;type RemT=PackingZq;}
impl KeyDiv6 of uH<KeyQuot6,PackingQ>{type DivT=KeyQuot7;type RemT=PackingZq;}
impl KeyDiv7 of uH<KeyQuot7,PackingQ>{type DivT=KeyQuot8;type RemT=PackingZq;}

// For a canonical final digit the numerator is nonnegative and below q*2^128.
// At q and above it is negative. Its residue is the negative of the coordinate residual.
#[inline(always)]
fn key_last(w:Word,digit:felt252,dv:NonZero<TypedBase>)->felt252{
    let(a,c)=qR(w.value,dv);
    let a:felt252=a.into();
    let c:felt252=c.into();
    (a*digit+c)*0x320c4a691dcf616daa0c7512e4f09052539e42094a791d7a0d750d8fb7ac2c7
}
#[inline(always)]fn ce(value:u128,a:[[Word;3];3],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->bool{let[ta,tb,tc]=a;let[a0,a1,a2]=ta;let x=value;let(x,d0)=qR(x,q);if let qS::Wide(_)=qT(ak(a0,d0,dv)){return false;}let(x,d1)=qR(x,q);if let qS::Wide(_)=qT(ak(a1,d1,dv)){return false;}let(x,d2)=qR(x,q);if let qS::Wide(_)=qT(ak(a2,d2,dv)){return false;}
let(x,d3)=qR(x,q);let[a3,a4,a5]=tb;if let qS::Wide(_)=qT(ak(a3,d3,dv)){return false;}let(x,d4)=qR(x,q);if let qS::Wide(_)=qT(ak(a4,d4,dv)){return false;}let(x,d5)=qR(x,q);if let qS::Wide(_)=qT(ak(a5,d5,dv)){return false;}let(x,d6)=qR(x,q);let[a6,a7,a8]=tc;if let qS::Wide(_)=qT(ak(a6,d6,dv)){return false;}let(x,d7)=qR(x,q);if let qS::Wide(_)=qT(ak(a7,d7,dv)){return false;}if let qS::Wide(_)=qT(key_last(a8,x.into(),dv)){return false;}true}#[inline(never)]fn bN(x:((felt252,pqbench_ntt::K),((felt252,pqbench_ntt::K),((felt252,pqbench_ntt::K),((felt252,pqbench_ntt::K),((felt252,pqbench_ntt::K),((felt252,pqbench_ntt::K),(felt252,pqbench_ntt::K))))))),q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->(felt252,felt252,felt252){let(h,r)=x;let(f0,pqbench_ntt::K{value:a0})=h;if!aC_wi(f0,a0,q,dv){return(-1,-1,-1);}let(h,r)=r;let(f1,pqbench_ntt::K{value:a1})=h;if!aC_wi(f1,a1,q,dv){return(-1,-1,-1);}let(h,r)=r;let(f2,pqbench_ntt::K{value:a2})=h;if!aC_wide(f2,a2,q,dv){return(-1,-1,-1);}let(h,r)=r;let(f3,pqbench_ntt::K{value:a3})=h;if!aC_wide(f3,a3,q,dv){return(-1,-1,-1);}let(h,r)=r;let(f4,pqbench_ntt::K{value:a4})=h;if!aC_wide(f4,a4,q,dv){return(-1,-1,-1);}let(h,r)=r;let(f5,pqbench_ntt::K{value:a5})=h;if!aC_wide(f5,a5,q,dv){return(-1,-1,-1);}let(f6,pqbench_ntt::K{value:a6})=r;let[a0,a1,a2,a3,a4,a5]=a6;let(high,low)=match qT(f6){qS::Wide(x)=>x,qS::Narrow(x)=>{if aC_narrow(x,[a0,a1,a2,a3,a4,a5],q,dv){return(0,0,0);}return(-1,-1,-1);},};if!ce(low,[a0,a1,a2],q,dv){return(-1,-1,-1);}zL(high,[a3,a4,a5],q,dv)}#[inline(always)]fn zL(value:u128,a:[[Word;3];3],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->(felt252,felt252,felt252){let[ta,tb,tc]=a;let[a0,a1,a2]=ta;let x=value;let(x,d0)=qR(x,q);if let qS::Wide(_)=qT(ak(a0,d0,dv)){return(-1,-1,-1);}let(x,d1)=qR(x,q);if let qS::Wide(_)=qT(ak(a1,d1,dv)){return(-1,-1,-1);}let(x,d2)=qR(x,q);if let qS::Wide(_)=qT(ak(a2,d2,dv)){return(-1,-1,-1);}
let(x,d3)=qR(x,q);let[a3,a4,a5]=tb;if let qS::Wide(_)=qT(ak(a3,d3,dv)){return(-1,-1,-1);}let(x,d4)=qR(x,q);if let qS::Wide(_)=qT(ak(a4,d4,dv)){return(-1,-1,-1);}let(x,d5)=qR(x,q);if let qS::Wide(_)=qT(ak(a5,d5,dv)){return(-1,-1,-1);}let(x,d6)=qR(x,q);let[a6,a7,a8]=tc;let(x,d7)=qR(x,q);(ak(a6,d6,dv),ak(a7,d7,dv),key_last(a8,x.into(),dv))}
#[inline(never)]fn aC_narrow(low:u128,a:[[Word;3];6],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->bool{let[a0,a1,a2,a3,a4,a5]=a;ce(low,[a0,a1,a2],q,dv)&&ce(0,[a3,a4,a5],q,dv)}
#[inline(always)]fn aC_wide(felt:felt252,a:[[Word;3];6],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->bool{let[a0,a1,a2,a3,a4,a5]=a;let(high,low)=match qT(felt){qS::Wide(x)=>x,qS::Narrow(x)=>{return aC_narrow(x,[a0,a1,a2,a3,a4,a5],q,dv);},};ce(low,[a0,a1,a2],q,dv)&&ce(high,[a3,a4,a5],q,dv)}#[inline(always)]fn aC_wi(felt:felt252,a:[[Word;3];6],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->bool{let[a0,a1,a2,a3,a4,a5]=a;let(high,low)=match qT(felt){qS::Wide(x)=>x,qS::Narrow(x)=>{return aC_narrow(x,[a0,a1,a2,a3,a4,a5],q,dv);},};ce(low,[a0,a1,a2],q,dv)&&ce(high,[a3,a4,a5],q,dv)}#[inline(always)]fn cA(felt:felt252,a:[Word;8],q:NonZero<PackingQ>,dv:NonZero<TypedBase>)->bool{let[a0,a1,a2,a3,a4,a5,a6,a7]=a;let x=match qT(felt){qS::Narrow(x)=>x,qS::Wide(_)=>{return false;},};let(x,d0)=qR(x,q);if let qS::Wide(_)=qT(ak(a0,d0,dv)){return false;}let(x,d1)=qR(x,q);if let qS::Wide(_)=qT(ak(a1,d1,dv)){return false;}let(x,d2)=qR(x,q);if let qS::Wide(_)=qT(ak(a2,d2,dv)){return false;}let(x,d3)=qR(x,q);if let qS::Wide(_)=qT(ak(a3,d3,dv)){return false;}let(x,d4)=qR(x,q);if let qS::Wide(_)=qT(ak(a4,d4,dv)){return false;}let(x,d5)=qR(x,q);if let qS::Wide(_)=qT(ak(a5,d5,dv)){return false;}let(x,d6)=qR(x,q);if let qS::Wide(_)=qT(ak(a6,d6,dv)){return false;}if let qS::Wide(_)=qT(key_last(a7,x.into(),dv)){return false;}true}#[inline(always)]pub(crate)fn et(sigbox:@Box<[felt252;60]>,msg:Span<ae>,tF:@Box<[felt252;29]>,q:NonZero<PackingQ>,dv:NonZero<TypedBase>,nm:u128,hm:u128)->bool{let r=norm_transform(sigbox,msg,tF,q,dv,nm,hm,1479);match qT(r){qS::Narrow(_)=>true,qS::Wide(_)=>scalar_recheck(r,sigbox,q),}}#[inline(never)]fn norm_transform(sigbox:@Box<[felt252;60]>,mut msg:Span<ae>,tF:@Box<[felt252;29]>,q:NonZero<PackingQ>,dv:NonZero<TypedBase>,nm:u128,hm:u128,tw0:us<1479>)->felt252{let mball=match msg.multi_pop_front::<512>(){Some(b)=>b,None=>{return -0x100000000000000000000000000000000;},};let[pm0,pm1,pm2,pm3,pm4,pm5,pm6,pm7,pm8,pm9,pm10,pm11,pm12,pm13,pm14,pm15,pm16,pm17,pm18,pm19,pm20,pm21,pm22,pm23,pm24,pm25,pm26,pm27,pm28,pm29,pm30,pm31,pm32,pm33,pm34,pm35,pm36,pm37,pm38,pm39,pm40,pm41,pm42,pm43,pm44,pm45,pm46,pm47,pm48,pm49,pm50,pm51,pm52,pm53,pm54,pm55,pm56,pm57,pm58,pm59,pm60,pm61,pm62,pm63,pm64,pm65,pm66,pm67,pm68,pm69,pm70,pm71,pm72,pm73,pm74,pm75,pm76,pm77,pm78,pm79,pm80,pm81,pm82,pm83,pm84,pm85,pm86,pm87,pm88,pm89,pm90,pm91,pm92,pm93,pm94,pm95,pm96,pm97,pm98,pm99,pm100,pm101,pm102,pm103,pm104,pm105,pm106,pm107,pm108,pm109,pm110,pm111,pm112,pm113,pm114,pm115,pm116,pm117,pm118,pm119,pm120,pm121,pm122,pm123,pm124,pm125,pm126,pm127,pm128,pm129,pm130,pm131,pm132,pm133,pm134,pm135,pm136,pm137,pm138,pm139,pm140,pm141,pm142,pm143,pm144,pm145,pm146,pm147,pm148,pm149,pm150,pm151,pm152,pm153,pm154,pm155,pm156,pm157,pm158,pm159,pm160,pm161,pm162,pm163,pm164,pm165,pm166,pm167,pm168,pm169,pm170,pm171,pm172,pm173,pm174,pm175,pm176,pm177,pm178,pm179,pm180,pm181,pm182,pm183,pm184,pm185,pm186,pm187,pm188,pm189,pm190,pm191,pm192,pm193,pm194,pm195,pm196,pm197,pm198,pm199,pm200,pm201,pm202,pm203,pm204,pm205,pm206,pm207,pm208,pm209,pm210,pm211,pm212,pm213,pm214,pm215,pm216,pm217,pm218,pm219,pm220,pm221,pm222,pm223,pm224,pm225,pm226,pm227,pm228,pm229,pm230,pm231,pm232,pm233,pm234,pm235,pm236,pm237,pm238,pm239,pm240,pm241,pm242,pm243,pm244,pm245,pm246,pm247,pm248,pm249,pm250,pm251,pm252,pm253,pm254,pm255,pm256,pm257,pm258,pm259,pm260,pm261,pm262,pm263,pm264,pm265,pm266,pm267,pm268,pm269,pm270,pm271,pm272,pm273,pm274,pm275,pm276,pm277,pm278,pm279,pm280,pm281,pm282,pm283,pm284,pm285,pm286,pm287,pm288,pm289,pm290,pm291,pm292,pm293,pm294,pm295,pm296,pm297,pm298,pm299,pm300,pm301,pm302,pm303,pm304,pm305,pm306,pm307,pm308,pm309,pm310,pm311,pm312,pm313,pm314,pm315,pm316,pm317,pm318,pm319,pm320,pm321,pm322,pm323,pm324,pm325,pm326,pm327,pm328,pm329,pm330,pm331,pm332,pm333,pm334,pm335,pm336,pm337,pm338,pm339,pm340,pm341,pm342,pm343,pm344,pm345,pm346,pm347,pm348,pm349,pm350,pm351,pm352,pm353,pm354,pm355,pm356,pm357,pm358,pm359,pm360,pm361,pm362,pm363,pm364,pm365,pm366,pm367,pm368,pm369,pm370,pm371,pm372,pm373,pm374,pm375,pm376,pm377,pm378,pm379,pm380,pm381,pm382,pm383,pm384,pm385,pm386,pm387,pm388,pm389,pm390,pm391,pm392,pm393,pm394,pm395,pm396,pm397,pm398,pm399,pm400,pm401,pm402,pm403,pm404,pm405,pm406,pm407,pm408,pm409,pm410,pm411,pm412,pm413,pm414,pm415,pm416,pm417,pm418,pm419,pm420,pm421,pm422,pm423,pm424,pm425,pm426,pm427,pm428,pm429,pm430,pm431,pm432,pm433,pm434,pm435,pm436,pm437,pm438,pm439,pm440,pm441,pm442,pm443,pm444,pm445,pm446,pm447,pm448,pm449,pm450,pm451,pm452,pm453,pm454,pm455,pm456,pm457,pm458,pm459,pm460,pm461,pm462,pm463,pm464,pm465,pm466,pm467,pm468,pm469,pm470,pm471,pm472,pm473,pm474,pm475,pm476,pm477,pm478,pm479,pm480,pm481,pm482,pm483,pm484,pm485,pm486,pm487,pm488,pm489,pm490,pm491,pm492,pm493,pm494,pm495,pm496,pm497,pm498,pm499,pm500,pm501,pm502,pm503,pm504,pm505,pm506,pm507,pm508,pm509,pm510,pm511]=(*mball).unbox();let[s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,s16,s17,s18,s19,s20,s21,s22,s23,s24,tS,tT,tU,tV,_,_,t0,t1,t2,t3,t4,t5,t6,t7,t8,t9,t10,t11,t12,t13,t14,t15,ud,ue,uf,ug,uh,ui,uj,uk,ul,um,un,uo,up]=(*sigbox).unbox();let(x0,n0)=aKJ([s0,s1,s2,s3,s4,s5,s6],[t0,t1,t2,t3,t4,t5,t6],[pm0,pm1,pm2,pm3,pm4,pm5,pm6,pm7,pm8,pm9,pm10,pm11,pm12,pm13,pm14,pm15,pm16,pm17,pm18,pm19,pm20,pm21,pm22,pm23,pm24,pm25,pm26,pm27,pm28,pm29,pm30,pm31,pm32,pm33,pm34,pm35,pm36,pm37,pm38,pm39,pm40,pm41,pm42,pm43,pm44,pm45,pm46,pm47,pm48,pm49,pm50,pm51,pm52,pm53,pm54,pm55,pm56,pm57,pm58,pm59,pm60,pm61,pm62,pm63,pm64,pm65,pm66,pm67,pm68,pm69,pm70,pm71,pm72,pm73,pm74,pm75,pm76,pm77,pm78,pm79,pm80,pm81,pm82,pm83,pm84,pm85,pm86,pm87,pm88,pm89,pm90,pm91,pm92,pm93,pm94,pm95,pm96,pm97,pm98,pm99,pm100,pm101,pm102,pm103,pm104,pm105,pm106,pm107,pm108,pm109,pm110,pm111,pm112,pm113,pm114,pm115,pm116,pm117,pm118,pm119,pm120,pm121,pm122,pm123,pm124,pm125],q,nm,hm);let(x1,n1)=aKJ([s7,s8,s9,s10,s11,s12,s13],[t7,t8,t9,t10,t11,t12,t13],[pm126,pm127,pm128,pm129,pm130,pm131,pm132,pm133,pm134,pm135,pm136,pm137,pm138,pm139,pm140,pm141,pm142,pm143,pm144,pm145,pm146,pm147,pm148,pm149,pm150,pm151,pm152,pm153,pm154,pm155,pm156,pm157,pm158,pm159,pm160,pm161,pm162,pm163,pm164,pm165,pm166,pm167,pm168,pm169,pm170,pm171,pm172,pm173,pm174,pm175,pm176,pm177,pm178,pm179,pm180,pm181,pm182,pm183,pm184,pm185,pm186,pm187,pm188,pm189,pm190,pm191,pm192,pm193,pm194,pm195,pm196,pm197,pm198,pm199,pm200,pm201,pm202,pm203,pm204,pm205,pm206,pm207,pm208,pm209,pm210,pm211,pm212,pm213,pm214,pm215,pm216,pm217,pm218,pm219,pm220,pm221,pm222,pm223,pm224,pm225,pm226,pm227,pm228,pm229,pm230,pm231,pm232,pm233,pm234,pm235,pm236,pm237,pm238,pm239,pm240,pm241,pm242,pm243,pm244,pm245,pm246,pm247,pm248,pm249,pm250,pm251],q,nm,hm);let(x2,n2)=aKJ([s14,s15,s16,s17,s18,s19,s20],[t14,t15,ud,ue,uf,ug,uh],[pm252,pm253,pm254,pm255,pm256,pm257,pm258,pm259,pm260,pm261,pm262,pm263,pm264,pm265,pm266,pm267,pm268,pm269,pm270,pm271,pm272,pm273,pm274,pm275,pm276,pm277,pm278,pm279,pm280,pm281,pm282,pm283,pm284,pm285,pm286,pm287,pm288,pm289,pm290,pm291,pm292,pm293,pm294,pm295,pm296,pm297,pm298,pm299,pm300,pm301,pm302,pm303,pm304,pm305,pm306,pm307,pm308,pm309,pm310,pm311,pm312,pm313,pm314,pm315,pm316,pm317,pm318,pm319,pm320,pm321,pm322,pm323,pm324,pm325,pm326,pm327,pm328,pm329,pm330,pm331,pm332,pm333,pm334,pm335,pm336,pm337,pm338,pm339,pm340,pm341,pm342,pm343,pm344,pm345,pm346,pm347,pm348,pm349,pm350,pm351,pm352,pm353,pm354,pm355,pm356,pm357,pm358,pm359,pm360,pm361,pm362,pm363,pm364,pm365,pm366,pm367,pm368,pm369,pm370,pm371,pm372,pm373,pm374,pm375,pm376,pm377],q,nm,hm);let(x3,n3)=aKJ([s21,s22,s23,s24,tS,tT,tU],[ui,uj,uk,ul,um,un,uo],[pm378,pm379,pm380,pm381,pm382,pm383,pm384,pm385,pm386,pm387,pm388,pm389,pm390,pm391,pm392,pm393,pm394,pm395,pm396,pm397,pm398,pm399,pm400,pm401,pm402,pm403,pm404,pm405,pm406,pm407,pm408,pm409,pm410,pm411,pm412,pm413,pm414,pm415,pm416,pm417,pm418,pm419,pm420,pm421,pm422,pm423,pm424,pm425,pm426,pm427,pm428,pm429,pm430,pm431,pm432,pm433,pm434,pm435,pm436,pm437,pm438,pm439,pm440,pm441,pm442,pm443,pm444,pm445,pm446,pm447,pm448,pm449,pm450,pm451,pm452,pm453,pm454,pm455,pm456,pm457,pm458,pm459,pm460,pm461,pm462,pm463,pm464,pm465,pm466,pm467,pm468,pm469,pm470,pm471,pm472,pm473,pm474,pm475,pm476,pm477,pm478,pm479,pm480,pm481,pm482,pm483,pm484,pm485,pm486,pm487,pm488,pm489,pm490,pm491,pm492,pm493,pm494,pm495,pm496,pm497,pm498,pm499,pm500,pm501,pm502,pm503],q,nm,hm);let mut cy:felt252=n0+n1+n2+n3;let value:Acc7=match ra(tV){Some(v)=>v,None=>{return -0x100000000000000000000000000000000;},};let(e0,e1,e2,e3,e4,e5,e6,e7)=eE(value,ref cy,q,nm);let tv:Acc7=match ra(up){Some(v)=>v,None=>{return -0x100000000000000000000000000000000;},};let(ut,uu,uv,uw,ux,uy,uz,uA)=eZ(tv,[pm504,pm505,pm506,pm507,pm508,pm509,pm510,pm511],ref cy,q,hm);let(sa,sb)=typed_ntt_regs([x0,x1,x2,x3],[pack(e0,ut),pack(e1,uu),pack(e2,uv),pack(e3,uw),pack(e4,ux),pack(e5,uy),pack(e6,uz),pack(e7,uA)],tw0);let[a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,cJ,cK,cL,cM,cc,cp,cq,cN,cO,cP,cQ,cr,cR,cS,cT,qt,qu,qv]=sa;let[p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,tp,tq,tr,tt,tu,tw,tx,tz,tA,tB,tC,tD,tE]=(*tF).unbox();let(u0,v0,w0)=bN(((p0,a0),((p1,a1),((p2,a2),((p3,a3),((p4,a4),((p5,a5),(p6,a6))))))),q,dv);let(u1,v1,w1)=bN(((p7,a7),((p8,a8),((p9,a9),((p10,cJ),((p11,cK),((p12,cL),(p13,cM))))))),q,dv);let(u2,v2,w2)=bN(((p14,cc),((p15,cp),((tp,cq),((tq,cN),((tr,cO),((tt,cP),(tu,cQ))))))),q,dv);let(u3,v3,w3)=bN(((tw,cr),((tx,cR),((tz,cS),((tA,cT),((tB,qt),((tC,qu),(tD,qv))))))),q,dv);if let qS::Wide(_)=qT(u0){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(v0){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(u1){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(v1){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(u2){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(v2){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(u3){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(v3){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(w0){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(w1){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(w2){return -0x100000000000000000000000000000000;}if let qS::Wide(_)=qT(w3){return -0x100000000000000000000000000000000;}// Both norms use 34-bit slots. Cross-slot carries require a norm above the acceptance bound.
if !cA(tE,sb,q,dv){return -0x100000000000000000000000000000000;}norm_margin(cy)}
impl jU1 of uH<u128,us<0xffffffffffffffffff>>{type DivT=tX<0,0x100000000000000>;type RemT=tX<0,0xfffffffffffffffffe>;}impl jU4 of uH<u128,us<0x10000000000000000000000>>{type DivT=tX<0,0xffffffffff>;type RemT=tX<0,0xffffffffffffffffffffff>;}

// Extract independent centered-digit flags from separated norm lanes.
type N4D1=tX<0,0xc00000000000>;type N4D2=tX<0,0xc0000000000000000000000000000>;type N4P2=tX<0,0xc00000003000>;type N4P3=tX<0,0xc0000000000000000c00000003000>;const N4B:us<17179869184>=17179869184;const N4B3:us<0x40000000000000000000000000>=0x40000000000000000000000000;impl N4Mul1 of uL<PackingZq,us<17179869184>>{type Result=N4D1;}impl N4Mul2 of uL<PackingZq,us<0x40000000000000000000000000>>{type Result=N4D2;}impl N4Add1 of uI<PackingZq,N4D1>{type Result=N4P2;}impl N4Add2 of uI<N4P2,N4D2>{type Result=N4P3;}impl N4Bias2 of uI<N4P2,us<35167192221695>>{type Result=tX<35167192221695,0xdffc000037ff>;}impl N4Bias3 of uI<N4P3,us<0x1ffc00000000000001ffc000007ff>>{type Result=tX<0x1ffc00000000000001ffc000007ff,0xdffc0000000000000dffc000037ff>;}const N4QINV:felt252=0x3ffc000000000087f7800000000000000000000000000000000000000000002;



mod n3a{pub impl H<L,R,const LO:felt252,const HI:felt252> of super::uI<L,R>{type Result=super::tX<LO,HI>;}}
mod n3m{pub impl H<L,R,const LO:felt252,const HI:felt252> of super::uL<L,R>{type Result=super::tX<LO,HI>;}}
#[inline(always)]fn n3add<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->tX<LO,HI>{ur::add::<L,R,n3a::H<L,R,LO,HI>>(l,r)}
#[inline(always)]fn n3mul<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->tX<LO,HI>{ur::mul::<L,R,n3m::H<L,R,LO,HI>>(l,r)}
// In 34-bit slots, 43 * (d + 61q) selects the centered quotient for every
// coefficient that can occur in an accepted norm. Each field sum contains three squares.
#[inline(always)]fn hq3(ma:ae,ta:PackingZq,mb:ae,tb:PackingZq,mc:ae,tc:PackingZq,hm:u128)->felt252{
let da=ur::sub(ma,ta);let db=ur::sub(mb,tb);let dc=ur::sub(mc,tc);
let b:us<17179869184>=17179869184;let b3:us<0x40000000000000000000000000>=0x40000000000000000000000000;
let bd:tX<-0xc00000000000,0x3fffc00000000>=n3mul(db,b);let cd:tX<-0xc0000000000000000000000000000,0x3fffc0000000000000000000000000>=n3mul(dc,b3);
let ab:tX<-0xc00000003000,0x3fffc0000ffff>=n3add(da,bd);let abc:tX<-0xc0000000000000000c00000003000,0x3fffc0000000000003fffc0000ffff>=n3add(ab,cd);
let c:us<0x2dc0f4000000000002dc0f4000b703d>=0x2dc0f4000000000002dc0f4000b703d;let x:tX<0x2d00f4000000000002d00f4000b403d,0x31c0f00000000000031c0f0000c703c>=n3add(abc,c);
let m:us<43>=43;let w:tX<0x78f28fc000000000078f28fc01e3ca3f,0x85b6850000000000085b68500216da14>=n3mul(x,m);let w:u128=upcast(w);let f=w&hm;
let y:felt252=x.into();let v=y-f.into()*0x7cfff000000001099fde0000000000000000000000000000000000000000001;v*v}
// Two-slot form of hq3 for the final pair of coefficients (slot 102 empty).
#[inline(always)]fn hq2(ma:ae,ta:PackingZq,mb:ae,tb:PackingZq,hm:u128)->felt252{
let da=ur::sub(ma,ta);let db=ur::sub(mb,tb);let b:us<17179869184>=17179869184;
let bd:tX<-0xc00000000000,0x3fffc00000000>=n3mul(db,b);let ab:tX<-0xc00000003000,0x3fffc0000ffff>=n3add(da,bd);
let c:us<0x2dc0f4000000000002dc0f4000b703d>=0x2dc0f4000000000002dc0f4000b703d;let x:tX<0x2dc0f4000000000002d00f4000b403d,0x2dc0f40000000000031c0f0000c703c>=n3add(ab,c);
let m:us<43>=43;let w:tX<0x7af68fc000000000078f28fc01e3ca3f,0x7af68fc000000000085b68500216da14>=n3mul(x,m);let w:u128=upcast(w);let f=w&hm;
let y:felt252=x.into();let v=y-f.into()*0x7cfff000000001099fde0000000000000000000000000000000000000000001;v*v}
const N68:NonZero<us<0xfffffffffffffffff>>=0xfffffffffffffffff;
impl N3Div68 of uH<u128,us<0xfffffffffffffffff>>{type DivT=tX<0,0x1000000000000000>;type RemT=tX<0,0xffffffffffffffffe>;}
impl N3Div82 of uH<u128,us<0x400000000000000000000>>{type DivT=tX<0,70368744177663>;type RemT=tX<0,0x3ffffffffffffffffffff>;}

impl RH9S of uJ<tX<1,0x4cf16bc39af3b79c7de8dc14401b001>,us<1>>{type Result=Acc8;}


type P9E=tX<0,0x4cf16bc39af3b79c7de8dc14401b001>;type P9O=tX<1,0x4cf16bc39af3b79c7de8dc14401b001>;
impl C9E of uK<u128,0x4cf16bc39af3b79c7de8dc14401b002>{type LowT=P9E;type HighT=tX<0x4cf16bc39af3b79c7de8dc14401b002,0xffffffffffffffffffffffffffffffff>;}
impl T9O of core::internal::bounded_int::TrimMinHelper<P9E>{type Target=P9O;}



// The top bit gives a representative of the same residue with at least the centered magnitude.
#[inline(always)]fn sg_fast(d0:PackingZq,d1:PackingZq,d2:PackingZq,nm:u128)->felt252{let p=ur::add(ur::add(d0,ur::mul(d1,N4B)),ur::mul(d2,N4B3));let t:u128=upcast(p);let flags=t & nm;let v:felt252=p.into()-flags.into()*N4QINV;v*v}
#[inline(always)]fn norm_margin(cy:felt252)->felt252{let(zh,zl)=match qT(cy+748288838356978437086166757674196429767693469483008){qS::Wide(x)=>x,qS::Narrow(_)=>{return -0x100000000000000000000000000000000;},};// Cross terms are even. The low bit of the next slot carries the diagonal's bit 34.
let(_,z02)=qR(zl&0x7ffffffff000000007ffffffff,N68);let z2f:felt252=z02.into();let zhf:felt252=zh.into();
// z02 + floor(zh/2^76) <= 34034726 exactly when zh + z02*2^76 + 2^128 - 34034727*2^76 lies in [0, 2^128).
zhf+z2f*0x10000000000000000000+0xffffffdf8abd90000000000000000000}

// In the replay window the extracted norm is exact. Each wrongly centered digit
// reduces the rough norm by q*(2*d-q). Stop as soon as acceptance is certain.
#[inline(never)]fn digit_deficit(d:PackingZq)->felt252{
let x:felt252=d.into();let i:Option<tX<0,2046>>=ra(x-6145);
if i.is_some(){x+x-12289}else{0}}
#[inline(never)]fn half_deficit(h:u128,q:NonZero<PackingQ>)->felt252{
let v:Acc8=match ra(h){Some(v)=>v,None=>{return 0;},};
let(a,b,c,d,e,f,g,h,i)=aA(v,q);
digit_deficit(a)+digit_deficit(b)+digit_deficit(c)+digit_deficit(d)+digit_deficit(e)+digit_deficit(f)+digit_deficit(g)+digit_deficit(h)+digit_deficit(i)}
#[inline(never)]fn scalar_recheck(mut margin:felt252,sigbox:@Box<[felt252;60]>,q:NonZero<PackingQ>)->bool{
let band:Option<tX<0,0x5c6241ffffffffffffffffffff>>=ra(margin-0x1000000038dbda0000000000000000000);if band.is_none(){return false;}
let data=(*sigbox).unbox();let mut slots=data.span().slice(0,29);
while let Some(f)=slots.pop_front(){let (h,l)=match qT(*f){qS::Wide(w)=>w,qS::Narrow(x)=>(0,x),};
margin-=(half_deficit(l,q)+half_deficit(h,q))*0x30010000000000000000000;
if let qS::Narrow(_)=qT(margin){return true;}}
false}

#[inline(always)]fn g2s(x0:felt252,x1:felt252)->(u128,u128,u128,u128){match qT(x0){qS::Wide((h0,l0))=>match qT(x1){qS::Wide((h1,l1))=>(h0,l0,h1,l1),qS::Narrow(l1)=>(h0,l0,0,l1),},qS::Narrow(l0)=>match qT(x1){qS::Wide((h1,l1))=>(0,l0,h1,l1),qS::Narrow(l1)=>(0,l0,0,l1),},}}
#[inline(always)]fn g3s(x0:felt252,x1:felt252,x2:felt252)->(u128,u128,u128,u128,u128,u128){match qT(x0){qS::Wide((h0,l0))=>match qT(x1){qS::Wide((h1,l1))=>match qT(x2){qS::Wide((h2,l2))=>(h0,l0,h1,l1,h2,l2),qS::Narrow(l2)=>(h0,l0,h1,l1,0,l2),},qS::Narrow(l1)=>match qT(x2){qS::Wide((h2,l2))=>(h0,l0,0,l1,h2,l2),qS::Narrow(l2)=>(h0,l0,0,l1,0,l2),},},qS::Narrow(l0)=>match qT(x1){qS::Wide((h1,l1))=>match qT(x2){qS::Wide((h2,l2))=>(0,l0,h1,l1,h2,l2),qS::Narrow(l2)=>(0,l0,h1,l1,0,l2),},qS::Narrow(l1)=>match qT(x2){qS::Wide((h2,l2))=>(0,l0,0,l1,h2,l2),qS::Narrow(l2)=>(0,l0,0,l1,0,l2),},},}}
#[inline(always)]fn gs5(x0:felt252,x1:felt252,x2:felt252,x3:felt252,x4:felt252)->(u128,u128,u128,u128,u128,u128,u128,u128,u128,u128){let(h0,l0,h1,l1,h2,l2)=g3s(x0,x1,x2);let(h3,l3,h4,l4)=g2s(x3,x4);(h0,l0,h1,l1,h2,l2,h3,l3,h4,l4)}

