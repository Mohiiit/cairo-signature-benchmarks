use core::num::traits::DivRem;

fn split(v: u128) -> (u64,u64) {
    let (hi,lo) = DivRem::div_rem(v, 0x10000000000000000);
    (hi.try_into().unwrap(),lo.try_into().unwrap())
}
use starknet::SyscallResultTrait;
use super::XmssHash;

fn append(ref a: Array<u64>, x: u128) {
    let (hi, lo) = split(x);
    a.append(lo);
    a.append(hi);
}

// Rate 136 bytes. A delimited suffix of 0x1f selects SHAKE256 and 0x06 selects SHA3-256.
// The first squeeze suffices for both. Input words and the returned digest are little-endian.
pub impl SpongeHash<const DOMAIN: u64> of XmssHash {
    fn pair(pp: u128, address: u64, left: u128, right: u128) -> u128 {
        let (ph, pl) = split(pp);
        let (lh, ll) = split(left);
        let (rh, rl) = split(right);
        let input = array![pl, ph, address, 0, ll, lh, rl, rh, DOMAIN, 0, 0, 0, 0, 0, 0, 0, 0x8000000000000000];
        starknet::syscalls::keccak_syscall(input.span()).unwrap_syscall().low
    }

    fn message(pp: u128, address: u64, first: u128, second: u128, randomizer: u128) -> u128 {
        let (ph, pl) = split(pp);
        let mut data = array![pl, ph, address, 0];
        append(ref data, first);
        append(ref data, second);
        append(ref data, randomizer);
        // 80 bytes = 10 lanes. Pad to 17 lanes.
        data.append(DOMAIN);
        data.append(0);
        data.append(0);
        data.append(0);
        data.append(0);
        data.append(0);
        data.append(0x8000000000000000);
        starknet::syscalls::keccak_syscall(data.span()).unwrap_syscall().low
    }

    fn leaf(pp: u128, address: u64, tips: Span<u128>) -> u128 {
        let (ph, pl) = split(pp);
        let mut data = array![pl, ph, address, 0];
        for tip in tips {
            append(ref data, *tip);
        }
        // 1056 bytes = 132 lanes. Pad to 8 * 17 lanes.
        data.append(DOMAIN);
        data.append(0);
        data.append(0);
        data.append(0x8000000000000000);
        starknet::syscalls::keccak_syscall(data.span()).unwrap_syscall().low
    }
}
