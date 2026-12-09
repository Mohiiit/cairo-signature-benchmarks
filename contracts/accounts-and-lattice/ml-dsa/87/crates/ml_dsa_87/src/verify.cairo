//! ML-DSA-87 verification over bytes (FIPS 204, Algorithm 8), from scratch or from the work that
//! depends only on the public key (tr, A_hat and t1_hat), which an account does once
//! (cache.cairo).
use crate::keccak;
use crate::fk;
use crate::packing;
use crate::nttu;

use keccak::shake256;
use crate::ntt::{intt, ntt, row};
use packing::{hint_valid, t1_scaled, use_hints, w1_encode, z_unpack};
use crate::sampling::{expand_a, sample_in_ball};
use corelib_imports::bounded_int::{AddHelper,BoundedInt as B,upcast};
use corelib_imports::bounded_int::bounded_int::add;

pub const PK_BYTES: u32 = 2592;
pub const SIG_BYTES: u32 = 4627;
pub const C_TILDE_BYTES: u32 = 64;
const T1_BYTES: u32 = 320;
const Z_BYTES: u32 = 640;
const HINT_AT: u32 = 4544; // 64 + 7 * 640
pub(crate) const OMEGA: u32 = 75;

/// tr = H(pk, 64) (Algorithm 8, step 6).
pub fn tr(pk: Span<u8>) -> Array<u8> {
    shake256(pk, 64)
}

/// NTT(t1[i] * 2^d) for each of the key's 8 rows.
pub fn t1_hat(pk: Span<u8>) -> Array<Span<felt252>> {
    let mut out: Array<Span<felt252>> = array![];
    let mut i = 0;
    while i != 8 {
        out.append(ntt(t1_scaled(pk.slice(32 + T1_BYTES * i, T1_BYTES)).span()).span());
        i += 1;
    }
    out
}

/// ML-DSA.Verify_internal (Algorithm 8) on M', from scratch.
pub fn verify_internal(pk: Span<u8>, message_prime: Span<u8>, sig: Span<u8>) -> bool {
    if pk.len() != PK_BYTES {
        return false;
    }
    let tr = tr(pk);
    verify_with(tr.span(), expand_a(pk.slice(0, 32)).span(), t1_hat(pk).span(), message_prime, sig)
}

/// Algorithm 8 from mu = H(tr || M', 64) on, from scratch: FIPS 204's external-mu form.
pub fn verify_mu(pk: Span<u8>, mu: Span<u8>, sig: Span<u8>) -> bool {
    if pk.len() != PK_BYTES || mu.len() != 64 {
        return false;
    }
    check(expand_a(pk.slice(0, 32)).span(), t1_hat(pk).span(), mu, sig)
}

/// Algorithm 8 on M' from the key's work: tr, A_hat (56 polynomials, row by row) and t1_hat (8).
pub fn verify_with(
    tr: Span<u8>, a_hat: Span<Span<felt252>>, t1_hat: Span<Span<felt252>>, message_prime: Span<u8>,
    sig: Span<u8>,
) -> bool {
    let mut input: Array<u8> = array![];
    input.append_span(tr);
    input.append_span(message_prime);
    let mu = shake256(input.span(), 64);
    check(a_hat, t1_hat, mu.span(), sig)
}

/// The signature against mu. The checks that need no hashing (length, the hint, ||z||inf) come
/// first.
fn check(a_hat: Span<Span<felt252>>, t1_hat: Span<Span<felt252>>, mu: Span<u8>, sig: Span<u8>) -> bool {
    if sig.len() != SIG_BYTES {
        return false;
    }
    let hint = sig.slice(HINT_AT, OMEGA + 8);
    if !hint_valid(hint) {
        return false;
    }
    let mut z_hat: Array<Span<felt252>> = array![];
    let mut j = 0;
    while j != 7 {
        match z_unpack(sig.slice(C_TILDE_BYTES + Z_BYTES * j, Z_BYTES)) {
            Some(z) => z_hat.append(ntt(z.span()).span()),
            None => { break; },
        }
        j += 1;
    }
    if z_hat.len() != 7 {
        return false;
    }
    let z_hat = z_hat.span();
    let c_tilde = sig.slice(0, C_TILDE_BYTES);
    let c_hat = ntt(sample_in_ball(c_tilde).span());
    let mut h_input: Array<u8> = array![];
    h_input.append_span(mu);
    let mut first: u32 = 0;
    let mut i = 0;
    while i != 8 {
        let w_approx = intt(row(a_hat.slice(7 * i, 7), z_hat, c_hat.span(), *t1_hat.at(i)).span());
        let end: u32 = (*hint.at(OMEGA + i)).into();
        let w1 = use_hints(w_approx.span(), hint.slice(first, end - first));
        w1_encode(w1.span(), ref h_input);
        first = end;
        i += 1;
    }
    shake256(h_input.span(), C_TILDE_BYTES).span() == c_tilde
}
#[inline(never)]
fn vrow(sums:Span<crate::W>,s:u32,l:u32,pos:@Array<u8>,iq:nttu::IQ,um:u128,hpc:Span<packing::HintPos>,hd:Span<felt252>,hq:packing::HQ,ref h_lanes:Array<u128>,ref t:felt252){
let row=match corelib_imports::array::array_slice(pos,s,l){
Some(r)=>r.span(),
None=>{t+=512;return;},
};
let(w_approx,blk)=nttu::intt_row(sums,iq,um);
t+=packing::w1_lanes(w_approx.span(),blk,row,hpc,hd,hq,ref h_lanes).into();
}
#[inline(never)]pub fn verify_decoded(
tr:[crate::fk::u;8],rows:Span<felt252>,rows_b:Span<felt252>,last:[felt252;2],message_hash:felt252,c_tilde:[crate::fk::u;8],
z:Span<nttu::ZP>,lens:[u8;8],pos:@Array<u8>,p:[(u128,u128);6],
) -> bool {
let(mu,ball,more)=keccak::mu_ball_first(tr,message_hash,c_tilde);
let[m0,m1,m2,m3,m4,m5,m6,m7]=mu;let mu=(keccak::lp(m0,m1),keccak::lp(m5,m6),keccak::lp(m2,m3),upcast(m4),upcast(m7));
let[c0,c1,c2,c3,c4,c5,c6,c7]=c_tilde;let cl=(fk::aa(c0,c1),fk::aa(c2,c3),fk::aa(c5,c6),c4,c7);
let mut cs=crate::sampling::sample_in_ball_first(ball,more,tr,message_hash,c_tilde).span();
let qn=nttu::qn_cell();
let zw=nttu::zw_cell();
let c_hat=nttu::ntt_z(ref cs,qn,zw).unwrap();
let mut zs=z;
let z_hat:[nttu::Spectrum;7]=[nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap(),nttu::ntt_z(ref zs,qn,zw).unwrap()];
let[wa,wb]=crate::rowp::row_sums8(rows,rows_b,last,z_hat,c_hat,p);
let a0=wa.span();let mut o0=a0;match o0.pop_front(){Some(_)=>{},None=>{return false;}}let mut a1=o0;match a1.pop_front(){Some(_)=>{},None=>{return false;}}let mut o1=a1;match o1.pop_front(){Some(_)=>{},None=>{return false;}}
let a2=wb.span();let mut o2=a2;match o2.pop_front(){Some(_)=>{},None=>{return false;}}let mut a3=o2;match a3.pop_front(){Some(_)=>{},None=>{return false;}}let mut o3=a3;match o3.pop_front(){Some(_)=>{},None=>{return false;}}
let mut h_lanes:Array<u128>=array![];
let iq=nttu::iq_cells();
let um=packing::um_cell();
let hq=packing::hqc();
let hpc=packing::hint_positions();
let hd=packing::HD.span();
let[l0,l1,l2,l3,l4,l5,l6,l7]=lens;
let mut t:felt252=-2048;vrow(a0,0,l0.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s1=u8b(l0);vrow(o0,upcast(s1),l1.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s2=add(s1,u8b(l1));vrow(a1,upcast(s2),l2.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s3=add(s2,u8b(l2));vrow(o1,upcast(s3),l3.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s4=add(s3,u8b(l3));vrow(a2,upcast(s4),l4.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s5=add(s4,u8b(l4));vrow(o2,upcast(s5),l5.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s6=add(s5,u8b(l5));vrow(a3,upcast(s6),l6.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
let s7=add(s6,u8b(l6));vrow(o3,upcast(s7),l7.into(),pos,iq,um,hpc,hd,hq,ref h_lanes,ref t);
keccak::pairs_check(mu,h_lanes.span(),cl,t)
}
type VB=B<0,255>;
#[inline(always)]
fn u8b(x:u8)->VB{upcast(x)}
impl V2 of AddHelper<VB,VB>{type Result=B<0,510>;}impl V3 of AddHelper<B<0,510>,VB>{type Result=B<0,765>;}impl V4 of AddHelper<B<0,765>,VB>{type Result=B<0,1020>;}impl V5 of AddHelper<B<0,1020>,VB>{type Result=B<0,1275>;}impl V6 of AddHelper<B<0,1275>,VB>{type Result=B<0,1530>;}impl V7 of AddHelper<B<0,1530>,VB>{type Result=B<0,1785>;}
