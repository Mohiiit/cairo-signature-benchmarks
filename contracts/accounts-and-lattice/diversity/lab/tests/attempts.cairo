use snforge_std::{declare,ContractClassTrait,DeclareResultTrait};
use starknet::SyscallResultTrait;

fn check(h:felt252,sig:Array<felt252>,wrong_owner:bool)->bool {
    let cls=declare("Mayo2").unwrap().contract_class();
    let (a,_)=cls.deploy(@array![]).unwrap();
    let expected=core::poseidon::poseidon_hash_span(sig.span().slice(0,2));
    let mut args=array![if wrong_owner {expected+1} else {expected},h];
    sig.serialize(ref args);
    let res=starknet::syscalls::call_contract_syscall(a,selector!("verify_falcon"),args.span()).unwrap_syscall();
    assert!(res.len()==1);
    *res.at(0)==1
}
#[test]
#[available_gas(l1_gas: 100000000, l2_gas: 10000000000, l1_data_gas: 100000000)]
fn attempt_valid_1() {
    assert!(core::poseidon::poseidon_hash_span(array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880].span())==0x1ebd7cebe69d27d3fb002d8bd851896d081e18312b1a24ae5844027980e773b);
    assert!(check(0x6b1b71571732180f3d13d6f5283186bdb5592e1c08564ad58310345e9b5496b,array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880,0x5386f12dfa733c4adde0cc973a734244b82e3a869c19f890ef761771054b,0xf21f08ae203213b81dc13d30844bb48f2da6c496e83d0dfdb3e764ccaf62,0xf995cc585a8105f0a9e163d57ce42291496cb1c3fb2cbd64d3f5ca7448ae,0x1112a1c081b300db605281e965bf6b8b4782cb59ab84a1655de53177f251,0x148f456c5b2b00324dc85c13c2c7659a63c01d86548e01a3ff6431d6d104,0xaa4c6b7b54be6b909873c933fb473c491571dc08fb672a3ab42437f026ee,0xe762b424291338730517e544892d1c726a8acc115bab1168e94f090198b6,0x1f4db21173bb64dcecb05d7edead218f4e3c70585e6cd4b9952653a23f],false));
}
#[test]
#[available_gas(l1_gas: 100000000, l2_gas: 10000000000, l1_data_gas: 100000000)]
fn attempt_valid_2() {
    assert!(core::poseidon::poseidon_hash_span(array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880].span())==0x1ebd7cebe69d27d3fb002d8bd851896d081e18312b1a24ae5844027980e773b);
    assert!(check(0x3cdbdd876d7adfe35994680d5b116d82e07eaf04b7dd4385a3f4d806ae175d2,array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880,0x38bd48392fbb6c827157bd78238cffe5251ffdc9f4269dcdcb5ab5ace64d,0x1ab5bc86fc4981263f3dd6ba6c4fa0dc6ce82c8ef0a3fff12e4be66336f5,0x6620c47f94538e13bff40f92342e20adb24d922734f3e029121812e8227b,0x87b7261a8a19bbc6edd3cca3a9c0b352c27c2e075de37fda2045d60ee2,0xcdb1a2bfe3d3e6e6c540ca106137f40a63cb44eca77b203cd6b2a0fd7195,0xa61b24cf2cc964c88846f5e85aafae390e1200bcf6ffa3446d58070ce16e,0x58e726b03aaaf5680a2375886961d5f60b7c40e90fcce588c43ecb1962cd,0x6a1e0a335f56aee0c2c829ff90214bd0029e3345c1d05e10a5c31b4fc5],false));
}
#[test]
#[available_gas(l1_gas: 100000000, l2_gas: 10000000000, l1_data_gas: 100000000)]
fn attempt_valid_3() {
    assert!(core::poseidon::poseidon_hash_span(array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880].span())==0x1ebd7cebe69d27d3fb002d8bd851896d081e18312b1a24ae5844027980e773b);
    assert!(check(0x46eadf6ea9b394ae709117f9adf793ec6a4c8c33f56ddf6b5ffcb898a8f2d40,array![0xdc3f8d354088d62e180db373b331eeb,0xd9027a640cee0ad50d02325debd20880,0xfe1bf37d1801cac3705f3207b6c7a978f219372926d85e704d1467c4323d,0xd5a5598ce65e6a60f49d04f5a66c719ba6152bcb729a96f33a80cd5137f2,0x4e693288b02604b797ef16adb75675ee6522759c040199b04b2986c15d1b,0xa81224b89e733d96dd3a0cded4651aaad20213c5a83e188eaa1c7b097792,0xfa25cf0f8133fa47a105b6568b8e48480af8415f095fc557dd407e2551b0,0xc13a5b52c525fd4fff89496dc497c412e332fa558c74429503e6c13b8a60,0xd8cd6f9bd2a0cd60b3bb6540865cf5a7616ef5a552d05ab7687f55fd9444,0xe7acd6a5d4898b6f55b580d6f5292861fc535ae9b3ec8d6b5c50976cf0],false));
}
