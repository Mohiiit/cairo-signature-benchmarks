//! Modular Number-Theoretic Transform (NTT) for Starknet.
//!
//! A reusable, scheme-agnostic NTT engine optimized for the Cairo cost model: butterfly
//! arithmetic runs natively in `felt252` (one field multiplication and a few additions per
//! butterfly, no per-operation modular reduction), and reduction happens in at most two
//! u128 passes per transform — [`engine::ntt_lazy`] skips the forward transform's final
//! pass entirely and reports the exact output bound instead. See `engine` for the
//! algorithm and its safety argument, which is additionally proven executable by
//! `scripts/gen_ntt_tables.py`.
//!
//! Parameter sets plug in through [`engine::NttConfig`]: a modulus, root tables, and a
//! leaf permutation. [`falcon512`] provides the Falcon-512 set (q = 12289, n = 512,
//! tprest/falcon.py interop convention — the same transform s2morrow uses); other
//! lattice schemes (Falcon-1024, ML-DSA) can define their own config without touching
//! the engine. [`falcon512_fast::ntt_falcon512_fast_unchecked`] is the generated,
//! fixed-parameter forward path for callers that already hold canonical Falcon-512
//! coefficients. Its name makes the unchecked `[0, q)` input precondition explicit.

#[derive(Copy,Drop)]pub struct L{pub value:felt252,}
pub mod bitrev;
pub mod engine;
pub mod falcon512;
pub mod falcon512_fast;
pub mod roots;
pub mod roots_felt;
pub mod roots_scaled;

pub use engine::{NttConfig, intt, ntt, ntt_lazy, reduce_felt};
pub use falcon512_fast::{ad,aM,aw,ntt_falcon512_fast_u16_unchecked,ntt_falcon512_fast_unchecked,};

pub mod typed_ntt;

/// Packed two-lane Falcon transform output with a bounded arithmetic payload.
#[derive(Copy, Drop)]
pub struct W {
    /// Integer value used for the checked packed-coordinate product relation.
    pub value: typed_ntt::RawWord,
}

/// Packed transform input with its original bounded integer payload.
#[derive(Copy,Drop)]
pub struct I { pub value: typed_ntt::RawInput }

#[derive(Copy,Drop)]pub struct J{pub a:I,pub b:I,pub c:I,pub d:I,pub e:I,pub f:I,pub g:I,pub h:I,pub i:I,pub j:I,pub k:I,pub l:I,pub m:I,pub n:I,pub o:I,pub p:I,pub q:I,pub r:I,pub s:I,pub t:I,pub u:I,pub v:I,pub w:I,pub x:I,pub y:I,pub z:I,pub A:I,pub B:I,pub C:I,pub D:I,pub E:I,pub F:I,pub G:I,pub H:I,pub I:I,pub J:I,pub K:I,pub L:I,pub M:I,pub N:I,pub O:I,pub P:I,pub Q:I,pub R:I,pub S:I,pub T:I,pub U:I,pub V:I,pub W:I,pub X:I,pub Y:I,pub Z:I,pub aa:I,pub ab:I,pub ac:I,pub ad:I,pub ae:I,pub af:I,pub ag:I,pub ah:I,pub ai:I,pub aj:I,pub ak:I,pub al:I,pub am:I,pub an:I,pub ao:I,pub ap:I,pub aq:I,pub ar:I,pub at:I,pub au:I,pub av:I,pub aw:I,pub ax:I,pub ay:I,pub az:I,pub aA:I,pub aB:I,pub aC:I,pub aD:I,pub aE:I,pub aF:I,pub aG:I,pub aH:I,pub aI:I,pub aJ:I,pub aK:I,pub aL:I,pub aM:I,pub aN:I,pub aO:I,pub aP:I,pub aQ:I,pub aR:I,pub aS:I,pub aT:I,pub aU:I,pub aV:I,pub aW:I,pub aX:I,pub aY:I,pub aZ:I,pub ba:I,pub bb:I,pub bc:I,pub bd:I,pub be:I,pub bf:I,pub bg:I,pub bh:I,pub bi:I,pub bj:I,pub bk:I,pub bl:I,pub bm:I,pub bn:I,pub bo:I,pub bp:I,pub bq:I,pub br:I,pub bs:I,pub bt:I,pub bu:I,pub bv:I,pub bw:I}

#[derive(Copy,Drop)]pub struct K{pub value:[[W;3];6]}
