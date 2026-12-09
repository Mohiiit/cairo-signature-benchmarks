pub const Q:u32=8380417;
const Q_FELT:felt252=8380417;
const Q128:u128=8380417;
const N_INV:felt252=8347681;
const N_INV_ZETA1:felt252=46690;
const Q_SQUARED:felt252=70231389093889;
pub(crate)const FWD_OFF_0:felt252=70231389093889;
pub(crate)const FWD_OFF_1:felt252=588568397327431065602;
pub(crate)const FWD_OFF_2:felt252=4932449191193955195930181636;
pub(crate)const FWD_OFF_3:felt252=41335985985967263615166820925603848;
pub(crate)const INV_OFF_0:felt252=8380417;
pub(crate)const INV_OFF_1:felt252=140462761426944;
pub(crate)const INV_OFF_2:felt252=2354272676301716324353;
pub(crate)const INV_OFF_3:felt252=39459568809683448624138141696;
pub fn ntt(w:Span<felt252>)->Array<crate::nttu::Residue>{
crate::nttu::ntt(w)
}
use crate::sa0::C24;
type Prod=ZB<0,140600041021440>;
type Sum2=ZB<0,281200082042880>;
type Sum3=ZB<0,421800123064320>;
impl PM of MulHelper<C24,crate::nttu::Residue>{type Result=Prod;}
impl PA2 of AddHelper<Prod,Prod>{type Result=Sum2;}
impl PA3 of AddHelper<Sum2,Prod>{type Result=Sum3;}
impl PA4 of AddHelper<Sum3,Prod>{type Result=crate::nttu::RowSum;}
#[inline(always)]
fn dot4(a0:C24,z0:crate::nttu::Residue,a1:C24,z1:crate::nttu::Residue,a2:C24,z2:crate::nttu::Residue,a3:C24,z3:crate::nttu::Residue)->crate::nttu::RowSum{
zq::add(zq::add(zq::add(zq::mul(a0,z0),zq::mul(a1,z1)),zq::mul(a2,z2)),zq::mul(a3,z3))
}
use corelib_imports::bounded_int::{AddHelper,BoundedInt as ZB,MulHelper,UnitInt as ZU,bounded_int as zq};
#[inline(always)]
pub(crate)fn row_block32(ref a0:Span<C24>,ref a1:Span<C24>,ref a2:Span<C24>,ref a3:Span<C24>,ref z0:Span<crate::nttu::Residue>,ref z1:Span<crate::nttu::Residue>,ref z2:Span<crate::nttu::Residue>,ref z3:Span<crate::nttu::Residue>,qn:NonZero<ZU<8380417>>)->(crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum,crate::nttu::RowSum){
let ga0=a0.multi_pop_front::<32>().unwrap();
let[a0_0,a0_1,a0_2,a0_3,a0_4,a0_5,a0_6,a0_7,a0_8,a0_9,a0_10,a0_11,a0_12,a0_13,a0_14,a0_15,a0_16,a0_17,a0_18,a0_19,a0_20,a0_21,a0_22,a0_23,a0_24,a0_25,a0_26,a0_27,a0_28,a0_29,a0_30,a0_31]=(*ga0).unbox();
let[a1_0,a1_1,a1_2,a1_3,a1_4,a1_5,a1_6,a1_7,a1_8,a1_9,a1_10,a1_11,a1_12,a1_13,a1_14,a1_15,a1_16,a1_17,a1_18,a1_19,a1_20,a1_21,a1_22,a1_23,a1_24,a1_25,a1_26,a1_27,a1_28,a1_29,a1_30,a1_31]=(*a1.multi_pop_front::<32>().unwrap()).unbox();
let[a2_0,a2_1,a2_2,a2_3,a2_4,a2_5,a2_6,a2_7,a2_8,a2_9,a2_10,a2_11,a2_12,a2_13,a2_14,a2_15,a2_16,a2_17,a2_18,a2_19,a2_20,a2_21,a2_22,a2_23,a2_24,a2_25,a2_26,a2_27,a2_28,a2_29,a2_30,a2_31]=(*a2.multi_pop_front::<32>().unwrap()).unbox();
let[a3_0,a3_1,a3_2,a3_3,a3_4,a3_5,a3_6,a3_7,a3_8,a3_9,a3_10,a3_11,a3_12,a3_13,a3_14,a3_15,a3_16,a3_17,a3_18,a3_19,a3_20,a3_21,a3_22,a3_23,a3_24,a3_25,a3_26,a3_27,a3_28,a3_29,a3_30,a3_31]=(*a3.multi_pop_front::<32>().unwrap()).unbox();
let[z0_0,z0_1,z0_2,z0_3,z0_4,z0_5,z0_6,z0_7,z0_8,z0_9,z0_10,z0_11,z0_12,z0_13,z0_14,z0_15,z0_16,z0_17,z0_18,z0_19,z0_20,z0_21,z0_22,z0_23,z0_24,z0_25,z0_26,z0_27,z0_28,z0_29,z0_30,z0_31]=(*z0.multi_pop_front::<32>().unwrap()).unbox();
let[z1_0,z1_1,z1_2,z1_3,z1_4,z1_5,z1_6,z1_7,z1_8,z1_9,z1_10,z1_11,z1_12,z1_13,z1_14,z1_15,z1_16,z1_17,z1_18,z1_19,z1_20,z1_21,z1_22,z1_23,z1_24,z1_25,z1_26,z1_27,z1_28,z1_29,z1_30,z1_31]=(*z1.multi_pop_front::<32>().unwrap()).unbox();
let[z2_0,z2_1,z2_2,z2_3,z2_4,z2_5,z2_6,z2_7,z2_8,z2_9,z2_10,z2_11,z2_12,z2_13,z2_14,z2_15,z2_16,z2_17,z2_18,z2_19,z2_20,z2_21,z2_22,z2_23,z2_24,z2_25,z2_26,z2_27,z2_28,z2_29,z2_30,z2_31]=(*z2.multi_pop_front::<32>().unwrap()).unbox();
let[z3_0,z3_1,z3_2,z3_3,z3_4,z3_5,z3_6,z3_7,z3_8,z3_9,z3_10,z3_11,z3_12,z3_13,z3_14,z3_15,z3_16,z3_17,z3_18,z3_19,z3_20,z3_21,z3_22,z3_23,z3_24,z3_25,z3_26,z3_27,z3_28,z3_29,z3_30,z3_31]=(*z3.multi_pop_front::<32>().unwrap()).unbox();
(dot4(a0_0,z0_0,a1_0,z1_0,a2_0,z2_0,a3_0,z3_0),dot4(a0_1,z0_1,a1_1,z1_1,a2_1,z2_1,a3_1,z3_1),dot4(a0_2,z0_2,a1_2,z1_2,a2_2,z2_2,a3_2,z3_2),dot4(a0_3,z0_3,a1_3,z1_3,a2_3,z2_3,a3_3,z3_3),dot4(a0_4,z0_4,a1_4,z1_4,a2_4,z2_4,a3_4,z3_4),dot4(a0_5,z0_5,a1_5,z1_5,a2_5,z2_5,a3_5,z3_5),dot4(a0_6,z0_6,a1_6,z1_6,a2_6,z2_6,a3_6,z3_6),dot4(a0_7,z0_7,a1_7,z1_7,a2_7,z2_7,a3_7,z3_7),dot4(a0_8,z0_8,a1_8,z1_8,a2_8,z2_8,a3_8,z3_8),dot4(a0_9,z0_9,a1_9,z1_9,a2_9,z2_9,a3_9,z3_9),dot4(a0_10,z0_10,a1_10,z1_10,a2_10,z2_10,a3_10,z3_10),dot4(a0_11,z0_11,a1_11,z1_11,a2_11,z2_11,a3_11,z3_11),dot4(a0_12,z0_12,a1_12,z1_12,a2_12,z2_12,a3_12,z3_12),dot4(a0_13,z0_13,a1_13,z1_13,a2_13,z2_13,a3_13,z3_13),dot4(a0_14,z0_14,a1_14,z1_14,a2_14,z2_14,a3_14,z3_14),dot4(a0_15,z0_15,a1_15,z1_15,a2_15,z2_15,a3_15,z3_15),dot4(a0_16,z0_16,a1_16,z1_16,a2_16,z2_16,a3_16,z3_16),dot4(a0_17,z0_17,a1_17,z1_17,a2_17,z2_17,a3_17,z3_17),dot4(a0_18,z0_18,a1_18,z1_18,a2_18,z2_18,a3_18,z3_18),dot4(a0_19,z0_19,a1_19,z1_19,a2_19,z2_19,a3_19,z3_19),dot4(a0_20,z0_20,a1_20,z1_20,a2_20,z2_20,a3_20,z3_20),dot4(a0_21,z0_21,a1_21,z1_21,a2_21,z2_21,a3_21,z3_21),dot4(a0_22,z0_22,a1_22,z1_22,a2_22,z2_22,a3_22,z3_22),dot4(a0_23,z0_23,a1_23,z1_23,a2_23,z2_23,a3_23,z3_23),dot4(a0_24,z0_24,a1_24,z1_24,a2_24,z2_24,a3_24,z3_24),dot4(a0_25,z0_25,a1_25,z1_25,a2_25,z2_25,a3_25,z3_25),dot4(a0_26,z0_26,a1_26,z1_26,a2_26,z2_26,a3_26,z3_26),dot4(a0_27,z0_27,a1_27,z1_27,a2_27,z2_27,a3_27,z3_27),dot4(a0_28,z0_28,a1_28,z1_28,a2_28,z2_28,a3_28,z3_28),dot4(a0_29,z0_29,a1_29,z1_29,a2_29,z2_29,a3_29,z3_29),dot4(a0_30,z0_30,a1_30,z1_30,a2_30,z2_30,a3_30,z3_30),dot4(a0_31,z0_31,a1_31,z1_31,a2_31,z2_31,a3_31,z3_31))
}
// qalias
