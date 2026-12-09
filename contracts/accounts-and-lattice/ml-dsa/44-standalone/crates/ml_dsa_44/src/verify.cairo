use crate::kc0::shake256;
use crate::nt0::ntt;
use crate::pk0::{hint_valid,t1_scaled_by,use_hints_words_residue,z_unpack};
use crate::sa0::{ball_offsets_bytes,expand_a};
pub const PK_BYTES:u32=1312;
pub const SIG_BYTES:u32=2420;
const C_TILDE_BYTES:u32=32;
const T1_BYTES:u32=320;
const Z_BYTES:u32=576;
const HINT_AT:u32=2336;
const OMEGA:u32=80;
use corelib_imports::bounded_int::upcast;
pub fn verify_internal(pk:Span<u8>,message_prime:Span<u8>,sig:Span<u8>)->bool{
if pk.len()!=PK_BYTES{
return false;
}
let tr=shake256(pk,64);
let mut input:Array<u8>=array![];
input.append_span(tr.span());
input.append_span(message_prime);
let mu=shake256(input.span(),64);
verify_mu(pk,mu.span(),sig)
}
pub fn verify_mu(pk:Span<u8>,mu:Span<u8>,sig:Span<u8>)->bool{
verify_mu_z(pk,mu,sig,Option::None,Option::None)
}
pub fn verify_mu_z(
pk:Span<u8>,mu:Span<u8>,sig:Span<u8>,zf:Option<Span<felt252>>,
pre:Option<(Span<Span<crate::sa0::C24>>,Span<felt252>)>,
)->bool{
verify_mu_w(pk,mu,sig,zf,pre,None,None)
}
pub fn verify_mu_w(
pk:Span<u8>,mu:Span<u8>,sig:Span<u8>,zf:Option<Span<felt252>>,
pre:Option<(Span<Span<crate::sa0::C24>>,Span<felt252>)>,muw:Option<Span<u128>>,ctv:Option<u256>,
)->bool{
let sig_len=if ctv.is_some(){
OMEGA+4
}else if zf.is_some(){
C_TILDE_BYTES+OMEGA+4
}else{
SIG_BYTES
};
if(pre.is_none()&&pk.len()!=PK_BYTES)||sig.len()!=sig_len||(muw.is_none()&&mu.len()!=64){
return false;
}
let hint=sig.slice(sig_len-OMEGA-4,OMEGA+4);
if !hint_valid(hint){
return false;
}
let mut z_hat:Array<Span<crate::nttu::Residue>>=array![];
match zf{
Some(zs)=>{
let mut j=0;
while j !=4{
z_hat.append(ntt(zs.slice(256*j,256)).span());
j+=1;
}
},
None=>{
let mut j=0;
while j !=4{
match z_unpack(sig.slice(C_TILDE_BYTES+Z_BYTES*j,Z_BYTES)){
Some(z)=>z_hat.append(ntt(z.span()).span()),
None=>{break;},
}
j+=1;
}
},
}
if z_hat.len()!=4{
return false;
}
let z_hat=z_hat.span();
let(a_hat,t1s)=match pre{
Some((a,t))=>(a,Some(t)),
None=>(expand_a(pk.slice(0,32)).span(),None),
};
let c_tilde=if ctv.is_some(){
sig.slice(0,0)
}else{
sig.slice(0,C_TILDE_BYTES)
};
let offs=match ctv{
Some(v)=>{
let n64:NonZero<u128>=0x10000000000000000_u128.try_into().unwrap();
let(l1,l0)=DivRem::div_rem(v.low,n64);
let(l3,l2)=DivRem::div_rem(v.high,n64);
crate::sa0::ball_offsets_lanes(l0,l1,l2,l3)
},
None=>ball_offsets_bytes(c_tilde),
};
let f:Span<felt252>=match t1s{
Some(t)=>t,
None=>{
let mut rows:Array<felt252>=array![];
let mut sc:felt252=1;
let mut i=0;
while i !=4{
t1_scaled_by(pk.slice(32+T1_BYTES*i,T1_BYTES),sc,ref rows);
sc*=0x40000;
i+=1;
}
crate::ct::slices(rows.span()).span()
},
};
let corr=crate::ct::corrections(crate::ct::sum39(f,offs.span()).span());
let mut h_input:Array<u64>=array![];
if let Some(w)=muw{
for l in w{
h_input.append((*l).try_into().unwrap());
}
}
let mut mb=mu;
while let Some(g)=mb.multi_pop_front::<8>(){
let[b0,b1,b2,b3,b4,b5,b6,b7]=(*g).unbox();
let v:felt252=b0.into()+0x100*b1.into()+0x10000*b2.into()+0x1000000*b3.into()
+0x100000000*b4.into()+0x10000000000*b5.into()+0x1000000000000*b6.into()
+0x100000000000000*b7.into();
h_input.append(v.try_into().unwrap());
}
let mut first:u32=0;
let mut i=0;
while i !=4{
let w_approx=crate::nttu::intt_row(a_hat.slice(4*i,4),z_hat,corr.at(i).span());
let end:u32=(*hint.at(OMEGA+i)).into();
use_hints_words_residue(w_approx.span(),hint.slice(first,end-first),ref h_input);
first=end;
i+=1;
}
if let Some(v)=ctv{
return crate::kc0::shake256_32_words(h_input.span())==v;
}
let mut ct=c_tilde;
let mut low:u128=0;
let mut high:u128=0;
let mut scale:u128=1;
let mut k=0;
while k !=16{
low+=(*ct.pop_front().unwrap()).into()*scale;
if k !=15{
scale*=256;
}
k+=1;
}
scale=1;
k=0;
while k !=16{
high+=(*ct.pop_front().unwrap()).into()*scale;
if k !=15{
scale*=256;
}
k+=1;
}
crate::kc0::shake256_32_words(h_input.span())==u256{low,high}
}
pub fn m_lanes(mh:felt252)->[u128;5]{
let v:u256=mh.into();
let r1=core::integer::u128_byte_reverse(v.high);
let r2=core::integer::u128_byte_reverse(v.low);
let n48:NonZero<u128>=0x1000000000000_u128.try_into().unwrap();
let n64:NonZero<u128>=0x10000000000000000_u128.try_into().unwrap();
let(r1h,r1l)=DivRem::div_rem(r1,n48);
let(carry,l9)=DivRem::div_rem(r1h,n64);
let(r2h,r2l)=DivRem::div_rem(r2,n48);
let(top,l11)=DivRem::div_rem(r2h,n64);
[r1l*0x10000,l9,carry+r2l*0x10000,l11,top+0x1f0000]
}
pub fn verify_felts(pk:Span<felt252>,sig:Span<felt252>,mh:felt252)->bool{
if sig.len()!=79{
return false;
}
let z=match crate::zread::z_from_felts_typed(sig){
Some(z)=>z,
None=>{return false;},
};
let f0:u256=(*sig.at(0)).into();
if f0.high>=0x1000000000000000000000000000000{
return false;
}
let f1:u256=(*sig.at(1)).into();
let(_,b31)=DivRem::div_rem(f1.low,256_u128.try_into().unwrap());
let ctv=u256{low:f0.low,high:f0.high+b31*0x1000000000000000000000000000000};
let tail=match crate::pk0::hint_bytes(sig){
Some(b)=>b,
None=>{return false;},
};
let hint=tail.span();
let lanes=match crate::pk0::pk_lanes(pk){
Some(l)=>l,
None=>{return false;},
};
if !hint_valid(hint){
return false;
}
let(tr,a0,a1)=crate::x2::tr_a01(lanes.span());
let mut a_hat:Array<Span<crate::sa0::C24>>=array![a0,a1];
crate::x2::expand_a_from(upcast(*lanes.at(0)),upcast(*lanes.at(1)),upcast(*lanes.at(2)),upcast(*lanes.at(3)),1,ref a_hat);
let n64:NonZero<u128>=0x10000000000000000_u128.try_into().unwrap();
let(c1,c0)=DivRem::div_rem(ctv.low,n64);
let(c3,c2)=DivRem::div_rem(ctv.high,n64);
let(muw,offs)=crate::x2::mu_ball(tr.span(),m_lanes(mh),[c0,c1,c2,c3]);
let f=crate::pk0::slices_from_lanes(lanes.span());
verify_core(hint,z.span(),a_hat.span(),f.span(),muw,ctv,offs.span())
}
pub(crate) fn verify_core(
hint:Span<u8>,zs:Span<crate::nttu::ZCoeff>,a_hat:Span<Span<crate::sa0::C24>>,f:Span<felt252>,
muw:Array<u64>,ctv:u256,offs:Span<u32>,
)->bool{
let z_hat=array![
crate::nttu::ntt_z(zs.slice(0,256)).span(),crate::nttu::ntt_z(zs.slice(256,256)).span(),
crate::nttu::ntt_z(zs.slice(512,256)).span(),crate::nttu::ntt_z(zs.slice(768,256)).span(),
];
let z_hat=z_hat.span();
let corr=crate::ct::typed_corrections(crate::ct::sum39(f,offs).span());
let mut h_input:Array<u64>=muw;
let mut first:u32=0;
let w_approx=crate::nttu::intt_row(a_hat.slice(0,4),z_hat,corr.at(0).span());
let end:u32=(*hint.at(OMEGA+0)).into();
crate::pk0::use_hints_words_shifted(w_approx.span(),hint.slice(first,end-first),ref h_input);
first=end;
let w_approx=crate::nttu::intt_row(a_hat.slice(4,4),z_hat,corr.at(1).span());
let end:u32=(*hint.at(OMEGA+1)).into();
crate::pk0::use_hints_words_shifted(w_approx.span(),hint.slice(first,end-first),ref h_input);
first=end;
let w_approx=crate::nttu::intt_row(a_hat.slice(8,4),z_hat,corr.at(2).span());
let end:u32=(*hint.at(OMEGA+2)).into();
crate::pk0::use_hints_words_shifted(w_approx.span(),hint.slice(first,end-first),ref h_input);
first=end;
let w_approx=crate::nttu::intt_row(a_hat.slice(12,4),z_hat,corr.at(3).span());
let end:u32=(*hint.at(OMEGA+3)).into();
crate::pk0::use_hints_words_shifted(w_approx.span(),hint.slice(first,end-first),ref h_input);
h_input.append(0x1f);
h_input.append_span(array![0,0,0,0,0,0,0,0,0,0,0,0,0,0x8000000000000000].span());
starknet::SyscallResultTrait::unwrap_syscall(starknet::syscalls::keccak_syscall(h_input.span()))==ctv
}
