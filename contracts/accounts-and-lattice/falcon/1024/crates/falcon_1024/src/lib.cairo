//! Falcon-1024 (FN-DSA at NIST's level 5) signature verification for Starknet.
//!
//! `Falcon1024Verifier::verify` checks a Falcon-1024 signature over the transaction hash in the
//! Falcon-512 season's hint layout, at n = 1024:
//!
//! - the public key is the NTT-domain key h packed base q, 57 felts;
//! - the signature is packed s1 (57 felts) || the 40-byte salt as two 20-byte little-endian felts
//!   || packed mul_hint = s1 * h (57 felts);
//! - the message point is the standard SHAKE-256 hash-to-point of salt || the felt's 32
//!   little-endian bytes.
//!
//! A signature is valid when NTT(s1) * h_ntt == NTT(mul_hint) pointwise mod q, which binds the
//! hint to s1 * h, and ||message point - mul_hint||^2 + ||s1||^2 <= 70,265,242 over centered
//! coefficients. Checked against falcon.py (tests/).

pub mod falcon;
mod fk;
pub mod fixtures;
pub mod hash_to_point;
pub mod keccak;
pub mod ntt;
pub mod packing;
use pqbench_interface::PqSignatureVerifier;
/// The seven four-word blocks of one half's main NTT output, in order.
#[derive(Copy,Drop)]
pub struct M7{pub b0:pqbench_ntt::F,pub b1:pqbench_ntt::F,pub b2:pqbench_ntt::F,pub b3:pqbench_ntt::F,pub b4:pqbench_ntt::F,pub b5:pqbench_ntt::F,pub b6:pqbench_ntt::F}

pub const PUBKEY_FELTS: u32 = 57;
pub const SIG_FELTS: u32 = 116;

pub impl Falcon1024Verifier of PqSignatureVerifier {
#[inline(never)]
fn verify(message_hash:felt252,public_key:Span<felt252>,signature:Span<felt252>)->bool{
let sbx:Option<@Box<[felt252;116]>>=signature.try_into();
let Some(sbx)=sbx else{return false;};
let[_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,ls,sa,sb,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,lh]=(*sbx).unbox();
let point=
match hash_to_point::hash_to_point(message_hash,sa,sb){
            Some(v) => v,
            None => { return false; },
        };
let s1p=signature;let ps=point.span();let(nq,mk,hm)=packing::cells();
let st=packing::unpack_checked(s1p,sbx,ps,BoxTrait::new((nq,mk,hm)));
let(ev,eo,pnorm)=match packing::ubt(st,ls,lh){
packing::UbtR::Ok(v)=>v,
packing::UbtR::Fail=>{return false;},
        };

if let Err(n)=core::internal::bounded_int::constrain::<_,70265243,packing::SnBound>(pnorm){
if!packing::band_ok(pqbench_ntt::ci::bounded_int::upcast(n),signature,ps){return false;}
}
let pkb:Option<@Box<[felt252;57]>>=public_key.try_into();
let Some(pkb)=pkb else{return false;};
let[_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_,lk]=(*pkb).unbox();
falcon::verify_with_hint(ev,eo.span(),public_key,lk,nq)
    }
}



