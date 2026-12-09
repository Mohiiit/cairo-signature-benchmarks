const TWO_120: u128 = 0x1000000000000000000000000000000;
const BYTE: NonZero<u128> = 256;

pub fn unpack(mut wire: Span<felt252>) -> Option<Span<u128>> {
    if wire.len() != 125 {
        return None;
    }
    let mut nodes: Array<u128> = array![];
    let mut left: usize = 120;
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
    nodes.append((*wire.pop_front()?).try_into()?);
    Some(nodes.span())
}
