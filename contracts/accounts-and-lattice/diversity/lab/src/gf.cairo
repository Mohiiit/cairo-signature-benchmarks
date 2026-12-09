use core::num::traits::DivRem;

#[derive(Copy,Drop)]
pub struct V { pub lo:u128, pub hi:u128 }

#[derive(Copy,Drop)]
pub struct Mask { pub a:u128, pub b:u128, pub c:u128, pub d:u128 }

fn times_x(x:u128) -> u128 {
    let (top,_) = DivRem::div_rem(x & 0x88888888888888888888888888888888,8);
    ((x&0x77777777777777777777777777777777)*2) ^ (top*3)
}

#[inline(always)]
fn xor(a:V,b:V) -> V { V{lo:a.lo^b.lo,hi:a.hi^b.hi} }

fn twice(a:V) -> V { V{lo:times_x(a.lo),hi:times_x(a.hi)} }

#[inline(always)]
fn plus(ref a:V,b:V,m:u128) { a=V{lo:a.lo^(b.lo&m),hi:a.hi^(b.hi&m)}; }

fn dot(mut cols:Span<V>,mut masks:Span<Mask>) -> V {
    let mut v0=V{lo:0,hi:0};
    let mut v1=v0;
    let mut v2=v0;
    let mut v3=v0;
    for v in cols {
        let m=*masks.pop_front().unwrap();
        plus(ref v0,*v,m.a);
        plus(ref v1,*v,m.b);
        plus(ref v2,*v,m.c);
        plus(ref v3,*v,m.d);
    }
    xor(v0,twice(xor(v1,twice(xor(v2,twice(v3))))))
}

fn shift(a:V) -> V {
    let (carry,lo)=DivRem::div_rem(a.lo,0x10000000000000000000000000000000);
    let (top,hi)=DivRem::div_rem(a.hi,0x10000000000000000000000000000000);
    let taps: Array<u128> = array![0x0,0x8208,0x3403,0xb60b,0x6806,0xea0e,0x5c05,0xde0d,0xc30c,0x4104,0xf70f,0x7507,0xab0a,0x2902,0x9f09,0x1d01];
    V{lo:lo*16 ^ *taps.at(top.try_into().unwrap()),hi:hi*16+carry}
}

pub fn evaluate(s:Span<Mask>, lambda:Span<V>) -> V {
    let matrix=super::pk::matrix();
    let mut ps=array![];
    let mut k:u32=0;
    while k<5 {
        let mut p=matrix.span();
        let mut i:u32=0;
        while i<86 {
            let mut t=dot(p.slice(0,86-i),s.slice(k*86+i,86-i));
            if k==0 { t=xor(t,*lambda.at(i)); }
            ps.append(t);
            p=p.slice(86-i,p.len()-(86-i));
            i+=1;
        }
        k+=1;
    }
    let mut sps=array![];
    let mut i:u32=0;
    while i<5 {
        let mut j:u32=0;
        while j<5 {
            sps.append(dot(ps.span().slice(j*86,86),s.slice(i*86,86)));
            j+=1;
        }
        i+=1;
    }
    let order:Array<(u32,u32)> = array![(1,1),(3,2),(4,1),(2,0),(3,0),(4,2),(4,0),(4,4),(2,2),(4,3),(3,1),(0,0),(3,3),(1,0),(2,1)];
    let mut target=V{lo:0,hi:0};
    let mut pos:u32=15;
    while pos!=0 {
        pos-=1;
        let (r,c)=*order.at(pos);
        target=xor(shift(target),*sps.at(r*5+c));
        if r!=c {target=xor(target,*sps.at(c*5+r));}
    }
    target
}
