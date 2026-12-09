use crate::fk;
use corelib_imports::bounded_int::{BoundedInt,DivRemHelper,UnitInt,bounded_int_div_rem,upcast};
//! SHAKE-128 and SHAKE-256 (FIPS 202) for ML-DSA, on the Keccak-f[1600] permutation from
//! OpenZeppelin's Falcon-512 crate (crates/falcon_512/src/hashing/shake256.cairo), copied here so
//! this crate stands alone. `absorb` takes a whole input with SHAKE's padding; `squeeze` reads a
//! block of output, and a sampler that needs more permutes the state for the next block.

const MASK64: u128 = 0xffffffffffffffff;

/// Keccak-f[1600] round constants (FIPS 202, Table 1).
const ROUND_CONSTANTS: [u128; 24] = [
    0x0000000000000001, 0x0000000000008082, 0x800000000000808a, 0x8000000080008000,
    0x000000000000808b, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009,
    0x000000000000008a, 0x0000000000000088, 0x0000000080008009, 0x000000008000000a,
    0x000000008000808b, 0x800000000000008b, 0x8000000000008089, 0x8000000000008003,
    0x8000000000008002, 0x8000000000000080, 0x000000000000800a, 0x800000008000000a,
    0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008,
];

/// Rotate a 64-bit lane left, given `pow = 2^r` with 0 < r < 64. The widened felt
/// product `x * 2^r < 2^127` splits at bit 64 into the bits that stay (`lo`) and the
/// bits that wrap to the bottom (`hi`); they occupy disjoint positions, so `lo + hi`
/// is the rotation.
#[inline(always)]
fn rotl(x: u128, pow: felt252, two64: NonZero<u128>) -> u128 {
    let wide: u128 = (x.into() * pow).try_into().unwrap();
    let (hi, lo) = DivRem::div_rem(wide, two64);
    lo + hi
}

/// Keccak-f[1600] on 25 lanes, by `fk`'s packed permutation.
#[inline(always)]
pub fn keccak_f1600(state: [u128; 25]) -> [u128; 25] {
fk::keccak_f1600(BoxTrait::new(state)).unbox()
}

/// Keccak-f[1600]: 24 rounds of θ, ρ, π, χ, ι on the 25-lane state, fully unrolled
/// over lane locals. The ρ+π terms read `b[dst] = rotl(a[src] ^ d[src mod 5], ρ[dst])`
/// with the π source indices and ρ offsets from FIPS 202, precomposed per destination.
/// The lane-by-lane reference form of `keccak_f1600`.
pub fn keccak_f1600_ref(state: [u128; 25]) -> [u128; 25] {
    let two64: NonZero<u128> = 0x10000000000000000_u128.try_into().unwrap();
    let mut s = state;
    for rc in ROUND_CONSTANTS.span() {
        let rc = *rc;
        let [
            s00,
            s01,
            s02,
            s03,
            s04,
            s05,
            s06,
            s07,
            s08,
            s09,
            s10,
            s11,
            s12,
            s13,
            s14,
            s15,
            s16,
            s17,
            s18,
            s19,
            s20,
            s21,
            s22,
            s23,
            s24,
        ] =
            s;

        // theta: column parities and the per-column mixing term d[x] = c[x-1] ^ rotl(c[x+1], 1).
        let c0 = s00 ^ s05 ^ s10 ^ s15 ^ s20;
        let c1 = s01 ^ s06 ^ s11 ^ s16 ^ s21;
        let c2 = s02 ^ s07 ^ s12 ^ s17 ^ s22;
        let c3 = s03 ^ s08 ^ s13 ^ s18 ^ s23;
        let c4 = s04 ^ s09 ^ s14 ^ s19 ^ s24;
        let d0 = c4 ^ rotl(c1, 0x2, two64);
        let d1 = c0 ^ rotl(c2, 0x2, two64);
        let d2 = c1 ^ rotl(c3, 0x2, two64);
        let d3 = c2 ^ rotl(c4, 0x2, two64);
        let d4 = c3 ^ rotl(c0, 0x2, two64);

        // theta (fused) + rho + pi, straight into destination order.
        let b00 = s00 ^ d0;
        let b01 = rotl(s06 ^ d1, 0x100000000000, two64);
        let b02 = rotl(s12 ^ d2, 0x80000000000, two64);
        let b03 = rotl(s18 ^ d3, 0x200000, two64);
        let b04 = rotl(s24 ^ d4, 0x4000, two64);
        let b05 = rotl(s03 ^ d3, 0x10000000, two64);
        let b06 = rotl(s09 ^ d4, 0x100000, two64);
        let b07 = rotl(s10 ^ d0, 0x8, two64);
        let b08 = rotl(s16 ^ d1, 0x200000000000, two64);
        let b09 = rotl(s22 ^ d2, 0x2000000000000000, two64);
        let b10 = rotl(s01 ^ d1, 0x2, two64);
        let b11 = rotl(s07 ^ d2, 0x40, two64);
        let b12 = rotl(s13 ^ d3, 0x2000000, two64);
        let b13 = rotl(s19 ^ d4, 0x100, two64);
        let b14 = rotl(s20 ^ d0, 0x40000, two64);
        let b15 = rotl(s04 ^ d4, 0x8000000, two64);
        let b16 = rotl(s05 ^ d0, 0x1000000000, two64);
        let b17 = rotl(s11 ^ d1, 0x400, two64);
        let b18 = rotl(s17 ^ d2, 0x8000, two64);
        let b19 = rotl(s23 ^ d3, 0x100000000000000, two64);
        let b20 = rotl(s02 ^ d2, 0x4000000000000000, two64);
        let b21 = rotl(s08 ^ d3, 0x80000000000000, two64);
        let b22 = rotl(s14 ^ d4, 0x8000000000, two64);
        let b23 = rotl(s15 ^ d0, 0x20000000000, two64);
        let b24 = rotl(s21 ^ d1, 0x4, two64);

        // chi (complement as MASK64 - b), with iota folded into lane 0.
        s =
            [
                b00 ^ ((MASK64 - b01) & b02) ^ rc, b01 ^ ((MASK64 - b02) & b03),
                b02 ^ ((MASK64 - b03) & b04), b03 ^ ((MASK64 - b04) & b00),
                b04 ^ ((MASK64 - b00) & b01), b05 ^ ((MASK64 - b06) & b07),
                b06 ^ ((MASK64 - b07) & b08), b07 ^ ((MASK64 - b08) & b09),
                b08 ^ ((MASK64 - b09) & b05), b09 ^ ((MASK64 - b05) & b06),
                b10 ^ ((MASK64 - b11) & b12), b11 ^ ((MASK64 - b12) & b13),
                b12 ^ ((MASK64 - b13) & b14), b13 ^ ((MASK64 - b14) & b10),
                b14 ^ ((MASK64 - b10) & b11), b15 ^ ((MASK64 - b16) & b17),
                b16 ^ ((MASK64 - b17) & b18), b17 ^ ((MASK64 - b18) & b19),
                b18 ^ ((MASK64 - b19) & b15), b19 ^ ((MASK64 - b15) & b16),
                b20 ^ ((MASK64 - b21) & b22), b21 ^ ((MASK64 - b22) & b23),
                b22 ^ ((MASK64 - b23) & b24), b23 ^ ((MASK64 - b24) & b20),
                b24 ^ ((MASK64 - b20) & b21),
            ];
    }
    s
}

/// SHAKE-128's rate: 168 bytes (21 lanes).
pub const SHAKE128_RATE: u32 = 168;
/// SHAKE-256's rate: 136 bytes (17 lanes).
pub const SHAKE256_RATE: u32 = 136;

/// The state after absorbing `input` at `rate` bytes, padded with SHAKE's domain bits 0x1F,
/// zeros, and 0x80 in the block's last byte (pad10*1).
pub fn absorb(input: Span<u8>, rate: u32) -> [u128; 25] {
    let lanes = rate / 8;
    let mut state = [0_u128; 25];
    let mut rest = input;
    while rest.len() >= rate {
        state = keccak_f1600(xor_block(state, rest.slice(0, rate), lanes));
        rest = rest.slice(rate, rest.len() - rate);
    }
    let mut last: Array<u8> = array![];
    last.append_span(rest);
    if last.len() == rate - 1 {
        last.append(0x9f);
    } else {
        last.append(0x1f);
        while last.len() != rate - 1 {
            last.append(0);
        }
        last.append(0x80);
    }
    keccak_f1600(xor_block(state, last.span(), lanes))
}

/// The first `lanes` lanes of the state as bytes, each lane little-endian: a block of output.
#[inline(never)]
pub fn squeeze(state: [u128; 25], lanes: u32) -> Array<u8> {
    let byte: NonZero<u128> = 256_u128.try_into().unwrap();
let z=crate::cache::oz();
let mut out:Array<u8>=crate::cache::ea();
let mut lane=z;
    for s in state.span() {
        if lane == lanes {
            break;
        }
        let mut rest: u128 = *s;
let mut k=z;
        while k != 8 {
            let (above, low) = DivRem::div_rem(rest, byte);
            out.append(low.try_into().unwrap());
            rest = above;
            k += 1;
        }
        lane += 1;
    }
    out
}

/// SHAKE-256 of `input`, `out_bytes` long.
pub fn shake256(input: Span<u8>, out_bytes: u32) -> Array<u8> {
    let mut state = absorb(input, SHAKE256_RATE);
    let mut out: Array<u8> = array![];
    loop {
        let block = squeeze(state, SHAKE256_RATE / 8);
        let take = if out_bytes - out.len() < SHAKE256_RATE {
            out_bytes - out.len()
        } else {
            SHAKE256_RATE
        };
        out.append_span(block.span().slice(0, take));
        if out.len() == out_bytes {
            break;
        }
        state = keccak_f1600(state);
    }
    out
}

/// XOR a block into the state: its first 17 lanes, and 4 more at SHAKE-128's rate.
fn xor_block(state: [u128; 25], block: Span<u8>, lanes: u32) -> [u128; 25] {
    let [
        s0,
        s1,
        s2,
        s3,
        s4,
        s5,
        s6,
        s7,
        s8,
        s9,
        s10,
        s11,
        s12,
        s13,
        s14,
        s15,
        s16,
        s17,
        s18,
        s19,
        s20,
        s21,
        s22,
        s23,
        s24,
    ] =
        state;
    let mut b = block;
    let s0 = s0 ^ lane(ref b);
    let s1 = s1 ^ lane(ref b);
    let s2 = s2 ^ lane(ref b);
    let s3 = s3 ^ lane(ref b);
    let s4 = s4 ^ lane(ref b);
    let s5 = s5 ^ lane(ref b);
    let s6 = s6 ^ lane(ref b);
    let s7 = s7 ^ lane(ref b);
    let s8 = s8 ^ lane(ref b);
    let s9 = s9 ^ lane(ref b);
    let s10 = s10 ^ lane(ref b);
    let s11 = s11 ^ lane(ref b);
    let s12 = s12 ^ lane(ref b);
    let s13 = s13 ^ lane(ref b);
    let s14 = s14 ^ lane(ref b);
    let s15 = s15 ^ lane(ref b);
    let s16 = s16 ^ lane(ref b);
    if lanes == 17 {
        return [
            s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12, s13, s14, s15, s16, s17, s18,
            s19, s20, s21, s22, s23, s24,
        ];
    }
    let s17 = s17 ^ lane(ref b);
    let s18 = s18 ^ lane(ref b);
    let s19 = s19 ^ lane(ref b);
    let s20 = s20 ^ lane(ref b);
    [
        s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12, s13, s14, s15, s16, s17, s18, s19,
        s20, s21, s22, s23, s24,
    ]
}

/// The next 8 bytes as a little-endian lane.
#[inline(always)]
fn lane(ref bytes: Span<u8>) -> u128 {
    let [b0, b1, b2, b3, b4, b5, b6, b7] = (*bytes.multi_pop_front::<8>().unwrap()).unbox();
    let v: felt252 = b0.into()
        + 0x100 * b1.into()
        + 0x10000 * b2.into()
        + 0x1000000 * b3.into()
        + 0x100000000 * b4.into()
        + 0x10000000000 * b5.into()
        + 0x1000000000000 * b6.into()
        + 0x100000000000000 * b7.into();
    v.try_into().unwrap()
}
#[inline(always)]pub(crate)fn mu_and_ball_rate(tr:[HW64;8],message_hash:felt252,c_tilde:[HW64;8])->([u64;8],[HW64;10],[u128;7]){let(m,b,t)=mu_ball_first(tr,message_hash,c_tilde);(m,b,crate::k2::tail7(t))}
#[inline(always)]pub(crate)fn mu_ball_first(tr:[HW64;8],message_hash:felt252,c_tilde:[HW64;8])->([u64;8],[HW64;10],crate::k2::Tail){
let m:u256=message_hash.into();
let rh=core::integer::u128_byte_reverse(m.high);
let rl=core::integer::u128_byte_reverse(m.low);
let(h1,h0)=bounded_int_div_rem(rh,M48N);
let(h2,h1)=bounded_int_div_rem(h1,HW64N);
let(r1,r0)=bounded_int_div_rem(rl,M48N);
let(r2,r1)=bounded_int_div_rem(r1,HW64N);
let[t0,t1,t2,t3,t4,t5,t6,t7]=tr;
let[c0,c1,c2,c3,c4,c5,c6,c7]=c_tilde;
let(w,raw,dn)=crate::k2::rate_first([
fk::aa(t0,c0),fk::aa(t1,c1),fk::aa(t2,c2),fk::aa(t3,c3),fk::aa(t4,c4),fk::aa(t5,c5),fk::aa(t6,c6),fk::aa(t7,c7),
upcast(cb::add::<M64S,Qd,MA8>(cb::mul::<C48,Qf,MM16>(h0,M16K),M1F64)),upcast(h1),upcast(cb::add::<M64S,C16,MA10>(cb::mul::<C48,Qf,MM16>(r0,M16K),h2)),upcast(r1),upcast(cb::add::<C16,Qh,MA12>(r2,M1F16)),
]);
let[w0,w1,w2,w3,w4,w5,w6,w7,w8,w9]=w;
let[(h0,l0),(h1,l1),(h2,l2),(h3,l3),(h4,l4),(h5,l5),(h6,l6),(h7,l7),(h8,_),(h9,_)]=
[sp(w0,dn),sp(w1,dn),sp(w2,dn),sp(w3,dn),sp(w4,dn),sp(w5,dn),sp(w6,dn),sp(w7,dn),sp(w8,dn),sp(w9,dn)];
([upcast(l0),upcast(l1),upcast(l2),upcast(l3),upcast(l4),upcast(l5),upcast(l6),upcast(l7)],[h0,h1,h2,h3,h4,h5,h6,h7,h8,h9],raw)
}
pub(crate)type HW64=BoundedInt<0,0xffffffffffffffff>;
type M80=BoundedInt<0,0xffffffffffffffffffff>;
type M64S=BoundedInt<0,0xffffffffffff0000>;
impl MD48 of DivRemHelper<u128,Qb>{type DivT=M80;type RemT=C48;}
impl MD64 of DivRemHelper<M80,Qa>{type DivT=C16;type RemT=HW64;}
impl MM16 of cb::MulHelper<C48,Qf>{type Result=M64S;}
impl MA8 of cb::AddHelper<M64S,Qd>{type Result=BoundedInt<0x1f0000000000000000,0x1fffffffffffff0000>;}
impl MA10 of cb::AddHelper<M64S,C16>{type Result=HW64;}
impl MA12 of cb::AddHelper<C16,Qh>{type Result=BoundedInt<0x1f0000,0x1fffff>;}
const M48N:NonZero<Qb>=0x1000000000000;
const M16K:Qf=0x10000;
const M1F64:Qd=0x1f0000000000000000;
const M1F16:Qh=0x1f0000;
impl HW64D of DivRemHelper<u128,Qa>{
type DivT=HW64;
type RemT=HW64;
}
const HW64N:NonZero<Qa>=0x10000000000000000;
#[inline(always)]
pub(crate)fn hb(w:u128)->(HW64,u64){let(h,l)=bounded_int_div_rem(w,HW64N);(h,upcast(l))}

#[inline(always)]pub(crate)fn lanes8t(f0:felt252,w0:felt252,w1:felt252,w2:felt252)->Option<[HW64;8]>{
let v:u256=f0.into();
let vh=match cb::constrain::<u128,0x8000000000000000000000000000000,T123>(v.high){Ok(x)=>x,Err(_)=>{return None;},};
let(l1,l0)=bounded_int_div_rem(v.low,HW64N);
let(t,l2)=bounded_int_div_rem(vh,HW64N);
let w0:TQ69=corelib_imports::bounded_int::downcast(w0)?;
let w1:TQ98=corelib_imports::bounded_int::downcast(w1)?;
let w2:TQ94=corelib_imports::bounded_int::downcast(w2)?;
let(h3,l4)=bounded_int_div_rem(w0,HW64N);
let(l6l,l5)=bounded_int_div_rem(w1,HW64N);
let(l7,l6h)=bounded_int_div_rem(w2,TQ30N);
let l3=cb::add::<C59,C59Hi,T59A>(t,cb::mul::<C5,Qe,T59M>(h3,T59K));
let l6=cb::add::<TQ34,TQ64Hi,TQA>(l6l,cb::mul::<TQ30,Qg,TQM>(l6h,TQ34K));
Some([l0,l1,l2,l3,l4,l5,l6,l7])
}
type TQ69=BoundedInt<0,0x1fffffffffffffffff>;
type TQ98=BoundedInt<0,0x3ffffffffffffffffffffffff>;
type TQ94=BoundedInt<0,0x3fffffffffffffffffffffff>;
type TQ34=BoundedInt<0,0x3ffffffff>;
type TQ30=BoundedInt<0,0x3fffffff>;
type TQ64Hi=BoundedInt<0,0xfffffffc00000000>;
impl TQ69D of DivRemHelper<TQ69,Qa>{type DivT=C5;type RemT=HW64;}
impl TQ98D of DivRemHelper<TQ98,Qa>{type DivT=TQ34;type RemT=HW64;}
impl TQ94D of DivRemHelper<TQ94,Qi>{type DivT=HW64;type RemT=TQ30;}
impl TQM of cb::MulHelper<TQ30,Qg>{type Result=TQ64Hi;}
impl TQA of cb::AddHelper<TQ34,TQ64Hi>{type Result=HW64;}
const TQ30N:NonZero<Qi>=0x40000000;
const TQ34K:Qg=0x400000000;
type C123=BoundedInt<0,0x7ffffffffffffffffffffffffffffff>;
type C118=BoundedInt<0,0x3fffffffffffffffffffffffffffff>;
type C59=BoundedInt<0,0x7ffffffffffffff>;
type C54=BoundedInt<0,0x3fffffffffffff>;
type C5=BoundedInt<0,31>;
type C59Hi=BoundedInt<0,0xf800000000000000>;
impl T123 of cb::ConstrainHelper<u128,0x8000000000000000000000000000000>{
type LowT=C123;
type HighT=BoundedInt<0x8000000000000000000000000000000,0xffffffffffffffffffffffffffffffff>;
}
impl T123D64 of DivRemHelper<C123,Qa>{type DivT=C59;type RemT=HW64;}
impl T128D32 of DivRemHelper<u128,Qk>{type DivT=C123;type RemT=C5;}
impl T123D32 of DivRemHelper<C123,Qk>{type DivT=C118;type RemT=C5;}
impl T118D64 of DivRemHelper<C118,Qa>{type DivT=C54;type RemT=HW64;}
impl T59M of cb::MulHelper<C5,Qe>{type Result=C59Hi;}
impl T59A of cb::AddHelper<C59,C59Hi>{type Result=HW64;}
const T59K:Qe=0x800000000000000;
use core::internal::bounded_int as cb;
type C120=BoundedInt<0,0xffffffffffffffffffffffffffffff>;
type C112=BoundedInt<0,0xffffffffffffffffffffffffffff>;
type C56=BoundedInt<0,0xffffffffffffff>;
type C48=BoundedInt<0,0xffffffffffff>;
type C16=BoundedInt<0,0xffff>;
type C8=BoundedInt<0,0xff>;
type C56Hi=BoundedInt<0,0xff00000000000000>;
type C48Hi=BoundedInt<0,0xffff000000000000>;
impl C120Check of cb::ConstrainHelper<u128,0x1000000000000000000000000000000>{
type LowT=C120;
type HighT=BoundedInt<0x1000000000000000000000000000000,0xffffffffffffffffffffffffffffffff>;
}
impl C120D64 of DivRemHelper<C120,Qa>{type DivT=C56;type RemT=HW64;}
impl C128D8 of DivRemHelper<u128,Qj>{type DivT=C120;type RemT=C8;}
impl C120D8 of DivRemHelper<C120,Qj>{type DivT=C112;type RemT=C8;}
impl C112D64 of DivRemHelper<C112,Qa>{type DivT=C48;type RemT=HW64;}
impl C56Mul of cb::MulHelper<C8,Qc>{type Result=C56Hi;}
impl C48Mul of cb::MulHelper<C16,Qb>{type Result=C48Hi;}
impl C56Add of cb::AddHelper<C56,C56Hi>{type Result=HW64;}
impl C48Add of cb::AddHelper<C48,C48Hi>{type Result=HW64;}
const C256:NonZero<Qj>=256;
const C56K:Qc=0x100000000000000;
const C48K:Qb=0x1000000000000;
#[inline(always)]pub(crate)fn lanes8(f0:felt252,f1:felt252,head:C16)->Option<[HW64;8]>{
let v:u256=f0.into();
let w:u256=f1.into();
let vh=match cb::constrain::<u128,0x1000000000000000000000000000000,C120Check>(v.high){Ok(x)=>x,Err(_)=>{return None;},};
let wh=match cb::constrain::<u128,0x1000000000000000000000000000000,C120Check>(w.high){Ok(x)=>x,Err(_)=>{return None;},};
let(l1,l0)=bounded_int_div_rem(v.low,HW64N);
let(t,l2)=bounded_int_div_rem(vh,HW64N);
let(wl,a)=bounded_int_div_rem(w.low,C256);
let(c,b)=bounded_int_div_rem(wl,HW64N);
let(wh,d)=bounded_int_div_rem(wh,C256);
let(g,e)=bounded_int_div_rem(wh,HW64N);
let l3=cb::add::<C56,C56Hi,C56Add>(t,cb::mul::<C8,Qc,C56Mul>(a,C56K));
let l5=cb::add::<C56,C56Hi,C56Add>(c,cb::mul::<C8,Qc,C56Mul>(d,C56K));
let l7=cb::add::<C48,C48Hi,C48Add>(g,cb::mul::<C16,Qb,C48Mul>(head,C48K));
Some([l0,l1,l2,l3,b,l5,e,l7])
}

#[inline(always)]fn absorb_pre(st:([u128;12],fk::u),h8:HW64,pre:[u128;8],dn:NonZero<Qa>,kb:Box<fk::az>,rcb:Box<[u128;16]>,ones:fk::cn,ones64:fk::df)->([u128;12],fk::u){
let[p9,p10,p11,p12,p13,p14,p15,p16]=pre;
let(h9,l9)=sp(p9,dn);let(h10,l10)=sp(p10,dn);let(h13,l13)=sp(p13,dn);let(h14,l14)=sp(p14,dn);let(h15,l15)=sp(p15,dn);
let([w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11],w12)=st;
fk::cB([w0^fk::aa(h8,l9),w1^p11,w2^fk::aa(h13,l14),w3^p16,w4,w5^fk::aa(h9,l10),w6^p12,w7^fk::aa(h14,l15),w8,w9,w10^fk::aa(h10,l13),w11^upcast(h15)],w12,kb,rcb,ones,ones64)
}
#[inline(always)]fn absorb_mid(st:([u128;12],fk::u),b:[u128;17],dn:NonZero<Qa>,kb:Box<fk::az>,rcb:Box<[u128;16]>,ones:fk::cn,ones64:fk::df)->(([u128;12],fk::u),HW64,[u128;8]){
let[p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12,p13,p14,p15,p16]=b;
let(h2,l2)=sp(p2,dn);let(h3,l3)=sp(p3,dn);let(h4,l4)=sp(p4,dn);let(h7,l7)=sp(p7,dn);let(hn,l8)=sp(p8,dn);
let([w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11],w12)=st;
let st=fk::cB([w0^p0,w1^fk::aa(h2,l3),w2^p5,w3^fk::aa(h7,l8),w4,w5^p1,w6^fk::aa(h3,l4),w7^p6,w8,w9,w10^fk::aa(l2,h4),w11^upcast(l7)],w12,kb,rcb,ones,ones64);
(st,hn,[p9,p10,p11,p12,p13,p14,p15,p16])
}
/// mu (lane pairs 01, 56, 23) or c_tilde (01, 23, 56), then lanes 4, 7.
pub type L5=(u128,u128,u128,HW64,HW64);
/// Whether `bad` is zero and SHAKE-256(mu || w1 blocks) starts with `c_tilde`, for `pairs`
/// exactly the blocks' 64 packed lane pairs (else false).
#[inline(never)]pub fn shake256_pairs_packed(mu:L5,pairs:Span<u128>,c_tilde:L5,bad:felt252,kb:Box<fk::az>,rcb:Box<[u128;16]>,dn:NonZero<Qa>,ones:fk::cn,ones64:fk::df)->bool{
if bad!=0{return false;}
// Eight rows contribute eight packed words each. Check the full length once.
let Some(block):Option<@Box<[u128;64]>>=pairs.try_into()else{return false;};
core::internal::revoke_ap_tracking();
let(p01,p56,p23,m4,m7)=mu;
let[q0,q1,q2,q3,q4,r0,r1,r2,r3,r4,r5,r6,r7,v0,v1,v2,v3,v4,v5,v6,v7,v8,v9,v10,v11,v12,v13,v14,v15,v16,v17,v18,v19,v20,v21,v22,v23,v24,v25,v26,v27,v28,v29,v30,v31,v32,v33,v34,v35,v36,v37,v38,v39,v40,v41,v42,v43,v44,v45,v46,v47,v48,v49,v50]=(*block).unbox();
let(h4,l4)=sp(q0,dn);let(h7,l7)=sp(q3,dn);let(h8,l8)=sp(q4,dn);
let st=fk::cB([
p01,p56,q1,fk::aa(h7,l8),0,p23,
fk::aa(m7,l4),q2,0,0,fk::aa(m4,h4),
upcast(l7),
],upcast(0_u64),kb,rcb,ones,ones64);
let st=absorb_pre(st,h8,[r0,r1,r2,r3,r4,r5,r6,r7],dn,kb,rcb,ones,ones64);
let(st,h8,pre)=absorb_mid(st,[v0,v1,v2,v3,v4,v5,v6,v7,v8,v9,v10,v11,v12,v13,v14,v15,v16],dn,kb,rcb,ones,ones64);
let st=absorb_pre(st,h8,pre,dn,kb,rcb,ones,ones64);
let(st,h8,pre)=absorb_mid(st,[v17,v18,v19,v20,v21,v22,v23,v24,v25,v26,v27,v28,v29,v30,v31,v32,v33],dn,kb,rcb,ones,ones64);
let st=absorb_pre(st,h8,pre,dn,kb,rcb,ones,ones64);
let(st,h8,pre)=absorb_mid(st,[v34,v35,v36,v37,v38,v39,v40,v41,v42,v43,v44,v45,v46,v47,v48,v49,v50],dn,kb,rcb,ones,ones64);
let st=absorb_pre(st,h8,pre,dn,kb,rcb,ones,ones64);
let([w0,w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11],w12)=st;
let(o0,o1,o5,l6,l10)=fk::keccak_f1600_packed_out([
w0^0x1f,w1,w2,w3^0x80000000000000000000000000000000,w4,w5,w6,w7,w8,w9,w10,w11,
],w12,kb,rcb);
let(c01,c23,c56,c4,c7)=c_tilde;
eq_u128_felt(o0,c01)
&&eq_u128_felt(o5,c23)
&&eq_u128_felt(o1,c56)
&&eq_u128_felt(l10,upcast(c4))
&&eq_u128_felt(l6,upcast(c7))
}
/// `shake256_pairs_packed`, building the constants.
#[inline(always)]pub fn pairs_check(mu:L5,pairs:Span<u128>,c_tilde:L5,bad:felt252)->bool{let(kb,rcb)=fk::kc();let(dn,ones,ones64)=fk::rate_cells(kb);
shake256_pairs_packed(mu,pairs,c_tilde,bad,kb,rcb,dn,ones,ones64)}

#[inline(always)]
pub(crate)fn lp(lo:u64,hi:u64)->u128{
let lo:fk::u=upcast(lo);
let hi:fk::u=upcast(hi);
fk::aa(lo,hi)
}
#[inline(always)]
fn sp(p:u128,dn:NonZero<Qa>)->(HW64,HW64){
bounded_int_div_rem(p,dn)
}

#[inline(always)]
fn eq_u128_felt(lhs:u128,rhs:u128)->bool{
let lhs:felt252=lhs.into();
let rhs:felt252=rhs.into();
lhs==rhs
}
type Qa=UnitInt<0x10000000000000000>;type Qb=UnitInt<0x1000000000000>;type Qc=UnitInt<0x100000000000000>;type Qd=UnitInt<0x1f0000000000000000>;type Qe=UnitInt<0x800000000000000>;type Qf=UnitInt<0x10000>;type Qg=UnitInt<0x400000000>;type Qh=UnitInt<0x1f0000>;type Qi=UnitInt<0x40000000>;type Qj=UnitInt<256>;type Qk=UnitInt<32>;
