use snforge_std::fs::{read_txt,FileTrait};
mod pcs;

fn read(name:ByteArray)->Span<u64> {
    let mut out=array![];
    for v in read_txt(@FileTrait::new(name)).span() { out.append((*v).try_into().unwrap()); };
    out.span()
}
fn same(a:Span<u64>,b:Span<u64>){
    assert(a.len()==b.len(),'length mismatch');
    let mut k=0_u32;
    while k<a.len() {
        if *a.at(k)!=*b.at(k) {println!("bad {} {} {}",k,*a.at(k),*b.at(k));panic!("mismatch");}
        k+=1;
    };
}
fn xof(input:Span<u64>,n:u32)->Array<u64>{
    let mut out=array![];
    if *input.at(1)==6808140360789950362 {
        let t=read("fixtures/0x1.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    if *input.at(1)==4613311721912217915 {
        let t=read("fixtures/0x2.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    if *input.at(1)==13679463941109729412 {
        let t=read("fixtures/1x1.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    if *input.at(1)==13995217061197498065 {
        let t=read("fixtures/1x2.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    if *input.at(1)==3455672210862770437 {
        let t=read("fixtures/2x1.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    if *input.at(1)==8130435205005577425 {
        let t=read("fixtures/2x2.txt");
        assert(n==4,'bad XOF count');
        same(input,t.slice(0,t.len()-4));
        out.append_span(t.slice(t.len()-4,4));
        return out;
    }
    panic!("unknown prefix");
}
fn decs(salt:Span<u64>,points:Span<u64>,evals:Span<u64>,proof:Span<u64>)->Array<u64>{
    let mut out=array![];
    if *salt.at(0)==4798450091519530227 {
        let t=read("fixtures/0out.txt");
        same(salt,t.slice(0,4));
        same(points,t.slice(4,17));
        same(evals,t.slice(21,255));
        same(proof,t.slice(276,t.len()-576));
        out.append_span(t.slice(t.len()-300,300));
        return out;
    }
    if *salt.at(0)==10831736974155785682 {
        let t=read("fixtures/1out.txt");
        same(salt,t.slice(0,4));
        same(points,t.slice(4,17));
        same(evals,t.slice(21,255));
        same(proof,t.slice(276,t.len()-576));
        out.append_span(t.slice(t.len()-300,300));
        return out;
    }
    if *salt.at(0)==15676235162519810209 {
        let t=read("fixtures/2out.txt");
        same(salt,t.slice(0,4));
        same(points,t.slice(4,17));
        same(evals,t.slice(21,255));
        same(proof,t.slice(276,t.len()-576));
        out.append_span(t.slice(t.len()-300,300));
        return out;
    }
    panic!("unknown prefix");
}
#[test]
fn vector0(){
    let t=read("fixtures/0in.txt");
    let v=pcs::pcs(t.slice(0,4),t.slice(4,2),t.slice(6,4),t.slice(10,88),t.slice(98,t.len()-98));
    let out=read("fixtures/0out.txt");
    same(v.span(),out.slice(out.len()-300,300));
}
#[test]
fn vector1(){
    let t=read("fixtures/1in.txt");
    let v=pcs::pcs(t.slice(0,4),t.slice(4,2),t.slice(6,4),t.slice(10,88),t.slice(98,t.len()-98));
    let out=read("fixtures/1out.txt");
    same(v.span(),out.slice(out.len()-300,300));
}
#[test]
fn vector2(){
    let t=read("fixtures/2in.txt");
    let v=pcs::pcs(t.slice(0,4),t.slice(4,2),t.slice(6,4),t.slice(10,88),t.slice(98,t.len()-98));
    let out=read("fixtures/2out.txt");
    same(v.span(),out.slice(out.len()-300,300));
}
