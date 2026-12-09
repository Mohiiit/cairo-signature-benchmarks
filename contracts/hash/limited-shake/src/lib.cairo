// SP 800-230 initial draft, SHAKE-128-24, empty context and 32-byte transaction hash.
mod wire;
use core::integer::u128_byte_reverse;
const TWO_64: NonZero<u128> = 0x10000000000000000;
fn halves(value: u128) -> (u64, u64) {
    let (hi, lo) = DivRem::div_rem(value, TWO_64);
    (hi.try_into().unwrap(), lo.try_into().unwrap())
}
use core::poseidon::poseidon_hash_span;
use starknet::SyscallResultTrait;

fn address(kind: u128, key: u128, height: u128, index: u128) -> u128 {
    u128_byte_reverse(kind * 0x1000000000000000000000000 + key * 0x10000000000000000 + height * 0x100000000 + index)
}

fn append(ref lanes: Array<u64>, word: u128) {
    let (hi, lo) = halves(word);
    lanes.append(lo);
    lanes.append(hi);
}

// SHAKE256 with output of at most 32 bytes, over an integral number of 64-bit input lanes.
fn shake(mut lanes: Array<u64>) -> u256 {
    let left = 17 - lanes.len() % 17;
    if left == 1 {
        lanes.append(0x800000000000001f);
    } else {
        lanes.append(31);
        let mut i = 2;
        while i < left {
            lanes.append(0);
            i += 1;
        }
        lanes.append(0x8000000000000000);
    }
    starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall()
}

fn prefix(seed: u128, addr: u128) -> Array<u64> {
    let (s1, s0) = halves(seed);
    let (a1, a0) = halves(addr);
    array![s0, s1, 0, 0, a0, a1]
}

fn chain_hash(seed: u128, addr: u128, x: u128) -> u128 {
    let (s1, s0) = halves(seed);
    let (a1, a0) = halves(addr);
    let (hi, lo) = halves(x);
    let lanes = array![s0, s1, 0, 0, a0, a1, lo, hi, 31, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
    starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low
}

fn climb(seed: u128, kind: u128, key: u128, mut index: u128, mut node: u128, height: u128, ref nodes: Span<u128>) -> u128 {
    let mut z = 0;
    while z < height {
        let sibling = *nodes.pop_front().unwrap();
        let odd = index % 2;
        index /= 2;
        z += 1;
        let (x, y) = if odd == 0 { (node, sibling) } else { (sibling, node) };
        let (s1, s0) = halves(seed);
        let (a1, a0) = halves(address(kind, key, z, index));
        let (x1, x0) = halves(x);
        let (y1, y0) = halves(y);
        let lanes = array![s0, s1, 0, 0, a0, a1, x0, x1, y0, y1, 31, 0, 0, 0, 0, 0, 0x8000000000000000];
        node = starknet::syscalls::keccak_syscall(lanes.span()).unwrap_syscall().low;
    }
    node
}

fn message(seed: u128, root: u128, r: u128, hash: felt252) -> (u128, u128, u128) {
    let m: u256 = hash.into();
    let mut lanes = array![];
    append(ref lanes, r);
    append(ref lanes, seed);
    append(ref lanes, root);
    // Prefix the big-endian message with 00 00, then the SHAKE delimiter.
    let top = u128_byte_reverse(m.high);
    let bottom = u128_byte_reverse(m.low);
    let p: u128 = 0x10000000000000000000000000000;
    append(ref lanes, (top % p) * 65536);
    append(ref lanes, (bottom % p) * 65536 + top / p);
    lanes.append((bottom / p + 31 * 65536).try_into().unwrap());
    let digest = starknet::syscalls::keccak_syscall(
        array![*lanes.at(0), *lanes.at(1), *lanes.at(2), *lanes.at(3), *lanes.at(4), *lanes.at(5),
               *lanes.at(6), *lanes.at(7), *lanes.at(8), *lanes.at(9), *lanes.at(10), 0, 0, 0, 0, 0, 0x8000000000000000].span()
    ).unwrap_syscall();
    let left = u128_byte_reverse(digest.low);
    let right = u128_byte_reverse(digest.high);
    (left / 256, (left % 256) * 65536 + right / p, (right / 0x10000000000000000000000) % 0x400000)
}

fn verify(expected: felt252, hash: felt252, signature: Span<felt252>) -> Option<bool> {
    if signature.len() != 127 || poseidon_hash_span(signature.slice(0, 2)) != expected {
        return None;
    }
    let seed: u128 = (*signature.at(0)).try_into()?;
    let root: u128 = (*signature.at(1)).try_into()?;
    let mut nodes = wire::unpack(signature.slice(2, 125))?;
    let r = *nodes.pop_front()?;
    let (mut md, last, key) = message(seed, root, r, hash);
    let mut roots = prefix(seed, address(4, key, 0, 0));
    let mut i: u128 = 0;
    let mut scale: u128 = 0x1000000000000000000000000;
    while i < 6 {
        let position = if i == 5 { last } else { md / scale };
        if i < 5 {
            md %= scale;
            scale /= 0x1000000;
        }
        let index = i * 0x1000000 + position;
        let leaf = chain_hash(seed, address(3, key, 0, index), *nodes.pop_front()?);
        append(ref roots, climb(seed, 3, key, index, leaf, 24, ref nodes));
        i += 1;
    }
    let mut digits = u128_byte_reverse(shake(roots).low);
    let mut checksum: u128 = 0;
    let mut tips = prefix(seed, address(1, key, 0, 0));
    let mut chain: u128 = 0;
    let high: u128 = 0x40000000000000000000000000000000;
    while chain < 68 {
        if chain == 64 {
            digits = checksum * 0x1000000000000000000000000000000;
        }
        let mut j = digits / high;
        digits = (digits % high) * 4;
        checksum += 3 - j;
        let mut node = *nodes.pop_front()?;
        while j < 3 {
            node = chain_hash(seed, address(0, key, chain, j), node);
            j += 1;
        }
        append(ref tips, node);
        chain += 1;
    }
    let recovered = climb(seed, 2, 0, key, shake(tips).low, 22, ref nodes);
    Some(nodes.is_empty() && recovered == root)
}

#[starknet::contract]
pub mod LimitedShake {
    #[storage]
    struct Storage {}
    #[external(v0)]
    fn verify_falcon(self: @ContractState, expected: felt252, hash: felt252, signature: Span<felt252>) -> bool {
        super::verify(expected, hash, signature).unwrap_or(false)
    }
}
