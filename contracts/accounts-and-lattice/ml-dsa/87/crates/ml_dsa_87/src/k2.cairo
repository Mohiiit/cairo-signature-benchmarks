use corelib_imports::bounded_int::bounded_int::SubHelper;
use corelib_imports::bounded_int::{BoundedInt as ZB, bounded_int as zq, upcast as zu};
#[inline(always)]
fn rt(w: u128, aG: u128, aH: ZF) -> u128 {
let t: ZF = (w & aG).into();
let wf: ZF = w.into();
((wf - t * 0x80000000000001100000000000000000000000000000001) * aH).try_into().unwrap()
}
#[inline(always)]
fn notw(w: u128, an: ALL) -> u128 {
zu(zq::sub::<ALL, u128, NotHelper>(an, w))
}
type ALL = ZB<0xffffffffffffffffffffffffffffffff, 0xffffffffffffffffffffffffffffffff>;
const ALL_ONES: ALL = 0xffffffffffffffffffffffffffffffff;
impl NotHelper of SubHelper<ALL, u128> {
type Result = ZB<0, 0xffffffffffffffffffffffffffffffff>;
}
#[derive(Copy)]
struct MG0 {
m0: u128,
}
impl MG0Destruct of Destruct<MG0> {
#[inline(always)]
fn destruct(self: MG0) nopanic {
let MG0 { m0: _ } = self;
}
}
#[derive(Copy)]
struct PG0 {
p0: ZF,
}
impl PG0Destruct of Destruct<PG0> {
#[inline(always)]
fn destruct(self: PG0) nopanic {
let PG0 { p0: _ } = self;
}
}
#[derive(Copy)]
struct MG1 {
m1: u128,
m2: u128,
m3: u128,
m4: u128,
m5: u128,
m6: u128,
}
impl MG1Destruct of Destruct<MG1> {
#[inline(always)]
fn destruct(self: MG1) nopanic {
let MG1 { m1: _, m2: _, m3: _, m4: _, m5: _, m6: _ } = self;
}
}
#[derive(Copy)]
struct PG1 {
p1: ZF,
p2: ZF,
p3: ZF,
p4: ZF,
p5: ZF,
p6: ZF,
}
impl PG1Destruct of Destruct<PG1> {
#[inline(always)]
fn destruct(self: PG1) nopanic {
let PG1 { p1: _, p2: _, p3: _, p4: _, p5: _, p6: _ } = self;
}
}
#[derive(Copy)]
struct MG2 {
m7: u128,
m8: u128,
m9: u128,
m10: u128,
m11: u128,
m12: u128,
}
impl MG2Destruct of Destruct<MG2> {
#[inline(always)]
fn destruct(self: MG2) nopanic {
let MG2 { m7: _, m8: _, m9: _, m10: _, m11: _, m12: _ } = self;
}
}
#[derive(Copy)]
struct PG2 {
p7: ZF,
p8: ZF,
p9: ZF,
p10: ZF,
p11: ZF,
p12: ZF,
}
impl PG2Destruct of Destruct<PG2> {
#[inline(always)]
fn destruct(self: PG2) nopanic {
let PG2 { p7: _, p8: _, p9: _, p10: _, p11: _, p12: _ } = self;
}
}
#[derive(Copy)]
struct MG3 {
m13: u128,
m14: u128,
m15: u128,
m16: u128,
m17: u128,
m18: u128,
}
impl MG3Destruct of Destruct<MG3> {
#[inline(always)]
fn destruct(self: MG3) nopanic {
let MG3 { m13: _, m14: _, m15: _, m16: _, m17: _, m18: _ } = self;
}
}
#[derive(Copy)]
struct PG3 {
p13: ZF,
p14: ZF,
p15: ZF,
p16: ZF,
p17: ZF,
p18: ZF,
}
impl PG3Destruct of Destruct<PG3> {
#[inline(always)]
fn destruct(self: PG3) nopanic {
let PG3 { p13: _, p14: _, p15: _, p16: _, p17: _, p18: _ } = self;
}
}
#[derive(Copy)]
struct MG4 {
m19: u128,
m20: u128,
m21: u128,
m22: u128,
m23: u128,
}
impl MG4Destruct of Destruct<MG4> {
#[inline(always)]
fn destruct(self: MG4) nopanic {
let MG4 { m19: _, m20: _, m21: _, m22: _, m23: _ } = self;
}
}
#[derive(Copy)]
struct PG4 {
p19: ZF,
p20: ZF,
p21: ZF,
p22: ZF,
p23: ZF,
}
impl PG4Destruct of Destruct<PG4> {
#[inline(always)]
fn destruct(self: PG4) nopanic {
let PG4 { p19: _, p20: _, p21: _, p22: _, p23: _ } = self;
}
}
#[derive(Copy)]
struct MK {
g0: MG0,
g1: MG1,
g2: MG2,
g3: MG3,
g4: MG4,
al: ALL,
}
impl MKDestruct of Destruct<MK> {
#[inline(always)]
fn destruct(self: MK) nopanic {
let MK { g0: _, g1: _, g2: _, g3: _, g4: _, al: _ } = self;
}
}
#[derive(Copy)]
struct PW {
g0: PG0,
g1: PG1,
g2: PG2,
g3: PG3,
g4: PG4,
}
impl PWDestruct of Destruct<PW> {
#[inline(always)]
fn destruct(self: PW) nopanic {
let PW { g0: _, g1: _, g2: _, g3: _, g4: _ } = self;
}
}
const MKC: MK = MK {
g0: MG0 { m0: 0x80000000000000008000000000000000 },
g1: MG1 {
m1: 0xfffffffff0000000fffffffff0000000,
m2: 0xe000000000000000e000000000000000,
m3: 0xffffffffff800000ffffffffff800000,
m4: 0xffffc00000000000ffffc00000000000,
m5: 0xfffffffffff00000fffffffffff00000,
m6: 0xffc0000000000000ffc0000000000000,
},
g2: MG2 {
m7: 0xfffffffffff80000fffffffffff80000,
m8: 0xc000000000000000c000000000000000,
m9: 0xfffffffffffffffcfffffffffffffffc,
m10: 0xfc00000000000000fc00000000000000,
m11: 0xffffffffffe00000ffffffffffe00000,
m12: 0xfffe000000000000fffe000000000000,
},
g3: MG3 {
m13: 0xfffffffffffffff8fffffffffffffff8,
m14: 0xfffffff000000000fffffff000000000,
m15: 0xfffffffffffffe00fffffffffffffe00,
m16: 0xffffff8000000000ffffff8000000000,
m17: 0xfffff80000000000fffff80000000000,
m18: 0xffffffffffffff00ffffffffffffff00,
},
g4: MG4 {
m19: 0xffffffe000000000ffffffe000000000,
m20: 0xfffff00000000000fffff00000000000,
m21: 0xfffffffffe000000fffffffffe000000,
m22: 0xff00000000000000ff00000000000000,
m23: 0xfffc000000000000fffc000000000000,
},
al: ALL_ONES,
};
const PWC: PW = PW {
g0: PG0 { p0: 2 },
g1: PG1 { p1: 68719476736, p2: 8, p3: 2199023255552, p4: 262144, p5: 17592186044416, p6: 1024 },
g2: PG2 {
p7: 35184372088832, p8: 4, p9: 0x4000000000000000, p10: 64, p11: 8796093022208, p12: 32768,
},
g3: PG3 {
p13: 0x2000000000000000,
p14: 268435456,
p15: 0x80000000000000,
p16: 33554432,
p17: 2097152,
p18: 72057594037927936,
},
g4: PG4 { p19: 134217728, p20: 1048576, p21: 549755813888, p22: 256, p23: 16384 },
};

#[inline(always)]
fn th0(x: [u128; 13], a: MK) -> [u128; 25] {
let [s0, s1, s2, s3, s4, s5, s6, s7, x8, s9, s10, s11, s12] = x;
let d = PWC;
let s8 = notw(x8, a.al);
let s16 = notw(0x80000000000000008000000000000000, a.al);
let c0 = s0 ^ s5 ^ s10;
let c1 = s1 ^ s6 ^ s11 ^ s16;
let c2 = notw(s2 ^ s7 ^ s12, a.al);
let c3 = s3 ^ s8;
let c4 = notw(s4 ^ s9, a.al);
let d0 = c4 ^ rt(c1, a.g0.m0, d.g0.p0);
let d1 = c0 ^ rt(c2, a.g0.m0, d.g0.p0);
let d2 = c1 ^ rt(c3, a.g0.m0, d.g0.p0);
let d3 = c2 ^ rt(c4, a.g0.m0, d.g0.p0);
let d4 = c3 ^ rt(c0, a.g0.m0, d.g0.p0);
[
s0 ^ d0, s1 ^ d1, s2 ^ d2, s3 ^ d3, s4 ^ d4, s5 ^ d0, s6 ^ d1, s7 ^ d2, s8 ^ d3, s9 ^ d4,
s10 ^ d0, s11 ^ d1, s12 ^ d2, d3, notw(d4, a.al), d0, s16 ^ d1, d2, d3, d4, d0, d1,
notw(d2, a.al), d3, d4,
]
}
#[inline(always)]
fn thp(s: [u128; 25], a: MK) -> ([u128; 25], [u128; 5]) {
let [a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai] =
s;
let d = PWC;
let c0 = a0 ^ a5 ^ n ^ aa ^ ag;
let c1 = a1 ^ a6 ^ o ^ r ^ aj;
let c2 = a2 ^ a7 ^ p ^ ad ^ ah;
let c3 = a3 ^ a8 ^ q ^ ae ^ ak;
let c4 = a4 ^ a9 ^ z ^ af ^ ai;
let d0 = c4 ^ rt(c1, a.g0.m0, d.g0.p0);
let d1 = c0 ^ rt(c2, a.g0.m0, d.g0.p0);
let d2 = c1 ^ rt(c3, a.g0.m0, d.g0.p0);
let d3 = c2 ^ rt(c4, a.g0.m0, d.g0.p0);
let d4 = c3 ^ rt(c0, a.g0.m0, d.g0.p0);
(
[
a0 ^ d0, a1, a2, a3 ^ d3, a4, a5, a6 ^ d1, a7, a8, a9 ^ d4, n ^ d0,
o, p ^ d2, q, z, aa, r ^ d1, ad, ae ^ d3, af, ag, aj, ah ^ d2,
ak, ai ^ d4,
],
[d0, d1, d2, d3, d4],
)
}
#[inline(always)]
fn thf(e: [u128; 25], dd: [u128; 5]) -> [u128; 25] {
let [e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai] =
e;
let [d0, d1, d2, d3, d4] = dd;
[
e0, e1 ^ d1, e2 ^ d2, e3, e4 ^ d4, e5 ^ d0, e6, e7 ^ d2, e8 ^ d3, e9, n, o ^ d1, p, q ^ d3, z ^ d4, aa ^ d0, r, ad ^ d2, ae, af ^ d4,
ag ^ d0, aj ^ d1, ah, ak ^ d3, ai,
]
}
#[inline(always)]
fn rh(s: [u128; 25], a: MK) -> [u128; 25] {
let [e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, ar, at, au, av, aI, aJ, aw, ax, ay, az, aA, aK, aB, aL, aC] =
s;
let d = PWC;
let b0 = e0;
let h = rt(e5, a.g1.m1, d.g1.p1);
let b7 = rt(ar, a.g1.m2, d.g1.p2);
let ab = rt(aJ, a.g1.m3, d.g1.p3);
let i = rt(aA, a.g1.m4, d.g1.p4);
let e = rt(e1, a.g0.m0, d.g0.p0);
let b1 = rt(e6, a.g1.m5, d.g1.p5);
let j = rt(at, a.g1.m6, d.g1.p6);
let b8 = rt(aw, a.g2.m7, d.g2.p7);
let u = rt(aK, a.g2.m8, d.g2.p8);
let ac = rt(e2, a.g2.m9, d.g2.p9);
let f = rt(e7, a.g2.m10, d.g2.p10);
let b2 = rt(au, a.g2.m11, d.g2.p11);
let m = rt(ax, a.g2.m12, d.g2.p12);
let b9 = rt(aB, a.g3.m13, d.g3.p13);
let b5 = rt(e3, a.g3.m14, d.g3.p14);
let v = rt(e8, a.g3.m15, d.g3.p15);
let k = rt(av, a.g3.m16, d.g3.p16);
let b3 = rt(ay, a.g3.m17, d.g3.p17);
let x = rt(aL, a.g3.m18, d.g3.p18);
let l = rt(e4, a.g4.m19, d.g4.p19);
let b6 = rt(e9, a.g4.m20, d.g4.p20);
let y = rt(aI, a.g4.m21, d.g4.p21);
let g = rt(az, a.g4.m22, d.g4.p22);
let b4 = rt(aC, a.g4.m23, d.g4.p23);
[b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, e, f, k, g, i, l, h, j, m, x, ac, v, y, ab, u]
}
#[inline(always)]
fn rh_first(s: [u128; 25], a: MK) -> ([u128;10],[u128;9]) {
let [e0, e1, _, e3, e4, e5, e6, e7, _, e9, ar, at, au, av, _, _, aw, ax, ay, az, aA, _, aB, _, aC] =
s;
let d = PWC;
let b0 = e0;
let b7 = rt(ar, a.g1.m2, d.g1.p2);
let b1 = rt(e6, a.g1.m5, d.g1.p5);
let b8 = rt(aw, a.g2.m7, d.g2.p7);
let b2 = rt(au, a.g2.m11, d.g2.p11);
let b9 = rt(aB, a.g3.m13, d.g3.p13);
let b5 = rt(e3, a.g3.m14, d.g3.p14);
let b3 = rt(ay, a.g3.m17, d.g3.p17);
let b6 = rt(e9, a.g4.m20, d.g4.p20);
let b4 = rt(aC, a.g4.m23, d.g4.p23);
([b0,b1,b2,b3,b4,b5,b6,b7,b8,b9],[e1,e7,av,az,aA,e4,e5,at,ax])
}

#[inline(always)]
fn ch0(b: [u128; 25], rc: u128, a: MK) -> [u128; 25] {
let [b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, e, f, k, g, i, l, h, j, m, x, ac, v, y, ab, u] = b;
let n3 = notw(b3, a.al);
let a0 = b0 ^ (b1 & b2) ^ rc;
let a1 = b1 ^ (b2 | n3);
let a2 = b2 ^ (b3 | b4);
let a3 = b3 ^ (b4 & b0);
let a4 = b4 ^ (b0 | b1);
let n8 = notw(b8, a.al);
let a5 = b5 ^ (b6 & b7);
let a6 = b6 ^ (b7 | n8);
let a7 = b7 ^ (b8 | b9);
let a8 = b8 ^ (b9 & b5);
let a9 = b9 ^ (b5 | b6);
let aD = notw(k, a.al);
let n = e ^ (f | aD);
let o = f ^ (k | g);
let p = aD ^ (g & i);
let q = g ^ (i | e);
let z = i ^ (e & f);
let aq = notw(m, a.al);
let aa = l ^ (h | j);
let r = h ^ (j & m);
let ad = j ^ (aq & x);
let ae = aq ^ (x | l);
let af = x ^ (l & h);
let am = notw(ab, a.al);
let ag = ac ^ (v & y);
let aj = v ^ (y | am);
let ah = y ^ (ab | u);
let ak = ab ^ (u & ac);
let ai = u ^ (ac | v);
[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai]
}
#[inline(always)]
fn ch1(b: [u128; 25], rc: u128, a: MK) -> [u128; 25] {
let [b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, e, f, k, g, i, l, h, j, m, x, ac, v, y, ab, u] = b;
let n1 = notw(b1, a.al);
let a0 = b0 ^ (b1 & b2) ^ rc;
let a1 = b1 ^ (b2 | b3);
let a2 = b2 ^ (b3 & b4);
let a3 = b3 ^ (b4 | b0);
let a4 = b4 ^ (b0 & n1);
let n7 = notw(b7, a.al);
let a5 = b5 ^ (b6 | b7);
let a6 = b6 ^ (n7 | b8);
let a7 = b7 ^ (b8 & b9);
let a8 = b8 ^ (b9 | b5);
let a9 = b9 ^ (b5 & b6);
let aE = notw(i, a.al);
let n = e ^ (f | k);
let o = f ^ (k & g);
let p = k ^ (g | i);
let q = g ^ (aE | e);
let z = aE ^ (e & f);
let aq = notw(m, a.al);
let aa = l ^ (h & j);
let r = h ^ (j | aq);
let ad = j ^ (m | x);
let ae = m ^ (x & l);
let af = x ^ (l | h);
let am = notw(ab, a.al);
let ag = ac ^ (v & y);
let aj = v ^ (y | ab);
let ah = y ^ (am | u);
let ak = am ^ (u & ac);
let ai = u ^ (ac | v);
[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai]
}
#[inline(always)]
fn ch2(b: [u128; 25], rc: u128, a: MK) -> [u128; 25] {
let [b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, e, f, k, g, i, l, h, j, m, x, ac, v, y, ab, u] = b;
let n4 = notw(b4, a.al);
let a0 = b0 ^ (b1 & b2) ^ rc;
let a1 = b1 ^ (b2 | b3);
let a2 = b2 ^ (b3 & b4);
let a3 = b3 ^ (n4 & b0);
let a4 = n4 ^ (b0 | b1);
let n5 = notw(b5, a.al);
let a5 = n5 ^ (b6 | b7);
let a6 = b6 ^ (b7 & b8);
let a7 = b7 ^ (b8 | b9);
let a8 = b8 ^ (b9 & n5);
let a9 = b9 ^ (b5 & b6);
let aM = notw(g, a.al);
let n = e ^ (f & k);
let o = f ^ (k | aM);
let p = k ^ (g | i);
let q = g ^ (i & e);
let z = i ^ (e | f);
let aN = notw(x, a.al);
let aa = l ^ (h & j);
let r = h ^ (j | m);
let ad = j ^ (m & aN);
let ae = m ^ (x & l);
let af = x ^ (l | h);
let aF = notw(ac, a.al);
let ag = aF ^ (v & y);
let aj = v ^ (y | ab);
let ah = y ^ (ab & u);
let ak = ab ^ (u | aF);
let ai = u ^ (ac | v);
[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai]
}
#[inline(always)]
fn chi25(b: [u128; 25], rc: u128, a: MK) -> [u128; 25] {
let [b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, e, f, k, g, i, l, h, j, m, x, ac, v, y, ab, u] = b;
let n1 = notw(b1, a.al);
let a0 = b0 ^ (n1 | b2) ^ rc;
let a1 = n1 ^ (b2 & b3);
let a2 = b2 ^ (b3 | b4);
let a3 = b3 ^ (b4 & b0);
let a4 = b4 ^ (b0 | b1);
let n9 = notw(b9, a.al);
let a5 = b5 ^ (b6 & b7);
let a6 = b6 ^ (b7 | b8);
let a7 = b7 ^ (b8 & b9);
let a8 = b8 ^ (n9 & b5);
let a9 = n9 ^ (b5 | b6);
let ao = notw(e, a.al);
let n = e ^ (f | k);
let o = f ^ (k & g);
let p = k ^ (g | i);
let q = g ^ (i & ao);
let z = i ^ (e & f);
let ap = notw(j, a.al);
let aa = l ^ (h & ap);
let r = h ^ (j & m);
let ad = j ^ (m | x);
let ae = m ^ (x & l);
let af = x ^ (l | h);
let am = notw(ab, a.al);
let ag = ac ^ (v & y);
let aj = v ^ (y | am);
let ah = y ^ (ab | u);
let ak = ab ^ (u & ac);
let ai = u ^ (ac | v);
[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, n, o, p, q, z, aa, r, ad, ae, af, ag, aj, ah, ak, ai]
}
#[inline(always)]
fn chi_first(b: [u128; 10], rc: u128, mk: MK) -> [u128; 10] {
let [b0,b1,b2,b3,b4,b5,b6,b7,b8,b9] = b;
let n1 = notw(b1, mk.al);
let a0 = b0 ^ (n1 | b2) ^ rc;
let a1 = n1 ^ (b2 & b3);
let a2 = b2 ^ (b3 | b4);
let a3 = b3 ^ (b4 & b0);
let a4 = b4 ^ (b0 | b1);
let n9 = notw(b9, mk.al);
let a5 = b5 ^ (b6 & b7);
let a6 = b6 ^ (b7 | b8);
let a7 = b7 ^ (b8 & b9);
let a8 = b8 ^ (n9 & b5);
let a9 = n9 ^ (b5 | b6);
[a0,a1,a2,a3,a4,a5,a6,a7,notw(a8,mk.al),a9]
}
pub(crate)type Tail=([u128;9],[u128;5]);
#[inline(never)]
pub(crate)fn tail7(raw:Tail)->[u128;7]{
let ([e1,e7,av,az,aA,e4,e5,at,ax],[d0,d1,d2,d3,d4])=raw;
let a=MKC;let d=PWC;
let b10=rt(e1^d1,a.g0.m0,d.g0.p0);
let b11=rt(e7^d2,a.g2.m10,d.g2.p10);
let b12=rt(av^d3,a.g3.m16,d.g3.p16);
let b13=rt(az^d4,a.g4.m22,d.g4.p22);
let b14=rt(aA^d0,a.g1.m4,d.g1.p4);
let b15=rt(e4^d4,a.g4.m19,d.g4.p19);
let b16=rt(e5^d0,a.g1.m1,d.g1.p1);
let b17=rt(at^d1,a.g1.m6,d.g1.p6);
let b18=rt(ax^d2,a.g2.m12,d.g2.p12);
let n10 = notw(b10, a.al);
let a10 = b10 ^ (b11 | b12);
let a11 = b11 ^ (b12 & b13);
let a12 = b12 ^ (b13 | b14);
let a13 = b13 ^ (b14 & n10);
let a14 = b14 ^ (b10 & b11);
let n17 = notw(b17, a.al);
let a15 = b15 ^ (b16 & n17);
let a16 = b16 ^ (b17 & b18);
[a10,a11,a12,a13,notw(a14,a.al),a15,notw(a16,a.al)]
}
pub(crate) type D64 = NonZero<ZB<0x10000000000000000, 0x10000000000000000>>;
#[inline(always)]
pub(crate)fn rate_first(x: [u128; 13]) -> ([u128;10],Tail,D64) {
let mk = MKC;
x2_rounds(th0(x, mk), RC0, RCS.span(), mk)
}
fn x2_rounds(st: [u128; 25], r: [u128; 4], rc: Span<[u128; 4]>, mk: MK) -> ([u128;10],Tail,D64) {
let mut rc = rc;
let [r0, r1, r2, r3] = r;
let (e0, d0) = thp(ch0(rh(st, mk), r0, mk), mk);
let (e1, d1) = thp(ch1(rh(thf(e0, d0), mk), r1, mk), mk);
let (e, dd) = thp(ch2(rh(thf(e1, d1), mk), r2, mk), mk);
match rc.pop_front() {
Some(n) => {
let (e3, d3) = thp(chi25(rh(thf(e, dd), mk), r3, mk), mk);
x2_rounds(thf(e3, d3), *n, rc, mk)
},
None => {
let (first,raw)=rh_first(e,mk);
(chi_first(first,r3,mk),(raw,dd),0x10000000000000000)
},
}
}

const RC0: [u128; 4] = [0x10000000000000001, 0x80820000000000008082, 0x800000000000808a800000000000808a, 0x7fffffff7fff7fff7fffffff7fff7fff];
const RCS: [[u128; 4]; 5] = [
[0x808b000000000000808b, 0x800000010000000080000001, 0x80000000800080818000000080008081, 0x7fffffffffff7ff67fffffffffff7ff6],
[0x8a000000000000008a, 0x880000000000000088, 0x800080090000000080008009, 0xffffffff7ffffff5ffffffff7ffffff5],
[0x8000808b000000008000808b, 0x800000000000008b800000000000008b, 0x80000000000080898000000000008089, 0x7fffffffffff7ffc7fffffffffff7ffc],
[0x80000000000080028000000000008002, 0x80000000000000808000000000000080, 0x800a000000000000800a, 0x7fffffff7ffffff57fffffff7ffffff5],
[0x80000000800080818000000080008081, 0x80000000000080808000000000008080, 0x800000010000000080000001, 0x7fffffff7fff7ff77fffffff7fff7ff7],
];
type ZF = felt252;
