// F64 Anemoi CAPSS variant 1 only. All inputs are little-endian Goldilocks words.
// proof[0] is the zero-extended u32 nonce removed from bytes [816,820).
const P: u128 = 0xffffffff00000001;
#[inline(always)]
fn mul(a:u64,b:u64)->u64 { (a.into()*b.into()%P).try_into().unwrap() }
#[inline(always)]
fn madd(a:u64,b:u64,c:u64)->u64 { ((a.into()*b.into()+c.into())%P).try_into().unwrap() }
#[inline(always)]
fn sub(a:u64,b:u64)->u64 { ((P+a.into()-b.into())%P).try_into().unwrap() }

fn inv(a:u64)->u64 {
    assert(a!=0, 'duplicate PCS evaluation');
    let mut e=0xfffffffeffffffff_u64;
    let mut x=a;
    let mut y=1_u64;
    while e!=0 {
        if e%2!=0 { y=mul(y,x); }
        x=mul(x,x);
        e/=2;
    };
    y
}

fn extended(r:u64, e:Span<u64>, partial:Span<u64>, extra:Span<u64>, ref m:Array<u64>){
    // Forty width-one polynomials followed by widths 8,8,2,2.
    m.append_span(e.slice(0,20));
    m.append_span(extra.slice(0,17));
    m.append_span(e.slice(20,20));
    m.append_span(extra.slice(17,17));
    let r2=mul(r,r);
    let r3=mul(r2,r);
    let mut k=0_u32;
    while k<4 {
        let (start,len,x)=if k<2 { (7*k,7_u32,r3) } else { (k+12,1_u32,r2) };
        let tail=partial.slice(start,len);
        let mut sum=0_u64;
        let mut i=len;
        while i!=0 {
            i-=1;
            sum=madd(sum,x,*tail.at(i));
        };
        m.append(sub(*e.at(40+k),mul(sum,x)));
        m.append_span(tail);
        k+=1;
    };
    m.append_span(extra.slice(34,17));
}

fn opening(ch:Span<u64>)->Array<u64>{
    // The reference uses log2(order)=63.999999 and pow_bits=6.
    // Three fractional bits plus epsilon below four, then three more from word 0.
    let mut raw=array![];
    let mut k=0_u32;
    while k<4 {
        let mut w=*ch.at(k);
        let mut n=if k==0 { assert(w<0x1000000000000000,'DECS pow0');5_u32 }
                 else { assert(w<0x8000000000000000,'DECS pow');4_u32 };
        while n!=0 {
            raw.append(w%4096+1);
            w/=4096;
            n-=1;
        };
        k+=1;
    };
    let mut result=array![];
    let mut prev=0_u64;
    while result.len()<17 {
        let mut best=4097_u64;
        for v in raw.span() {
            if *v>prev && *v<best {best=*v;}
        };
        assert(best<=4096,'duplicate DECS challenge');
        result.append(best-1);
        prev=best;
    };
    result
}

fn eval6(z:u64, den:Span<u64>, m:Span<u64>)->Array<u64>{
    // Lagrange nodes are 17..36,0..16 in each row. Prefix/suffix products
    // work without special casing challenges landing on an interpolation node.
    let mut prefix=array![];
    let mut left=1_u64;
    let mut i=0_u32;
    while i<37 {
        prefix.append(mul(left,*den.at(i)));
        left=mul(left,sub(z,i.into()));
        i+=1;
    };
    let mut right=1_u64;
    let mut a=0_u64; let mut b=0_u64; let mut c=0_u64;
    let mut d=0_u64; let mut e=0_u64; let mut f=0_u64;
    while i!=0 {
        i-=1;
        let w=mul(right,*prefix.at(i));
        let j=if i>=17 {i-17} else {i+20};
        a=madd(w,*m.at(j),a); b=madd(w,*m.at(j+37),b); c=madd(w,*m.at(j+74),c);
        d=madd(w,*m.at(j+111),d); e=madd(w,*m.at(j+148),e); f=madd(w,*m.at(j+185),f);
        right=mul(right,sub(z,i.into()));
    };
    array![a,b,c,d,e,f]
}

#[inline(always)]
fn rem(e:u64,x:u64,x2:u64,a:u64,b:u64,c:u64)->u64 {
    sub(e,mul(x2,madd(x,madd(x,c,b),a)))
}

pub fn pcs(salt:Span<u64>, eval_points:Span<u64>, prior:Span<u64>, evals:Span<u64>, proof:Span<u64>)->Array<u64>{
    assert(salt.len()==4 && eval_points.len()==2 && prior.len()==4 && evals.len()==88,'PCS dimensions');
    assert(proof.len()>=288 && *proof.at(0)<=0xffffffff,'PCS encoding');
    let r0=*eval_points.at(0); let r1=*eval_points.at(1);
    let mut mat=array![];
    mat.append_span(prior);
    extended(r0,evals.slice(0,44),proof.slice(proof.len()-32,16),proof.slice(1,51),ref mat);
    extended(r1,evals.slice(44,44),proof.slice(proof.len()-16,16),proof.slice(52,51),ref mat);
    let digest=super::xof(mat.span(),4);
    let mut nonce=array![*proof.at(0)];
    nonce.append_span(digest.span());
    let points=opening(super::xof(nonce.span(),4).span());
    let m=mat.span().slice(4,222);
    // den[i] = ((-1)^(36-i) i! (36-i)!)^-1 mod P.
    let den:Span<u64>=array![7807485201895246764, 14078437842404465632, 11881754729726031934, 616236238811923102, 4139423064508926569, 3022482898206204872, 8979497118487387256, 6315676517918045111, 2469945717992139914, 2563915582588111557, 9679497589485224685, 3952815253092500666, 13286169637040971987, 10946194649721636949, 9687082036722044351, 6698589624810863849, 6196080673835090959, 3561519248084942590, 6488809721140663000, 3561519248084942590, 6196080673835090959, 6698589624810863849, 9687082036722044351, 10946194649721636949, 13286169637040971987, 3952815253092500666, 9679497589485224685, 2563915582588111557, 2469945717992139914, 6315676517918045111, 8979497118487387256, 3022482898206204872, 4139423064508926569, 616236238811923102, 11881754729726031934, 14078437842404465632, 7807485201895246764].span();
    let inv_diff=inv(sub(r1,r0));
    let r02=mul(r0,r0); let r12=mul(r1,r1);
    let mut eval=array![];
    let mut j=103_u32;
    for z in points.span() {
        let q=eval6(*z,den,m);
        let mut b=0_u32;
        while b<3 {
            // Block-diagonal Vandermonde. Recover columns 0 and 1 in each
            // consecutive group of 5 given the last three and two constraints.
            let a2=*proof.at(j); let a3=*proof.at(j+1); let a4=*proof.at(j+2);
            let t0=rem(*q.at(b),r0,r02,a2,a3,a4);
            let t1=rem(*q.at(3+b),r1,r12,a2,a3,a4);
            let y=mul(sub(t1,t0),inv_diff);
            eval.append(sub(t0,mul(y,r0)));
            eval.append(y); eval.append(a2); eval.append(a3); eval.append(a4);
            j+=3;
            b+=1;
        };
    };
    super::decs(salt,points.span(),eval.span(),proof.slice(256,proof.len()-288))
}
