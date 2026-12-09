//! Bit packing (FIPS 204, Section 7.1): t1 and z from their bytes, the hint's validity and its
//! positions, UseHint, and w1Encode.

use crate::ntt::Q;
use corelib_imports::bounded_int::{AddHelper,BoundedInt,DivRemHelper,MulHelper,UnitInt,bounded_int_div_rem,upcast};
use corelib_imports::bounded_int as bint;
use core::internal::bounded_int::{ConstrainHelper,constrain};
use crate::nttu::{Residue,W1x};

const GAMMA1: u32 = 524288;
const GAMMA2: u32 = 261888;
/// (q - 1) / (2 * GAMMA2): w1's coefficients are in [0, 16).
const W1_MOD: u32 = 16;
const OMEGA: u32 = 75;
const TWO_POW_D: u32 = 8192;

/// t1[i] * 2^d (pkDecode, Algorithm 23): `bytes` are t1[i]'s 320 bytes, 10 bits a coefficient.
/// t1 < 2^10, so t1 * 2^13 <= q - 1 needs no reduction.
pub fn t1_scaled(bytes: Span<u8>) -> Array<felt252> {
    let mut out: Array<felt252> = array![];
    let mut at = 0;
    while at != 320 {
        let b0: u32 = (*bytes.at(at)).into();
        let b1: u32 = (*bytes.at(at + 1)).into();
        let b2: u32 = (*bytes.at(at + 2)).into();
        let b3: u32 = (*bytes.at(at + 3)).into();
        let b4: u32 = (*bytes.at(at + 4)).into();
        out.append(((b0 + 256 * (b1 % 4)) * TWO_POW_D).into());
        out.append(((b1 / 4 + 64 * (b2 % 16)) * TWO_POW_D).into());
        out.append(((b2 / 16 + 16 * (b3 % 64)) * TWO_POW_D).into());
        out.append(((b3 / 64 + 4 * b4) * TWO_POW_D).into());
        at += 5;
    }
    out
}

/// z[i] mod q (sigDecode, Algorithm 27, BitUnpack with a = GAMMA1 - 1, b = GAMMA1): `bytes` are
/// z[i]'s 640 bytes, 20 bits x a coefficient, z = GAMMA1 - x. None when ||z||inf >= GAMMA1 - BETA,
/// which is x <= 120 or x >= 1048456.
pub fn z_unpack(bytes: Span<u8>) -> Option<Array<felt252>> {
    let mut out: Array<felt252> = array![];
    let mut at = 0;
    let mut short = true;
    while at != 640 {
        let b2: u32 = (*bytes.at(at + 2)).into();
        let b7: u32 = (*bytes.at(at + 7)).into();
        let x0 = (*bytes.at(at)).into() + 256 * (*bytes.at(at + 1)).into() + 65536 * (b2 % 16);
        let x1 = b2 / 16 + 16 * (*bytes.at(at + 3)).into() + 4096 * (*bytes.at(at + 4)).into();
        let x2 = (*bytes.at(at + 5)).into() + 256 * (*bytes.at(at + 6)).into() + 65536 * (b7 % 16);
        let x3 = b7 / 16 + 16 * (*bytes.at(at + 8)).into() + 4096 * (*bytes.at(at + 9)).into();
        for x in array![x0, x1, x2, x3] {
            if x <= 120 || x >= 1048456 {
                short = false;
            }
            let z = if x <= GAMMA1 {
                GAMMA1 - x
            } else {
                Q + GAMMA1 - x
            };
            out.append(z.into());
        }
        if !short {
            break;
        }
        at += 10;
    }
    if short {
        Some(out)
    } else {
        None
    }
}

/// HintBitUnpack's validity (Algorithm 21) on the hint's 83 bytes: per polynomial, its count
/// y[OMEGA + i] never falls and stays within OMEGA, its positions strictly increase, and every
/// byte after the last position is zero.
pub fn hint_valid(y: Span<u8>) -> bool {
    let mut index: u32 = 0;
    let mut valid = true;
    let mut i = 0;
    while i != 8 {
        let end: u32 = (*y.at(OMEGA + i)).into();
        if end < index || end > OMEGA {
            valid = false;
            break;
        }
        let first = index;
        while index != end {
            if index > first && *y.at(index - 1) >= *y.at(index) {
                valid = false;
                break;
            }
            index += 1;
        }
        if !valid {
            break;
        }
        i += 1;
    }
    while valid && index != OMEGA {
        if *y.at(index) != 0 {
            valid = false;
        }
        index += 1;
    }
    valid
}

/// UseHint (Algorithm 40, with Decompose, Algorithm 36) on every coefficient of one polynomial in
/// [0, q); `positions` are its hinted coefficients, strictly increasing.
pub fn use_hints(w: Span<felt252>, positions: Span<u8>) -> Array<u32> {
    let mut out: Array<u32> = array![];
    let mut rest = positions;
    let mut next: u32 = match rest.pop_front() {
        Some(p) => (*p).into(),
        None => 256,
    };
    let mut n: u32 = 0;
    for r in w {
        let hint = n == next;
        if hint {
            next = match rest.pop_front() {
                Some(p) => (*p).into(),
                None => 256,
            };
        }
        out.append(use_hint(hint, (*r).try_into().unwrap()));
        n += 1;
    }
    out
}

/// r = r1 * 2 * GAMMA2 + r0 with r0 in (-GAMMA2, GAMMA2], except that r1 = 16 becomes r1 = 0 with
/// r0 - 1, which is negative; a hint moves r1 one step towards r0's sign, mod 16.
fn use_hint(hint: bool, r: u32) -> u32 {
    let (quotient, rem) = DivRem::div_rem(r, (2 * GAMMA2).try_into().unwrap());
    let negative = rem > GAMMA2;
    let r1 = if negative {
        quotient + 1
    } else {
        quotient
    };
    if r1 == W1_MOD {
        return if hint {
            W1_MOD - 1
        } else {
            0
        };
    }
    if !hint {
        r1
    } else if !negative && rem != 0 {
        (r1 + 1) % W1_MOD
    } else {
        (r1 + W1_MOD - 1) % W1_MOD
    }
}

/// w1Encode for one polynomial (Algorithm 28): 4 bits a coefficient, appended to `out`.
pub fn w1_encode(w1: Span<u32>, ref out: Array<u8>) {
    let mut at = 0;
    while at != 256 {
        out.append((*w1.at(at) + 16 * *w1.at(at + 1)).try_into().unwrap());
        at += 2;
    }
}
const UMASK:u128=0x780000000000000078000000000;
#[inline(always)]
pub(crate)fn pr(x:W1x,c:felt252,um:u128)->felt252{
let x:u128=upcast(x);
let y:u128=x&um;
let y:felt252=y.into();
y*c
}
#[inline(always)]
pub(crate)fn um_cell()->u128{
UMASK
}
/// The two divisors `hint_term` reads a coefficient's field with: 2^102 and 2^108.
#[derive(Copy,Drop)]
pub(crate)struct HQ{n:NonZero<HHi>,m:NonZero<H108>}
#[inline(always)]
pub(crate)fn hqc()->HQ{
HQ{n:HNB,m:H108B}
}
#[inline(always)]
pub fn w1_lanes(w:Span<W1x>,blk:[felt252;8],positions:Span<u8>,hpc:Span<HintPos>,hd:Span<felt252>,hq:HQ,ref lanes:Array<u128>)->u32{
let w:@Array<W1x>=w.into();
let hpc:@Array<HintPos>=hpc.into();
let hd:@Array<felt252>=hd.into();
let mut rest=positions;
let mut next:u32=pos0(ref rest);
let[l0,l1,l2,l3,l4,l5,l6,l7]=blk;
let u0=w1_lane_inl::<BoundedInt<0,31>,true,false,false>(l0,32,w,hpc,hd,hq,ref rest,ref next);
let u1=w1_lane_inl::<BoundedInt<0,63>,true,false,false>(l1,64,w,hpc,hd,hq,ref rest,ref next);
let u2=w1_lane_inl::<BoundedInt<0,95>,true,true,false>(l2,96,w,hpc,hd,hq,ref rest,ref next);
let u3=w1_lane_inl::<BoundedInt<0,127>,true,true,false>(l3,128,w,hpc,hd,hq,ref rest,ref next);
let u4=w1_lane_inl::<BoundedInt<0,159>,true,false,false>(l4,160,w,hpc,hd,hq,ref rest,ref next);
let u5=w1_lane_inl::<BoundedInt<0,191>,true,false,false>(l5,192,w,hpc,hd,hq,ref rest,ref next);
let u6=w1_lane_inl::<BoundedInt<0,223>,true,false,false>(l6,224,w,hpc,hd,hq,ref rest,ref next);
let u7=w1_lane_inl::<BoundedInt<0,255>,true,false,true>(l7,256,w,hpc,hd,hq,ref rest,ref next);
lanes.append(u0.try_into().unwrap());lanes.append(u1.try_into().unwrap());lanes.append(u2.try_into().unwrap());lanes.append(u3.try_into().unwrap());lanes.append(u4.try_into().unwrap());lanes.append(u5.try_into().unwrap());lanes.append(u6.try_into().unwrap());lanes.append(u7.try_into().unwrap());
next
}
#[inline(always)]
fn pos0(ref rest:Span<u8>)->u32{
match rest.pop_front(){
Some(p)=>{return(*p).into();},
None=>{return 256;},
}
}
/// Adds a lane's hint terms: the first two inline, a third inline when `P3` (and a fourth when
/// `P4` too), the rest through `hint_run`. `TOP` marks the last lane, whose base exceeds every position.
#[inline(always)]
fn w1_lane_inl<T,const P3:bool,const P4:bool,const TOP:bool>(lane:felt252,base:u32,all:@Array<W1x>,hpc:@Array<HintPos>,hd:@Array<felt252>,hq:HQ,ref rest:Span<u8>,ref next:u32)->felt252{
if let Some(k)=bint::downcast::<u32,T>(next){
let kb:E8=upcast(k);
next=upcast(kb);
let lane=lane+hint_term(next,all,hpc,hd,hq);
match rest.pop_front(){
Some(p)=>{
let pb:E8=upcast(*p);
if let Some(k)=bint::downcast::<E8,T>(pb){
let k:E8=upcast(k);
if let Err(_)=constrain::<ED,0>(bint::bounded_int::sub(kb,k)){
next=512;
return lane;
}
let lane=lane+hint_term(upcast(k),all,hpc,hd,hq);
match rest.pop_front(){
Some(p)=>{
let pb:E8=upcast(*p);
let n2:u32=upcast(pb);
if !TOP && n2>=base{
next=n2;
return lane;
}
if let Err(_)=constrain::<ED,0>(bint::bounded_int::sub(k,pb)){
next=512;
return lane;
}
if P3{
let lane=lane+hint_term(upcast(pb),all,hpc,hd,hq);
match rest.pop_front(){
Some(q)=>{
let qb:E8=upcast(*q);
let n3:u32=upcast(qb);
if !TOP && n3>=base{
next=n3;
return lane;
}
if let Err(_)=constrain::<ED,0>(bint::bounded_int::sub(pb,qb)){
next=512;
return lane;
}
if P4{
let lane=lane+hint_term(upcast(qb),all,hpc,hd,hq);
match rest.pop_front(){
Some(v)=>{
let vb:E8=upcast(*v);
let n4:u32=upcast(vb);
if !TOP && n4>=base{
next=n4;
return lane;
}
if let Err(_)=constrain::<ED,0>(bint::bounded_int::sub(qb,vb)){
next=512;
return lane;
}
let mut r:@Array<u8>=rest.into();
let(lane,n)=hint_run(lane,vb,base,all,hpc,hd,hq,ref r);
rest=r.span();
next=n;
return lane;
},
None=>{
next=256;
return lane;
},
}
}
let mut r:@Array<u8>=rest.into();
let(lane,n)=hint_run(lane,qb,base,all,hpc,hd,hq,ref r);
rest=r.span();
next=n;
return lane;
},
None=>{
next=256;
return lane;
},
}
}
let mut r:@Array<u8>=rest.into();
let(lane,n)=hint_run(lane,pb,base,all,hpc,hd,hq,ref r);
rest=r.span();
next=n;
return lane;
},
None=>{
next=256;
return lane;
},
}
}
next=upcast(pb);
return lane;
},
None=>{
next=256;
return lane;
},
}
}
lane
}

/// The UseHint change of the w1 coefficient at hint position `k`, scaled to its lane nibble. The
/// table gives its word in `all`, a multiplier and the nibble weight; the multiplier puts the
/// field at bits 102-107 and the rest of the word above bit 108 (words are below 2^108, a low
/// half below 2^44), so the remainder mod 2^108 keeps the field and its quotient indexes `HD`.
#[inline(always)]
fn hint_term(k:u32,all:@Array<W1x>,hpc:@Array<HintPos>,hd:@Array<felt252>,hq:HQ)->felt252{
let(e,s,pwk)=*hpc.at(k);
let word=*all.at(e.into());
let HQ{n,m}=hq;
let x=bint::bounded_int::mul(word,upcast::<u128,HS>(s));
let(_,r)=bounded_int_div_rem(x,m);
let(i,_)=bounded_int_div_rem(r,n);
*hd.at(upcast(i))*pwk.into()
}

/// Continues a lane's hint run at position `nb` through `hint_run`; the two call each other
/// while the lane's positions last. Lane bases are 32 to 256, so the `base == 0` arm never
/// runs: its self-call makes this function the point of the cycle that withdraws gas, and
/// `hint_run`, entered once per lane from `w1_lane_inl`, withdraws none.
fn hint_more(lane:felt252,nb:E8,base:u32,all:@Array<W1x>,hpc:@Array<HintPos>,hd:@Array<felt252>,hq:HQ,ref rest:@Array<u8>)->(felt252,u32){
if base==0{
return hint_more(lane,nb,1,all,hpc,hd,hq,ref rest);
}
hint_run(lane,nb,base,all,hpc,hd,hq,ref rest)
}
/// Adds the lane's hint terms from position `nb` on, two per call, while the next `rest` position
/// is below `base` and above the last. Returns the lane and the next position: 512 on a
/// non-increasing one, 256 when `rest` runs out; `rest` is left after the positions read.
fn hint_run(lane:felt252,nb:E8,base:u32,all:@Array<W1x>,hpc:@Array<HintPos>,hd:@Array<felt252>,hq:HQ,ref rest:@Array<u8>)->(felt252,u32){let lane=lane+hint_term(upcast(nb),all,hpc,hd,hq);let mut sp=rest.span();let p=sp.pop_front();rest=sp.into();match p{None=>(lane,256),Some(p)=>{let pb:E8=upcast(*p);let next:u32=upcast(pb);if next>=base{return(lane,next);}if let Err(_)=constrain::<ED,0>(bint::bounded_int::sub(nb,pb)){return(lane,512);}hint_run(lane,pb,base,all,hpc,hd,hq,ref rest)},}}
type RG=BoundedInt<261887,8642303>;
type G2U=UnitInt<523776>;
impl RgAdd of AddHelper<Residue,Qe>{
type Result=RG;
}
impl RgDiv of DivRemHelper<RG,G2U>{
type DivT=BoundedInt<0,16>;
type RemT=Qf;
}
type HHi=UnitInt<0x40000000000000000000000000>;
const HNB:NonZero<HHi>=0x40000000000000000000000000;
/// A hint table multiplier: 1 for a coefficient in the high half of its word, 2^64 for one in
/// the low half.
type HS=BoundedInt<0,0xffffffffffffffffffffffffffffffff>;
type HX=BoundedInt<0,0x840000fe30100000840000fe2fefffff7bffff01cfefffff7bffff01d01>;
type H108=UnitInt<0x1000000000000000000000000000>;
type HW=BoundedInt<0,0xfffffffffffffffffffffffffff>;
const H108B:NonZero<H108>=0x1000000000000000000000000000;
impl HintMul of MulHelper<W1x,HS>{type Result=HX;}
impl HintWrap of DivRemHelper<HX,H108>{type DivT=BoundedInt<0,0x840000fe30100000840000fe2fefffff>;type RemT=HW;}
impl HintTop of DivRemHelper<HW,HHi>{type DivT=BoundedInt<0,63>;type RemT=BoundedInt<0,0x3fffffffffffffffffffffffff>;}
pub(crate)const HD:[felt252;33]=[15,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,1,-1,-15,15];
type DU=BoundedInt<261888,8380416>;
type DX=BoundedInt<261887,8380415>;
impl DUS of bint::bounded_int::SubHelper<DU,UnitInt<1>>{type Result=DX;}
impl DXD of DivRemHelper<DX,G2U>{type DivT=BoundedInt<0,15>;type RemT=Qf;}
pub(crate) type HintPos=(u8,u128,u128);
type H=HintPos;
const fn weight(n:u8)->u128{
    if n==0 {1} else {16*weight(n-1)}
}
const fn at(k:u8)->H{(16*(k/32)+k%16,if (k/16)%2==1 {1} else {0x10000000000000000},weight(k%32))}
#[derive(Copy,Drop)]
struct HintPositions {
    h0:H,h1:H,h2:H,h3:H,h4:H,h5:H,h6:H,h7:H,
    h8:H,h9:H,ha:H,hb:H,hc:H,hd:H,he:H,hf:H,
    h10:H,h11:H,h12:H,h13:H,h14:H,h15:H,h16:H,h17:H,
    h18:H,h19:H,h1a:H,h1b:H,h1c:H,h1d:H,h1e:H,h1f:H,
    h20:H,h21:H,h22:H,h23:H,h24:H,h25:H,h26:H,h27:H,
    h28:H,h29:H,h2a:H,h2b:H,h2c:H,h2d:H,h2e:H,h2f:H,
    h30:H,h31:H,h32:H,h33:H,h34:H,h35:H,h36:H,h37:H,
    h38:H,h39:H,h3a:H,h3b:H,h3c:H,h3d:H,h3e:H,h3f:H,
    h40:H,h41:H,h42:H,h43:H,h44:H,h45:H,h46:H,h47:H,
    h48:H,h49:H,h4a:H,h4b:H,h4c:H,h4d:H,h4e:H,h4f:H,
    h50:H,h51:H,h52:H,h53:H,h54:H,h55:H,h56:H,h57:H,
    h58:H,h59:H,h5a:H,h5b:H,h5c:H,h5d:H,h5e:H,h5f:H,
    h60:H,h61:H,h62:H,h63:H,h64:H,h65:H,h66:H,h67:H,
    h68:H,h69:H,h6a:H,h6b:H,h6c:H,h6d:H,h6e:H,h6f:H,
    h70:H,h71:H,h72:H,h73:H,h74:H,h75:H,h76:H,h77:H,
    h78:H,h79:H,h7a:H,h7b:H,h7c:H,h7d:H,h7e:H,h7f:H,
    h80:H,h81:H,h82:H,h83:H,h84:H,h85:H,h86:H,h87:H,
    h88:H,h89:H,h8a:H,h8b:H,h8c:H,h8d:H,h8e:H,h8f:H,
    h90:H,h91:H,h92:H,h93:H,h94:H,h95:H,h96:H,h97:H,
    h98:H,h99:H,h9a:H,h9b:H,h9c:H,h9d:H,h9e:H,h9f:H,
    ha0:H,ha1:H,ha2:H,ha3:H,ha4:H,ha5:H,ha6:H,ha7:H,
    ha8:H,ha9:H,haa:H,hab:H,hac:H,had:H,hae:H,haf:H,
    hb0:H,hb1:H,hb2:H,hb3:H,hb4:H,hb5:H,hb6:H,hb7:H,
    hb8:H,hb9:H,hba:H,hbb:H,hbc:H,hbd:H,hbe:H,hbf:H,
    hc0:H,hc1:H,hc2:H,hc3:H,hc4:H,hc5:H,hc6:H,hc7:H,
    hc8:H,hc9:H,hca:H,hcb:H,hcc:H,hcd:H,hce:H,hcf:H,
    hd0:H,hd1:H,hd2:H,hd3:H,hd4:H,hd5:H,hd6:H,hd7:H,
    hd8:H,hd9:H,hda:H,hdb:H,hdc:H,hdd:H,hde:H,hdf:H,
    he0:H,he1:H,he2:H,he3:H,he4:H,he5:H,he6:H,he7:H,
    he8:H,he9:H,hea:H,heb:H,hec:H,hed:H,hee:H,hef:H,
    hf0:H,hf1:H,hf2:H,hf3:H,hf4:H,hf5:H,hf6:H,hf7:H,
    hf8:H,hf9:H,hfa:H,hfb:H,hfc:H,hfd:H,hfe:H,hff:H,
}
const HINTS:HintPositions=HintPositions{
    h0:at(0),h1:at(1),h2:at(2),h3:at(3),h4:at(4),h5:at(5),h6:at(6),h7:at(7),
    h8:at(8),h9:at(9),ha:at(10),hb:at(11),hc:at(12),hd:at(13),he:at(14),hf:at(15),
    h10:at(16),h11:at(17),h12:at(18),h13:at(19),h14:at(20),h15:at(21),h16:at(22),h17:at(23),
    h18:at(24),h19:at(25),h1a:at(26),h1b:at(27),h1c:at(28),h1d:at(29),h1e:at(30),h1f:at(31),
    h20:at(32),h21:at(33),h22:at(34),h23:at(35),h24:at(36),h25:at(37),h26:at(38),h27:at(39),
    h28:at(40),h29:at(41),h2a:at(42),h2b:at(43),h2c:at(44),h2d:at(45),h2e:at(46),h2f:at(47),
    h30:at(48),h31:at(49),h32:at(50),h33:at(51),h34:at(52),h35:at(53),h36:at(54),h37:at(55),
    h38:at(56),h39:at(57),h3a:at(58),h3b:at(59),h3c:at(60),h3d:at(61),h3e:at(62),h3f:at(63),
    h40:at(64),h41:at(65),h42:at(66),h43:at(67),h44:at(68),h45:at(69),h46:at(70),h47:at(71),
    h48:at(72),h49:at(73),h4a:at(74),h4b:at(75),h4c:at(76),h4d:at(77),h4e:at(78),h4f:at(79),
    h50:at(80),h51:at(81),h52:at(82),h53:at(83),h54:at(84),h55:at(85),h56:at(86),h57:at(87),
    h58:at(88),h59:at(89),h5a:at(90),h5b:at(91),h5c:at(92),h5d:at(93),h5e:at(94),h5f:at(95),
    h60:at(96),h61:at(97),h62:at(98),h63:at(99),h64:at(100),h65:at(101),h66:at(102),h67:at(103),
    h68:at(104),h69:at(105),h6a:at(106),h6b:at(107),h6c:at(108),h6d:at(109),h6e:at(110),h6f:at(111),
    h70:at(112),h71:at(113),h72:at(114),h73:at(115),h74:at(116),h75:at(117),h76:at(118),h77:at(119),
    h78:at(120),h79:at(121),h7a:at(122),h7b:at(123),h7c:at(124),h7d:at(125),h7e:at(126),h7f:at(127),
    h80:at(128),h81:at(129),h82:at(130),h83:at(131),h84:at(132),h85:at(133),h86:at(134),h87:at(135),
    h88:at(136),h89:at(137),h8a:at(138),h8b:at(139),h8c:at(140),h8d:at(141),h8e:at(142),h8f:at(143),
    h90:at(144),h91:at(145),h92:at(146),h93:at(147),h94:at(148),h95:at(149),h96:at(150),h97:at(151),
    h98:at(152),h99:at(153),h9a:at(154),h9b:at(155),h9c:at(156),h9d:at(157),h9e:at(158),h9f:at(159),
    ha0:at(160),ha1:at(161),ha2:at(162),ha3:at(163),ha4:at(164),ha5:at(165),ha6:at(166),ha7:at(167),
    ha8:at(168),ha9:at(169),haa:at(170),hab:at(171),hac:at(172),had:at(173),hae:at(174),haf:at(175),
    hb0:at(176),hb1:at(177),hb2:at(178),hb3:at(179),hb4:at(180),hb5:at(181),hb6:at(182),hb7:at(183),
    hb8:at(184),hb9:at(185),hba:at(186),hbb:at(187),hbc:at(188),hbd:at(189),hbe:at(190),hbf:at(191),
    hc0:at(192),hc1:at(193),hc2:at(194),hc3:at(195),hc4:at(196),hc5:at(197),hc6:at(198),hc7:at(199),
    hc8:at(200),hc9:at(201),hca:at(202),hcb:at(203),hcc:at(204),hcd:at(205),hce:at(206),hcf:at(207),
    hd0:at(208),hd1:at(209),hd2:at(210),hd3:at(211),hd4:at(212),hd5:at(213),hd6:at(214),hd7:at(215),
    hd8:at(216),hd9:at(217),hda:at(218),hdb:at(219),hdc:at(220),hdd:at(221),hde:at(222),hdf:at(223),
    he0:at(224),he1:at(225),he2:at(226),he3:at(227),he4:at(228),he5:at(229),he6:at(230),he7:at(231),
    he8:at(232),he9:at(233),hea:at(234),heb:at(235),hec:at(236),hed:at(237),hee:at(238),hef:at(239),
    hf0:at(240),hf1:at(241),hf2:at(242),hf3:at(243),hf4:at(244),hf5:at(245),hf6:at(246),hf7:at(247),
    hf8:at(248),hf9:at(249),hfa:at(250),hfb:at(251),hfc:at(252),hfd:at(253),hfe:at(254),hff:at(255),
};
extern fn span_from_tuple<T>(t:Box<@T>)->@Array<HintPos> nopanic;
#[inline(always)]
pub(crate) fn hint_positions()->Span<HintPos>{span_from_tuple(BoxTrait::new(@HINTS)).span()}
type E8=BoundedInt<0,255>;
type ED=BoundedInt<-255,255>;
impl EDSub of bint::bounded_int::SubHelper<E8,E8>{type Result=ED;}
impl EDCon of ConstrainHelper<ED,0>{type LowT=BoundedInt<-255,-1>;type HighT=BoundedInt<0,255>;}
type Qa=UnitInt<0x3fffeffaff0000000000000000>;type Qb=UnitInt<0x3fffffff000000000000000000>;type Qc=UnitInt<0x1004010000000000000000>;type Qd=UnitInt<0x10000000000000000>;type Qe=UnitInt<261887>;type Qf=BoundedInt<0,523775>;
