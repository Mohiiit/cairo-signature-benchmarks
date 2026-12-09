pub mod address;
pub mod encoding;
pub mod fixtures;
pub mod fors;
pub mod lanes;
pub mod shake;
pub mod verify;
pub mod wots;
pub mod xmss;
use pqbench_interface::PqSignatureVerifier;
pub const PUBKEY_FELTS:u32=2;
pub const SIG_FELTS:u32=254;
pub impl SlhDsa128sVerifier of PqSignatureVerifier {
#[inline(always)]
fn verify(message_hash:felt252,public_key:Span<felt252>,signature:Span<felt252>)->bool {
lanes::verify_account(message_hash,public_key,signature)
}
}
