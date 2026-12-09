// CAPSS F64, Anemoi profile 1. All scalars are canonical Goldilocks representatives.
const P: u128 = 0xffffffff00000001;
const D: u64 = 2635249152773512046;
fn add(a: u64, b: u64) -> u64 {
    let t: u128 = a.into() + b.into();
    (if t >= P {
        t - P
    } else {
        t
    }).try_into().unwrap()
}
fn sub(a: u64, b: u64) -> u64 {
    let t: u128 = a.into() + P - b.into();
    (if t >= P {
        t - P
    } else {
        t
    }).try_into().unwrap()
}
fn mul(a: u64, b: u64) -> u64 {
    let t: u128 = a.into() * b.into();
    (t % P).try_into().unwrap()
}
fn inv(mut x: u64) -> u64 {
    let mut n = 0xfffffffeffffffff_u64;
    let mut r = 1_u64;
    while n != 0 {
        if n % 2 == 1 {
            r = mul(r, x);
        }
        x = mul(x, x);
        n /= 2;
    }
    r
}
fn van(x: u64) -> u64 {
    mul(mul(x, sub(x, 1)), sub(x, 2))
}
fn lin(x: u64, y: u64, scalar: u64) -> u64 {
    add(x, mul(y, scalar))
}
fn mds(a: u64, b: u64, c: u64, d: u64) -> [u64; 4] {
    let a = add(a, b);
    let c = add(c, d);
    let d = lin(d, a, 7);
    let b = mul(7, add(b, c));
    let a = add(a, b);
    let c = lin(c, d, 7);
    [a, add(b, c), c, add(d, a)]
}
fn dot(a: Span<u64>, b: Span<u64>) -> u64 {
    let mut sum = 0;
    for i in 0..a.len() {
        sum = lin(sum, *a.at(i), *b.at(i));
    }
    sum
}
fn horner(a: Span<u64>, x: u64) -> u64 {
    let mut r = 0_u64;
    let mut j = a.len();
    while j != 0 {
        j -= 1;
        r = lin(*a.at(j), r, x);
    }
    r
}
fn powers(g: Span<u64>, k: u32) -> Array<u64> {
    let mut a = *g.at(3 * k);
    let mut b = *g.at(3 * k + 1);
    let mut c = *g.at(3 * k + 2);
    let x = *g.at(6);
    let y = *g.at(7);
    let z = *g.at(8);
    let mut out = array![];
    for _ in 0..32_u32 {
        out.append(add(add(a, b), c));
        a = mul(a, x);
        b = mul(b, y);
        c = mul(c, z);
    }
    out
}

fn constraints(x: u64, e: Span<u64>, keys: Span<u64>) -> (Array<u64>, Array<u64>) {
    // Lagrange basis for the three packing points 0, 1, 2.
    let half = 0x7fffffff80000001_u64;
    let l0 = mul(mul(sub(x, 1), sub(x, 2)), half);
    let l1 = mul(x, sub(2, x));
    let l2 = mul(mul(x, sub(x, 1)), half);
    let mut poly = array![];
    for j in 0..4_u32 {
        let mut state = array![];
        let k = 8 * j;
        let pad = if j == 3 {
            0
        } else {
            64 + k
        };
        for i in 0..8_u32 {
            let c = lin(
                lin(mul(l0, *keys.at(k + i)), l1, *keys.at(32 + k + i)), l2, *keys.at(pad + i),
            );
            state.append(add(*e.at(k + i), c));
        }
        let a = mds(*state.at(0), *state.at(1), *state.at(2), *state.at(3));
        let b = mds(*state.at(5), *state.at(6), *state.at(7), *state.at(4));
        let mut second = array![];
        for i in 0..4_u32 {
            let y = add(*a.span().at(i), *b.span().at(i));
            let u = *e.at(k + 8 + i);
            let v = *e.at(k + 12 + i);
            let t = sub(add(*a.span().at(i), y), mul(7, mul(y, y)));
            let w = sub(y, v);
            let w3 = mul(w, mul(w, w));
            poly.append(sub(mul(w, mul(w3, w3)), t));
            second.append(sub(sub(sub(u, D), mul(7, mul(v, v))), t));
        }
        poly.append_span(second.span());
    }
    let mut linear = array![];
    for j in 0..2_u32 {
        let (a, b) = if j == 0 {
            (l0, l1)
        } else {
            (l1, l2)
        };
        for i in 0..8_u32 {
            linear.append(sub(mul(a, *e.at(32 + i)), mul(b, *e.at(i))));
        }
    }
    for i in 0..4_u32 {
        linear.append(mul(l0, *e.at(i)));
    }
    for i in 0..4_u32 {
        linear.append(mul(l2, *e.at(i + 24)));
    }
    (poly, linear)
}

fn residual(
    x: u64,
    evals: Span<u64>,
    p: Span<u64>,
    l: Span<u64>,
    gam: Span<u64>,
    k: u32,
    inv_z: u64,
    pp: Span<u64>,
    pl: Span<u64>,
) -> (u64, u64) {
    let xx = mul(x, x);
    let py = add(mul(dot(p, gam), inv_z), *evals.at(40 + k));
    let ly = add(dot(l, gam), *evals.at(42 + k));
    (sub(py, mul(xx, horner(pp, x))), sub(ly, mul(mul(x, xx), horner(pl, x))))
}

pub fn piop(
    pk: Span<u64>, data: Span<u64>, eval_points: Span<u64>, evals: Span<u64>, proof: Span<u64>,
) -> Array<u64> {
    if pk.len() != 8
        || data.len() != 304
        || eval_points.len() != 2
        || evals.len() != 88
        || proof.len() != 56 {
        return array![];
    }
    for s in array![pk, eval_points, evals, proof].span() {
        for x in *s {
            if *x >= 0xffffffff00000001 {
                return array![];
            }
        }
    }
    let a = *eval_points.at(0);
    let b = *eval_points.at(1);
    let sum = add(a, b);
    let z0 = van(a);
    let z1 = van(b);
    let diff = sub(a, b);
    // Sum of (x-a)(x-b) at 0,1,2, used to restore the omitted constant.
    let scale = lin(sub(5, mul(3, sum)), 3, mul(a, b));
    let zz = mul(z0, z1);
    let ds = mul(diff, scale);
    let all = mul(zz, ds);
    if all == 0 {
        return array![];
    }
    let iv = inv(all);
    let iz = mul(ds, iv);
    let ix = mul(zz, iv);
    let za = mul(z1, iz);
    let zb = mul(z0, iz);
    let idiff = mul(scale, ix);
    let iscale = mul(diff, ix);
    let mut out = super::xof(data, 4);
    let g = super::xof(out.span(), 9);
    let keys = round_keys();
    let ea = evals.slice(0, 44);
    let eb = evals.slice(44, 44);
    let (pa, la) = constraints(a, ea, keys.span());
    let (pb, lb) = constraints(b, eb, keys.span());
    for k in 0..2_u32 {
        let gamma = powers(g.span(), k);
        let gam = gamma.span();
        let pp = proof.slice(k * 28, 24);
        let pl = proof.slice(k * 28 + 24, 4);
        let (ap, al) = residual(a, ea, pa.span(), la.span(), gam, k, za, pp, pl);
        let (bp, bl) = residual(b, eb, pb.span(), lb.span(), gam, k, zb, pp, pl);
        let p1 = mul(sub(ap, bp), idiff);
        out.append(sub(ap, mul(a, p1)));
        out.append(p1);
        out.append_span(pp);
        // The two residual values fix a line. Adding a multiple of the vanishing
        // quadratic preserves them and enforces the linear constraint sum.
        let slope = mul(sub(al, bl), idiff);
        let intercept = sub(al, mul(a, slope));
        let target = sub(sub(dot(pk, gam.slice(16, 8)), horner(pl, 1)), mul(8, horner(pl, 2)));
        let l2 = mul(sub(target, mul(3, add(intercept, slope))), iscale);
        out.append(sub(slope, mul(sum, l2)));
        out.append(l2);
        out.append_span(pl);
    }
    out
}
fn round_keys() -> Array<u64> {
    array![
        135, 11838461599927962280, 6695425721971157745, 5019557931754813304, 2635249152773512181,
        6157005413239783064, 68462008871283793, 1116237429717582885, 2495927434367559449,
        13492968121013574904, 10098914474676720416, 4843826562618834151, 5762606100895777574,
        8442941448080101767, 4103380275331552543, 1571935574336309811, 6426088485207136111,
        5831914601985236665, 3131753839109558676, 3931787235364236402, 13733991889676916174,
        4823112666993325466, 1177444377705952741, 4701120985023274000, 15630856188639316257,
        1985318265374982878, 2310933915074061319, 82460173033028635, 8470567618884092005,
        4955068425572651685, 4335176548860035390, 4830346017881646239, 35751876663066701,
        12218846398244870934, 12158495329324236791, 14193345342118923896, 1762538920950224372,
        5628928103070337343, 4623069507738008464, 9381562731595339102, 10762311532495310736,
        1602790612750887683, 10558955589715575707, 4268644503140521285, 7562502807542755678,
        8533020617751225684, 16543678068304218972, 12977010192791808083, 13776040199363511613,
        2645507812358398727, 11189896514172536637, 2832927452123329016, 12515775684509917073,
        11515282027457697246, 667419133445556099, 13480837351873576332, 7954822014402935159,
        4221275062851635374, 4146348742796636803, 11984179805579125028, 4309793999236275086,
        10706285777637868360, 9685851931171175053, 1800582135601722490, 16207264356032897204,
        14947325633951015074, 12682075457336921621, 3428661900037965523, 168687491574439534,
        9038787499445450463, 5828029796419662274, 17745003519597934030, 11395204924706988113,
        1445298492587981366, 1648821176782737788, 15250803325479081487, 16776936635835678651,
        16957068933669564963, 16215084091452626649, 14093965381797029560, 16536231370017439012,
        7360252512197717923, 2705763861182069829, 10717289112464514560, 14988442143969286076,
        15942502016102458046, 10342505838675115216, 2630930231605619159,
    ]
}
