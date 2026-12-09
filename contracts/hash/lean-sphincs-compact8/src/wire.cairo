//! Unpack 241 pairs of nodes and a final node with three counters.
//! The group header restores each second node's missing low byte.
use corelib_imports::bounded_int::{bounded_int_div_rem, BoundedInt, DivRemHelper, UnitInt, upcast};

const BYTE: NonZero<UnitInt<256>> = 256;
impl ByByte of DivRemHelper<u128, UnitInt<256>> {
    type DivT = BoundedInt<0, 0xffffffffffffffffffffffffffffff>;
    type RemT = BoundedInt<0, 255>;
}

#[inline(always)]
fn pair(ref nodes: Array<u128>, word: felt252, extra: u128) -> Option<u128> {
    let pair: u256 = word.into();
    let (next, byte) = bounded_int_div_rem(extra, BYTE);
    let byte: felt252 = upcast(byte);
    let high: felt252 = pair.high.into() * 256 + byte;
    nodes.append(pair.low);
    nodes.append(high.try_into()?);
    Some(upcast(next))
}

pub fn unpack(mut wire: Span<felt252>) -> Option<(Span<u128>, u128)> {
    if wire.len() != 250 {
        return None;
    }
    let mut nodes: Array<u128> = array![];
    let mut groups = 0;
    while groups != 8 {
        let [head, v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23] = (*wire.multi_pop_front::<25>()?).unbox();
        let header: u256 = head.into();
        let mut extra = header.low;
        extra = pair(ref nodes, v0, extra)?;
        extra = pair(ref nodes, v1, extra)?;
        extra = pair(ref nodes, v2, extra)?;
        extra = pair(ref nodes, v3, extra)?;
        extra = pair(ref nodes, v4, extra)?;
        extra = pair(ref nodes, v5, extra)?;
        extra = pair(ref nodes, v6, extra)?;
        extra = pair(ref nodes, v7, extra)?;
        extra = pair(ref nodes, v8, extra)?;
        extra = pair(ref nodes, v9, extra)?;
        extra = pair(ref nodes, v10, extra)?;
        extra = pair(ref nodes, v11, extra)?;
        extra = pair(ref nodes, v12, extra)?;
        extra = pair(ref nodes, v13, extra)?;
        extra = pair(ref nodes, v14, extra)?;
        extra = pair(ref nodes, v15, extra)?;
        extra = header.high;
        extra = pair(ref nodes, v16, extra)?;
        extra = pair(ref nodes, v17, extra)?;
        extra = pair(ref nodes, v18, extra)?;
        extra = pair(ref nodes, v19, extra)?;
        extra = pair(ref nodes, v20, extra)?;
        extra = pair(ref nodes, v21, extra)?;
        extra = pair(ref nodes, v22, extra)?;
        extra = pair(ref nodes, v23, extra)?;
        if groups != 7 {
            let [v24, v25, v26, v27, v28, v29, v30] = (*wire.multi_pop_front::<7>()?).unbox();
            extra = pair(ref nodes, v24, extra)?;
            extra = pair(ref nodes, v25, extra)?;
            extra = pair(ref nodes, v26, extra)?;
            extra = pair(ref nodes, v27, extra)?;
            extra = pair(ref nodes, v28, extra)?;
            extra = pair(ref nodes, v29, extra)?;
            extra = pair(ref nodes, v30, extra)?;
        }
        if extra != 0 {
            return None;
        }
        groups += 1;
    }
    let last: u256 = (*wire.pop_front()?).into();
    if last.high >= 0x1000000000000000000000000 || !wire.is_empty() {
        return None;
    }
    nodes.append(last.low);
    Some((nodes.span(), last.high))
}
