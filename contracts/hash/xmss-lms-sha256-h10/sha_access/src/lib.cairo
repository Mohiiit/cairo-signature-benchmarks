// The pinned core library exposes the compression syscall but keeps its state constructors private.
// This small compatibility module re-exports those primitives for fixed-length RFC hash inputs.
pub use core::sha256::{
    SHA256_INITIAL_STATE, Sha256StateHandle, sha256_state_handle_digest, sha256_state_handle_init,
};
