// 31 full-byte pairs plus one header filled with each pair's 17th byte.
pub fn unpack(mut wire: Span<felt252>, mut pairs: u32, tail: bool) -> Option<Span<u128>> {
    let mut nodes: Array<u128> = array![];
    while pairs > 0 {
        let mut header: u256 = (*wire.pop_front()?).into();
        let mut left = if pairs>31 { 31 } else { pairs };
        pairs -= left;
        while left > 0 {
            let pair: u256 = (*wire.pop_front()?).into();
            let b: u128 = (header % 256).try_into()?;
            header /= 256;
            nodes.append(pair.low);
            nodes.append((pair.high.into()*256_felt252 + b.into()).try_into()?);
            left -= 1;
        }
        if header != 0 { return None; }
    }
    if tail {
        let last: u256 = (*wire.pop_front()?).into();
        if last.high >= 0x10000000000000000 { return None; }
        nodes.append(last.low);
        nodes.append(last.high);
    }
    if !wire.is_empty() { return None; }
    Some(nodes.span())
}
