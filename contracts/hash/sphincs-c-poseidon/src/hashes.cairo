use core::poseidon::hades_permutation;
pub trait Engine {
    type Prefix;
    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix;
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128;
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128;
    fn many(words: Span<u128>, extra: Option<u32>) -> u256;
}

// Experimental sponge over Starknet Hades. One felt per LE 16-byte chunk.
// The capacity binds the scheme, version and exact byte length before absorption.
const DOMAIN: felt252 = 'MADARA_PC128F_POS_V1' * 0x100000000;
const B64: felt252 = 0x10000000000000000;
pub type Triple = (felt252, felt252, felt252);

#[inline(always)]
fn first_half(word: felt252) -> u128 {
    let x: u256 = word.into();
    x.low
}

pub impl Poseidon of Engine {
    type Prefix = (Triple, Triple, felt252);

    fn prefix(seed: u128, tree: u128, addr: u128) -> Self::Prefix {
        let f = hades_permutation(seed.into(), tree.into(), DOMAIN + 64);
        let h = hades_permutation(seed.into(), tree.into(), DOMAIN + 80);
        (f, h, addr.into())
    }

    #[inline(always)]
    fn f(prefix: @Self::Prefix, addr: u64, x: u128) -> u128 {
        let ((a, b, c), _, lo) = *prefix;
        let (d, _, _) = hades_permutation(a + lo + addr.into() * B64, b + x.into(), c);
        first_half(d)
    }

    #[inline(always)]
    fn h(prefix: @Self::Prefix, addr: u64, x: u128, y: u128) -> u128 {
        let (_, (a, b, c), lo) = *prefix;
        let (d, e, f) = hades_permutation(a + lo + addr.into() * B64, b + x.into(), c);
        let (g, _, _) = hades_permutation(d + y.into(), e, f);
        first_half(g)
    }

    fn many(mut words: Span<u128>, extra: Option<u32>) -> u256 {
        let n: felt252 = words.len().into();
        let mut c = DOMAIN + n * 16 + if extra.is_some() { 4 } else { 0 };
        let mut a = 0_felt252;
        let mut b = 0_felt252;
        while words.len() >= 2 {
            let [x, y] = (*words.multi_pop_front::<2>().unwrap()).unbox();
            let (u, v, w) = hades_permutation(a + x.into(), b + y.into(), c);
            a = u;
            b = v;
            c = w;
        }
        let e: felt252 = extra.unwrap_or(0).into();
        let (u, v, _) = if let Some(last) = words.pop_front() {
            hades_permutation(a + (*last).into(), b + e, c)
        } else if extra.is_some() {
            hades_permutation(a + e, b, c)
        } else {
            (a,b,c)
        };
        u256 { low: first_half(u), high: first_half(v) }
    }
}

pub type Prefix = (Triple, Triple, felt252);
pub fn chain(prefix:@Prefix, index:u128, start:u128, mut node:u128) -> u128 {
    let ((a,b,c),_,lo)=*prefix;
    let base=a+lo+index.into()*0x10000000000000000000000;
    let digit:felt252=start.into();
    if digit != 15 {
        if digit != 14 {
            if digit != 13 {
                if digit != 12 {
                    if digit != 11 {
                        if digit != 10 {
                            if digit != 9 {
                                if digit != 8 {
                                    if digit != 7 {
                                        if digit != 6 {
                                            if digit != 5 {
                                                if digit != 4 {
                                                    if digit != 3 {
                                                        if digit != 2 {
                                                            if digit != 1 {

        let (o,_,_)=hades_permutation(base+0,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+1329227995784915872903807060280344576,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+2658455991569831745807614120560689152,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+3987683987354747618711421180841033728,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+5316911983139663491615228241121378304,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+6646139978924579364519035301401722880,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+7975367974709495237422842361682067456,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+9304595970494411110326649421962412032,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+10633823966279326983230456482242756608,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+11963051962064242856134263542523101184,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+13292279957849158729038070602803445760,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+14621507953634074601941877663083790336,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+15950735949418990474845684723364134912,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+17279963945203906347749491783644479488,b+node.into(),c);
        node=first_half(o);
    }

        let (o,_,_)=hades_permutation(base+18609191940988822220653298843924824064,b+node.into(),c);
        node=first_half(o);
    }

    node
}
