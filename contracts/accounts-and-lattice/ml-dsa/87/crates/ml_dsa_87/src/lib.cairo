//! ML-DSA-87 (NIST FIPS 204, level 5) signature verification for Starknet.
//!
//! `MlDsa87Verifier::verify` is ML-DSA.Verify (FIPS 204, Algorithm 3: the pure variant, with the
//! empty context) over this felt encoding:
//!
//! - the message is the transaction hash, a felt, signed as its 32 big-endian bytes, so
//!   M' = 0x00 || 0x00 || M;
//! - the public key (2,592 bytes) and the signature (4,627 bytes) are packed 31 bytes per felt,
//!   little-endian within each felt, the last felt holding the remainder: 84 and 150 felts. A felt
//!   with any bit set above its bytes is malformed, so every key and signature has one encoding.
//!
//! An account does not verify from scratch: it stores the key's work once (`cache::part`, in
//! parts that fit a transaction each) and checks each transaction with `cache::verify_cached`,
//! which is what the season scores. Written from FIPS 204 and the ML-DSA-44 season's verifier,
//! and checked against NIST's ACVP vectors and an independent Python reference (tests/).

pub mod cache;
pub mod encoding;
pub mod keccak;
mod k2;
mod fk;
pub mod ntt;
mod nttu;
pub mod packing;
pub mod sampling;
pub mod verify;
mod zread;
mod rowp;
#[derive(Copy, Drop)]
pub(crate) struct Z {
    pub(crate) v: nttu::ZV,
}
#[derive(Copy, Drop)]
pub(crate) struct W {
    pub(crate) v: nttu::RowSum,
}
/// One window of an NTT spectrum: 85 consecutive residues, read as a span through
/// `nttu::window_span`.
#[derive(Copy,Drop)]
pub(crate)struct V{
    pub o0:nttu::Residue,pub o1:nttu::Residue,pub o2:nttu::Residue,pub o3:nttu::Residue,pub o4:nttu::Residue,pub o5:nttu::Residue,pub o6:nttu::Residue,pub o7:nttu::Residue,pub o8:nttu::Residue,pub o9:nttu::Residue,
    pub o10:nttu::Residue,pub o11:nttu::Residue,pub o12:nttu::Residue,pub o13:nttu::Residue,pub o14:nttu::Residue,pub o15:nttu::Residue,pub o16:nttu::Residue,pub o17:nttu::Residue,pub o18:nttu::Residue,pub o19:nttu::Residue,
    pub o20:nttu::Residue,pub o21:nttu::Residue,pub o22:nttu::Residue,pub o23:nttu::Residue,pub o24:nttu::Residue,pub o25:nttu::Residue,pub o26:nttu::Residue,pub o27:nttu::Residue,pub o28:nttu::Residue,pub o29:nttu::Residue,
    pub o30:nttu::Residue,pub o31:nttu::Residue,pub o32:nttu::Residue,pub o33:nttu::Residue,pub o34:nttu::Residue,pub o35:nttu::Residue,pub o36:nttu::Residue,pub o37:nttu::Residue,pub o38:nttu::Residue,pub o39:nttu::Residue,
    pub o40:nttu::Residue,pub o41:nttu::Residue,pub o42:nttu::Residue,pub o43:nttu::Residue,pub o44:nttu::Residue,pub o45:nttu::Residue,pub o46:nttu::Residue,pub o47:nttu::Residue,pub o48:nttu::Residue,pub o49:nttu::Residue,
    pub o50:nttu::Residue,pub o51:nttu::Residue,pub o52:nttu::Residue,pub o53:nttu::Residue,pub o54:nttu::Residue,pub o55:nttu::Residue,pub o56:nttu::Residue,pub o57:nttu::Residue,pub o58:nttu::Residue,pub o59:nttu::Residue,
    pub o60:nttu::Residue,pub o61:nttu::Residue,pub o62:nttu::Residue,pub o63:nttu::Residue,pub o64:nttu::Residue,pub o65:nttu::Residue,pub o66:nttu::Residue,pub o67:nttu::Residue,pub o68:nttu::Residue,pub o69:nttu::Residue,
    pub o70:nttu::Residue,pub o71:nttu::Residue,pub o72:nttu::Residue,pub o73:nttu::Residue,pub o74:nttu::Residue,pub o75:nttu::Residue,pub o76:nttu::Residue,pub o77:nttu::Residue,pub o78:nttu::Residue,pub o79:nttu::Residue,
    pub o80:nttu::Residue,pub o81:nttu::Residue,pub o82:nttu::Residue,pub o83:nttu::Residue,pub o84:nttu::Residue,
}
use pqbench_interface::PqSignatureVerifier;

pub const PK_FELTS: u32 = 84;
pub const SIG_FELTS: u32 = 150;

pub impl MlDsa87Verifier of PqSignatureVerifier {
    fn verify(message_hash: felt252, public_key: Span<felt252>, signature: Span<felt252>) -> bool {
        let pk = match encoding::felts_to_bytes(public_key, verify::PK_BYTES) {
            Some(bytes) => bytes,
            None => { return false; },
        };
        let sig = match encoding::felts_to_bytes(signature, verify::SIG_BYTES) {
            Some(bytes) => bytes,
            None => { return false; },
        };
        verify::verify_internal(pk.span(), encoding::message_prime(message_hash).span(), sig.span())
    }
}
