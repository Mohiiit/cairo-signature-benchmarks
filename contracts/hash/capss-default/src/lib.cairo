// Goldilocks Anemoi-8. Equivalent to CryptoExperts/smallwood F64, not Starknet Poseidon.
const P: u128 = 18446744069414584321;
type Row = (u128,u128,u128,u128);
type State = (Row,Row);
#[inline(always)]
fn mix(v:Row)->Row{
    let (a,b,c,d)=v;
    let a=a+b; let c=c+d; let d=d+7*a; let b=7*(b+c);
    let a=a+b; let c=c+7*d; (a,b+c,c,d+a)
}
#[inline(never)]
fn layer(s:State)->State{
    let (first,(e,f,g,h))=s;
    let (a,b,c,d)=mix(first);
    let (e,f,g,h)=mix((f,g,h,e));
    (((a+a+e)%P,(b+b+f)%P,(c+c+g)%P,(d+d+h)%P),((a+e)%P,(b+f)%P,(c+g)%P,(d+h)%P))
}
#[inline(never)]
fn root(x:u128)->u128{
    let a=(x*x)%P;
    let b=(a*a)%P;
    let c0=(b*b)%P;
    let c1=(c0*c0)%P;
    let c2=(c1*c1)%P;
    let c=(c2*b)%P;
    let d0=(c*c)%P;
    let d1=(d0*d0)%P;
    let d2=(d1*d1)%P;
    let d3=(d2*d2)%P;
    let d4=(d3*d3)%P;
    let d5=(d4*d4)%P;
    let d=(d5*c)%P;
    let e0=(d*d)%P;
    let e1=(e0*e0)%P;
    let e2=(e1*e1)%P;
    let e3=(e2*e2)%P;
    let e4=(e3*e3)%P;
    let e5=(e4*e4)%P;
    let e6=(e5*e5)%P;
    let e7=(e6*e6)%P;
    let e8=(e7*e7)%P;
    let e9=(e8*e8)%P;
    let e10=(e9*e9)%P;
    let e11=(e10*e10)%P;
    let e=(e11*d)%P;
    let f0=(e*e)%P;
    let f1=(f0*f0)%P;
    let f2=(f1*f1)%P;
    let f3=(f2*f2)%P;
    let f4=(f3*f3)%P;
    let f5=(f4*f4)%P;
    let f=(f5*c)%P;
    let g0=(f*f)%P;
    let g1=(g0*g0)%P;
    let g2=(g1*g1)%P;
    let g3=(g2*g2)%P;
    let g4=(g3*g3)%P;
    let g5=(g4*g4)%P;
    let g6=(g5*g5)%P;
    let g7=(g6*g6)%P;
    let g8=(g7*g7)%P;
    let g9=(g8*g8)%P;
    let g10=(g9*g9)%P;
    let g11=(g10*g10)%P;
    let g12=(g11*g11)%P;
    let g13=(g12*g12)%P;
    let g14=(g13*g13)%P;
    let g15=(g14*g14)%P;
    let g16=(g15*g15)%P;
    let g17=(g16*g16)%P;
    let g18=(g17*g17)%P;
    let g19=(g18*g18)%P;
    let g20=(g19*g19)%P;
    let g21=(g20*g20)%P;
    let g22=(g21*g21)%P;
    let g23=(g22*g22)%P;
    let g24=(g23*g23)%P;
    let g25=(g24*g24)%P;
    let g26=(g25*g25)%P;
    let g27=(g26*g26)%P;
    let g28=(g27*g27)%P;
    let g29=(g28*g28)%P;
    let g30=(g29*g29)%P;
    let g=(g30*f)%P;
    let l=(g*g)%P;
    let l1=(l*f)%P;
    let l2=(l1*l1)%P;
    let l3=(l2*l2)%P;
    let r=(a*b)%P;
    let r1=(r*x)%P;
    let res=(r1*l3)%P;

    res
}
#[inline(never)]
fn sub(x:u128,y:u128)->(u128,u128){
    let r=(x+P-7*((y*y)%P)%P)%P;
    let z=(y+P-root(r))%P;
    ((r+7*((z*z)%P)+2635249152773512046)%P,z)
}
#[inline(never)]
fn round(s:State, k:State)->State{
    let ((a,b,c,d),(e,f,g,h))=s;
    let ((i,j,k,l),(m,n,o,p))=k;
    let ((a,b,c,d),(e,f,g,h))=layer(((a+i,b+j,c+k,d+l),(e+m,f+n,g+o,h+p)));
    let (a,e)=sub(a,e);let (b,f)=sub(b,f);let (c,g)=sub(c,g);let (d,h)=sub(d,h);
    ((a,b,c,d),(e,f,g,h))
}
#[inline(never)]
fn perm(s:State)->State{
    let mut s=s;
    let mut idx=0_u32;
    while idx<11 {
        let k=match idx {
            0 => ((135, 11838461599927962280, 6695425721971157745, 5019557931754813304),(2635249152773512181, 6157005413239783064, 68462008871283793, 1116237429717582885)),
            1 => ((2495927434367559449, 13492968121013574904, 10098914474676720416, 4843826562618834151),(5762606100895777574, 8442941448080101767, 4103380275331552543, 1571935574336309811)),
            2 => ((6426088485207136111, 5831914601985236665, 3131753839109558676, 3931787235364236402),(13733991889676916174, 4823112666993325466, 1177444377705952741, 4701120985023274000)),
            3 => ((15630856188639316257, 1985318265374982878, 2310933915074061319, 82460173033028635),(8470567618884092005, 4955068425572651685, 4335176548860035390, 4830346017881646239)),
            4 => ((35751876663066701, 12218846398244870934, 12158495329324236791, 14193345342118923896),(1762538920950224372, 5628928103070337343, 4623069507738008464, 9381562731595339102)),
            5 => ((10762311532495310736, 1602790612750887683, 10558955589715575707, 4268644503140521285),(7562502807542755678, 8533020617751225684, 16543678068304218972, 12977010192791808083)),
            6 => ((13776040199363511613, 2645507812358398727, 11189896514172536637, 2832927452123329016),(12515775684509917073, 11515282027457697246, 667419133445556099, 13480837351873576332)),
            7 => ((7954822014402935159, 4221275062851635374, 4146348742796636803, 11984179805579125028),(4309793999236275086, 10706285777637868360, 9685851931171175053, 1800582135601722490)),
            8 => ((16207264356032897204, 14947325633951015074, 12682075457336921621, 3428661900037965523),(168687491574439534, 9038787499445450463, 5828029796419662274, 17745003519597934030)),
            9 => ((11395204924706988113, 1445298492587981366, 1648821176782737788, 15250803325479081487),(16776936635835678651, 16957068933669564963, 16215084091452626649, 14093965381797029560)),
            10 => ((16536231370017439012, 7360252512197717923, 2705763861182069829, 10717289112464514560),(14988442143969286076, 15942502016102458046, 10342505838675115216, 2630930231605619159)),

            _ => panic!(),
        };
        s=round(s,k); idx+=1;
    };
    layer(s)
}
fn next(ref data:Span<u64>)->u128{(*data.pop_front().unwrap()).into()}
fn take4(ref data:Span<u64>)->Row{(next(ref data),next(ref data),next(ref data),next(ref data))}
fn pop(ref data:Span<u64>,ref pad:bool)->u128{
 if !data.is_empty(){ next(ref data) }else if !pad {pad=true;1} else {0}
}
#[inline(never)]
fn xof(mut data:Span<u64>,out_len:u32)->Array<u64>{
 let mut output=array![];
 assert(data.len()>=4 && out_len>0,'xof dimensions');
 if data.len()<=8 && out_len==4{
    let mut pad=true;
    let (a,b,c,d)=take4(ref data);
    let (e,f,g,h)=(pop(ref data,ref pad),pop(ref data,ref pad),pop(ref data,ref pad),pop(ref data,ref pad));
    let ((i,j,k,l),(m,n,o,p))=perm(((a,b,c,d),(e,f,g,h)));
    return array![word(a+e+i+m),word(b+f+j+n),word(c+g+k+o),word(d+h+l+p)];
 }
 let mut s:State=((0,0,0,0),(0,0,0,0));
 let mut pad=false;
 while !data.is_empty(){
   let ((a,b,c,d),v)=s;
   let x=pop(ref data,ref pad);let y=pop(ref data,ref pad);let z=pop(ref data,ref pad);let t=pop(ref data,ref pad);
   s=perm(((a+x,b+y,c+z,d+t),v));
 };
 if !pad { let (u,(e,f,g,h))=s;s=(u,(e,f,g,(h+1)%P)); }
 loop {
    let ((a,b,c,d),_)=s;
    output.append(word(a));if output.len()==out_len{break;}
    output.append(word(b));if output.len()==out_len{break;}
    output.append(word(c));if output.len()==out_len{break;}
    output.append(word(d));if output.len()==out_len{break;}
    s=perm(s);
 };output
}
fn word(x:u128)->u64{(x%P).try_into().unwrap()}
fn v(x:Span<u64>,i:u32)->u128{(*x.at(i)).into()}
fn pow(mut a:u128,mut n:u64)->u128{
 let mut r=1_u128;
 while n>0{
   if n%2==1{r=r*a%P;}
   a=a*a%P;n/=2;
 };r
}
// Newton divided differences then convert to monomials, interpolating only the residual.
#[inline(never)]
fn restore(points:Span<u64>,high:Span<u64>,y:Span<u64>)->Array<u64>{
 let mut a=array![];let mut i=0;
 while i<17{
   let x=v(points,i);let mut t=0_u128;let mut j=20;
   while j>0{j-=1;t=(t*x+v(high,j))%P;};
   a.append(word(v(y,i)+P-t*pow(x,17)%P));i+=1;
 };
 let mut order=1;
 let mut coeff=array![*a.at(0)];
 while order<17{
   let mut b=array![];let mut j=0;
   while j<17-order{
     let dx=(P+v(points,j+order)-v(points,j))%P;
     let dy=(P+v(a.span(),j+1)-v(a.span(),j))%P;
     b.append(word(dy*pow(dx,18446744069414584319)));j+=1;
   };
   coeff.append(*b.at(0));a=b;order+=1;
 };
 let mut r=array![*coeff.at(16)];let mut k=16;
 while k>0{
   k-=1;
   let f=P-v(points,k);
   let mut b=array![word(v(coeff.span(),k)+f*v(r.span(),0))];
   let mut j=1;
   while j<r.len(){b.append(word(v(r.span(),j-1)+f*v(r.span(),j)));j+=1;};
   b.append(*r.at(j-1));r=b;
 };
 r.append_span(high);r
}
#[inline(never)]
fn merkle(mut indices:Span<u64>,mut nodes:Span<u64>,mut auth:Span<u64>)->Array<u64>{
 let mut level=0_u32;
 while level<12{
   let mut parents=array![];let mut next_nodes=array![];
   while !indices.is_empty(){
     let i=*indices.pop_front().unwrap();
     let mut input=array![];
     if i%2==1{input.append_span(auth.slice(0,4));auth=auth.slice(4,auth.len()-4);}
     input.append_span(nodes.slice(0,4));nodes=nodes.slice(4,nodes.len()-4);
     if i%2==0{
       if !indices.is_empty() && *indices.at(0)==i+1{
          indices.pop_front().unwrap();input.append_span(nodes.slice(0,4));nodes=nodes.slice(4,nodes.len()-4);
       }else{input.append_span(auth.slice(0,4));auth=auth.slice(4,auth.len()-4);}
     }
     parents.append(i/2);next_nodes.append_span(xof(input.span(),4).span());
   };
   indices=parents.span();nodes=next_nodes.span();level+=1;
 };
 assert(indices.len()==1 && *indices.at(0)==0 && nodes.len()==4 && auth.is_empty(),'merkle');
 let mut out=array![];out.append_span(nodes);out
}
#[inline(never)]
fn decs(salt:Span<u64>,points:Span<u64>,evals:Span<u64>,proof:Span<u64>)->Array<u64>{
 assert(points.len()==17 && evals.len()==255 && salt.len()==4 && proof.len()>=296,'decs lengths');
 let n=proof.len()-296;let mask=proof.slice(n,136);
 let mut leaves=array![];
 let mut i=0;
 while i<17{
   assert(*points.at(i)<4096 && (i==0 || *points.at(i)>*points.at(i-1)),'indexes');
   let mut a=array![];a.append_span(salt);a.append_span(evals.slice(15*i,15));a.append_span(mask.slice(8*i,8));
   leaves.append_span(xof(a.span(),4).span());i+=1;
 };
 let root=merkle(points,leaves.span(),proof.slice(0,n));
 let mut pre=array![];pre.append_span(salt);pre.append_span(root.span());
 let mut transcript=xof(pre.span(),4);
 let gammas=xof(transcript.span(),8);let mut k=0;
 while k<8{
   let g=v(gammas.span(),k);let mut y=array![];let mut j=0;
   while j<17{
     let mut t=0_u128;let mut h=15;
     while h>0{h-=1;t=(t+v(evals,15*j+h))%P*g%P;};
     y.append(word(t+v(mask,8*j+k)));j+=1;
   };
   transcript.append_span(restore(points,proof.slice(n+136+20*k,20),y.span()).span());k+=1;
 };
 transcript
}
mod pcs;
mod piop;
use core::integer::u128_byte_reverse;
const B: u128=18446744073709551616;
fn unpack(mut encoded:Span<felt252>)->Option<Array<u64>>{
 let mut a=array![];
 while let Some(w)=encoded.pop_front(){
   let x:u256=(*w).into();
   let h:u64=x.high.try_into()?;
   a.append((x.low%B).try_into()?);a.append((x.low/B).try_into()?);a.append(h);
 };Some(a)
}
fn verify(expected:felt252,hash:felt252,signature:Span<felt252>)->Option<bool>{
 if signature.len()!=527 || core::poseidon::poseidon_hash_span(signature.slice(0,8))!=expected{return None;}
 let mut pk=array![];let mut i=0;
 while i<8{
   let w:u64=(*signature.at(i)).try_into()?;
   if w>=0xffffffff00000001{return None;}pk.append(w);i+=1;
 };
 let n:u32=(*signature.at(8)).try_into()?;
 if n<737 || n>1553 || n%4!=1{return None;}
 let data=unpack(signature.slice(9,518))?;
 let s=data.span();let mut j=0;
 while j<s.len(){
   let t=*s.at(j);
   if t>=0xffffffff00000001 || (j>=n && t!=0){return None;}
   j+=1;
 };
 if *s.at(0)>0xffffffff || *s.at(65)>0xffffffff{return None;}
 let salt=s.slice(1,4);let prior=s.slice(5,4);let pi=s.slice(9,56);
 let pcsproof=s.slice(65,n-153);let evals=s.slice(n-88,88);
 let mut seed=array![*s.at(0)];seed.append_span(prior);
 let challenge=xof(seed.span(),3);
 if *challenge.at(2)%16!=0{return None;}
 let points=challenge.span().slice(0,2);
 let mut transcript=pcs::pcs(salt,points,prior,evals,pcsproof);
 if transcript.len()!=300{return None;}
 let h:u256=hash.into();
 let x=u128_byte_reverse(h.high);let y=u128_byte_reverse(h.low);
 transcript.append((x%B).try_into()?);transcript.append((x/B).try_into()?);
 transcript.append((y%B).try_into()?);transcript.append((y/B).try_into()?);
 let digest=piop::piop(pk.span(),transcript.span(),points,evals,pi);
 if digest.len()!=68{return None;}
 Some(xof(digest.span(),4).span()==prior)
}
#[starknet::contract]
mod CapssFull {
 #[storage] struct Storage {}
 #[external(v0)]
 fn verify_falcon(self:@ContractState,expected:felt252,hash:felt252,signature:Span<felt252>)->bool{
   super::verify(expected,hash,signature).unwrap_or(false)
 }
}
