//! 241 pairs of 16-byte nodes, 8 group headers, and a final node with three counters.
//! A pair stores its low 31 bytes in one felt. The group header carries one extra
//! byte per pair. Reject non-canonical high bits and unused bytes in the final header.
const TWO_120: u128 = 0x1000000000000000000000000000000;
const BYTE: NonZero<u128> = 256;

pub fn unpack(mut wire: Span<felt252>) -> Option<(Span<u128>, u128)> {
    if wire.len() != 250 {
        return None;
    }
    let mut nodes: Array<u128> = array![];
    let mut left: usize = 241;
    while left != 0 {
        let header: u256 = (*wire.pop_front()?).into();
        let mut extra = header.low;
        let mut i: usize = 0;
        while i < 31 && left != 0 {
            if i == 16 {
                extra = header.high;
            }
            let pair: u256 = (*wire.pop_front()?).into();
            if pair.high >= TWO_120 {
                return None;
            }
            let (next, byte) = DivRem::div_rem(extra, BYTE);
            extra = next;
            nodes.append(pair.low);
            nodes.append(pair.high + byte * TWO_120);
            i += 1;
            left -= 1;
        }
        if extra != 0 {
            return None;
        }
    }
    let last: u256 = (*wire.pop_front()?).into();
    if last.high >= 0x1000000000000000000000000 || !wire.is_empty() {
        return None;
    }
    nodes.append(last.low);
    Some((nodes.span(), last.high))
}
