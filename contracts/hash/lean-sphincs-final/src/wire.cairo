//! Unpack 241 pairs of nodes and a final node with three counters.
//! The group header restores each second node's missing high byte.
use corelib_imports::bounded_int::{bounded_int_div_rem, BoundedInt, DivRemHelper, UnitInt, upcast};

const BYTE: NonZero<UnitInt<256>> = 256;
impl ByByte of DivRemHelper<u128, UnitInt<256>> {
    type DivT = BoundedInt<0, 0xffffffffffffffffffffffffffffff>;
    type RemT = BoundedInt<0, 255>;
}

#[inline(always)]
fn pair(ref nodes: Array<u128>, ref wire: Span<felt252>, extra: u128) -> Option<u128> {
    let pair: u256 = (*wire.pop_front()?).into();
    if pair.high >= 0x1000000000000000000000000000000 {
        return None;
    }
    let (next, byte) = bounded_int_div_rem(extra, BYTE);
    let byte: felt252 = upcast(byte);
    let high: felt252 = pair.high.into() + byte * 0x1000000000000000000000000000000;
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
        let header: u256 = (*wire.pop_front()?).into();
        let mut extra = header.low;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = header.high;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        extra = pair(ref nodes, ref wire, extra)?;
        if groups != 7 {
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
            extra = pair(ref nodes, ref wire, extra)?;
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
