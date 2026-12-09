// Combinatorial CS-WOTS+ unranking, according to the actual 128s C submission.
// Rows 0 through 21 suffice. The largest coefficient of row 21 fits in 128 bits.
use core::integer::u128_byte_reverse;
const WIDTH: u32 = 793;
const B64: u128 = 0x10000000000000000;

pub fn counts() -> Span<u128> {
    let mut table = array![1_u128];
    while table.len() < WIDTH { table.append(0); }
    let mut row = 0_u32;
    while row < 21 {
        let mut sum = 0_felt252;
        let mut j = 0_u32;
        while j < WIDTH {
            let idx = row * WIDTH + j;
            sum += (*table.at(idx)).into();
            if j >= 73 { sum -= (*table.at(idx-73)).into(); }
            table.append(sum.try_into().unwrap());
            j += 1;
        }
        row += 1;
    }
    table.span()
}

pub fn digits(msg: u128, table: Span<u128>) -> Option<Span<u128>> {
    let reversed = u128_byte_reverse(msg);
    // The C signer reads two big-endian 64-bit words, low limb first.
    let mut rank = (reversed%B64)*B64 + reversed/B64;
    let mut out = array![];
    let mut sum = 792_u32;
    let mut n = 22_u32;
    while n != 0 {
        n -= 1;
        let mut j = 0_u32;
        loop {
            if j > sum || j >= 73 { return None; }
            let count = *table.at(n*WIDTH + sum - j);
            if rank < count { break; }
            rank -= count;
            j += 1;
        };
        out.append(j.into());
        sum -= j;
    }
    if rank != 0 || sum != 0 { return None; }
    Some(out.span())
}
