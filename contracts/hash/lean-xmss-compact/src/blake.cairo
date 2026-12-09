use core::blake::{blake2s_compress, blake2s_finalize};
use core::num::traits::DivRem;
use super::XmssHash;

// Sequential, unkeyed BLAKE2s-256. Each hash is truncated after computing the full 256-bit digest.
const INIT: [u32; 8] = [
    0x6b08e647, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
];

fn words(v: u128) -> (u32, u32, u32, u32) {
    let (tail, a) = DivRem::div_rem(v, 0x100000000);
    let (tail, b) = DivRem::div_rem(tail, 0x100000000);
    let (d, c) = DivRem::div_rem(tail, 0x100000000);
    (a.try_into().unwrap(), b.try_into().unwrap(), c.try_into().unwrap(), d.try_into().unwrap())
}

fn block(x: u128, y: u128, z: u128, w: u128) -> Box<[u32; 16]> {
    let (a, b, c, d) = words(x);
    let (e, f, g, h) = words(y);
    let (i, j, k, l) = words(z);
    let (m, n, o, p) = words(w);
    BoxTrait::new([a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p])
}

fn truncate(output: Box<[u32; 8]>) -> u128 {
    let [a,b,c,d,_,_,_,_] = output.unbox();
    let base = 0x100000000_u128;
    ((d.into() * base + c.into()) * base + b.into()) * base + a.into()
}

pub impl BlakeHash of XmssHash {
    fn pair(pp: u128, address: u64, left: u128, right: u128) -> u128 {
        truncate(blake2s_finalize(BoxTrait::new(INIT),64,block(pp,address.into(),left,right)))
    }

    fn message(pp: u128, address: u64, first: u128, second: u128, randomizer: u128) -> u128 {
        let state = blake2s_compress(BoxTrait::new(INIT),64,block(pp,address.into(),first,second));
        truncate(blake2s_finalize(state,80,block(randomizer,0,0,0)))
    }

    fn leaf(pp: u128, address: u64, tips: Span<u128>) -> u128 {
        let start = block(pp,address.into(),*tips.at(0),*tips.at(1));
        let mut state = blake2s_compress(BoxTrait::new(INIT),64,start);
        let mut i: u32 = 2;
        let mut size: u32 = 64;
        while i < 62 {
            let data = block(*tips.at(i),*tips.at(i+1),*tips.at(i+2),*tips.at(i+3));
            size += 64;
            state = blake2s_compress(state,size,data);
            i += 4;
        }
        truncate(blake2s_finalize(state,1056,block(*tips.at(62),*tips.at(63),0,0)))
    }
}
