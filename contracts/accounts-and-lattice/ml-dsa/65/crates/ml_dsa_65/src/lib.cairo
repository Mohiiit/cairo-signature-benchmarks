//! ML-DSA-65 (NIST FIPS 204, level 3) signature verification for Starknet.
//!
//! `MlDsa65Verifier::verify` is ML-DSA.Verify (FIPS 204, Algorithm 3: the pure variant, with the
//! empty context) over this felt encoding:
//!
//! - the message is the transaction hash, a felt, signed as its 32 big-endian bytes, so
//!   M' = 0x00 || 0x00 || M;
//! - the public key (1,952 bytes) and the signature (3,309 bytes) are packed 31 bytes per felt,
//!   little-endian within each felt, the last felt holding the remainder: 63 and 107 felts. A felt
//!   with any bit set above its bytes is malformed, so every key and signature has one encoding.
//!
//! An account does not verify from scratch: it stores the key's work once (`cache::part`, in
//! parts that fit a transaction each) and checks each transaction with `cache::verify_cached`,
//! which is what the season scores. Written from FIPS 204 and the ML-DSA-44 season's verifier,
//! adapted for the ML-DSA-65 parameter set.

pub mod cache;
pub mod encoding;
pub mod keccak;
pub mod ntt;
pub mod packing;
pub mod sampling;
pub mod verify;
use pqbench_interface::PqSignatureVerifier;

pub const PK_FELTS: u32 = 63;
pub const SIG_FELTS: u32 = 107;

pub impl MlDsa65Verifier of PqSignatureVerifier {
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
