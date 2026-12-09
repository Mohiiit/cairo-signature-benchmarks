const PairUnit:felt252=0x100000000000000000000000000001;
const S64:felt252=0x10000000000000000;
use crate::W;use corelib_imports::bounded_int::{BoundedInt,DivRemHelper,UnitInt,bounded_int,upcast};pub(crate)const QN:NonZero<QA>=8380417;#[inline(always)]pub(crate)fn mod_q(p:u128)->Residue{let(_,r)=bounded_int::div_rem(p,QN);r}impl RQ of DivRemHelper<u128,QA>{type DivT=ZB<0,0x200801c060148460ef330ae452f>;type RemT=Residue;}pub(crate)type Residue=ZB<0,8380416>;pub(crate)type RowSum=ZB<0x0,0x3fefffffffffff>;use corelib_imports::bounded_int::{AddHelper,MulHelper};use corelib_imports::bounded_int::bounded_int::SubHelper;use crate::packing::pr;mod stage_ah{pub impl H<L,R,const LO:felt252,const HI:felt252>of super::AddHelper<L,R>{type Result=super::BoundedInt<LO,HI>;}}mod stage_sh{pub impl H<L,R,const LO:felt252,const HI:felt252>of super::SubHelper<L,R>{type Result=super::BoundedInt<LO,HI>;}}mod stage_mh{pub impl H<L,R,const LO:felt252,const HI:felt252>of super::MulHelper<L,R>{type Result=super::BoundedInt<LO,HI>;}}#[inline(always)]pub(crate)fn sA<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->BoundedInt<LO,HI>{bounded_int::add::<L,R,stage_ah::H<L,R,LO,HI>>(l,r)}#[inline(always)]pub(crate)fn Ss<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->BoundedInt<LO,HI>{bounded_int::sub::<L,R,stage_sh::H<L,R,LO,HI>>(l,r)}#[inline(always)]pub(crate)fn Sm<L,R,const LO:felt252,const HI:felt252>(l:L,r:R)->BoundedInt<LO,HI>{bounded_int::mul::<L,R,stage_mh::H<L,R,LO,HI>>(l,r)}type IW=ZB<0,0x1fd813db288bfcff6008000003be13473e000>;impl IWD of DivRemHelper<IW,QA>{type DivT=ZB<0,0x3fc0173ca011851fe4fefff606fdf9f>;type RemT=Residue;}type ITP=ZB<-4190208,4190208>;type ITS=ZB<-4398046507008,4398046507008>;type ITP64=ZB<{-0x3ff000*S64},{0x3ff000*S64}>;type ITS64=ZB<{-0x3fffffff000*S64},{0x3fffffff000*S64}>;type IUA=ZB<0x0,0xffbffffffffffc>;type ISA=ZB<-0x1ff7ffff801fff80000002000,0x1ff7ffff801fff80000002000>;type IUB=ZB<0x0,0x3fefffffffffff0>;type ISB=ZB<-0x1ff001ff803ff780200001ff8000000,0x1ff001ff803ff780200001ff8000000>;type IUC=ZB<0x0,0xffbffffffffffc0>;type ISCA=ZB<-0x1fe805ff005fe7823ff801ff0020000000000,0x1fe805ff005fe7823ff801ff0020000000000>;type ISCB=ZB<{-0x1fe805ff005fe7823ff801ff0020000000000*S64},{0x1fe805ff005fe7823ff801ff0020000000000*S64}>;type IRB=ZB<0,0x800000fe400ffffffffffffffff>;type IRA=ZB<0,8796094063616>;pub(crate)type W1x=ZB<0,0x840000fe30100000840000fe2ff>;
#[derive(Copy,Drop)]
pub(crate)struct IQ{a:NonZero<Xe>,b:NonZero<Q5>}
#[inline(always)]pub(crate)fn iq_cells()->IQ{IQ{a:8796094063617,b:0x800000fe4010000000000000000}}fn ia(a:RowSum,b:RowSum,c:RowSum,d:RowSum,u:ITS,v:ITS,w:ITS,x:ITS,y:ITS)->(IUA,ISA,ISA,ISA){let q:Xo=sA(a,b);let d0:Xc=Ss(a,b);let s1:Xo=sA(c,d);let d1:Xc=Ss(c,d);let i:IUA=sA(q,s1);let e:ZB<-0x7fdffffffffffe,0x7fdffffffffffe>=Ss(q,s1);let m:ISA=Sm(e,w);let p:Qv=Sm(d0,u);let r:Qv=Sm(d1,v);let j:ISA=sA(p,r);let t:Qv=Sm(d0,x);let o:Qv=Sm(d1,y);let n:ISA=Ss(t,o);(i,j,m,n)}
fn iaY(a:RowSum,b:RowSum,c:RowSum,d:RowSum,u:ITS,v:ITS,w:ITS,x:ITS,y:ITS)->(IUA,ISA,ISA,ISA){let q:Xo=sA(a,b);let d0:Xc=Ss(a,b);let s1:Xo=sA(c,d);let d1:Xc=Ss(c,d);let i:IUA=sA(q,s1);let e:ZB<-0x7fdffffffffffe,0x7fdffffffffffe>=Ss(q,s1);let m:ISA=Sm(e,w);let p:Qv=Sm(d0,u);let r:Qv=Sm(d1,v);let j:ISA=sA(p,r);let t:Qv=Sm(d0,x);let o:Qv=Sm(d1,y);let n:ISA=sA(t,o);(i,j,m,n)}fn iaXY(a:RowSum,b:RowSum,c:RowSum,d:RowSum,u:ITS,v:ITS,w:ITS,x:ITS,y:ITS)->(IUA,ISA,ISA,ISA){let q:Xo=sA(a,b);let d0:Xc=Ss(a,b);let s1:Xo=sA(c,d);let d1:Xc=Ss(c,d);let i:IUA=sA(q,s1);let e:ZB<-0x7fdffffffffffe,0x7fdffffffffffe>=Ss(q,s1);let m:ISA=Sm(e,w);let p:Qv=Sm(d0,u);let r:Qv=Sm(d1,v);let j:ISA=sA(p,r);let t:Qv=Sm(d0,x);let o:Qv=Sm(d1,y);let n:ISA=Ss(o,t);(i,j,m,n)}fn ibuY(a:IUA,b:IUA,c:IUA,d:IUA,u:ITS,v:ITS,w:ITS,x:ITS,y:ITS)->(IUB,ISB,ISB,ISB){let q:Xp=sA(a,b);let d0:Xd=Ss(a,b);let s1:Xp=sA(c,d);let d1:Xd=Ss(c,d);let i:IUB=sA(q,s1);let e:ZB<-0x1ff7ffffffffff8,0x1ff7ffffffffff8>=Ss(q,s1);let m:Qi=Sm(e,w);let p:Qb=Sm(d0,u);let r:Qb=Sm(d1,v);let j:Qi=sA(p,r);let t:Qb=Sm(d0,x);let o:Qb=Sm(d1,y);let n:Qi=sA(t,o);(i,zu(j),zu(m),zu(n))}fn ibsU(a:ISA,b:ISA,c:ISA,d:ISA,u:ITP,v:ITP,w:ITP,x:ITP,y:ITP)->(ISB,ISB,ISB,ISB){let q:Qb=sA(a,b);let d0:Qb=Ss(a,b);let s1:Qb=sA(c,d);let d1:Qb=Ss(c,d);let i:Qi=sA(q,s1);let e:Qi=Ss(q,s1);let m:ISB=Sm(e,w);let p:Qm=Sm(d0,u);let r:Qm=Sm(d1,v);let j:ISB=Ss(r,p);let t:Qm=Sm(d0,x);let o:Qm=Sm(d1,y);let n:ISB=Ss(t,o);(zu(i),j,m,n)}fn icuVY(a:IUB,b:IUB,c:IUB,d:IUB,u:ITS64,v:ITS64,w:ITS,x:ITS64,y:ITS64)->(IUC,ISCB,ISCA,ISCB){let q:Xm=sA(a,b);let d0:Xa=Ss(a,b);let s1:Xm=sA(c,d);let d1:Xa=Ss(c,d);let i:IUC=sA(q,s1);let e:ZB<-0x7fdffffffffffe0,0x7fdffffffffffe0>=Ss(q,s1);let m:ZB<-0x1ff7ffff801fff800000020000,0x1ff7ffff801fff800000020000>=Sm(e,w);let p:Qg=Sm(d0,u);let r:Qg=Sm(d1,v);let j:QI=Ss(p,r);let t:Qg=Sm(d0,x);let o:Qg=Sm(d1,y);let n:QI=sA(t,o);(i,zu(j),zu(m),zu(n))}fn icuY(a:IUB,b:IUB,c:IUB,d:IUB,u:ITS64,v:ITS64,w:ITS,x:ITS64,y:ITS64)->(IUC,ISCB,ISCA,ISCB){let q:Xm=sA(a,b);let d0:Xa=Ss(a,b);let s1:Xm=sA(c,d);let d1:Xa=Ss(c,d);let i:IUC=sA(q,s1);let e:ZB<-0x7fdffffffffffe0,0x7fdffffffffffe0>=Ss(q,s1);let m:ZB<-0x1ff7ffff801fff800000020000,0x1ff7ffff801fff800000020000>=Sm(e,w);let p:Qg=Sm(d0,u);let r:Qg=Sm(d1,v);let j:QI=sA(p,r);let t:Qg=Sm(d0,x);let o:Qg=Sm(d1,y);let n:QI=sA(t,o);(i,zu(j),zu(m),zu(n))}fn icuUXY(a:IUB,b:IUB,c:IUB,d:IUB,u:ITS64,v:ITS64,w:ITS,x:ITS64,y:ITS64)->(IUC,ISCB,ISCA,ISCB){let q:Xm=sA(a,b);let d0:Xa=Ss(a,b);let s1:Xm=sA(c,d);let d1:Xa=Ss(c,d);let i:IUC=sA(q,s1);let e:ZB<-0x7fdffffffffffe0,0x7fdffffffffffe0>=Ss(q,s1);let m:ZB<-0x1ff7ffff801fff800000020000,0x1ff7ffff801fff800000020000>=Sm(e,w);let p:Qg=Sm(d0,u);let r:Qg=Sm(d1,v);let j:QI=Ss(r,p);let t:Qg=Sm(d0,x);let o:Qg=Sm(d1,y);let n:QI=Ss(o,t);(i,zu(j),zu(m),zu(n))}fn icsVXY(a:ISB,b:ISB,c:ISB,d:ISB,u:ITP64,v:ITP64,w:ITP,x:ITP64,y:ITP64)->(QT,ISCB,ISCA,ISCB){let q:Qk=sA(a,b);let d0:Qk=Ss(a,b);let s1:Qk=sA(c,d);let d1:Qk=Ss(c,d);let i:QT=sA(q,s1);let e:QT=Ss(q,s1);let m:ISCA=Sm(e,w);let p:Qe=Sm(d0,u);let r:Qe=Sm(d1,v);let j:ISCB=Ss(p,r);let t:Qe=Sm(d0,x);let o:Qe=Sm(d1,y);let n:ISCB=Ss(o,t);(i,j,m,n)}
fn icsXY(a:ISB,b:ISB,c:ISB,d:ISB)->(LightBias,HighLift,RowBias,HighLift){
let step:ZU<0xc29efbe5c09258758636d4f9614aed40>=0xc29efbe5c09258758636d4f9614aed40;
let u:ZU<{0xf56b7*S64}>=0xf56b70000000000000000;
let v:ZU<{-0x397283*S64}>=-0x3972830000000000000000;
let x:ZU<{-0x92e53*S64}>=-0x92e530000000000000000;
let y:ZU<{-0x360dd5*S64}>=-0x360dd50000000000000000;
let w:ZU<3145678>=3145678;
let ap:ZB<0xc09ffbc5c88e58fd8436d4d9694aed40,0xc49dfc05b89657ed8836d519594aed40>=sA(a,step);
let q:LiftRange0=sA(ap,b);
let boosted:LiftRange0=Ss(ap,b);
let s1:Qk=sA(c,d);
let d1:Qk=Ss(c,d);
let i:LightBias=sA(q,s1);
let e:LightBias=Ss(q,s1);
let cm:ZU<-0x1c808bf600388f93c1bd4594c187bdcd0d8c60>=-0x1c808bf600388f93c1bd4594c187bdcd0d8c60;
let m0:ZB<0x22fe6aaf44fe8b2291f9153012be513b5da980,0x25fce7c0c8d296d055cd9240068c5dbb5da980>=Sm(e,w);
let m:RowBias=sA(m0,cm);
let p:ZB<{0xb6c011854cfb1cbcb7964f78600030f0318c0*S64},{0xbe6797d22415036a3af3ab72f70ac2f0318c0*S64}>=Sm(boosted,u);
let r:ZB<{-0xe55735530b63270f3a9a1a590997d0000000*S64},{0xe55735530b63270f3a9a1a590997d0000000*S64}>=Sm(d1,v);
let j:ZB<{0xa86a9e301c44ea4bc3ecadd2cf66b3f0318c0*S64},{0xccbd0b2754cb35db2e9d4d1887a43ff0318c0*S64}>=sA(p,r);
let t:ZB<{-0x71f757787bb61105070af291b49d3292c6bc0*S64},{-0x6d627943db7189ea2979c8c85461d892c6bc0*S64}>=Sm(boosted,x);
let o:ZB<{-0xd7cb45d61612e53a25e761801462b0000000*S64},{0xd7cb45d61612e53a25e761801462b0000000*S64}>=Sm(d1,y);
let n:ZB<{0x5fe5c4e67a105b96871b52b0531bad92c6bc0*S64},{0x7f740bd5dd173f58a96968a9b5e35d92c6bc0*S64}>=Ss(o,t);
(i,zu(j),m,zu(n))
}fn icsU(a:ISB,b:ISB,c:ISB,d:ISB,u:ITP64,v:ITP64,w:ITP,x:ITP64,y:ITP64)->(QT,ISCB,ISCA,ISCB){let q:Qk=sA(a,b);let d0:Qk=Ss(a,b);let s1:Qk=sA(c,d);let d1:Qk=Ss(c,d);let i:QT=sA(q,s1);let e:QT=Ss(q,s1);let m:ISCA=Sm(e,w);let p:Qe=Sm(d0,u);let r:Qe=Sm(d1,v);let j:ISCB=Ss(r,p);let t:Qe=Sm(d0,x);let o:Qe=Sm(d1,y);let n:ISCB=Ss(t,o);(i,j,m,n)}fn icu(a:IUB,b:IUB,c:IUB,d:IUB,u:ITS64,v:ITS64,w:ITS,x:ITS64,y:ITS64)->(IUC,ISCB,ISCA,ISCB){let q:Xm=sA(a,b);let d0:Xa=Ss(a,b);let s1:Xm=sA(c,d);let d1:Xa=Ss(c,d);let i:IUC=sA(q,s1);let e:ZB<-0x7fdffffffffffe0,0x7fdffffffffffe0>=Ss(q,s1);let m:ZB<-0x1ff7ffff801fff800000020000,0x1ff7ffff801fff800000020000>=Sm(e,w);let p:Qg=Sm(d0,u);let r:Qg=Sm(d1,v);let j:QI=sA(p,r);let t:Qg=Sm(d0,x);let o:Qg=Sm(d1,y);let n:QI=Ss(t,o);(i,zu(j),zu(m),zu(n))}fn ics(a:ISB,b:ISB,c:ISB,d:ISB,u:ITP64,v:ITP64,w:ITP,x:ITP64,y:ITP64)->(QT,ISCB,ISCA,ISCB){let q:Qk=sA(a,b);let d0:Qk=Ss(a,b);let s1:Qk=sA(c,d);let d1:Qk=Ss(c,d);let i:QT=sA(q,s1);let e:QT=Ss(q,s1);let m:ISCA=Sm(e,w);let p:Qe=Sm(d0,u);let r:Qe=Sm(d1,v);let j:ISCB=sA(p,r);let t:Qe=Sm(d0,x);let o:Qe=Sm(d1,y);let n:ISCB=Ss(t,o);(i,j,m,n)}
#[inline(always)]fn kfu(a:IUC,b:IUC,c:IUC,d:IUC,g:NonZero<Xe>)->(IRA,IRA,IRA,IRA){
let shift:ZU<0x4000007f20080000>=0x4000007f20080000;
let nc:ZU<-34359738336>=-34359738336;
let uc:ZU<3592350737787>=3592350737787;
let vc:Xt=3523614467499;
let wc:ZU<49005870690>=49005870690;
let dp:ZB<-0x4000007f20080000,-0x3004007f20080040>=Ss(d,shift);
let q:ZB<0x0,0x1ff7ffffffffff80>=sA(a,b);
let d0:Xb=Ss(a,b);
let s1:ZB<-0x4000007f20080000,-0x2008007f20080080>=sA(c,dp);
let d1:ZB<0x3004007f20080040,0x4ffc007f2007ffc0>=Ss(c,dp);
let f:ZB<-0x4000007f20080000,-0x10007f20080100>=sA(q,s1);
let i:ZB<0x8003f8fe3ff81bfeffe000,0x2000003f1003ff01bff000000>=Sm(f,nc);
let e:ZB<0x2008007f20080080,0x5ff8007f2007ff80>=Ss(q,s1);
let m:ZB<0x16d7a9548b4af87f0b02f3100,0x44702953d4e8f7c87b5f0cf00>=Sm(e,wc);
let p:QZ=Sm(d0,uc);
let r:ZB<0x99e049119dca7237f37fd16ac0,0x100539f1003fd189dbf9ade9540>=Sm(d1,vc);
let j:ZB<0x65a6ce126eb05f090db25ac980,0x1348d1a0f33172bcca568553680>=sA(p,r);
let v:ZB<0x65a6ce126eb05f090db25ac980,0x1348d1a0f33172bcca568553680>=Ss(r,p);
let z:ZU<4808194>=4808194;
let n:ZB<0x1d21e4ce39f114b9daf8f57c30329300,0x586d8aa7015a7c659ea715e6a52d6d00>=Sm(v,z);
let(_,r0)=zq::div_rem(zu::<_,LowNum>(i),g);
let(_,r1)=zq::div_rem(zu::<_,LowNum>(j),g);
let(_,r2)=zq::div_rem(zu::<_,LowNum>(m),g);
let(_,r3)=zq::div_rem(zu::<_,LowNum>(n),g);
(r0,r1,r2,r3)
}
#[inline(always)]fn kfa(a:ISCA,bp:LowLift,c:ISCA,d:ISCA,g:NonZero<Xe>)->(IRA,IRA,IRA,IRA){
let uc:ZU<-3761513>=-3761513;
let vc:Xl=-3765607;
let wc:ZU<3572223>=3572223;
let xc:Xl=-3765607;
let yc:Xf=3761513;
let q:ZB<0x4001c8226a404756a270de36b1999ae501d20,0xbfa1e01e6bbfe55fa250e632b2199ae501d20>=sA(a,bp);
let d0:ZB<-0xbfa1e01e6bbfe55fa250e632b2199ae501d20,-0x4001c8226a404756a270de36b1999ae501d20>=Ss(a,bp);
let s1:Qh=sA(c,d);
let d1:Qh=Ss(c,d);
let i:LiftRange1=sA(q,s1);
let e:LiftRange1=Ss(q,s1);
let m:ZB<0xa96f107028834ec8461544558bd7b9d1253a22e0,0x3663bea87365ec7a3a5eb23af16f477a9d1253a22e0>=Sm(e,wc);
let p:ZB<0xe59c0845a5258d2cc9bc0a22443b3ef1a496799220,0x2af6f45d96eab6f97ef346bf4a12c2a39a496799220>=Sm(d0,uc);
let r:QF=Sm(d1,vc);
let j:ZB<0x72a169c3e19c402c60793318424955a496799220,0x39498acb54fef60848c8ffce3cd251fd5a496799220>=sA(p,r);
let t:ZB<0xe5dc020d8e8b802c1773a6b25f260259563bab57e0,0x2b02ecfc551136205522ac890b717ed91563bab57e0>=Sm(d0,xc);
let o:QE=Sm(d1,yc);
let n:ZB<0xf26343a9c88ef684b775c930ad8cb5563bab57e0,0x395186e8f35d6533ae4e6f979e5906335563bab57e0>=Ss(t,o);
let(_,r0)=zq::div_rem(zu::<_,LowNum>(i),g);
let(_,r1)=zq::div_rem(zu::<_,LowNum>(j),g);
let(_,r2)=zq::div_rem(zu::<_,LowNum>(m),g);
let(_,r3)=zq::div_rem(zu::<_,LowNum>(n),g);
(r0,r1,r2,r3)
}#[inline(always)]fn kfb(a:ISCB,bp:HighLift,c:ISCB,d:ISCB,g:NonZero<Q5>)->(IRB,IRB,IRB,IRB){
let uc:ZU<-3761513>=-3761513;
let vc:Xl=-3765607;
let wc:ZU<3572223>=3572223;
let xc:Xl=-3765607;
let yc:Xf=3761513;
let q:ZB<{0x3ffdbee779b07414472350b152fbad92c6bc0*S64},{0xeca51126552b1d5d6e954f1787c43ff0318c0*S64}>=sA(a,bp);
let d0:ZB<{-0xeca51126552b1d5d6e954f1787c43ff0318c0*S64},{-0x3ffdbee779b07414472350b152fbad92c6bc0*S64}>=Ss(a,bp);
let s1:Qc=sA(c,d);
let d1:Qc=Ss(c,d);
let i:LiftBound0=sA(q,s1);
let e:LiftBound0=Ss(q,s1);
let m:ZB<{0x9baf1ec5f438c3562ea739336e6985ec700b1440*S64},{0x3ff9467201760ad2c71edd4c364ce21d1e2cc0e6740*S64}>=Sm(e,wc);
let p:ZB<{0xe58d8dceeb83d5faf733f13cd8881fa635977af1c0*S64},{0x350e7f01011eec7b128731dfaef3e95933053c8e6c0*S64}>=Sm(d0,uc);
let r:Qo=Sm(d1,vc);
let j:ZB<{0x6426f30a3fe50e59d8604dac8f2a0a35977af1c0*S64},{0x4361156ebf332b89dc5ceaeea1b378b2f3053c8e6c0*S64}>=sA(p,r);
let t:ZB<{0xe5cd838e1b209738fcf88ba91fc4f0f452abde1a40*S64},{0x351d4778c961f2829223605775ce368da98874eb540*S64}>=Sm(d0,xc);
let o:Qn=Sm(d1,yc);
let n:ZB<{0xe3e4c4365da6036a3c5abff14c7b5052abde1a40*S64},{0x436be16567ae2195eb4f236608b5bde7e98874eb540*S64}>=Ss(t,o);
let(_,r0)=zq::div_rem(zu::<_,HighNum>(i),g);
let(_,r1)=zq::div_rem(zu::<_,HighNum>(j),g);
let(_,r2)=zq::div_rem(zu::<_,HighNum>(m),g);
let(_,r3)=zq::div_rem(zu::<_,HighNum>(n),g);
(r0,r1,r2,r3)
}fn ki4a(a0:RowSum,a1:RowSum,a2:RowSum,a3:RowSum,a4:RowSum,a5:RowSum,a6:RowSum,a7:RowSum,a8:RowSum,a9:RowSum,ag:RowSum,ah:RowSum,ai:RowSum,aj:RowSum,ak:RowSum,al:RowSum,z0:ITS,z1:ITS,z2:ITS,z3:ITS,z4:ITS,z5:ITS,z6:ITS,z7:ITS,z8:ITS,z9:ITS,fT:ITS,fU:ITS,fV:ITS,fW:ITS,fX:ITS,gW:ITS,gX:ITS,iQ:ITS,iR:ITS,iS:ITS,iT:ITS,iU:ITS,iV:ITS,iW:ITS,iX:ITS,gY:ITP,gZ:ITP,hg:ITP,hh:ITP,hi:ITP)->(IUB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB,ISB){let(t0,t1,t2,t3)=ia(a0,a1,a2,a3,z0,z1,z2,z3,z4);let(t4,t5,t6,t7)=iaY(a4,a5,a6,a7,z5,z6,z7,z8,z9);let(t8,t9,az,am)=iaY(a8,a9,ag,ah,fT,fU,fV,fW,fX);let(an,aA,ax,ay)=iaXY(ai,aj,ak,al,gW,gX,iQ,iR,iS);let(i,y4,y8,fY)=ibuY(t0,t4,t8,an,iT,iU,iV,iW,iX);let(j,y5,y9,fZ)=ibsU(t1,t5,t9,aA,gY,gZ,hg,hh,hi);let(m,y6,gg,gh)=ibsU(t2,t6,az,ax,gY,gZ,hg,hh,hi);let(n,y7,gi,gj)=ibsU(t3,t7,am,ay,gY,gZ,hg,hh,hi);(i,j,m,n,y4,y5,y6,y7,y8,y9,gg,gi,fY,fZ,gh,gj)}type T8X=(W1x,W1x,W1x,W1x,W1x,W1x,W1x,W1x);
#[derive(Drop)]
struct W40{e0:W1x,e1:W1x,e2:W1x,e3:W1x,e4:W1x,e5:W1x,e6:W1x,e7:W1x,e8:W1x,e9:W1x,e10:W1x,e11:W1x,e12:W1x,e13:W1x,e14:W1x,e15:W1x,e16:W1x,e17:W1x,e18:W1x,e19:W1x,e20:W1x,e21:W1x,e22:W1x,e23:W1x,e24:W1x,e25:W1x,e26:W1x,e27:W1x,e28:W1x,e29:W1x,e30:W1x,e31:W1x,e32:W1x,e33:W1x,e34:W1x,e35:W1x,e36:W1x,e37:W1x,e38:W1x,e39:W1x}
#[inline(never)]fn ki2s5(a0:ISB,b0:ISB,c0:ISB,d0:ISB,e0:ISB,f0:ISB,g0:ISB,h0:ISB,j0:ISB,k0:ISB,l0:ISB,m0:ISB,n0:ISB,p0:ISB,q0:ISB,r0:ISB,a1:ISB,b1:ISB,c1:ISB,d1:ISB,e1:ISB,f1:ISB,g1:ISB,h1:ISB,j1:ISB,k1:ISB,l1:ISB,m1:ISB,n1:ISB,p1:ISB,q1:ISB,r1:ISB,a2:ISB,b2:ISB,c2:ISB,d2:ISB,e2:ISB,f2:ISB,g2:ISB,h2:ISB,j2:ISB,k2:ISB,l2:ISB,m2:ISB,n2:ISB,p2:ISB,q2:ISB,r2:ISB,a3:ISB,b3:ISB,c3:ISB,d3:ISB,e3:ISB,f3:ISB,g3:ISB,h3:ISB,j3:ISB,k3:ISB,l3:ISB,m3:ISB,n3:ISB,p3:ISB,q3:ISB,r3:ISB,a4:ISB,b4:ISB,c4:ISB,d4:ISB,e4:ISB,f4:ISB,g4:ISB,h4:ISB,j4:ISB,k4:ISB,l4:ISB,m4:ISB,n4:ISB,p4:ISB,q4:ISB,r4:ISB,g:IQ)->W40{let(o0_0,o0_1,o0_2,o0_3,o0_4,o0_5,o0_6,o0_7)=ki2si(a0,b0,c0,d0,e0,f0,g0,h0,j0,k0,l0,m0,n0,p0,q0,r0,g);let(o1_0,o1_1,o1_2,o1_3,o1_4,o1_5,o1_6,o1_7)=ki2si(a1,b1,c1,d1,e1,f1,g1,h1,j1,k1,l1,m1,n1,p1,q1,r1,g);let(o2_0,o2_1,o2_2,o2_3,o2_4,o2_5,o2_6,o2_7)=ki2si(a2,b2,c2,d2,e2,f2,g2,h2,j2,k2,l2,m2,n2,p2,q2,r2,g);let(o3_0,o3_1,o3_2,o3_3,o3_4,o3_5,o3_6,o3_7)=ki2si(a3,b3,c3,d3,e3,f3,g3,h3,j3,k3,l3,m3,n3,p3,q3,r3,g);let(o4_0,o4_1,o4_2,o4_3,o4_4,o4_5,o4_6,o4_7)=ki2si(a4,b4,c4,d4,e4,f4,g4,h4,j4,k4,l4,m4,n4,p4,q4,r4,g);W40{e0:o0_0,e1:o0_1,e2:o0_2,e3:o0_3,e4:o0_4,e5:o0_5,e6:o0_6,e7:o0_7,e8:o1_0,e9:o1_1,e10:o1_2,e11:o1_3,e12:o1_4,e13:o1_5,e14:o1_6,e15:o1_7,e16:o2_0,e17:o2_1,e18:o2_2,e19:o2_3,e20:o2_4,e21:o2_5,e22:o2_6,e23:o2_7,e24:o3_0,e25:o3_1,e26:o3_2,e27:o3_3,e28:o3_4,e29:o3_5,e30:o3_6,e31:o3_7,e32:o4_0,e33:o4_1,e34:o4_2,e35:o4_3,e36:o4_4,e37:o4_5,e38:o4_6,e39:o4_7}}
#[inline(always)]fn ki2si(a0:ISB,a1:ISB,a2:ISB,a3:ISB,a4:ISB,a5:ISB,a6:ISB,a7:ISB,a8:ISB,a9:ISB,ag:ISB,ah:ISB,ai:ISB,aj:ISB,ak:ISB,al:ISB,g:IQ)->T8X{let IQ{a:qa,b:qb}=g;let(t0,t1,t2,t3)=icsU(a0,a1,a2,a3,-0x12a2390000000000000000,-0x881920000000000000000,3201430,-0x207fe40000000000000000,-0x28edb00000000000000000);let(t4,t5,t6,t7)=icsXY(a4,a5,a6,a7);let(t8,t9,az,am)=ics(a8,a9,ag,ah,-0x207fe40000000000000000,-0x28edb00000000000000000,2883726,-0x881920000000000000000,-0x12a2390000000000000000);let(an,aA,ax,ay)=icsVXY(ai,aj,ak,al,-0x360dd50000000000000000,-0x92e530000000000000000,3201494,0xf56b70000000000000000,-0x3972830000000000000000);let(o0,o4,o8,gk)=kfsmall(t0,t4,t8,an,qa);let(o1,o5,o9,gl)=kfb(t1,t5,t9,aA,qb);let(o2,o6,gm,gn)=kfa(t2,zu(t6),az,ax,qa);let(o3,o7,go,gp)=kfb(t3,t7,am,ay,qb);let x0:W1x=pack_round(o0,o1);let x1:W1x=pack_round(o2,o3);let x2:W1x=pack_round(o4,o5);let x3:W1x=pack_round(o6,o7);let x4:W1x=pack_round(o8,o9);let x5:W1x=pack_round(gm,go);let x6:W1x=pack_round(gk,gl);let x7:W1x=pack_round(gn,gp);(x0,x1,x2,x3,x4,x5,x6,x7)}#[inline(always)]fn ki2u(a0:IUB,a1:IUB,a2:IUB,a3:IUB,a4:IUB,a5:IUB,a6:IUB,a7:IUB,a8:IUB,a9:IUB,ag:IUB,ah:IUB,ai:IUB,aj:IUB,ak:IUB,al:IUB,g:IQ)->T8X{let IQ{a:qa,b:qb}=g;let(t0,t1,t2,t3)=icu(a0,a1,a2,a3,-0x1c6d5955e3e0000000000000000,-0x370884202c20000000000000000,3655258573722,-0xe208821d000000000000000000,-0x2828f83d6ee0000000000000000);let(t4,t5,t6,t7)=icuUXY(a4,a5,a6,a7,-0x248f5ad62370000000000000000,-0x3eb9815f5d30000000000000000,1730884413888,0x2976cfb34720000000000000000,-0x15b61b868ae0000000000000000);let(t8,t9,az,am)=icuY(a8,a9,ag,ah,-0xe208821d000000000000000000,-0x2828f83d6ee0000000000000000,3928833925569,-0x370884202c20000000000000000,-0x1c6d5955e3e0000000000000000);let(an,aA,ax,ay)=icuVY(ai,aj,ak,al,-0x15b61b868ae0000000000000000,0x2976cfb34720000000000000000,1456235320218,-0x248f5ad62370000000000000000,-0x3eb9815f5d30000000000000000);let(o0,o4,o8,gk)=kfu(t0,t4,t8,an,qa);let(o1,o5,o9,gl)=kfb(t1,lift_high(t5),t9,aA,qb);let(o2,o6,gm,gn)=kfa(t2,lift_low(t6),az,ax,qa);let(o3,o7,go,gp)=kfb(t3,lift_high(t7),am,ay,qb);let x0:W1x=pack_round(o0,o1);let x1:W1x=pack_round(o2,o3);let x2:W1x=pack_round(o4,o5);let x3:W1x=pack_round(o6,o7);let x4:W1x=pack_round(o8,o9);let x5:W1x=pack_round(gm,go);let x6:W1x=pack_round(gk,gl);let x7:W1x=pack_round(gn,gp);(x0,x1,x2,x3,x4,x5,x6,x7)}#[inline(always)]pub(crate)fn intt_row(vs:Span<W>,g:IQ,h:u128)->(Array<W1x>,[felt252;8]){let mut cells:@Array<W> =vs.into();
let RowWindow{v0,v1,v2,v3,v4,v5,v6,v7,v8,v9,dU,dV,dW,dX,dY,dZ,eg,eh,ei,ej,ek,el,em,en,eo,ep,eq,er,es,et,eu,ev,ew,ex,ey,ez,eA,eB,eC,eD,eE,eF,eG,eH,eI,eJ,eK,eL,eM,eN,eO,eP,eQ,eR,eS,eT,eU,eV,eW,eX,eY,eZ,fg,fh,fi,fj,fk,fl,fm,fo,fp,fq,fr,fs,ft,fu,fv,fw,fx,fy,fz,fA,fB,fC,fD,fE,fF,fG,fH,fI,fJ,fK,fL,fM,fN,fO,fP,fQ,fR,fS,aB,aC,aD,aE,aF,aG,aH,aI,aJ,aK,aL,aM,aN,aO,aP,aQ,aR,aS,aT,aU,aV,aW,aX,aY,aZ,bg,bh,bi,bj,bk,bl,bm,bn,bo,bp,bq,br,bs,bt,bu,bv,bw,bx,by,bz,bA,bB,bC,bD,bE,bF,bG,bH,bI,bJ,bK,bL,bM,bN,bO,bP,bQ,bR,bS,bT,bU,bV,bW,bX,bY,bZ,cg,ch,ci,cj,ck,cl,cm,co,cp,cq,cr,cs,ct,cu,cv,cw,cx,cy,cz,cA,cB,cC,cD,cE,cF,cG,cH,cI,cJ,cK,cL,cM,cN,cO,cP,cQ,cR,cS,cT,cU,cV,cW,cX,cY,cZ,dg,dh,di,dj,dk,dl,dm,dn,do,dp,dq,dr,ds,dt,du,dv,dw,dx,dy,dz,dA,dB,dC,dD,dE,dF,dG,dH,dI,dJ,dK,dL,dM,dN,dO,dP,dQ,dR,dS,dT,..}=(*array_snapshot_multi_pop_front::<RowWindow>(ref cells).unwrap()).unbox();let(a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,aa,ab,ac,ad,ae,af)=ki4a(v0.v,v1.v,v2.v,v3.v,v4.v,v5.v,v6.v,v7.v,v8.v,v9.v,dU.v,dV.v,dW.v,dX.v,dY.v,dZ.v,-1440110300055,476713030185,4219095834114,3685426205664,-2504904274530,-1749141173682,679404628098,-1846255506207,3565052714979,-2397474463377,-1187118673419,-2904282703035,1760228109045,1863306274452,-414197745024,-1217069037954,3402856822848,4310624190117,2041460300187,120874150362,3840671639973,1463750463378,-1486832238969,609635550426,425609007096,1858416,-3345963,-2283733,-2156050,-3241972);let(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,ba,bb,bc,bd,be,bf)=ki4a(eg.v,eh.v,ei.v,ej.v,ek.v,el.v,em.v,en.v,eo.v,ep.v,eq.v,er.v,es.v,et.v,eu.v,ev.v,-101469127074,-905350136166,-1330377664308,4181585193576,1477835059197,-2673020965902,-674835714945,786128057778,-1833359058720,377375642742,2242374923607,3460664647524,3025001512449,-1815694273890,0xea1e27863a,1705179685398,-4251649209129,-3987160253139,4051935329253,3991285185069,3771971056119,-1317631309764,-3619317086679,713060084163,-1529710539021,1853806,-2917338,-2815639,-2071829,-4018989);let(c0,c1,c2,c3,c4,c5,c6,c7,c8,c9,ca,cb,cc,cd,ce,cf)=ki4a(ew.v,ex.v,ey.v,ez.v,eA.v,eB.v,eC.v,eD.v,eE.v,eF.v,eG.v,eH.v,eI.v,eJ.v,eK.v,eL.v,3029865363483,-1512403668132,3472216556130,3036697216392,3024758005017,1222885926696,-553282472736,1273988900184,1948716506226,-3489885539364,345867670323,-517479533025,-4201371222027,-1504561049460,3006657635772,554279593686,743181533661,3828148850442,-3841210085286,1434118127946,3729343610706,1921862464641,-2527922024460,-656642980812,3162712312452,3870317,-556856,3585098,-928749,-394148);let(d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,da,db,dc,dd,de,df)=ki4a(eM.v,eN.v,eO.v,eP.v,eQ.v,eR.v,eS.v,eT.v,eU.v,eV.v,eW.v,eX.v,eY.v,eZ.v,fg.v,fh.v,4091968160994,3296299230126,3172489345767,1226114499372,948970504125,3297654265017,-1456899717651,-4202889994674,-4363738199121,1575405968157,3595389332682,3682111565706,1832446955451,3533969830965,-499658357646,-3539004766962,1598529727788,-3304096715955,1193176970391,-2695423649646,1155142578954,3241694787702,-2333827708338,-1801082778369,1507337244105,3192354,2897314,642628,-3506380,1095468);let(e0,e1,e2,e3,e4,e5,e6,e7,e8,e9,ea,eb,ec,ed,ee,ef)=ki4a(fi.v,fj.v,fk.v,fl.v,fm.v,fo.v,fp.v,fq.v,fr.v,fs.v,ft.v,fu.v,fv.v,fw.v,fx.v,fy.v,-1944691286391,2675289153663,-2968772287677,-2802259386633,2659168331904,197843490894,1298842402263,-286873796517,-293015011968,-2636284930902,3188390800917,2961561528807,3131765876568,-3024014887509,-1197743784342,1741813909101,1873465362531,0xfc4691a078,-4175630807103,-36971145624,943908278502,144478627251,-624464313354,3931715080314,-2153427536463,-3950053,1716988,-1460718,3586446,-2740543);let(f0,f1,f2,f3,f4,f5,f6,f7,f8,f9,fa,fb,fc,fd,fe,ff)=ki4a(fz.v,fA.v,fB.v,fC.v,fD.v,fE.v,fF.v,fG.v,fH.v,fI.v,fJ.v,fK.v,fL.v,fM.v,fN.v,fO.v,1184724533538,306164413296,3708305408262,-612506209161,2038128866613,-394965905901,-4009377157506,2598892895277,-1340037142311,-2053649316600,-1524168645741,-2416038756264,-1831158045423,-412074402201,4111801421490,413704432554,3929448991755,-1575145667109,-95780289654,1913237893224,2516197981290,-359000278035,-1143932840274,1428340074441,0xecf62d87af,-1935799,-3756790,-2453983,-3602218,3182878);let(g0,g1,g2,g3,g4,g5,g6,g7,g8,g9,ga,gb,gc,gd,ge,gf)=ki4a(fP.v,fQ.v,fR.v,fS.v,aB.v,aC.v,aD.v,aE.v,aF.v,aG.v,aH.v,aI.v,aJ.v,aK.v,aL.v,aM.v,-0xee3fafe842,-2333490786417,1693311846891,-3970277421054,195177504354,-1541318076480,788191573344,-1643937566250,3271084665303,4137152434443,-234806239710,-2312317185444,4312117772340,-2679033080430,-2773072082025,2122128434643,-4151473190487,3215538730782,1784099184588,-0xec9c370a11,2144959355595,-4394695131015,4081780733688,-324427470696,-2100699780627,-3574466,817536,-1714295,-3704823,1159875);let(h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,ha,hb,hc,hd,he,hf)=ki4a(aN.v,aO.v,aP.v,aQ.v,aR.v,aS.v,aT.v,aU.v,aV.v,aW.v,aX.v,aY.v,aZ.v,bg.v,bh.v,bi.v,-3940122384324,3743047201362,4166773224264,-3648679674654,-3599657010348,1207427403168,31956152046,-1673823905124,3592359134595,1665491122785,3890989511913,-58984427397,1332699381720,-1481607325191,4373749293459,-2001496742112,-1986209303547,-1810491401733,443304230355,3161210333421,3944157050568,982430734404,975307092417,3238431578193,3242570154936,1759347,-3415069,3227876,2101410,-3110818);let(j0,j1,j2,j3,j4,j5,j6,j7,j8,j9,ja,jb,jc,jd,je,jf)=ki4a(bj.v,bk.v,bl.v,bm.v,bn.v,bo.v,bp.v,bq.v,br.v,bs.v,bt.v,bu.v,bv.v,bw.v,bx.v,by.v,3685426205664,-2504904274530,3044657390376,3029865363483,-1512403668132,-2397474463377,3565052714979,769239977688,-553282472736,1222885926696,2041460300187,120874150362,-3883616064888,554279593686,-743181533661,1863306274452,414197745024,4150409944674,345867670323,-517479533025,609635550426,-425609007096,-4392569688990,3729343610706,-1921862464641,2156050,-3241972,1335936,-3870317,-556856);let(k0,k1,k2,k3,k4,k5,k6,k7,k8,k9,ka,kb,kc,kd,ke,kf)=ki4a(bz.v,bA.v,bB.v,bC.v,bD.v,bE.v,bF.v,bG.v,bH.v,bI.v,bJ.v,bK.v,bL.v,bM.v,bN.v,bO.v,0xea1e27863a,-1815694273890,-2185914786615,3595389332682,3682111565706,4051935329253,3991285185069,-901503348501,1598529727788,-3539004766962,4181585193576,1477835059197,-4349384905446,3296299230126,4091968160994,377375642742,-1833359058720,-841911202125,3297654265017,-1456899717651,-1529710539021,713060084163,-621249385491,3241694787702,1155142578954,-4018989,-2071829,-676590,2897314,3192354);let(l0,l1,l2,l3,l4,l5,l6,l7,l8,l9,la,lb,lc,ld,le,lf)=ki4a(bP.v,bQ.v,bR.v,bS.v,bT.v,bU.v,bV.v,bW.v,bX.v,bY.v,bZ.v,cg.v,ch.v,ci.v,cj.v,ck.v,4363738199121,1575405968157,597786604737,-1187118673419,-2904282703035,1226114499372,948970504125,-697290878739,3402856822848,-1217069037954,-499658357646,3533969830965,-1375085418903,476713030185,-1440110300055,1193176970391,-2695423649646,-3399295526655,-1749141173682,679404628098,1801082778369,1507337244105,1754126778432,1463750463378,3840671639973,-3506380,-1095468,434125,-3345963,1858416);let(m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,ma,mb,mc,md,me,mf)=ki4a(cl.v,cm.v,co.v,cp.v,cq.v,cr.v,cs.v,ct.v,cu.v,cv.v,cw.v,cx.v,cy.v,cz.v,cA.v,cB.v,3036697216392,3024758005017,-3011512040397,-2673020965902,-674835714945,-3489885539364,1948716506226,-2409892292808,101469127074,-905350136166,-3841210085286,1434118127946,3056038214019,3460664647524,2242374923607,-1504561049460,-3006657635772,62454408303,1705179685398,-4251649209129,-656642980812,-3162712312452,-3077926593273,-3771971056119,-1317631309764,928749,-394148,3524442,1853806,2917338);let(n0,n1,n2,n3,n4,n5,n6,n7,n8,n9,na,nb,nc,nd,ne,nf)=ki4a(cC.v,cD.v,cE.v,cF.v,cG.v,cH.v,cI.v,cJ.v,cK.v,cL.v,cM.v,cN.v,cO.v,cP.v,cQ.v,cR.v,-2773072082025,-2679033080430,-4140217269363,1184724533538,306164413296,1784099184588,-0xec9c370a11,-407767889298,-4009377157506,-394965905901,-3970277421054,195177504354,-3458100472281,413704432554,-3929448991755,4137152434443,3271084665303,-3481860290118,-1524168645741,-2416038756264,-2100699780627,-324427470696,-4081943421843,2516197981290,359000278035,1159875,-3704823,1674615,1935799,-3756790);let(p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,pa,pb,pc,pd,pe,pf)=ki4a(cS.v,cT.v,cU.v,cV.v,cW.v,cX.v,cY.v,cZ.v,dg.v,dh.v,di.v,dj.v,dk.v,dl.v,dm.v,dn.v,-3592359134595,1665491122785,-1530543922215,197843490894,1298842402263,-3648679674654,-3599657010348,-3237759833553,1944691286391,2675289153663,4373749293459,-1481607325191,2946622557774,2961561528807,3188390800917,443304230355,3161210333421,-2621627252937,1741813909101,1873465362531,-3238431578193,3242570154936,-1591468012260,-943908278502,144478627251,2101410,3110818,-2663378,-3950053,-1716988);let(q0,q1,q2,q3,q4,q5,q6,q7,q8,q9,qa,qb,qc,qd,qe,qf)=ki4a(do.v,dp.v,dq.v,dr.v,ds.v,dt.v,du.v,dv.v,dw.v,dx.v,dy.v,dz.v,dA.v,dB.v,dC.v,dD.v,-2802259386633,2659168331904,3986853769647,-234806239710,-2312317185444,-2636284930902,-293015011968,-0xfd0531485f,-4151473190487,2122128434643,-4175630807103,-36971145624,-777060554739,-2333490786417,-0xee3fafe842,-3024014887509,1197743784342,2594188583595,-1541318076480,788191573344,3931715080314,2153427536463,-2629041634401,-4394695131015,2144959355595,-3586446,-2740543,4063053,817536,-3574466);let(r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,ra,rb,rc,rd,re,rf)=ki4a(dE.v,dF.v,dG.v,dH.v,dI.v,dJ.v,dK.v,dL.v,dM.v,dN.v,dO.v,dP.v,dQ.v,dR.v,dS.v,dT.v,4111801421490,-412074402201,-599908897959,1207427403168,31956152046,-95780289654,1913237893224,1625713344087,3940122384324,3743047201362,-612506209161,2038128866613,-2444779980447,-58984427397,3890989511913,-2053649316600,-1340037142311,-527995485444,-2001496742112,-1986209303547,0xecf62d87af,1428340074441,-3731393481459,-3944157050568,982430734404,3182878,-3602218,3370349,1759347,3415069);let(q,s1,s2,s3,s4,s5,s6,s7)=ki2u(a0,b0,c0,d0,e0,f0,g0,h0,j0,k0,l0,m0,n0,p0,q0,r0,g);let mut ao=pr(q,K7,h);let mut ap=pr(s1,K7,h);let mut aq=pr(s2,K7,h);let mut ar=pr(s3,K7,h);let mut at=pr(s4,K7,h);let mut au=pr(s5,K7,h);let mut av=pr(s6,K7,h);let mut aw=pr(s7,K7,h);let W40{e0:t0,e1:t1,e2:t2,e3:t3,e4:t4,e5:t5,e6:t6,e7:t7,e8:u0,e9:u1,e10:u2,e11:u3,e12:u4,e13:u5,e14:u6,e15:u7,e16:v0,e17:v1,e18:v2,e19:v3,e20:v4,e21:v5,e22:v6,e23:v7,e24:w0,e25:w1,e26:w2,e27:w3,e28:w4,e29:w5,e30:w6,e31:w7,e32:x0,e33:x1,e34:x2,e35:x3,e36:x4,e37:x5,e38:x6,e39:x7}=ki2s5(a1,b1,c1,d1,e1,f1,g1,h1,j1,k1,l1,m1,n1,p1,q1,r1,a2,b2,c2,d2,e2,f2,g2,h2,j2,k2,l2,m2,n2,p2,q2,r2,a3,b3,c3,d3,e3,f3,g3,h3,j3,k3,l3,m3,n3,p3,q3,r3,a4,b4,c4,d4,e4,f4,g4,h4,j4,k4,l4,m4,n4,p4,q4,r4,a5,b5,c5,d5,e5,f5,g5,h5,j5,k5,l5,m5,n5,p5,q5,r5,g);ao+=pr(t0,K6,h);ap+=pr(t1,K6,h);aq+=pr(t2,K6,h);ar+=pr(t3,K6,h);at+=pr(t4,K6,h);au+=pr(t5,K6,h);av+=pr(t6,K6,h);aw+=pr(t7,K6,h);ao+=pr(u0,K5,h);ap+=pr(u1,K5,h);aq+=pr(u2,K5,h);ar+=pr(u3,K5,h);at+=pr(u4,K5,h);au+=pr(u5,K5,h);av+=pr(u6,K5,h);aw+=pr(u7,K5,h);ao+=pr(v0,K4,h);ap+=pr(v1,K4,h);aq+=pr(v2,K4,h);ar+=pr(v3,K4,h);at+=pr(v4,K4,h);au+=pr(v5,K4,h);av+=pr(v6,K4,h);aw+=pr(v7,K4,h);ao+=pr(w0,K3,h);ap+=pr(w1,K3,h);aq+=pr(w2,K3,h);ar+=pr(w3,K3,h);at+=pr(w4,K3,h);au+=pr(w5,K3,h);av+=pr(w6,K3,h);aw+=pr(w7,K3,h);ao+=pr(x0,K2,h);ap+=pr(x1,K2,h);aq+=pr(x2,K2,h);ar+=pr(x3,K2,h);at+=pr(x4,K2,h);au+=pr(x5,K2,h);av+=pr(x6,K2,h);aw+=pr(x7,K2,h);let W40{e0:i,e1:j,e2:m,e3:n,e4:y4,e5:y5,e6:y6,e7:y7,e8:z0,e9:z1,e10:z2,e11:z3,e12:z4,e13:z5,e14:z6,e15:z7,e16:A0,e17:A1,e18:A2,e19:A3,e20:A4,e21:A5,e22:A6,e23:A7,e24:B0,e25:B1,e26:B2,e27:B3,e28:B4,e29:B5,e30:B6,e31:B7,e32:C0,e33:C1,e34:C2,e35:C3,e36:C4,e37:C5,e38:C6,e39:C7}=ki2s5(a6,b6,c6,d6,e6,f6,g6,h6,j6,k6,l6,m6,n6,p6,q6,r6,a7,b7,c7,d7,e7,f7,g7,h7,j7,k7,l7,m7,n7,p7,q7,r7,a8,b8,c8,d8,e8,f8,g8,h8,j8,k8,l8,m8,n8,p8,q8,r8,a9,b9,c9,d9,e9,f9,g9,h9,j9,k9,l9,m9,n9,p9,q9,r9,aa,ba,ca,da,ea,fa,ga,ha,ja,ka,la,ma,na,pa,qa,ra,g);ao+=pr(i,K1,h);ap+=pr(j,K1,h);aq+=pr(m,K1,h);ar+=pr(n,K1,h);at+=pr(y4,K1,h);au+=pr(y5,K1,h);av+=pr(y6,K1,h);aw+=pr(y7,K1,h);ao+=pr(z0,K0,h);ap+=pr(z1,K0,h);aq+=pr(z2,K0,h);ar+=pr(z3,K0,h);at+=pr(z4,K0,h);au+=pr(z5,K0,h);av+=pr(z6,K0,h);aw+=pr(z7,K0,h);ao+=pr(A0,K9,h);ap+=pr(A1,K9,h);aq+=pr(A2,K9,h);ar+=pr(A3,K9,h);at+=pr(A4,K9,h);au+=pr(A5,K9,h);av+=pr(A6,K9,h);aw+=pr(A7,K9,h);ao+=pr(B0,K8,h);ap+=pr(B1,K8,h);aq+=pr(B2,K8,h);ar+=pr(B3,K8,h);at+=pr(B4,K8,h);au+=pr(B5,K8,h);av+=pr(B6,K8,h);aw+=pr(B7,K8,h);ao+=pr(C0,2,h);ap+=pr(C1,2,h);aq+=pr(C2,2,h);ar+=pr(C3,2,h);at+=pr(C4,2,h);au+=pr(C5,2,h);av+=pr(C6,2,h);aw+=pr(C7,2,h);let W40{e0:D0,e1:D1,e2:D2,e3:D3,e4:D4,e5:D5,e6:D6,e7:D7,e8:E0,e9:E1,e10:E2,e11:E3,e12:E4,e13:E5,e14:E6,e15:E7,e16:F0,e17:F1,e18:F2,e19:F3,e20:F4,e21:F5,e22:F6,e23:F7,e24:G0,e25:G1,e26:G2,e27:G3,e28:G4,e29:G5,e30:G6,e31:G7,e32:H0,e33:H1,e34:H2,e35:H3,e36:H4,e37:H5,e38:H6,e39:H7}=ki2s5(ab,bb,cb,db,eb,fb,gb,hb,jb,kb,lb,mb,nb,pb,qb,rb,ac,bc,cc,dc,ec,fc,gc,hc,jc,kc,lc,mc,nc,pc,qc,rc,ad,bd,cd,dd,ed,fd,gd,hd,jd,kd,ld,md,nd,pd,qd,rd,ae,be,ce,de,ee,fe,ge,he,je,ke,le,me,ne,pe,qe,re,af,bf,cf,df,ef,ff,gf,hf,jf,kf,lf,mf,nf,pf,qf,rf,g);ao+=pr(D0,32,h);ap+=pr(D1,32,h);aq+=pr(D2,32,h);ar+=pr(D3,32,h);at+=pr(D4,32,h);au+=pr(D5,32,h);av+=pr(D6,32,h);aw+=pr(D7,32,h);ao+=pr(E0,512,h);ap+=pr(E1,512,h);aq+=pr(E2,512,h);ar+=pr(E3,512,h);at+=pr(E4,512,h);au+=pr(E5,512,h);av+=pr(E6,512,h);aw+=pr(E7,512,h);ao+=pr(F0,8192,h);ap+=pr(F1,8192,h);aq+=pr(F2,8192,h);ar+=pr(F3,8192,h);at+=pr(F4,8192,h);au+=pr(F5,8192,h);av+=pr(F6,8192,h);aw+=pr(F7,8192,h);ao+=pr(G0,131072,h);ap+=pr(G1,131072,h);aq+=pr(G2,131072,h);ar+=pr(G3,131072,h);at+=pr(G4,131072,h);au+=pr(G5,131072,h);av+=pr(G6,131072,h);aw+=pr(G7,131072,h);ao+=pr(H0,2097152,h);ap+=pr(H1,2097152,h);aq+=pr(H2,2097152,h);ar+=pr(H3,2097152,h);at+=pr(H4,2097152,h);au+=pr(H5,2097152,h);av+=pr(H6,2097152,h);aw+=pr(H7,2097152,h);(array![q,t0,u0,v0,w0,x0,i,z0,A0,B0,C0,D0,E0,F0,G0,H0,s1,t1,u1,v1,w1,x1,j,z1,A1,B1,C1,D1,E1,F1,G1,H1,s2,t2,u2,v2,w2,x2,m,z2,A2,B2,C2,D2,E2,F2,G2,H2,s3,t3,u3,v3,w3,x3,n,z3,A3,B3,C3,D3,E3,F3,G3,H3,s4,t4,u4,v4,w4,x4,y4,z4,A4,B4,C4,D4,E4,F4,G4,H4,s5,t5,u5,v5,w5,x5,y5,z5,A5,B5,C5,D5,E5,F5,G5,H5,s6,t6,u6,v6,w6,x6,y6,z6,A6,B6,C6,D6,E6,F6,G6,H6,s7,t7,u7,v7,w7,x7,y7,z7,A7,B7,C7,D7,E7,F7,G7,H7],[ao,ap,aq,ar,at,au,av,aw])}pub(crate)type ZC87=ZB<-524167,524408>;type FR4z=ZB<7721807,0x2a7c0f8be43d3070c26f7d5207d4d>;impl FR4zD of DivRemHelper<FR4z,QA>{type DivT=ZB<0,0x550d61c61f3ea44c1a9d09b>;type RemT=Residue;}#[inline(always)]pub(crate)fn qn_cell()->NonZero<QA>{QN}

use corelib_imports::bounded_int::{BoundedInt as ZB,UnitInt as ZU,upcast as zu,bounded_int as zq};
pub(crate)type ZV=ZB<{-0x7ff87*PairUnit},{0x80078*PairUnit}>;
pub(crate)use crate::Z as ZP;
type PA=ZB<{-0x2a4f18b03d76e2000*PairUnit},{0x2a4f18b044fd00000*PairUnit}>;type PB=ZB<{-0x3f66c78970b8332136e2000*PairUnit},{0x3f66c789747a5164fd00000*PairUnit}>;type PC=ZB<{-0x1cb1027115f*PairUnit},{0x1cb462f8938*PairUnit}>;type PD=ZB<{-0x396a03693b0*PairUnit},{0x3970c569180*PairUnit}>;type PE=ZB<{0x5f0265c0f649f20adee6bb7a1e0f1*PairUnit},{0x5f0265c0f64aefe573b1a99234300*PairUnit}>;type PF=ZB<{-0xbe34571b46f73b65fffc08f*PairUnit},{0xbe34571b43351d29bffc180*PairUnit}>;type PG=ZB<{0x5f026502c1f355b13210d0493c0f1*PairUnit},{0x5f02667f2aa18c3b5e69600934300*PairUnit}>;
pub(crate)type ZW=ZU<{0x10000000000000*S64}>;
#[inline(always)]pub(crate)fn zw_cell()->NonZero<ZW>{0x100000000000000000000000000000}
type Y1=ZB<{-0x54b35e3808f*PairUnit},{0x54b35e38180*PairUnit}>;type Y1K=ZB<{0x5f0265c0f64a70f828f782eb000f1*PairUnit},{0x5f0265c0f64a70f829a0e9a770300*PairUnit}>;type Y2=ZB<{-0x7eed4a657acf1a08f*PairUnit},{0x7eed4a65825538180*PairUnit}>;type Y2K=ZB<{0x5f0265c0f649f20adee6bb7a1e0f1*PairUnit},{0x5f0265c0f64aefe573b1b89e70300*PairUnit}>;
type Y3=ZB<{-0xbe34571b46f73b65fffc08f*PairUnit},{0xbe34571b4ab959b14c38180*PairUnit}>;type Y3K=ZB<{0x5f026502c1f355b13210d0493c0f1*PairUnit},{0x5f02667f2aa18c42e2a5e79570300*PairUnit}>;type Y7=ZB<{0x3c21e4b4c3c0f1*PairUnit},{0xbe04cb81ec94e1f052986c9270300*PairUnit}>;type YH=ZB<0x3c21e4b4c3c0f1,0xbe04cb81ec94e1f052986c9270300>;type YL=ZB<0,0xfffffffffffffffffffffffffffff>;type YO=ZB<0,0x5eeaa627860cde5beb41e33ba5c9f9fffff>;
impl Y7D of DivRemHelper<Y7,ZW>{type DivT=YH;type RemT=YL;}impl YOD of DivRemHelper<YO,QA>{type DivT=ZB<0,0xbe04cc060402b15c282b18ed30ae4>;type RemT=Residue;}
#[inline(always)]fn y1(a:ZV,b:ZV,c:ZV,d:ZV)->(Y1,Y1,Y1,Y1){let ua:ZU<-3761513>=-3761513;let uc:ZU<3765607>=3765607;let ux:ZU<-3572223>=-3572223;let ap:ZB<{-0x1cb462f8938*PairUnit},{0x1cb1027115f*PairUnit}>=Sm(a,ua);let p:ZB<{-0x1cb900f8251*PairUnit},{0x1cbc6270848*PairUnit}>=Sm(c,uc);let A:ZB<{-0x396d63f0b89*PairUnit},{0x396d64e19a7*PairUnit}>=sA(ap,p);let C:ZB<{-0x3970c569180*PairUnit},{0x396a03693b0*PairUnit}>=Ss(ap,p);let s:ZB<{-0x1b42984ef88*PairUnit},{0x1b3f6348e79*PairUnit}>=Sm(d,ux);let D:ZB<{-0x1b4298cef0f*PairUnit},{0x1b3f63c8ef1*PairUnit}>=sA(b,s);let t:ZB<{-0x1b42984ef88*PairUnit},{0x1b3f6348e79*PairUnit}>=Sm(b,ux);let E:ZB<{-0x1b4298cef0f*PairUnit},{0x1b3f63c8ef1*PairUnit}>=sA(t,d);let i:ZB<{-0x54affcbfa98*PairUnit},{0x54acc8aa898*PairUnit}>=sA(A,D);let j:ZB<{-0x54acc7b9a7a*PairUnit},{0x54affdb08b6*PairUnit}>=Ss(A,D);let m:ZB<{-0x54b35e3808f*PairUnit},{0x54a967322a1*PairUnit}>=sA(C,E);let n:ZB<{-0x54b02932071*PairUnit},{0x54ac9c382bf*PairUnit}>=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y1k(a:ZV,b:ZV,c:ZV,d:ZV)->(Y1K,Y1K,Y1K,Y1K){let ua:ZU<-3761513>=-3761513;let uc:ZU<3765607>=3765607;let ux:ZU<-3572223>=-3572223;let k:ZU<{0x5f0265c0f64a70f8294c364938180*PairUnit}>=0x5f0265c0f64a70f8294c3649381805f0265c0f64a70f8294c364938180;let ap0:ZB<{-0x1cb462f8938*PairUnit},{0x1cb1027115f*PairUnit}>=Sm(a,ua);let ap:ZB<{0x5f0265c0f64a70f8292f81e63f848*PairUnit},{0x5f0265c0f64a70f82968e74ba92df*PairUnit}>=sA(ap0,k);let p:ZB<{-0x1cb900f8251*PairUnit},{0x1cbc6270848*PairUnit}>=Sm(c,uc);let A:ZB<{0x5f0265c0f64a70f82912c8e5475f7*PairUnit},{0x5f0265c0f64a70f82985a3ae19b27*PairUnit}>=sA(ap,p);let C:ZB<{0x5f0265c0f64a70f82912c583cf000*PairUnit},{0x5f0265c0f64a70f82985a04ca1530*PairUnit}>=Ss(ap,p);let s:ZB<{-0x1b42984ef88*PairUnit},{0x1b3f6348e79*PairUnit}>=Sm(d,ux);let D:ZB<{-0x1b4298cef0f*PairUnit},{0x1b3f63c8ef1*PairUnit}>=sA(b,s);let t:ZB<{-0x1b42984ef88*PairUnit},{0x1b3f6348e79*PairUnit}>=Sm(b,ux);let E:ZB<{-0x1b4298cef0f*PairUnit},{0x1b3f63c8ef1*PairUnit}>=sA(t,d);let i:ZB<{0x5f0265c0f64a70f828f7864c786e8*PairUnit},{0x5f0265c0f64a70f829a0e311e2a18*PairUnit}>=sA(A,D);let j:ZB<{0x5f0265c0f64a70f828f789817e706*PairUnit},{0x5f0265c0f64a70f829a0e646e8a36*PairUnit}>=Ss(A,D);let m:ZB<{0x5f0265c0f64a70f828f782eb000f1*PairUnit},{0x5f0265c0f64a70f829a0dfb06a421*PairUnit}>=sA(C,E);let n:ZB<{0x5f0265c0f64a70f828f786200610f*PairUnit},{0x5f0265c0f64a70f829a0e2e57043f*PairUnit}>=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y2(a:Y1,b:Y1,c:Y1,d:Y1,u:Residue,v:Residue,x:Residue,w:Residue,y:Residue)->(Y2,Y2,Y2,Y2){let p:PA=Sm(c,u);let A:ZB<{-0x2a4f1904f0d51a08f*PairUnit},{0x2a4f1904f85b38180*PairUnit}>=sA(a,p);let C:ZB<{-0x2a4f1904f85b3808f*PairUnit},{0x2a4f1904f0d51a180*PairUnit}>=Ss(a,p);let r:PA=Sm(b,v);let s:PA=Sm(d,x);let D:ZB<{-0x549e31607aedc4000*PairUnit},{0x549e316089fa00000*PairUnit}>=sA(r,s);let t:PA=Sm(b,w);let o:PA=Sm(d,y);let E:ZB<{-0x549e31608273e2000*PairUnit},{0x549e31608273e2000*PairUnit}>=Ss(t,o);let i:ZB<{-0x7eed4a656bc2de08f*PairUnit},{0x7eed4a65825538180*PairUnit}>=sA(A,D);let j:ZB<{-0x7eed4a657acf1a08f*PairUnit},{0x7eed4a657348fc180*PairUnit}>=Ss(A,D);let m:ZB<{-0x7eed4a657acf1a08f*PairUnit},{0x7eed4a657348fc180*PairUnit}>=sA(C,E);let n:ZB<{-0x7eed4a657acf1a08f*PairUnit},{0x7eed4a657348fc180*PairUnit}>=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y2k(a:Y1K,b:Y1,c:Y1,d:Y1,u:Residue,v:Residue,x:Residue,w:Residue,y:Residue)->(Y2K,Y2K,Y2K,Y2K){let p:PA=Sm(c,u);let A:ZB<{0x5f0265c0f64a46a9104745741e0f1*PairUnit},{0x5f0265c0f64a9b4742512ea470300*PairUnit}>=sA(a,p);let C:ZB<{0x5f0265c0f64a46a910473dee000f1*PairUnit},{0x5f0265c0f64a9b474251271e52300*PairUnit}>=Ss(a,p);let r:PA=Sm(b,v);let s:PA=Sm(d,x);let D:ZB<{-0x549e31607aedc4000*PairUnit},{0x549e316089fa00000*PairUnit}>=sA(r,s);let t:PA=Sm(b,w);let o:PA=Sm(d,y);let E:ZB<{-0x549e31608273e2000*PairUnit},{0x549e31608273e2000*PairUnit}>=Ss(t,o);let i:ZB<{0x5f0265c0f649f20adee6ca865a0f1*PairUnit},{0x5f0265c0f64aefe573b1b89e70300*PairUnit}>=sA(A,D);let j:PE=Ss(A,D);let m:PE=sA(C,E);let n:PE=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y3(a:Y2,b:Y2,c:Y2,d:Y2,u:Residue,v:Residue,x:Residue,w:Residue,y:Residue)->(Y3,Y3,Y3,Y3){let p:PB=Sm(c,u);let A:ZB<{-0x3f66c8085e02989c05fc08f*PairUnit},{0x3f66c80861c4b6e75238180*PairUnit}>=sA(a,p);let C:ZB<{-0x3f66c80861c4b6dfcc1a08f*PairUnit},{0x3f66c8085e0298a38c1a180*PairUnit}>=Ss(a,p);let r:PB=Sm(b,v);let s:PB=Sm(d,x);let D:ZB<{-0x7ecd8f12e17066426dc4000*PairUnit},{0x7ecd8f12e8f4a2c9fa00000*PairUnit}>=sA(r,s);let t:PB=Sm(b,w);let o:PB=Sm(d,y);let E:ZB<{-0x7ecd8f12e532848633e2000*PairUnit},{0x7ecd8f12e532848633e2000*PairUnit}>=Ss(t,o);let i:ZB<{-0xbe34571b3f72fede73c008f*PairUnit},{0xbe34571b4ab959b14c38180*PairUnit}>=sA(A,D);let j:PF=Ss(A,D);let m:PF=sA(C,E);let n:PF=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y3k(a:Y2K,b:Y2,c:Y2,d:Y2,u:Residue,v:Residue,x:Residue,w:Residue,y:Residue)->(Y3K,Y3K,Y3K,Y3K){let p:PB=Sm(c,u);let A:ZB<{0x5f0265818f82689a26b39a433c0f1*PairUnit},{0x5f0266005d127959ee031d9b70300*PairUnit}>=sA(a,p);let C:ZB<{0x5f0265818f8268966495567d1e0f1*PairUnit},{0x5f0266005d1279562be4d9d552300*PairUnit}>=Ss(a,p);let r:PB=Sm(b,v);let s:PB=Sm(d,x);let D:ZB<{-0x7ecd8f12e17066426dc4000*PairUnit},{0x7ecd8f12e8f4a2c9fa00000*PairUnit}>=sA(r,s);let t:PB=Sm(b,w);let o:PB=Sm(d,y);let E:ZB<{-0x7ecd8f12e532848633e2000*PairUnit},{0x7ecd8f12e532848633e2000*PairUnit}>=Ss(t,o);let i:ZB<{0x5f026502c1f355b8b64d57d5780f1*PairUnit},{0x5f02667f2aa18c42e2a5e79570300*PairUnit}>=sA(A,D);let j:PG=Ss(A,D);let m:PG=sA(C,E);let n:PG=Ss(C,E);(zu(i),zu(j),zu(m),zu(n))}
#[inline(always)]fn y7(a:Y3K,b:Y3,z:Residue)->(Y7,Y7){let p:ZB<{-0x5f026502c012becb933e04f6e2000*PairUnit},{0x5f026502c1f355ad6ff284fd00000*PairUnit}>=Sm(b,z);let s:ZB<{0x1e096e59ed2cb525a0f1*PairUnit},{0xbe04cb81ec94e1f052986c9270300*PairUnit}>=sA(a,p);let d:ZB<{0x3c21e4b4c3c0f1*PairUnit},{0xbe04cb81eab44b0e75e3ec8c52300*PairUnit}>=Ss(a,p);(zu(s),zu(d))}
#[inline(always)]fn y8(x:Y7,z:Residue,zh:Residue,n:NonZero<ZW>,g:NonZero<QA>)->(Residue,Residue){let(hi,lo)=zq::div_rem(x,n);let p:ZB<0,0x5eeaa527860cde5beb41e33ba5c9fa00000>=Sm(hi,z);let s:YO=sA(lo,p);let r:ZB<0,0x5eeaa527860cde5beb41e33ba5c9fa00000>=Sm(hi,zh);let d:YO=sA(lo,r);let(_,a)=zq::div_rem(s,g);let(_,b)=zq::div_rem(d,g);(a,b)}
#[derive(Drop)]
struct Y16{e0:Y2,e1:Y2,e2:Y2,e3:Y2,e4:Y2,e5:Y2,e6:Y2,e7:Y2,e8:Y2,e9:Y2,e10:Y2,e11:Y2,e12:Y2,e13:Y2,e14:Y2,e15:Y2}
#[inline(always)]fn ya(x0:ZP,x1:ZP,x2:ZP,x3:ZP,x4:ZP,x5:ZP,x6:ZP,x7:ZP,x8:ZP,x9:ZP,x10:ZP,x11:ZP,x12:ZP,x13:ZP,x14:ZP,x15:ZP)->Y16{let ZP{v:x0}=x0;let ZP{v:x1}=x1;let ZP{v:x2}=x2;let ZP{v:x3}=x3;let ZP{v:x4}=x4;let ZP{v:x5}=x5;let ZP{v:x6}=x6;let ZP{v:x7}=x7;let ZP{v:x8}=x8;let ZP{v:x9}=x9;let ZP{v:x10}=x10;let ZP{v:x11}=x11;let ZP{v:x12}=x12;let ZP{v:x13}=x13;let ZP{v:x14}=x14;let ZP{v:x15}=x15;let(a0,a4,a8,a12)=y1(x0,x4,x8,x12);let(a1,a5,a9,a13)=y1(x1,x5,x9,x13);let(a2,a6,a10,a14)=y1(x2,x6,x10,x14);let(a3,a7,a11,a15)=y1(x3,x7,x11,x15);let(b0,b1,b2,b3)=y2(a0,a1,a2,a3,5178923,7778734,3764867,3542485,7375178);let(b4,b5,b6,b7)=y2(a4,a5,a6,a7,5496691,2682288,7159240,2129892,7822959);let(b8,b9,b10,b11)=y2(a8,a9,a10,a11,5234739,3764867,3542485,7375178,601683);let(b12,b13,b14,b15)=y2(a12,a13,a14,a15,5178987,557458,5698129,7159240,6250525);Y16{e0:b0,e1:b1,e2:b2,e3:b3,e4:b4,e5:b5,e6:b6,e7:b7,e8:b8,e9:b9,e10:b10,e11:b11,e12:b12,e13:b13,e14:b14,e15:b15}}
#[inline(always)]fn yak(x0:ZV,x1:ZP,x2:ZP,x3:ZP,x4:ZP,x5:ZP,x6:ZP,x7:ZP,x8:ZP,x9:ZP,x10:ZP,x11:ZP,x12:ZP,x13:ZP,x14:ZP,x15:ZP)->(Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K,Y2K){let ZP{v:x1}=x1;let ZP{v:x2}=x2;let ZP{v:x3}=x3;let ZP{v:x4}=x4;let ZP{v:x5}=x5;let ZP{v:x6}=x6;let ZP{v:x7}=x7;let ZP{v:x8}=x8;let ZP{v:x9}=x9;let ZP{v:x10}=x10;let ZP{v:x11}=x11;let ZP{v:x12}=x12;let ZP{v:x13}=x13;let ZP{v:x14}=x14;let ZP{v:x15}=x15;let(a0,a4,a8,a12)=y1k(x0,x4,x8,x12);let(a1,a5,a9,a13)=y1(x1,x5,x9,x13);let(a2,a6,a10,a14)=y1(x2,x6,x10,x14);let(a3,a7,a11,a15)=y1(x3,x7,x11,x15);let(b0,b1,b2,b3)=y2k(a0,a1,a2,a3,5178923,7778734,3764867,3542485,7375178);let(b4,b5,b6,b7)=y2k(a4,a5,a6,a7,5496691,2682288,7159240,2129892,7822959);let(b8,b9,b10,b11)=y2k(a8,a9,a10,a11,5234739,3764867,3542485,7375178,601683);let(b12,b13,b14,b15)=y2k(a12,a13,a14,a15,5178987,557458,5698129,7159240,6250525);(b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12,b13,b14,b15)}
#[inline(always)]fn yc(a0:Y2K,a1:Y2,a2:Y2,a3:Y2,a4:Y2,a5:Y2,a6:Y2,a7:Y2,u:Residue,v:Residue,x:Residue,w:Residue,y:Residue,z0:Residue,z1:Residue,z2:Residue,z3:Residue,e0:Residue,f0:Residue,e1:Residue,f1:Residue,e2:Residue,f2:Residue,e3:Residue,f3:Residue,e4:Residue,f4:Residue,e5:Residue,f5:Residue,e6:Residue,f6:Residue,e7:Residue,f7:Residue,n:NonZero<ZW>,g:NonZero<QA>)->(Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue,Residue){let(b0,b2,b4,b6)=y3k(a0,a2,a4,a6,u,v,x,w,y);let(b1,b3,b5,b7)=y3(a1,a3,a5,a7,u,v,x,w,y);let(c0,c1)=y7(b0,b1,z0);let(c2,c3)=y7(b2,b3,z1);let(c4,c5)=y7(b4,b5,z2);let(c6,c7)=y7(b6,b7,z3);let(r0,r1)=y8(c0,e0,f0,n,g);let(r2,r3)=y8(c1,e1,f1,n,g);let(r4,r5)=y8(c2,e2,f2,n,g);let(r6,r7)=y8(c3,e3,f3,n,g);let(r8,r9)=y8(c4,e4,f4,n,g);let(r10,r11)=y8(c5,e5,f5,n,g);let(r12,r13)=y8(c6,e6,f6,n,g);let(r14,r15)=y8(c7,e7,f7,n,g);(r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10,r11,r12,r13,r14,r15)}
#[inline(always)]pub(crate)fn ntt_z(ref w:Span<ZP>,g:NonZero<QA>,n:NonZero<ZW>)->Option<Spectrum>{
let mut cells:@Array<ZP>=w.into();
let b=input::array_snapshot_multi_pop_front::<InputWindow>(ref cells)?;
w=cells.span();
Some(z_window(b,g,n))
}
#[inline(never)]fn z_window(b:@Box<InputWindow>,g:NonZero<QA>,n:NonZero<ZW>)->Spectrum{
core::internal::revoke_ap_tracking();
let InputWindow{x0,x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17,x18,x19,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29,x30,x31,x32,x33,x34,x35,x36,x37,x38,x39,x40,x41,x42,x43,x44,x45,x46,x47,x48,x49,x50,x51,x52,x53,x54,x55,x56,x57,x58,x59,x60,x61,x62,x63,x64,x65,x66,x67,x68,x69,x70,x71,x72,x73,x74,x75,x76,x77,x78,x79,x80,x81,x82,x83,x84,x85,x86,x87,x88,x89,x90,x91,x92,x93,x94,x95,x96,x97,x98,x99,x100,x101,x102,x103,x104,x105,x106,x107,x108,x109,x110,x111,x112,x113,x114,x115,x116,x117,x118,x119,x120,x121,x122,x123,x124,x125,x126,x127}=(*b).unbox();
let(g0_0,g0_1,g0_2,g0_3,g0_4,g0_5,g0_6,g0_7,g0_8,g0_9,g0_10,g0_11,g0_12,g0_13,g0_14,g0_15)=yak(x0.v,x8,x16,x24,x32,x40,x48,x56,x64,x72,x80,x88,x96,x104,x112,x120);let Y16{e0:g1_0,e1:g1_1,e2:g1_2,e3:g1_3,e4:g1_4,e5:g1_5,e6:g1_6,e7:g1_7,e8:g1_8,e9:g1_9,e10:g1_10,e11:g1_11,e12:g1_12,e13:g1_13,e14:g1_14,e15:g1_15}=ya(x1,x9,x17,x25,x33,x41,x49,x57,x65,x73,x81,x89,x97,x105,x113,x121);let Y16{e0:g2_0,e1:g2_1,e2:g2_2,e3:g2_3,e4:g2_4,e5:g2_5,e6:g2_6,e7:g2_7,e8:g2_8,e9:g2_9,e10:g2_10,e11:g2_11,e12:g2_12,e13:g2_13,e14:g2_14,e15:g2_15}=ya(x2,x10,x18,x26,x34,x42,x50,x58,x66,x74,x82,x90,x98,x106,x114,x122);let Y16{e0:g3_0,e1:g3_1,e2:g3_2,e3:g3_3,e4:g3_4,e5:g3_5,e6:g3_6,e7:g3_7,e8:g3_8,e9:g3_9,e10:g3_10,e11:g3_11,e12:g3_12,e13:g3_13,e14:g3_14,e15:g3_15}=ya(x3,x11,x19,x27,x35,x43,x51,x59,x67,x75,x83,x91,x99,x107,x115,x123);let Y16{e0:g4_0,e1:g4_1,e2:g4_2,e3:g4_3,e4:g4_4,e5:g4_5,e6:g4_6,e7:g4_7,e8:g4_8,e9:g4_9,e10:g4_10,e11:g4_11,e12:g4_12,e13:g4_13,e14:g4_14,e15:g4_15}=ya(x4,x12,x20,x28,x36,x44,x52,x60,x68,x76,x84,x92,x100,x108,x116,x124);let Y16{e0:g5_0,e1:g5_1,e2:g5_2,e3:g5_3,e4:g5_4,e5:g5_5,e6:g5_6,e7:g5_7,e8:g5_8,e9:g5_9,e10:g5_10,e11:g5_11,e12:g5_12,e13:g5_13,e14:g5_14,e15:g5_15}=ya(x5,x13,x21,x29,x37,x45,x53,x61,x69,x77,x85,x93,x101,x109,x117,x125);let Y16{e0:g6_0,e1:g6_1,e2:g6_2,e3:g6_3,e4:g6_4,e5:g6_5,e6:g6_6,e7:g6_7,e8:g6_8,e9:g6_9,e10:g6_10,e11:g6_11,e12:g6_12,e13:g6_13,e14:g6_14,e15:g6_15}=ya(x6,x14,x22,x30,x38,x46,x54,x62,x70,x78,x86,x94,x102,x110,x118,x126);let Y16{e0:g7_0,e1:g7_1,e2:g7_2,e3:g7_3,e4:g7_4,e5:g7_5,e6:g7_6,e7:g7_7,e8:g7_8,e9:g7_9,e10:g7_10,e11:g7_11,e12:g7_12,e13:g7_13,e14:g7_14,e15:g7_15}=ya(x7,x15,x23,x31,x39,x47,x55,x63,x71,x79,x87,x95,x103,x111,x119,x127);let(o0,o1,o2,o3,o4,o5,o6,o7,o8,o9,o10,o11,o12,o13,o14,o15)=yc(g0_0,g1_0,g2_0,g3_0,g4_0,g5_0,g6_0,g7_0,5010068,3602218,3415069,3182878,1759347,3073009,1277625,5744944,3852015,1753,8378664,6444997,1935420,5720892,2659525,6924527,1455890,2660408,5720009,6600190,1780227,8321269,59148,2772600,5607817,n,g);let(o16,o17,o18,o19,o20,o21,o22,o23,o24,o25,o26,o27,o28,o29,o30,o31)=yc(g0_1,g1_1,g2_1,g3_1,g4_1,g5_1,g6_1,g7_1,4317364,2740543,4805951,4793971,817536,4183372,5157610,5258977,8106357,1182243,7198174,87208,8293209,636927,7743490,4415111,3965306,4423672,3956745,6084020,2296397,5095502,3284915,4663471,3716946,n,g);let(o32,o33,o34,o35,o36,o37,o38,o39,o40,o41,o42,o43,o44,o45,o46,o47)=yc(g0_2,g1_2,g2_2,g3_2,g4_2,g5_2,g6_2,g7_2,2663378,5269599,6663429,2101410,4430364,2508980,2028118,1937570,4564692,8352605,27812,822541,7557876,1009365,7371052,5926272,2454145,6400920,1979497,1596822,6783595,4423473,3956944,4620952,3759465,n,g);let(o48,o49,o50,o51,o52,o53,o54,o55,o56,o57,o58,o59,o60,o61,o62,o63)=yc(g0_3,g1_3,g2_3,g3_3,g4_3,g5_3,g6_3,g7_3,6705802,3704823,4623627,1159875,1935799,2811291,5396636,7270901,4158088,6695264,1685153,4969849,3410568,2678278,5702139,4611469,3768948,4829411,3551006,635956,7744461,8129971,250446,5925040,2455377,n,g);let(o64,o65,o66,o67,o68,o69,o70,o71,o72,o73,o74,o75,o76,o77,o78,o79)=yc(g0_4,g1_4,g2_4,g3_4,g4_4,g5_4,g6_4,g7_4,4855975,394148,2917338,928749,1853806,1528066,482649,1148858,5418153,4234153,4146264,6607829,1772588,2192938,6187479,6653329,1727088,2387513,5992904,4768667,3611750,8111961,268456,5199961,3180456,n,g);let(o80,o81,o82,o83,o84,o85,o86,o87,o88,o89,o90,o91,o92,o93,o94,o95)=yc(g0_5,g1_5,g2_5,g3_5,g4_5,g5_5,g6_5,g7_5,7946292,1095468,1858416,4874037,5034454,7814814,169688,2462444,5046034,3747250,4633167,2296099,6084318,1239911,7140506,4541938,3838479,3195676,5184741,2642980,5737437,1254190,7126227,8368000,12417,n,g);let(o96,o97,o98,o99,o100,o101,o102,o103,o104,o105,o106,o107,o108,o109,o110,o111)=yc(g0_6,g1_6,g2_6,g3_6,g4_6,g5_6,g6_6,g7_6,676590,2071829,3192354,4361428,2897314,4213992,4892034,1987814,5183169,2998219,5382198,141835,8238582,8291116,89301,2513018,5867399,7025525,1354892,613238,7767179,7070156,1310261,6161950,2218467,n,g);let(o112,o113,o114,o115,o116,o117,o118,o119,o120,o121,o122,o123,o124,o125,o126,o127)=yc(g0_7,g1_7,g2_7,g3_7,g4_7,g5_7,g6_7,g7_7,7044481,3241972,7823561,2156050,4510100,1736313,235407,5130263,3258457,7921677,458740,6458423,1921994,4040196,4340221,4908348,3472069,2039144,6341273,6500539,1879878,7561656,818761,6201452,2178965,n,g);let(o128,o129,o130,o131,o132,o133,o134,o135,o136,o137,o138,o139,o140,o141,o142,o143)=yc(g0_8,g1_8,g2_8,g3_8,g4_8,g5_8,g6_8,g7_8,5152541,3415069,5269599,1759347,2101410,5801164,1787943,5989328,6125690,6757063,1623354,2105286,6275131,6006015,2374402,6346610,2033807,586241,7794176,7200804,1179613,527981,7852436,5637006,2743411,n,g);let(o144,o145,o146,o147,o148,o149,o150,o151,o152,o153,o154,o155,o156,o157,o158,o159)=yc(g0_9,g1_9,g2_9,g3_9,g4_9,g5_9,g6_9,g7_9,1714295,7562881,1159875,4805951,4675594,3482206,4197502,7080401,6018354,6903432,1476985,1994046,6386371,2491325,5889092,6987258,1393159,507927,7872490,7192532,1187885,7655613,724804,6545891,1834526,n,g);let(o160,o161,o162,o163,o164,o165,o166,o167,o168,o169,o170,o171,o172,o173,o174,o175)=yc(g0_10,g1_10,g2_10,g3_10,g4_10,g5_10,g6_10,g7_10,2453983,3756790,3182878,6444618,4778199,7062739,2461387,3035980,621164,5346675,3033742,8041997,338420,2647994,5732423,3009748,5370669,5767564,2612853,4148469,4231948,749577,7630840,4357667,4022750,n,g);let(o176,o177,o178,o179,o180,o181,o182,o183,o184,o185,o186,o187,o188,o189,o190,o191)=yc(g0_11,g1_11,g2_11,g3_11,g4_11,g5_11,g6_11,g7_11,1460718,6663429,5639874,4430364,3586446,3901472,7153756,2925816,3374250,3980599,4399818,2569011,5811406,6764887,1615530,1723229,6657188,1665318,6715099,2028038,6352379,1163598,7216819,5011144,3369273,n,g);let(o192,o193,o194,o195,o196,o197,o198,o199,o200,o201,o202,o203,o204,o205,o206,o207)=yc(g0_12,g1_12,g2_12,g3_12,g4_12,g5_12,g6_12,g7_12,7737789,5483103,1095468,3192354,4874037,1356448,5604662,2683270,5601629,3994671,4385746,8368538,11879,7009900,1370517,3020393,5360024,3363542,5016875,214880,8165537,545376,7835041,7609976,770441,n,g);let(o208,o209,o210,o211,o212,o213,o214,o215,o216,o217,o218,o219,o220,o221,o222,o223)=yc(g0_13,g1_13,g2_13,g3_13,g4_13,g5_13,g6_13,g7_13,4795319,556856,7986269,3870317,7451668,4912752,2312838,7727142,7921254,3105558,5274859,7277073,1103344,508145,7872272,7826699,553718,860144,7520273,3430436,4949981,140244,8240173,6866265,1514152,n,g);let(o224,o225,o226,o227,o228,o229,o230,o231,o232,o233,o234,o235,o236,o237,o238,o239)=yc(g0_14,g1_14,g2_14,g3_14,g4_14,g5_14,g6_14,g7_14,2815639,2917338,4361428,1853806,6308588,348812,8052569,1011223,6026202,6195333,2185084,3123762,5256655,2358373,6022044,6187330,2193087,5365997,3014420,6663603,1716814,2926054,5454363,7987710,392707,n,g);let(o240,o241,o242,o243,o244,o245,o246,o247,o248,o249,o250,o251,o252,o253,o254,o255)=yc(g0_15,g1_15,g2_15,g3_15,g4_15,g5_15,g6_15,g7_15,2283733,3345963,5138445,1858416,6224367,4561790,6458164,6143691,1744507,8077412,303005,3531229,4849188,4405932,3974485,4606686,3773731,1900052,6480365,7598542,781875,1054478,7325939,7648983,731434,n,g);let(g0,g1,g2)=struct_boxed_deconstruct(BoxTrait::new(W3{
a:Window{
    o0,o1,o2,o3,o4,o5,o6,o7,o8,o9,
    o10,o11,o12,o13,o14,o15,o16,o17,o18,o19,
    o20,o21,o22,o23,o24,o25,o26,o27,o28,o29,
    o30,o31,o32,o33,o34,o35,o36,o37,o38,o39,
    o40,o41,o42,o43,o44,o45,o46,o47,o48,o49,
    o50,o51,o52,o53,o54,o55,o56,o57,o58,o59,
    o60,o61,o62,o63,o64,o65,o66,o67,o68,o69,
    o70,o71,o72,o73,o74,o75,o76,o77,o78,o79,
    o80,o81,o82,o83,o84,
},
b:Window{
    o0:o85,o1:o86,o2:o87,o3:o88,o4:o89,o5:o90,o6:o91,o7:o92,o8:o93,o9:o94,
    o10:o95,o11:o96,o12:o97,o13:o98,o14:o99,o15:o100,o16:o101,o17:o102,o18:o103,o19:o104,
    o20:o105,o21:o106,o22:o107,o23:o108,o24:o109,o25:o110,o26:o111,o27:o112,o28:o113,o29:o114,
    o30:o115,o31:o116,o32:o117,o33:o118,o34:o119,o35:o120,o36:o121,o37:o122,o38:o123,o39:o124,
    o40:o125,o41:o126,o42:o127,o43:o128,o44:o129,o45:o130,o46:o131,o47:o132,o48:o133,o49:o134,
    o50:o135,o51:o136,o52:o137,o53:o138,o54:o139,o55:o140,o56:o141,o57:o142,o58:o143,o59:o144,
    o60:o145,o61:o146,o62:o147,o63:o148,o64:o149,o65:o150,o66:o151,o67:o152,o68:o153,o69:o154,
    o70:o155,o71:o156,o72:o157,o73:o158,o74:o159,o75:o160,o76:o161,o77:o162,o78:o163,o79:o164,
    o80:o165,o81:o166,o82:o167,o83:o168,o84:o169,
},
c:Window{
    o0:o170,o1:o171,o2:o172,o3:o173,o4:o174,o5:o175,o6:o176,o7:o177,o8:o178,o9:o179,
    o10:o180,o11:o181,o12:o182,o13:o183,o14:o184,o15:o185,o16:o186,o17:o187,o18:o188,o19:o189,
    o20:o190,o21:o191,o22:o192,o23:o193,o24:o194,o25:o195,o26:o196,o27:o197,o28:o198,o29:o199,
    o30:o200,o31:o201,o32:o202,o33:o203,o34:o204,o35:o205,o36:o206,o37:o207,o38:o208,o39:o209,
    o40:o210,o41:o211,o42:o212,o43:o213,o44:o214,o45:o215,o46:o216,o47:o217,o48:o218,o49:o219,
    o50:o220,o51:o221,o52:o222,o53:o223,o54:o224,o55:o225,o56:o226,o57:o227,o58:o228,o59:o229,
    o60:o230,o61:o231,o62:o232,o63:o233,o64:o234,o65:o235,o66:o236,o67:o237,o68:o238,o69:o239,
    o70:o240,o71:o241,o72:o242,o73:o243,o74:o244,o75:o245,o76:o246,o77:o247,o78:o248,o79:o249,
    o80:o250,o81:o251,o82:o252,o83:o253,o84:o254,
}}));
Spectrum{groups:[g0,g1,g2],tail:o255}}
type Qb=ZB<-0x3fefffff003fff00000004000,0x3fefffff003fff00000004000>;type Qc=ZB<{-0x3fd00bfe00bfcf047ff003fe0040000000000*S64},{0x3fd00bfe00bfcf047ff003fe0040000000000*S64}>;type Qd=ZB<0x7f6050eb02ddd1809c09ffc000000,0xfec0a4d306e96886ebd200c7fe000>;type Qe=ZB<{-0xff402ff802ff3c11ffc00ff8010000000000*S64},{0xff402ff802ff3c11ffc00ff8010000000000*S64}>;type Qg=ZB<{-0xffbffffc00fffc00000010000*S64},{0xffbffffc00fffc00000010000*S64}>;type Qh=ZB<-0x3fd00bfe00bfcf047ff003fe0040000000000,0x3fd00bfe00bfcf047ff003fe0040000000000>;type Qi=ZB<-0x7fdffffe007ffe00000008000,0x7fdffffe007ffe00000008000>;type Qj=ZB<-0x1fe8063f6004000000,70231380713472>;type Qk=ZB<-0x3fe003ff007fef00400003ff0000000,0x3fe003ff007fef00400003ff0000000>;type Ql=ZB<0x1fe00bfe001f803ff8000000,0x7f6055e604cb770847cc0087fe000>;type Qm=ZB<-0xff800ffc01ffbc0100000ffc000000,0xff800ffc01ffbc0100000ffc000000>;type Qn=ZB<{-0xe4e99ec9e4c2f13592bc30e92e7875a40000000000*S64},{0xe4e99ec9e4c2f13592bc30e92e7875a40000000000*S64}>;type Qo=ZB<{-0xe52966dbe143f0ec9d5b90ef2bf8f59c0000000000*S64},{0xe52966dbe143f0ec9d5b90ef2bf8f59c0000000000*S64}>;type Qq=ZB<-70231372333056,8380416>;type Qr=ZB<-0xff0061ee815ff8000000000,0x1fe8063f6004000000>;type Qt=ZB<0x7f6051ea0341be825ff8000000000,0x7f6052e903a7aa048bda00c7fe000>;type Qu=ZB<0x7f6052e903a1ae835bf9ffc000000,0x7f6053e804079a0587dc0087fe000>;type Qv=ZB<-0xffbffffc00fffc0000001000,0xffbffffc00fffc0000001000>;type Qw=ZB<0,70231372333056>;type Qy=ZB<-0x1fe00c3dd02bff0000000000,0x7f6050eb02e1ce8163f6004000000>;type Qz=ZB<-0x7f6051ea0341be825ff8000000000,0xff0063ed01c3ee004000000>;type QA=UnitInt<8380417>;type QB=ZB<0,70231380713472>;type QC=ZB<-0x1fe805ff8000000000,70231372333056>;type QE=ZB<-0xe4e99ec9e4c2f13592bc30e92e7875a40000000000,0xe4e99ec9e4c2f13592bc30e92e7875a40000000000>;type QF=ZB<-0xe52966dbe143f0ec9d5b90ef2bf8f59c0000000000,0xe52966dbe143f0ec9d5b90ef2bf8f59c0000000000>;type QI=ZB<{-0x1ff7ffff801fff800000020000*S64},{0x1ff7ffff801fff800000020000*S64}>;type QJ=ZB<0,0x7f6053e8040b97064fc80107fe000>;type QK=ZB<-0xff0063ed01c3ee004000000,0x1fe8067f40087fe000>;type QL=ZB<-0x3fd00c7ec008000000,0xff0061ee8163f60047fe000>;type QR=ZB<0x7f6052e903a3ad03bff0000000000,0x7f6052e903a5ab8427e40087fe000>;type QS=ZB<-0x7fc008000000,0x1fe805ff80007fe000>;type QT=ZB<-0x7fc007fe00ffde00800007fe0000000,0x7fc007fe00ffde00800007fe0000000>;type QU=ZB<0,0x1fe8063f6004000000>;type QZ=ZB<-0x34397aff2f1a132ee5cd76a140,0x34397aff2f1a132ee5cd76a140>;type Q0=ZB<-0x19a33e4f2d57f32e60d869540,0x19a33e4f2d57f32e60d869540>;type Q2=ZB<-0x3fd00bff0000000000,0xff005ff00103fe004000000>;type Q4=ZB<0,0x1fe8067f40087fe000>;type Q5=ZU<{0x800000fe401*S64}>;type Q9=ZB<0,0xff0063ed01c3ee004000000>;type Xa=ZB<-0x3fefffffffffff0,0x3fefffffffffff0>;type Xb=ZB<-0xffbffffffffffc0,0xffbffffffffffc0>;type Xc=ZB<-0x3fefffffffffff,0x3fefffffffffff>;type Xd=ZB<-0xffbffffffffffc,0xffbffffffffffc>;type Xe=ZU<8796094063617>;type Xf=ZU<3761513>;type Xl=ZU<-3765607>;type Xm=ZB<0x0,0x7fdffffffffffe0>;type Xo=ZB<0x0,0x7fdffffffffffe>;type Xp=ZB<0x0,0x1ff7ffffffffff8>;type Xq=ZB<0,3765607>;type Xr=ZB<0,5496691>;type Xs=ZB<0,7778734>;type Xt=ZU<3523614467499>;
const K8:felt252=0x70000000000000ee00000000000000000000000000000000000000000000001;const K9:felt252=0x7f0000000000010de0000000000000000000000000000000000000000000001;const K0:felt252=0x7ff000000000010fde000000000000000000000000000000000000000000001;const K1:felt252=0x7fff00000000010ffde00000000000000000000000000000000000000000001;const K2:felt252=0x7ffff0000000010fffde0000000000000000000000000000000000000000001;const K3:felt252=0x7fffff000000010ffffde000000000000000000000000000000000000000001;const K4:felt252=0x7ffffff00000010fffffde00000000000000000000000000000000000000001;const K5:felt252=0x7fffffff0000010ffffffde0000000000000000000000000000000000000001;const K6:felt252=0x7ffffffff000010fffffffde000000000000000000000000000000000000001;const K7:felt252=0x7fffffffff00010ffffffffde00000000000000000000000000000000000001;

type LowNum=ZB<0x8003f8fe3ff81bfeffe000,0x395186e8f35d6533ae4e6f979e5906335563bab57e0>;impl IXAShift of DivRemHelper<LowNum,Xe>{type DivT=ZB<0x10007effff00,0x72a30cee31cd46e3d29755fe929d6951>;type RemT=IRA;}

type HighNum=ZB<{0x2db2e978f0a50fc7334cb352bbad92c6bc0*S64},{0x436be16567ae2195eb4f236608b5bde7e98874eb540*S64}>;impl IXBShift of DivRemHelper<HighNum,Q5>{type DivT=ZB<0x5b65d23c557e99fc4d15d92b,0x86d7c1bef7bb10608bad47a493a937bf>;type RemT=IRB;}

#[inline(always)]
fn pack_round(lo:IRA,hi:IRB)->W1x{
let both:ZB<0,0x800000fe40100000800000fe3ff>=sA(lo,hi);
let bias:ZU<0x3fffffff000000003fffffff00>=0x3fffffff000000003fffffff00;
let w:ZB<0x3fffffff000000003fffffff00,0x840000fe30100000840000fe2ff>=sA(both,bias);
zu(w)
}


type HighLift=ZB<{0x5fe5c4e67a105b96871b52b0531bad92c6bc0*S64},{0xccbd0b2754cb35db2e9d4d1887a43ff0318c0*S64}>;

#[inline(always)]fn lift_high(b:ISCB)->HighLift{let k:ZU<{0x7fd1d4206b00165b2260e234b1d99ae501d20*S64}>=0x7fd1d4206b00165b2260e234b1d99ae501d200000000000000000;let t:ZB<{0x5fe9ce216aa02ed8e268e035b1b99ae501d20*S64},{0x9fb9da1f6b5ffddd6258e433b1f99ae501d20*S64}>=sA(b,k);zu(t)}

type LiftBound0=ZB<{0x2db2e978f0a50fc7334cb352bbad92c6bc0*S64},{0x12c751d2455eaec61ee85531588043ff0318c0*S64}>;

type LightBias=ZB<0xbaa2fb65e0825a957e36d479814aed40,0xca9afc65a0a256558e36d579414aed40>;
type RowBias=ZB<0x67ddeb944c5fb8ed03bcf9b5136936e501d20,0x97c5bcac89a073c94104cab45049fee501d20>;
type LowLift=ZB<0x5fe9ce216aa02ed8e268e035b1b99ae501d20,0x9fb9da1f6b5ffddd6258e433b1f99ae501d20>;

#[inline(always)]
fn kfsmall(a:QT,bp:LightBias,c:QT,d:QT,g:NonZero<Xe>)->(IRA,IRA,IRA,IRA){
let uc:ZU<-3761513>=-3761513;
let vc:Xl=-3765607;
let wc:ZU<3572223>=3572223;
let q:ZB<0xb2a6fae600725cb57636d3f9a14aed40,0xd296fce580b254359636d5f9214aed40>=sA(a,bp);
let d0:ZB<-0xd296fce580b254359636d5f9214aed40,-0xb2a6fae600725cb57636d3f9a14aed40>=Ss(a,bp);
let s1:LiftRange2=sA(c,d);
let d1:LiftRange2=Ss(c,d);
let i:LiftRange3=sA(q,s1);
let e:LiftRange3=Ss(q,s1);
let m:ZB<0x22a384eec9842408adcc82f1a1973c36af92c0,0x303d3548bb196269997e038b73113d36af92c0>=Sm(e,wc);
let p:ZB<0x280df304afbff9f1e2f04650b357b48a958f40,0x2f370a40cded9ce44c2073e36177000a958f40>=Sm(d0,uc);
let r:ZB<-0x3958afe2f10d3f8b0a196a96709a640000000,0x3958afe2f10d3f8b0a196a96709a640000000>=Sm(d1,vc);
let j:ZB<0x2478680680af25f9324eafa74c4e0e4a958f40,0x32cc953efcfe70dcfcc20a8cc880a64a958f40>=sA(p,r);
let n2:ZB<0x28191c0f102a3516c98e3ed18549d5f6d3b4c0,0x2f44320b6e4bdd082ad16c24535d2276d3b4c0>=Sm(d0,vc);
let n3:ZB<-0x3948b9e0f16d179349816c9570fa5c0000000,0x3948b9e0f16d179349816c9570fa5c0000000>=Sm(d1,uc);
let n:ZB<0x248490710113639d94f628082e3a3036d3b4c0,0x32d8bda97d62ae815f6982edaa6cc836d3b4c0>=sA(n2,n3);
let(_,r0)=zq::div_rem(zu::<_,LowNum>(i),g);
let(_,r1)=zq::div_rem(zu::<_,LowNum>(j),g);
let(_,r2)=zq::div_rem(zu::<_,LowNum>(m),g);
let(_,r3)=zq::div_rem(zu::<_,FoldS>(n),g);
(r0,r1,r2,r3)
}

#[inline(always)]
fn lift_low(b:ISCA)->LowLift{let k:ZU<0x7fd1d4206b00165b2260e234b1d99ae501d20>=0x7fd1d4206b00165b2260e234b1d99ae501d20;let t:ZB<0x5fe9ce216aa02ed8e268e035b1b99ae501d20,0x9fb9da1f6b5ffddd6258e433b1f99ae501d20>=sA(b,k);zu(t)}
type LiftRange0=ZB<0xbea0fba5d08a59858236d4b9714aed40,0xc69cfc25b09a57658a36d539514aed40>;
type LiftRange1=ZB<0x31bc24698078522280da38b1599ae501d20,0xff71ec1c6c7fb4642240ea30b2599ae501d20>;
type LiftRange2=ZB<-0xff800ffc01ffbc0100000ffc0000000,0xff800ffc01ffbc0100000ffc0000000>;
type LiftRange3=ZB<0xa2aef9e6405260f56636d2f9e14aed40,0xe28efde540d24ff5a636d6f8e14aed40>;

#[derive(Copy,Drop)]
struct RowWindow {
    v0:W,_1:W,_2:W,_3:W,v1:W,_5:W,_6:W,_7:W,v2:W,_9:W,_10:W,_11:W,
    v3:W,_13:W,_14:W,_15:W,v4:W,_17:W,_18:W,_19:W,v5:W,_21:W,_22:W,_23:W,
    v6:W,_25:W,_26:W,_27:W,v7:W,_29:W,_30:W,_31:W,v8:W,_33:W,_34:W,_35:W,
    v9:W,_37:W,_38:W,_39:W,dU:W,_41:W,_42:W,_43:W,dV:W,_45:W,_46:W,_47:W,
    dW:W,_49:W,_50:W,_51:W,dX:W,_53:W,_54:W,_55:W,dY:W,_57:W,_58:W,_59:W,
    dZ:W,_61:W,_62:W,_63:W,eg:W,_65:W,_66:W,_67:W,eh:W,_69:W,_70:W,_71:W,
    ei:W,_73:W,_74:W,_75:W,ej:W,_77:W,_78:W,_79:W,ek:W,_81:W,_82:W,_83:W,
    el:W,_85:W,_86:W,_87:W,em:W,_89:W,_90:W,_91:W,en:W,_93:W,_94:W,_95:W,
    eo:W,_97:W,_98:W,_99:W,ep:W,_101:W,_102:W,_103:W,eq:W,_105:W,_106:W,_107:W,
    er:W,_109:W,_110:W,_111:W,es:W,_113:W,_114:W,_115:W,et:W,_117:W,_118:W,_119:W,
    eu:W,_121:W,_122:W,_123:W,ev:W,_125:W,_126:W,_127:W,ew:W,_129:W,_130:W,_131:W,
    ex:W,_133:W,_134:W,_135:W,ey:W,_137:W,_138:W,_139:W,ez:W,_141:W,_142:W,_143:W,
    eA:W,_145:W,_146:W,_147:W,eB:W,_149:W,_150:W,_151:W,eC:W,_153:W,_154:W,_155:W,
    eD:W,_157:W,_158:W,_159:W,eE:W,_161:W,_162:W,_163:W,eF:W,_165:W,_166:W,_167:W,
    eG:W,_169:W,_170:W,_171:W,eH:W,_173:W,_174:W,_175:W,eI:W,_177:W,_178:W,_179:W,
    eJ:W,_181:W,_182:W,_183:W,eK:W,_185:W,_186:W,_187:W,eL:W,_189:W,_190:W,_191:W,
    eM:W,_193:W,_194:W,_195:W,eN:W,_197:W,_198:W,_199:W,eO:W,_201:W,_202:W,_203:W,
    eP:W,_205:W,_206:W,_207:W,eQ:W,_209:W,_210:W,_211:W,eR:W,_213:W,_214:W,_215:W,
    eS:W,_217:W,_218:W,_219:W,eT:W,_221:W,_222:W,_223:W,eU:W,_225:W,_226:W,_227:W,
    eV:W,_229:W,_230:W,_231:W,eW:W,_233:W,_234:W,_235:W,eX:W,_237:W,_238:W,_239:W,
    eY:W,_241:W,_242:W,_243:W,eZ:W,_245:W,_246:W,_247:W,fg:W,_249:W,_250:W,_251:W,
    fh:W,_253:W,_254:W,_255:W,fi:W,_257:W,_258:W,_259:W,fj:W,_261:W,_262:W,_263:W,
    fk:W,_265:W,_266:W,_267:W,fl:W,_269:W,_270:W,_271:W,fm:W,_273:W,_274:W,_275:W,
    fo:W,_277:W,_278:W,_279:W,fp:W,_281:W,_282:W,_283:W,fq:W,_285:W,_286:W,_287:W,
    fr:W,_289:W,_290:W,_291:W,fs:W,_293:W,_294:W,_295:W,ft:W,_297:W,_298:W,_299:W,
    fu:W,_301:W,_302:W,_303:W,fv:W,_305:W,_306:W,_307:W,fw:W,_309:W,_310:W,_311:W,
    fx:W,_313:W,_314:W,_315:W,fy:W,_317:W,_318:W,_319:W,fz:W,_321:W,_322:W,_323:W,
    fA:W,_325:W,_326:W,_327:W,fB:W,_329:W,_330:W,_331:W,fC:W,_333:W,_334:W,_335:W,
    fD:W,_337:W,_338:W,_339:W,fE:W,_341:W,_342:W,_343:W,fF:W,_345:W,_346:W,_347:W,
    fG:W,_349:W,_350:W,_351:W,fH:W,_353:W,_354:W,_355:W,fI:W,_357:W,_358:W,_359:W,
    fJ:W,_361:W,_362:W,_363:W,fK:W,_365:W,_366:W,_367:W,fL:W,_369:W,_370:W,_371:W,
    fM:W,_373:W,_374:W,_375:W,fN:W,_377:W,_378:W,_379:W,fO:W,_381:W,_382:W,_383:W,
    fP:W,_385:W,_386:W,_387:W,fQ:W,_389:W,_390:W,_391:W,fR:W,_393:W,_394:W,_395:W,
    fS:W,_397:W,_398:W,_399:W,aB:W,_401:W,_402:W,_403:W,aC:W,_405:W,_406:W,_407:W,
    aD:W,_409:W,_410:W,_411:W,aE:W,_413:W,_414:W,_415:W,aF:W,_417:W,_418:W,_419:W,
    aG:W,_421:W,_422:W,_423:W,aH:W,_425:W,_426:W,_427:W,aI:W,_429:W,_430:W,_431:W,
    aJ:W,_433:W,_434:W,_435:W,aK:W,_437:W,_438:W,_439:W,aL:W,_441:W,_442:W,_443:W,
    aM:W,_445:W,_446:W,_447:W,aN:W,_449:W,_450:W,_451:W,aO:W,_453:W,_454:W,_455:W,
    aP:W,_457:W,_458:W,_459:W,aQ:W,_461:W,_462:W,_463:W,aR:W,_465:W,_466:W,_467:W,
    aS:W,_469:W,_470:W,_471:W,aT:W,_473:W,_474:W,_475:W,aU:W,_477:W,_478:W,_479:W,
    aV:W,_481:W,_482:W,_483:W,aW:W,_485:W,_486:W,_487:W,aX:W,_489:W,_490:W,_491:W,
    aY:W,_493:W,_494:W,_495:W,aZ:W,_497:W,_498:W,_499:W,bg:W,_501:W,_502:W,_503:W,
    bh:W,_505:W,_506:W,_507:W,bi:W,_509:W,_510:W,_511:W,bj:W,_513:W,_514:W,_515:W,
    bk:W,_517:W,_518:W,_519:W,bl:W,_521:W,_522:W,_523:W,bm:W,_525:W,_526:W,_527:W,
    bn:W,_529:W,_530:W,_531:W,bo:W,_533:W,_534:W,_535:W,bp:W,_537:W,_538:W,_539:W,
    bq:W,_541:W,_542:W,_543:W,br:W,_545:W,_546:W,_547:W,bs:W,_549:W,_550:W,_551:W,
    bt:W,_553:W,_554:W,_555:W,bu:W,_557:W,_558:W,_559:W,bv:W,_561:W,_562:W,_563:W,
    bw:W,_565:W,_566:W,_567:W,bx:W,_569:W,_570:W,_571:W,by:W,_573:W,_574:W,_575:W,
    bz:W,_577:W,_578:W,_579:W,bA:W,_581:W,_582:W,_583:W,bB:W,_585:W,_586:W,_587:W,
    bC:W,_589:W,_590:W,_591:W,bD:W,_593:W,_594:W,_595:W,bE:W,_597:W,_598:W,_599:W,
    bF:W,_601:W,_602:W,_603:W,bG:W,_605:W,_606:W,_607:W,bH:W,_609:W,_610:W,_611:W,
    bI:W,_613:W,_614:W,_615:W,bJ:W,_617:W,_618:W,_619:W,bK:W,_621:W,_622:W,_623:W,
    bL:W,_625:W,_626:W,_627:W,bM:W,_629:W,_630:W,_631:W,bN:W,_633:W,_634:W,_635:W,
    bO:W,_637:W,_638:W,_639:W,bP:W,_641:W,_642:W,_643:W,bQ:W,_645:W,_646:W,_647:W,
    bR:W,_649:W,_650:W,_651:W,bS:W,_653:W,_654:W,_655:W,bT:W,_657:W,_658:W,_659:W,
    bU:W,_661:W,_662:W,_663:W,bV:W,_665:W,_666:W,_667:W,bW:W,_669:W,_670:W,_671:W,
    bX:W,_673:W,_674:W,_675:W,bY:W,_677:W,_678:W,_679:W,bZ:W,_681:W,_682:W,_683:W,
    cg:W,_685:W,_686:W,_687:W,ch:W,_689:W,_690:W,_691:W,ci:W,_693:W,_694:W,_695:W,
    cj:W,_697:W,_698:W,_699:W,ck:W,_701:W,_702:W,_703:W,cl:W,_705:W,_706:W,_707:W,
    cm:W,_709:W,_710:W,_711:W,co:W,_713:W,_714:W,_715:W,cp:W,_717:W,_718:W,_719:W,
    cq:W,_721:W,_722:W,_723:W,cr:W,_725:W,_726:W,_727:W,cs:W,_729:W,_730:W,_731:W,
    ct:W,_733:W,_734:W,_735:W,cu:W,_737:W,_738:W,_739:W,cv:W,_741:W,_742:W,_743:W,
    cw:W,_745:W,_746:W,_747:W,cx:W,_749:W,_750:W,_751:W,cy:W,_753:W,_754:W,_755:W,
    cz:W,_757:W,_758:W,_759:W,cA:W,_761:W,_762:W,_763:W,cB:W,_765:W,_766:W,_767:W,
    cC:W,_769:W,_770:W,_771:W,cD:W,_773:W,_774:W,_775:W,cE:W,_777:W,_778:W,_779:W,
    cF:W,_781:W,_782:W,_783:W,cG:W,_785:W,_786:W,_787:W,cH:W,_789:W,_790:W,_791:W,
    cI:W,_793:W,_794:W,_795:W,cJ:W,_797:W,_798:W,_799:W,cK:W,_801:W,_802:W,_803:W,
    cL:W,_805:W,_806:W,_807:W,cM:W,_809:W,_810:W,_811:W,cN:W,_813:W,_814:W,_815:W,
    cO:W,_817:W,_818:W,_819:W,cP:W,_821:W,_822:W,_823:W,cQ:W,_825:W,_826:W,_827:W,
    cR:W,_829:W,_830:W,_831:W,cS:W,_833:W,_834:W,_835:W,cT:W,_837:W,_838:W,_839:W,
    cU:W,_841:W,_842:W,_843:W,cV:W,_845:W,_846:W,_847:W,cW:W,_849:W,_850:W,_851:W,
    cX:W,_853:W,_854:W,_855:W,cY:W,_857:W,_858:W,_859:W,cZ:W,_861:W,_862:W,_863:W,
    dg:W,_865:W,_866:W,_867:W,dh:W,_869:W,_870:W,_871:W,di:W,_873:W,_874:W,_875:W,
    dj:W,_877:W,_878:W,_879:W,dk:W,_881:W,_882:W,_883:W,dl:W,_885:W,_886:W,_887:W,
    dm:W,_889:W,_890:W,_891:W,dn:W,_893:W,_894:W,_895:W,do:W,_897:W,_898:W,_899:W,
    dp:W,_901:W,_902:W,_903:W,dq:W,_905:W,_906:W,_907:W,dr:W,_909:W,_910:W,_911:W,
    ds:W,_913:W,_914:W,_915:W,dt:W,_917:W,_918:W,_919:W,du:W,_921:W,_922:W,_923:W,
    dv:W,_925:W,_926:W,_927:W,dw:W,_929:W,_930:W,_931:W,dx:W,_933:W,_934:W,_935:W,
    dy:W,_937:W,_938:W,_939:W,dz:W,_941:W,_942:W,_943:W,dA:W,_945:W,_946:W,_947:W,
    dB:W,_949:W,_950:W,_951:W,dC:W,_953:W,_954:W,_955:W,dD:W,_957:W,_958:W,_959:W,
    dE:W,_961:W,_962:W,_963:W,dF:W,_965:W,_966:W,_967:W,dG:W,_969:W,_970:W,_971:W,
    dH:W,_973:W,_974:W,_975:W,dI:W,_977:W,_978:W,_979:W,dJ:W,_981:W,_982:W,_983:W,
    dK:W,_985:W,_986:W,_987:W,dL:W,_989:W,_990:W,_991:W,dM:W,_993:W,_994:W,_995:W,
    dN:W,_997:W,_998:W,_999:W,dO:W,_1001:W,_1002:W,_1003:W,dP:W,_1005:W,_1006:W,_1007:W,
    dQ:W,_1009:W,_1010:W,_1011:W,dR:W,_1013:W,_1014:W,_1015:W,dS:W,_1017:W,_1018:W,_1019:W,
    dT:W,
}
extern fn array_snapshot_multi_pop_front<T>(ref s: @Array<W>) -> Option<@Box<T>> implicits(core::RangeCheck) nopanic;

#[derive(Copy,Drop)]
pub(crate)struct Spectrum{
    pub(crate) groups:[Box<Window>;3],
    pub(crate) tail:Residue,
}

pub(crate) use crate::V as Window;
/// A spectrum's three windows, boxed as one.
#[derive(Copy,Drop)]
struct W3{a:Window,b:Window,c:Window}
extern fn struct_boxed_deconstruct<T>(s:Box<T>)->(Box<Window>,Box<Window>,Box<Window>) nopanic;

extern fn span_from_tuple<T>(t:Box<@T>)->@Array<Residue> nopanic;
#[inline(always)]
pub(crate)fn window_span(w:@Box<Window>)->Span<Residue>{span_from_tuple(w.as_snapshot()).span()}

#[derive(Copy,Drop)]
struct InputWindow{
    x0:ZP,x1:ZP,x2:ZP,x3:ZP,x4:ZP,x5:ZP,x6:ZP,x7:ZP,x8:ZP,x9:ZP,
    x10:ZP,x11:ZP,x12:ZP,x13:ZP,x14:ZP,x15:ZP,x16:ZP,x17:ZP,x18:ZP,x19:ZP,
    x20:ZP,x21:ZP,x22:ZP,x23:ZP,x24:ZP,x25:ZP,x26:ZP,x27:ZP,x28:ZP,x29:ZP,
    x30:ZP,x31:ZP,x32:ZP,x33:ZP,x34:ZP,x35:ZP,x36:ZP,x37:ZP,x38:ZP,x39:ZP,
    x40:ZP,x41:ZP,x42:ZP,x43:ZP,x44:ZP,x45:ZP,x46:ZP,x47:ZP,x48:ZP,x49:ZP,
    x50:ZP,x51:ZP,x52:ZP,x53:ZP,x54:ZP,x55:ZP,x56:ZP,x57:ZP,x58:ZP,x59:ZP,
    x60:ZP,x61:ZP,x62:ZP,x63:ZP,x64:ZP,x65:ZP,x66:ZP,x67:ZP,x68:ZP,x69:ZP,
    x70:ZP,x71:ZP,x72:ZP,x73:ZP,x74:ZP,x75:ZP,x76:ZP,x77:ZP,x78:ZP,x79:ZP,
    x80:ZP,x81:ZP,x82:ZP,x83:ZP,x84:ZP,x85:ZP,x86:ZP,x87:ZP,x88:ZP,x89:ZP,
    x90:ZP,x91:ZP,x92:ZP,x93:ZP,x94:ZP,x95:ZP,x96:ZP,x97:ZP,x98:ZP,x99:ZP,
    x100:ZP,x101:ZP,x102:ZP,x103:ZP,x104:ZP,x105:ZP,x106:ZP,x107:ZP,x108:ZP,x109:ZP,
    x110:ZP,x111:ZP,x112:ZP,x113:ZP,x114:ZP,x115:ZP,x116:ZP,x117:ZP,x118:ZP,x119:ZP,
    x120:ZP,x121:ZP,x122:ZP,x123:ZP,x124:ZP,x125:ZP,x126:ZP,x127:ZP,
}
mod input{
    use super::ZP;
    pub extern fn array_snapshot_multi_pop_front<T>(ref s:@Array<ZP>)->Option<@Box<T>> implicits(core::RangeCheck) nopanic;
}

type FoldS=ZB<0x248490710113639d94f628082e3a3036d3b4c0,0x32d8bda97d62ae815f6982edaa6cc836d3b4c0>;impl FoldSD of DivRemHelper<FoldS,Xe>{type DivT=ZB<0x49092050ef7cf5536c19143d7a3,0x65b17a88fbb0c1bb7d1abed91dc>;type RemT=IRA;}
