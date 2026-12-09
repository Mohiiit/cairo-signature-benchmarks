use core::poseidon::poseidon_hash_span;
use snforge_std::{DeclareResultTrait, declare};
use starknet::SyscallResultTrait;

fn check(name: ByteArray, expected: felt252, hash: felt252, sig: Span<felt252>, verdict: felt252) {
    let class = declare(name).unwrap().contract_class();
    let mut data: Array<felt252> = array![expected, hash, sig.len().into()];
    data.append_span(sig);
    let before = core::testing::get_available_gas();
    let answer = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), data.span(),
    )
        .unwrap_syscall();
    let after = core::testing::get_available_gas();
    if verdict == 1 {
        println!("meter {} {} {} {}", hash, *sig.at(2), sig.len(), before - after);
    }
    assert(answer.len() == 1 && *answer.at(0) == verdict, 'unexpected verdict');
}

fn shake320_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x5b82553a5b747528946a4693b243a580, 0x947482cc4d69371074319e21ab8e0416,
        0x64e295733078b27d94e40202cb1765fe,
        0x6349a525f6c176381a1327dde4eab8f0d1ef52cf8855ecfeee097100b72a584,
        0x40615f526ccd553690d5900eeb00104d87cd46e751c9a3555ffed9b6797f038,
        0x2f0594fd4e725b4d6ce6ca7168b95d2a6461287953f7ad4e23ffb3b46ad3171,
        0x2ca47b394be53ed9a6c218d6eca19b33a0e82778b0ebe705ba8732bb58fcb98,
        0x6d5647e9ac669959e5770a7c3b0a416730a644a912c8b8a1ad3a8b9ac8236bc,
        0x65a0b61df4fdaf44b6956d9272b040ca4efdae682b2190e89244fbdab468e4d,
        0x715440eda253b73c9c6f77454b027954c73e68604f9f64e26fb2a2202ddedee,
        0x7d59a9609bb3013d5be4d313739a82acd6aec96f88a79883a1f304a3d3286f7,
        0x5e99d88395a5de360f1e52d95cdf0521103b7777e9f756dba5c0602c35921c3,
        0x3b95f4b4333ba52b1277832b37fd3efbf47101316a9819bd4c68138bb92928a,
        0x4bd23ccce2d2210015afce9f61afc065254e59fe97de0163b5ac87e46686679,
        0xf57456569442674af943dc3ed7632a2ad86c22758a64add563ff40d8c5f8a2,
        0x294125dbbead90c5a20922d97153b752970bc9644b4b18e8e46f4083d7ea103,
        0x342464bd6346432771297c0f254575f97231de750bab43e8f0293568d331025,
        0x66dbbbffdd0ab8f82945612537b5f7ce909999aeaef247e5e35a929ab4e8d40,
        0x466d4ca3b0c2d13d9c02d01fc5f1c4aaeb2885a055bccdaa17454e4f59294f7,
        0x5abcbf2767ae57e0ec57b3a4e3f92f954e86991fd8473386c8a1eb2aeb689a9,
        0x166357e67d8c7d2d931e4cd6a7bbd83ee4ba896c8c33f631ec28163478fc410,
        0x27c92645a6b857f6074addba7d0f6ecbc7b64e70b3c24c9c813263c09b5526,
        0x54881d286b14fab63fbc3fed2b03c41a85dbd5e58da23f30b53115f8c81a76e,
        0xe4eed10ba20d566716ccf023bc37703c31474051c629a90b4db21e9bb34db8,
        0x5a3bbd74ad5524620491952aa5e36d25cfb6c22bc845f72946e36e79cf97b1e,
        0x57d2282357d3477d62ded152fb65adcc5a769d64d8d1c8ba8a37e878edc3924,
        0x547cbd5eeb261f2916c749b849475499b4370c41021c8626bbbe6c02e748183,
        0x2eb18d54ba93e20bf34fd8c7eb05b52013326eef6af87b0e170eb11d82dc7a3,
        0x65e42999b4e95f39f670587ffec17dfb4fa6d7a2fd7aae47317a1262ce2d56f,
        0x74a9ca8f2594a75b6f115a14454c28de5768904dfcaf5557bc0ce5e3a2dae6,
        0x53c820aa049c6d2bda791838fcd2986e60a7c3ea1afe6256cdf57f284b4d2a0,
        0x7bfa7b0d9eb81eb4ec2b439b29198deb34e9e546645195f616acc84b8ee46b9,
        0x6e15823047df52260cf9b877de656763714de47c62172993f296dffca212e96,
        0xcc47be65b847b5566afccc2a9c152c3eb3bd1e8a8e9844c08aa1f6cc80b484,
        0x54141a05ab5a1d0db20e0ca4e192a868202cbbbd829ce00f5d3b1c7d8a6e67b,
        0x71f540c7db7a78cbde628cd2f109b0a28ee6ffdfb1c048f9d752048cc1c6e13,
        0x552a54ecdfdcbf698176dd1f444f4d00af96fb3687c9806189b237e181ac6c3,
        0x73af5ec1191a4bd3b7969e5fe0cd1f6700e4ee45d4291c87aea3fcf75facd9d,
        0x3d02745b9aa998bbcff801e56f317c85c3214ef49cfeedab8ef10a60e2e5ba8,
        0x13e33e32a1a51a112a7685f633ec4bd7db2f24a0be6b4c1a3ea2ca86db98a00,
        0x2747a9b6bb22cbccf61c5f2ebb6be08246a049203fe2f4d4e48cf2bea1996aa,
        0x23cae283342c27239513f6b4fcd14bdc7e7838f4f1e85899f824e8c59a0ae92,
        0x785030b24961f50eb296aa877c80bad803dff5eee0041524e62048d786092d6,
        0x493fcbcde21ec3d003f583567bac5de6e112e6377f20ded27fc8974f164ec0b,
        0x7246d1730ffce0ee70a370346a588bcef83b5b24ef7ba2f5855442220c7360a,
        0x61577b7b44818b14d6c20fbc5496870c8f68b65fffe68528197c06c9f3cf557,
        0x6c193c2513d34c46e1cf3afb074885271a3ec66e250fd0b05690facf0faffc9,
        0x15c8298727d990f0d802eaf6bf9f9ad10e824cb9271b6dd130971a503772147,
        0x7037ad49db94223fe3853565cafbb56f3b64bfa356d7b390f973a007d727ce8,
        0x5e3108e3f7ab5d1bf8cfcca9f147e51a0d84ae7cf0535099420e33497da726d,
        0x3534ef10ca5b4a93ca07618da91a4160caefe243c4c324687d60e34f9f9590c,
        0x74753cfcb976711210879accc009e6e0f60851ec4e892230867480f6020650a,
        0x131b9e3b1c27b894c29c711b8fb1c5b615c7922926082679a5448e301ed2436,
        0x5545f74714dea343a18c3c2d66189a8255ef54647895d1590a8a17ca537324f,
        0xf1519de16569b29790e3a2e10788914fa700798dd50de8b67212e72d7feb80,
        0x3489f6507351d452c3db2116c6fa50e0bfdf96634fa9a021af9a0707a15b467,
        0xf767ec550c4b42dcf82baca24c06b1b1fa5a78bcf1ffa83e791170efc5be52,
        0x32bcd376e8ed76a6361ffdbbc9927db11fe2e975dca4089f8723d28cad3ca86,
        0x5a2ebf40a51199d90e93e2e89179d53dece0f73628d04cd007e9335e54cfb7f,
        0x705d5803e04e9607895d4eb93396486ba5dc78a230cc7fe181f3b4d29da750f,
        0x559b4346e9603d0a698c1c458bf1dba47286902f05e778fd6eddba99cbda71a,
        0x56fdbe24d762a2ffa1787e4b9288a82cd0a0f4df572536ccbcf0664651d9c59,
        0x4fdc8adfe6a1081db0f5924b5a942d9424cf1e7ca507c7de16fc6911d16da16,
        0x18c8f00b57f203626176abd26db143954afe48b3b63fda03338be8dd3109caf,
        0x70d834f738413fcce70edf3e361114ad938674084fef66aa08aaec80c8b0643,
        0x6fce8f386e41118bfefc59116f983e547948ad0a3d0451dff75a52809c745c4,
        0x2fee19b12001e6c6fe032d338ea208cc23ee03634f7c9f95a40ab1d8f4f01f9,
        0x36e7b10814ae2936ecafb18fa820aeddb24c7a6217b027d121fc7bff52d6e09,
        0x191151fe2e8d39ecef7dd1b3aa8f8d328ed084fd7617b50b58e80eeb987cdb1,
        0x238adae9afee47c40b3b192eacd7fceb6e525c38e9a304117cdc11819f48f0d,
        0x79c317bf1a4da143cc73b61efe50e79cad7f4a75ff8a715f17ad38edc0501ab,
        0x42da457565d4a9c9428deb36e15047f4e2d98bf14e180df6aad6844c6d61341,
        0x27fa6bee8455c0af934913e09750dc8b661210f0f88eb92147e0645fdad98e2,
        0x8a516b882320f08f09d0f6eba76bead033df1c23d7b04fabf83e235aee0b8a,
        0x63c2141120f6ff6c48141af7e496bd5d8509105ebdb8099fa9386aeafc7bcfc,
        0x2e9150b963734314a93a3d0448fbf6e32528da0cca5568fcb121d3a79388117,
        0x7b91afa9ed0b8b06b7ad324f6c85fec81dda0881acb873921b5d46d9af2a2cb,
        0x348f68add93229ad1e9f44a4dbc5becb472ee35701e421af7fccb72e5b34da1,
        0x7017dbf127f6067658ef32f096869b492ddfbc8ac7d9247b76f8aeb6449b726,
        0x4b574524b4e374a71da9b5a85eb77242bc97bef2e81edb2d15e6f6167740304,
        0x68f0288c864ea1173b54b40e4f2d0baeaeed9816ca6f0ff9c7f779176dc23ab,
        0x3e5cb016c329a639bdb22a6a7387dd3371dba93080b26bf2ed8fc97f4b49ce,
        0x30da9e64b4c8f163d3fa17fa0e7b442c26606a195d3c9c15e7440ff5221ccd5,
        0x4cedb0d5c3d8aa6d13017a81e8464c747cc59f90a12bdacaa1f3ead7c6f3bd4,
        0x3fcc56014e5bd590789eb408e34969189f58d1c20b9fcfa2502393f96bc1c73,
        0x69b8694596440b8fc0c5ed4e36f6eebf11fa0ff4dbb9ceb0eab685f9b1c8d31,
        0x1c4f7a6803076eed5f0b63ef4b0a4435f2e17316d1f30a26a48a85cc36ca2f,
        0x7b7b21b077899a83564c1f43a77055cff7d37a12292a465cf7a246b955b597f,
        0x6fdb454cd3c9b0c22cf0695e2e068409e2a6c6417c04b5da48282e93ee04701,
        0x4c5235d16f6a5246870b9d6d742485ca9afd326616c78c39127ae352454c5e2,
        0x2b40834503a292bdef0a11e1a2e838d4f72e08b7fdec1e69c3780aaa6cf056b,
        0x3a2912a9c711eeb7ff8255ae336841e052864d15c030a681a283a83aaa675e3,
        0x3ea427df0cf7e5e4f94562e1e9414b3e4d8466202962151371334747bc9566c,
        0x5eb064990cd810cf275b201f4acc4ee815ee1532d069b5595025bcb18db4334,
        0x2849f0d1613deb042050ff11702eeb8d2c0e24a1e69e0515b60e25b89361dee,
        0x2fdd792eb0ffc5c305aafffc325f3a27e4861a7c086a8af7b685b1d0a68be72,
        0x7d2dc7de703232c33aa0ebb5f5727af50aa62a04d343fca0cfe3d2bcb4eb4b2,
        0x7ea5f672be56912c406328ae5ffa92de47451986f2cd0838b24d2d92c6fbee7,
        0x1fb9c483cf3fbd308ecd51c262063cfbea8cca1271bc81a3dbc0d7cb8598f48,
        0x5c7caa3816f4c405c56d3f9ec81da32e64767ca128c25a036f2c07e7c5daa8,
        0x59f2514df9009e073ba86c6fdbca17c0b684e36b2bfe1a8414b48e95a0f643,
        0x1ba1e84c9f903706a8fad66906df0d3af53acc17570bd20c824215b1b7658b0,
        0x363ebae76bfe2f59069efdf1ca315cb050695ace56f3bc65fed3c6f858dbfa0,
        0x2c7864e1c3c789e817a2149d0b7a56ceedd50fb3ea572e59fb816b09628885e,
        0x4cb95ba67cdb418ab57186038108be9a479348a19e64f2c1037738a3be6308c,
        0x53b3727b6a8bc28985caf485a587dcc4e7bbbf5b54d2c86e48e8d23e3071045,
        0x17f9c78ca95150337030ce211fc90e49f74759090a5ed79a3ca7b5d0534368a,
        0x69d3762b7817552853b32a416e9c506791fff577f55c9ef2a9a7afa45b48c67,
        0x4424aa158b0e58a9606f8b544fe7ec42d94ff2531dc27c4ec2418c701c2ae14,
        0x5cfca4337091a29d64aab22cf8f708196400c8ac6d76977ac74c5e62f13a3b8,
        0x2ddfcd3acd19bb5df0bfc0179c275c8a7e4a2e95271f619abbeed2ba1125af4,
        0x42bdf7a83f6c32e138ed489b0fab849eae52f14de3e49b9c1ca30447fb90e6d,
        0x40f50d1ddae29988ffceff6fdc49e363a41afa6c82ca413df4803320e6d2a84,
        0x2825b69d8d466665ee7ed5fa17d03fec65fd091dd01a53a14b1bc370f7b1f66,
        0x78aca9141ae83eebec8950bc82ec29d219946ff8c96212bd70e4bdf4067765b,
        0x735099285868cb26f3beb6fe0662d5751e11c20f64eda545c54ef6d13e9265a,
        0x6a25495f33dbb6c5d1aa6172f9a94b4d4c5406722d118caf3a2e8b6ab1cd6c4,
        0x33f007cd172a90c966b4ab19991dc56ec4be4aa4e8e575b1138d0c4a37dc800,
        0x6c6bf713a2741dde2ca0040e1388f604b4d5baea6f1ebc3fbd16cf82b0e675e,
        0x55f03a387dc1e09f342099a4d0c2daea5eb9e6b6efb254b1dc0a5c8f221e80e,
        0x454c3ce0a7feea4907714074c8f6b918c103654d01f4080cb0d0b7e488b93df,
        0x4bf863d2cf6fe5f9eb2aff7c7f003dd4d21781791fceb9d3823b8e6496dd2a0,
        0x657a7f85ca34d8edcdd996b85f91acd3e91d2da6899884a76e5e5cb0acb3f54,
        0x3b554c03f137297f016583684c08c6edd37d841e8e51299a938f87650632e09,
        0x295039e9f9a55b4c7d47792ae95c1ae2e754b70bd5802d64f6e1baee4290f62,
        0x2d648e47f4954d76ed09104c92abc7f4400a72ca0201576190343ffd938ba27,
        0x65db62a616175332f8fc96769d8e9bbcde7ce960c3303de3246333d5adf3ce7,
        0x34cf5b3a1d94d1d2f16cb751e4ef35da286c4fda0930ae3191a94bcf68527cd,
        0x371b33541b7cf754c67408d2b9d7c76817f60a4719cd647535f220a1e9668b8,
        0x15fcd7aef9628e08bbe886edf51e78436d3484740bc1ea64e6420463549980c,
        0xfef61dfc79f5e6b566804eb72c76ec6ec45e0b0c5600ec84dd7a40c342f021,
        0x6f5d6eb6d6219a361066397c9ea49e49645d53642372ca3b8fe413180e15e11,
        0x8637b5a70093c2af801a14810ed8b23922dcda7de5844975f5e926c02418c7,
        0x3fc5bbf2efe7fa5f05a5d128857c23baf35729ca6db85fe98f16271dc66edaa,
        0x35f4b188d01bdbe344724d2fd3147b0172ef8d9991762f77ec399a3ab98ed86,
        0x6d83b0f6510a00cbdd9a70ef1072f1d92a3f0516a99bb6ac62d9cd956c98994,
        0x39bced5156639cb4831fb2ed169dab6a1c2a197a5a7c48d80ea83d9faafedb,
        0x5f6101b9c1a6f84cb9e8edb859f6e9846b9c00d9b9b076514a2fae52611603e,
        0x760b969851cf3d7822dbe4f0d43ac5efebe546452df8a4e19434a4fb182aa73,
        0x10cb2b322888c2e74f4d282db71cfc5f65eda81625b39e81e63b6fabd28d115,
        0xea609a3090b664ce7ee2a6dfafa42efd31f1510f6d11315c88be4be28119f3,
        0x33fa825e43bfbbaa9d14e0b1616af2a7cc98bbb1109785c18335690e2142682,
        0x108a6c28e3aed5c0a9f56ff5c97451a92c3ca5a135a9bbf85006e7fc379671f,
        0x219ae573dcca0dd7f3b270ddc242e00adce61799921f64309ac1a2bd3377b28,
        0x7baea15b2cb10692456332d0f2c98e6f1d1b52cbb864f7a32554558601d5551,
        0x76171e2746ad55366c5db13c25edddff5257caecaca09b76136d5d54abc146c,
        0x7328f13716986bc38c69f10e5c75ee1db01052c059928c8b3149cf7e7ef15c1,
        0x9518849364594114972b001a055ff30071f74f7a9cab74dc8100611b395c4a,
        0x658186c1258814b635565b05efc3360a923f795758c417925741555491f629,
        0xd71fa24f89c391a0ad27ed9a0338b11011f705f7fcacb01609313c8051fc6c,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_valid() {
    let mut a = shake320_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_message() {
    let mut a = shake320_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 1,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_commitment() {
    let mut a = shake320_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 1,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_short() {
    let mut a = shake320_base();
    let original = a.span();
    let s = original.slice(0, original.len() - 1);
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_trailing() {
    let mut a = shake320_base();
    a.append(0);
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_root() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 3));
    b.append(0x947482cc4d69371074319e21ab8e0417);
    b.append_span(old.slice(4, old.len() - 4));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_id() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 2));
    b.append(0x5b82553a5b747528946a4693b243a581);
    b.append_span(old.slice(3, old.len() - 3));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_type() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 0));
    b.append(0x11);
    b.append_span(old.slice(1, old.len() - 1));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wide_id() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 2));
    b.append(0x100000000000000000000000000000000);
    b.append_span(old.slice(3, old.len() - 3));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wide_root() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 3));
    b.append(0x100000000000000000000000000000000);
    b.append_span(old.slice(4, old.len() - 4));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_c() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 5));
    b.append(0x6349a525f6c176381a1327dde4eab8f0d1ef52cf8855ecfeee097100b72a585);
    b.append_span(old.slice(6, old.len() - 6));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_y() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 6));
    b.append(0x40615f526ccd553690d5900eeb00104d87cd46e751c9a3555ffed9b6797f039);
    b.append_span(old.slice(7, old.len() - 7));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_oversized() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 5));
    b.append(0x800000000000000000000000000000000000000000000000000000000000000);
    b.append_span(old.slice(6, old.len() - 6));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_checksum() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 134));
    b.append(0x8637b5a70093c2af801a14810ed8b23922dcda7de5844975f5e926c02418c6);
    b.append_span(old.slice(135, old.len() - 135));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_auth() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 148));
    b.append(0x7328f13716986bc38c69f10e5c75ee1db01052c059928c8b3149cf7e7ef15c0);
    b.append_span(old.slice(149, old.len() - 149));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_chain_high() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 149));
    b.append(0x9518849364594114972b001a055ff30071f74f7a9cab74dc8100611b395c4b);
    b.append_span(old.slice(150, old.len() - 150));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_index() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 149));
    b.append(0x9518849364594114972b001a055ff30171f74f7a9cab74dc8100611b395c4a);
    b.append_span(old.slice(150, old.len() - 150));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_ots() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 150));
    b.append(0x658186c1258814b635565b05efc3360b923f795758c417925741555491f629);
    b.append_span(old.slice(151, old.len() - 151));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_wrong_lms() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 151));
    b.append(0xd71fa24f89c391a0ad27ed9a0338b11111f705f7fcacb01609313c8051fc6c);
    b.append_span(old.slice(152, old.len() - 152));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake320_reserved() {
    let mut a = shake320_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 149));
    b.append(0x49518849364594114972b001a055ff30071f74f7a9cab74dc8100611b395c4a);
    b.append_span(old.slice(150, old.len() - 150));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
fn shake321_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x5b82553a5b747528946a4693b243a580, 0x947482cc4d69371074319e21ab8e0416,
        0x64e295733078b27d94e40202cb1765fe,
        0x6191b369593cd848cfb43e45d23fd6686716aeab8b4f70c8e7aeec515d63f9f,
        0x927245bff7a031988f0fd352262922137f7dbd21fc3f88ccf362cdcde26db0,
        0x2979db3fc86467be7d43792d7481dd2608a3fa0bdb9d1f566e4266f28fe8a97,
        0x4ed7b10f3a9f5fec1a3ed9fb097e4e8b260de0fee811dc57ecb5a32ed11a6ae,
        0x60ff31897f84096f1df536f8a1fbc9d7d0c5256ac2f227e4df1a52c74d4890b,
        0x457c3e0f4984cb705c7f42226d6a92a364163c8bbd9092ecdfc169a8f0b71c9,
        0x55f0b964d2c756630d3cfb0be3ae1362dbe7dcdda5f3700c601754dcd1dcb93,
        0x50db3fbdc52aa7a60c7f1997631e154e9050285441758f6a35473533c9b2c88,
        0x1e1f831569adcc8bd3c3906b0da71d9961a9cd5ca0d038cb4a0acd7c6d983e8,
        0x58e7c233c75cc89a5a4a4055a1510221d9a8d060d10dff8eac12fcdff750a03,
        0x6358189a85d991ade00ae68067ec4f6cfeea8dc36a11640b8870a298e0da969,
        0x3e21ec8086a027cf757dfdd8b5d5483cf546b27037720d85a0c6e27feb09d28,
        0x2059a9474dbedc72470ca30d0b826157ea897fe55700f823fb37f0a77bfa33c,
        0xa7ee20893cf4be8ed33e14bf4ddf0eba80242183a4f4e9070ad86c74a13b26,
        0x58e4e807476927610707fee2c46fa5663148d4e1147bb8ccc93da655bc7a103,
        0x21eff68cf39b047b59c85ec969ead0342875368b4a4096267e70151d955fc10,
        0x2146b082eb8c14415e5da6caa35bc11d649ee5d943e266b8ad4b144ac40b008,
        0x7a7101bbb1939870e2b8868a38b299464944eda0e72a78a89dc3a28d7fc7735,
        0x7f47a7fc964decc7ab8c6e5125bb6045ea2f505d6935ff8f0a1e34caacc0c34,
        0x13c999e1ebe9d9b7952680bde158290aa9a9ab59d51678f779a8d59aeae5b7f,
        0x1bf74cebd5dc6c461c2221981e39253fc9fd63cfe3d336207260aef7c524ee9,
        0x28b8cfd195790357c472a7b2ec5e2cd87acd500e85ecdccc2f45ef569762b89,
        0x3869528cbec2440b97f002a14e494a983ddfc06701d0445a3a1365eb2dfd360,
        0x7d57722c465f2852f69cc85e5f2120a9ebe8f8266f16e663e4870049bdd880a,
        0x66bc5a7919fecaef4a54118970cc6d706e961f7b752d2aed43d657d913f99fe,
        0x4e116938c5f371b13f6fd63af606836ba64591c82c8f028711b18ca8d2ebf19,
        0x2e3407c4823f107539c4c094c1c9347e3a8dfba369770a45dca1e908ead9286,
        0x2a50fc91a20c6b44d7a99d221edb1e9dd0a4bcb041b12c65c6e86b6a8c078d2,
        0x31fa517776aac8e28b343c002b64a5bc0204ed533654eebdedb0a66ca7f6731,
        0x20a5e363504f1dac35fffc543dbb460d0cfaba7001ffd8ba276f10ba74d374c,
        0x3cdb263fb5cd0a18846577fc9ff713664086a4cb0dad9ec001fce42ea4008b3,
        0x60a5bcd4c5f0e395e22ee4c66220da8ef58891c8e36fe76fb247721969e7161,
        0x1f5948d542ff5bc11dc551f41ddc576f529fe0d3fec7354f3546a31981f66e4,
        0x20a1e3934260bd14212fa18d90913e0e38f55bcff2971341c9de63e90dcb9d0,
        0x2b7fd1233afad0cfc61ec7347074d622f5b8f169c9f07cd35ac8bd5c842774c,
        0x1db48f7052fa091e16eee82fc02e3abcb8b83fa99e24160b008d037af245725,
        0x3b224c95eb14f3d2d08572fb78e270a640e75f8052527c8600c76487c805644,
        0x2015adf346edef89646819fe0619e2a4422c54921cbf1f3f4235c6e96782b4d,
        0x517a6ae3e6019f64a6ee0101f1500cd8ca2a35393df89e5d782c80ef9ccb3ad,
        0x223dbf74c786733df98e3bd72edbb55f3e0ff4f3d48932b489f90d077b3302d,
        0x185cba794f37d93dba56fb87019b9d4ee3d22172262eca242fff75a7a0ab454,
        0x247daaca08fca2764b1b22d1bc9ff82b171ff939f2206710c33bd365bf5794f,
        0x604711819da80d45dc4f76713bad5009d50b3f92bc3b28ef30532ae854164d8,
        0x4ab9f27a87142b8ee8e1b35034db8efcee4c9b5f59ff771278f9aeeb69dfdc5,
        0x167065b40d269a41171a71740cec90df44249755b802a4b2c2fb43fb62e039a,
        0x4a0f54e49de469840603456e4b8cab6064177cf79fa477032ee7a99b463a4a,
        0x76beabe9ca79b1c06841164c496a8e971e21ca69242019933e561842cf08eff,
        0x50c05cede28a6c0e190b15c18ea5a9397eb9afca6c0487403c4b402f559be65,
        0x3e338f91bb96b0423a20a13e80abcd77121d49d30ac517513fd80dafe2cdff3,
        0x319ae717a47e2db557f9d7be4a72edefcef7ca659448aae0b9b11add011c344,
        0x5b2c4fe1ce97c0e441a24c1f455231ae5df96c5746ed4a1a0e97eba366b514f,
        0x22db50ed2c41288dba87ea75b0db62d818d5a1afa2f82b1c2365eca3afebd4c,
        0x1060d6ccaa1af42ef0e3dfd1a2d1c4be8fcab1d50555a5d222b698887c8e0fd,
        0x5730a228d8a6571a0af641c9ae78bb2451044db14ddec0da182fbd1dc68ded2,
        0x2b7e49df8fccba1cb5b9a17cec33f2dc57b6b75b9af9cdc0d957d8bf8569abe,
        0x32d1ed4f5db4069d23f043975fb337a17941e06614f04f56d5a4b67ea1edb61,
        0x54b22fb01e80d004774fe94e69946c86b293e358de29b7c6394bc6c13672d5b,
        0x1e5463436804d31b0faef0cfec08ae4e62b75802953d095c8cbeb319a4c4a7e,
        0x42c96a4b48254c1b1216b7ed7b138f6c22802731eadb15ca92a0e1d6eef4251,
        0x2468b7a68c5da8ddac3a5c1142ea5b0c14d795b55938ec89d6d6b3cede149ce,
        0x19d811438176db77436345122a860fa917797e0146efc103996e84a9e4cd4be,
        0x3c1f31ed566fe02e319344b2616fb65d6d03203dd17483bacb17e9853f34222,
        0x14776b5de94b78f16bf27bed59baf23ee346e59ab2a85771369c88ce78be385,
        0x223c909b0a72fc86c71445786518a59059421675fbbbe566fd9b7c3cac34e3f,
        0x8db24763e4db7aebbb62d38e39f5bc29ae1af2509e4c8643862720dc7269cc,
        0x4bb984f1a761d4b6c0da75dbd4d93ef01385a049fd62c94229e3b82854bd28d,
        0x5f14386c45814663726ebd3356a82b7ad553aaec9f191dd10e6578f59ff0889,
        0x63cc70be54f92a530a3925317eeb938a69d27b46008e047501cdbdcf0337f1e,
        0x113c04bb196f0fa979aedf2ecba3c713783d6840959112cbf47680e8545a9e3,
        0x73645037f675b88e85bcc024e30356b6cdbe39fe8dcebde875d84da0c70d823,
        0x53936ff58749f6ca69ef6a20e6c93ef1b8b56cdc4c3e3356b4957136ebf543d,
        0x75e1c4ef24b9314f2c3e53012fa1ff1585628793b6c5c4126c48aaf7b515350,
        0x46afb0744c833813cae4d3287dae61e1bbb3a5dca71b1bd9197348a872de6ae,
        0x349d5f6a74bc4dc854c310a1dbb896512b50b0cf3a97d9b90bf41dbe62a8b47,
        0x55c143b011ae44c4da323e173a41880c914121f8ab9333d3e0cc318b37add9b,
        0x780af26e370b342010fdfe748154af4a100f53d7144b46b103a5945e63312ab,
        0x50d92138a6880094d3fba72f97b7193df92b1581875837e86a18a7cb50969cd,
        0x7641b299433e0905e65279bc51df1ec9343ea88df44df3d5ad690d81e0e4138,
        0x942693055f0ba43ba464aa763543ab4f602e52b12f83d65624382cea411f60,
        0x788bb375859d5133afee97a67c0dbc7014601b252cbcaaf1f2a7cb93afdb0d5,
        0xf7aa02c172c305dc44fb65b7c77d6e692d9a0bf18656253ea769dbac1745b9,
        0x1cdf18c0dcd5deabf4979ab9e64bd0f4e6e4d8379abd593021134f005c0dcba,
        0x1b4b89b5f5800b9179024a9b61e13d2fc7d1bc15b27d48dfc0d1e6bb7062a1f,
        0x163a6a651663110f6b29d84459d7b505b14be37830e6595308a5d0dccd592f5,
        0x545ade912f2001497f509780579d4abc02e190fc1f1ff5dc23fa90ee48858c3,
        0x38a7d4f0d7f3892d5c42bc09904ffbfef064af9635bc2c234da17c8da1dc494,
        0x6f3ae60baab03c4347c24ad84c45ac97e484582177d1808714f98637ae2091d,
        0x7b27ce0f97066f4226a7a8b75e48047ecf10e7bdbb4ef9711c2a4267f5e36d8,
        0x244a62c787abfbee0e57ad1f4d876f8a73a2cd1e1e9c6d6565a341177133efb,
        0x266c9920c8d01ecc049e1761f2344ef78b5bebbd645df5c93018d124b5dfaad,
        0x1eb374fc4bdd538d786580fcd8eca604a445c649fb1e87e582fdaa712a74fe6,
        0x4d63da7cf30787e0b99f6889cc49b7e7c5f71a7c0c678f48f5380ddbfefb45c,
        0x66d094b2b1589ba71eead261b823d1295aa5322693ea7bd5cfffea2300e7df3,
        0x126b4839f229d5213bce28459282c7c72ba51d08d36bebb7bf35783935380d1,
        0x260a0a5474bf179d004d025531c98c416356773f92e0649a275dba184dbd5ea,
        0x3fff1e4124f593ec2d06a81560a9038fe7555a99dca312773a02e2c595fb3b6,
        0x488036d65d20bedc92a6b15415b3c481e246c99d1651b72b3bd16c7c983d8cb,
        0x4392a9509971de4db440aa563298759e554d86035f892df3d241608086e3fbb,
        0x5624d3a18cf3d0ceddf0030da86b1587b5f6948944b6b72937c3c5e3b54f770,
        0x706ffbedd0da75b399429ed08b2e0df5597e2a8e5776db14ab7f6e2ce9a2337,
        0x3ac418133a4477090727a3d65ddc2fc3ee6d6e1a34e91689b867c9b7ba641f9,
        0x1629104a4ce0caac26ad380f462afac92fee9b5fe6fbaf92fb02fc4480dc00d,
        0x7d3d84e6b9f1fd07e5dc9d7f91c1d13255e038df8082c5ff1f9c330402ae924,
        0x6d71def48929db8551e0c57a203411be890bf3fdd98d86088fd51d8220d22a0,
        0x288867098642cf525aa80024855cd453940ad391790c1a4746e9f6f9fc625a8,
        0x90970c563dbdb85ed80f0f1d2554f6c6ae9f36f76fbde6158b406f6705475c,
        0x6ca4a3d134c6f240c9a4539fbbf88f86591583b83ca356404273d5337c6f85b,
        0x58344d60d59036fa0be2e9984c1d6f5c9f02eef382a12cf093932e490d523f1,
        0x67ce25ba366e475f6503726891e0aed7f939b73ce4400a332445b4bc54e0b30,
        0x4a87c591f168ef0ae4ebd56429fda0657232324304b7b1de80eac9b37bc5fe0,
        0x40022e8b468c2a6a192fa4840e6b569c13645bc23816c4b0b6360c8991f83a9,
        0x2e154bd9e635b1ac44d64eba1ef2e18fb65912ce652a80e37aec91b3e3c91d1,
        0x1abbd7ef2475500a32de02c23dddf7c402a181bb28d9e58bcb2679f137d7a5f,
        0x7babf879f6bc15e63b7504584d0d629ef987034e8e293215b6409b6c4d6a6f6,
        0xa39f9dff17332373daac3e51970b267e02c8d81438b4257cd4c2fc54b00a10,
        0x7b2bd925780b74cb7c936ee7c2c6d66b276bfb81a9e9c7d10285bd1661652f8,
        0x20dee6bfd2360c89f82890a19feebce9af86ce229b91745a229d0e56330b57f,
        0x7da1743b5f0116de8fc6a3b233f8ff10a2a94e12fa4e6b36bab92f7db80c641,
        0x3b934ef7e116cb3261ccc7f2b0d28284a191babd3bf96810850d040c8977a4a,
        0x458ce534f39b6b0c55645e55b24d47de867772674e9aef7b7999c4487d6dbf2,
        0x31b2c848dccd574fff8be44d9eb0381b70362137e6d9f98f0ad7b9e406a9cbc,
        0x786f577365571172ec0b8a7dd8af77f3b44938fe5b8b42aaad4d4d0bb86e241,
        0x4842cac9fee15ec5f6e7d6159a01df51176ae64020abf5745d075c8512242d2,
        0x470166002dd71f0dd594becd5373745a29959c4a63e5d61cd2cf0155ec6a0a2,
        0x455532a5d9d6bd85dec21b9ae004623340b70fff3b5e6cacc93b7cdb44ce0c4,
        0x7bee21be83ad8b0de4b7f4576c8733762ddf88ef79372eef6b54019a3d0508,
        0x74707f5259fb6211754c9d4689870d85a998486ed10a02e3def606c82bfe1d5,
        0x6342ca2f6487f1f19de24282901df044a42bf561c7cee9d39251f1cb56057a7,
        0x370ef56a76276f96734dec28a44db0fc473d1f87f712b6e5ae58988f5b00cc7,
        0x3c6b4124446846f8064ec7d576182f1b3a8101dac04d1ff871bae1c913b8b27,
        0x3bba986c7874c4cdd45bbee0029e7b94601546a967f4594e0cbe084e68ebdd7,
        0x4cfb722a79330c740ba877ce95d5ac7e98b574aee91ec20349470d0234129c,
        0x30a012cca2cde333c17d057d8eb9118b1aba95c6365851fc560c14707f9f0e3,
        0x1a93f9c6692af5a2bb79bca20a2f88fc5c624d4d7929f4a0cb6a86d1e511fdc,
        0x78965ad43de50d52140e21803ffa18912a6843afc81534c41cf2b09713c854e,
        0x760b969851cf3d7822dbe4f0d43ac5efebe546452df8a4e19434a4fb182aa73,
        0x10cb2b322888c2e74f4d282db71cfc5f65eda81625b39e81e63b6fabd28d115,
        0xea609a3090b664ce7ee2a6dfafa42efd31f1510f6d11315c88be4be28119f3,
        0x33fa825e43bfbbaa9d14e0b1616af2a7cc98bbb1109785c18335690e2142682,
        0x108a6c28e3aed5c0a9f56ff5c97451a92c3ca5a135a9bbf85006e7fc379671f,
        0x219ae573dcca0dd7f3b270ddc242e00adce61799921f64309ac1a2bd3377b28,
        0x7baea15b2cb10692456332d0f2c98e6f1d1b52cbb864f7a32554558601d5551,
        0x76171e2746ad55366c5db13c25edddff5257caecaca09b76136d5d54abc146c,
        0x7328f13716986bc38c69f10e5c75ee1db01052c059928c8b3149cf7e7ef15c1,
        0xb6f0d3118b72c5522f6dd0a5c3fc2d015d654812e6248598acc019b868a6cf,
        0xd76e000a03fd90013f92d61150f2c50a832bade3cabbcff872a31b62340134,
        0xd71fa24f89c2336c7da2aa8f3277a7102f179e615fee1d8ea3194df36575e1,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake321_valid() {
    let mut a = shake321_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x206b355fdf0da536f91bc1f83513fd6920c06d3fd6dd60ffc063d2d9f7d115e + 0,
        s,
        1,
    );
}
fn shake322_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x5b82553a5b747528946a4693b243a580, 0x947482cc4d69371074319e21ab8e0416,
        0x64e295733078b27d94e40202cb1765fe,
        0x5bf19bc5ed1ee994ee20e3c68fbbc9c49e03425299bec13a8bd80ffdf5658c7,
        0x69a73bff8dd7bcb005f19b619539f76040f8c28356ac467452b4a3ced17318b,
        0x7cabd14e575aea047e7cd87b557fdbe9488f9debe85e2428595c23cdc346b88,
        0x78eaa7023c5a462b5e796faaf09bf9f0f68ffc9392b02f35c6900f8c88e0834,
        0x3e8ecd4c6af62ca59b42ed0bd948f840631f312f4336b428e78fca95fc09e64,
        0x53b732337bcf2867abbf3d44dc488c2de57557a31ca6c69b200e38fe9ccb7ca,
        0x58059858f52ccc3601ea322724cb7717e50a21912e7dd021badd41ab34b090e,
        0x713a560d4e419e1fa0da3c0c952b685dac12ddad53b5ed3239016b0aa3c633b,
        0x477d480d95b250b0c6a6282b625224dcc0250eb27018657f3177f784e08881e,
        0x5e04828deeb9119e9c6a595cc29d78621752c6ec6ea91cf52ed4cdd381d55d,
        0x15e30e9fd49e250c6ae493e94799f008187cfc6bf66c21ac03bc05110c34f98,
        0x449e3949b6a9126ad4b6740fad3ced12ba99251f6def7a69c4fb4b32bb4ecd1,
        0x58626825d04bd867effcc9e42ed866e184f0412dbc724a918546b156bbcf391,
        0xc1f4acf31356682b08f3eb8f2569ace87dbc82f57d6044b638001d2ca23684,
        0x239c1f8e0d21b8c9e6813837e6407cb8d3ed9d8a42a9dbc07457c5abd88ebb6,
        0x260ab73e50b85f741d9b99aee6d0c52f84c0fb15ccce53091cdc7b081391290,
        0x6aa30e187fe0283ebc4db77876f35bd0710c40792c9139c0a6f0dec1a25d675,
        0x65a10b02e834d48fe7802503447738b911f063e85ceaabb75136a9f3b111dc0,
        0x418220f7785c72e087541c1f79ed9c479c277f31e132d52b20a246716401d4a,
        0x256b89c53ba9630d96e2e32ca726ab747a2f32b96d4990cf91cdac260ca1161,
        0x4b65b5bfb1eaba37b3eeead289d06b35f3dc808663be7b27d36da0585b0d477,
        0x3cc5838970c72f53f29398863b553661f428a108fe4829a8b538b513d3cfc81,
        0x65930cfb059ad72d6efe3c79bc4a2b23eb8d59aa62a7d541e340e7f7f134f57,
        0x7b36d2cdfc03a1c35c85eada224f7c203bbcf9373c1ffc6a584e1162dafe247,
        0x55308e9edf6464c6686fdec570c9caaef4c6b1354b799222954d080af70bb68,
        0x2785386a118637e97274cc29d1a14ee0e463d7a66dd3768e589e78b6d6c1f36,
        0x3671bb4877ab37a5c393082f5e2f80010fb3587690d661763a274bb0e66e1f,
        0x6e9eb295610a3cca6a80a8fafc902c8073bb889236429aacd141c79de97d5d,
        0x6fa1fe15e33f8526be61aa53b2c227ea501b001e6c23282a4f17bc08772a725,
        0x5746df224404a32d63ebcddbf86064d4ead347127cd131e216f2fea588f5fc1,
        0x7aed7371c7541e6feab3cda99055caf3734a5ee9f15a1edcb218df6cf768370,
        0x224610d2a0e5bc1aeaec49889e6473ce93b7c3d2f23450b08361c95193e1bc7,
        0x607b3625de1ce4203e8ed1c05c57b3b326547bd9d6a475ce5b34ae369dc74d4,
        0x6370a3d6e0645c32ddf6909666691cb9227f1b1b1b197e396cec3ee2eeb1d43,
        0x30ad83bc027bf9c807cbe3fbf94be9c3a2010a47afbbc45c5da3bce4994326d,
        0x2dbb331b89c54494f5871394d6025b5f81f11ea2839c1f4bd2d9ecb46ef967e,
        0x4b21d0f50c8e03896ad29c3e7fcbda25c8aae1783714db1dcbd32a2fbb74dd4,
        0x32a25d51bd67f8f6dc39ecece5fb8b3854c8421862cdcb1bad7ec1c9999d38d,
        0x3a8ef8d615844f68625f4a9f735d4e800cf53bffc8b165d9c40ec1cef201e75,
        0x4bc44d01e6649bb97dd34a1633cfa7e79874e7d3f01c6179f4d0b9c880131d8,
        0x619f5b31bf8fef8eb67d86d6187b6680bb8f0868846d3ed442943fcf0178812,
        0x197e5622a65a8f3b266952af2b7f0ddfab5c1bd7e5d9fd7a32a7b5341136ae0,
        0x22b0d0b026481eebd113abfe68cd0c29c86409c0024ed808716510c768dee48,
        0x7a15f81897d49a8a475ed716e00a56513ed2994f9ff997b5f55036e4d041a0,
        0x60fa122df2d7330a884a60e3d91cf87d9e9b5a51aa0eaf3a6a87489b976e6b8,
        0x1c25cccd29409f5b55c58745c740dc194c9c5693d285edafe95eae30978b89,
        0x536a1909b2f3b023c74c3c655b7e2b9089287a100d72338ca8481ca70570c5a,
        0x5943489805c29f6dfa0c056256535c70c4601e6e76b5f6ba0d194a9e4698ea8,
        0x3a80604a9989ac116477e968418d691feb1f0a757e342cca22e71d8ee3dedf2,
        0x2fb429ae321d95e49ea2c8dae3ce499776481416a857155f0f3ab68aef25d28,
        0x1d0c7dfa9cb6c3ccfc5e21aecea4d48d9b32c28eb4efc2855603ec7ba786190,
        0x4637c29e2519cb67b2f2a5c4e2bbc18dc05135bad0b6ed914f97ffe6a002051,
        0x680888815e72124f71cae08169c3565390f00da83d6ab37f5406841e0a47bcd,
        0x5cd790f4dceffd2755f4a906bb1dd55bd428d7480bee7cb5ad4b42dcf25e1a,
        0x480701e813ce485acdd374c38200d7feb9c80f2299a7a96108260b6f8b78717,
        0x19661d76544309286e5ab9364c6a07ac2c84486dc8d1ab80a83b2bfb331c11e,
        0x6ff7169257baf3c524bc6c8d9d61c2e3d91af182a411f9c905811e6e2f888d3,
        0x7e014eb5529fc4126db0bc4780bd842797f2f4cee8c2188491ffeb2fdf17ae5,
        0x10356c16e801acd368e560c2f5971777f1a17c5d89f1dc34cd51b739ca2a004,
        0x441e1059e109b1a9e32b48da2e97607f249f1c781a9339ac5b5a4bc3f86b46c,
        0x7f81c6ae8aa4f320e8541f562cbda5d25f2fc5ae38794ba841ba0b562b61c4c,
        0x3c7e0acfd6d8632804b5f35cfa2bc85d98932acbe3460c0640f6f29e2853aa,
        0x37c867eb8d447a367100884a5d93da24766cc02cca47dc366bf5d14d1607a7f,
        0x7a13715ef3b2f3ce575b995d2815b825d8bb3cba50660da3f4d283b58bbb52,
        0x6e3c1047c771b4d9207717ad8ab4efba187bc16c8bcbe6ad4a499fd7a2cbe7f,
        0x31ce1ed7ba522b8f0cf9cdc8cd2edb8d96a557ffaf2d4a62b4dd8689a456868,
        0x14586495148250a439b7ce82eab2f887c600923bae1da99f2f0b9452290b385,
        0x273bd4cbce409b5ee8a8e729c9b0b489efb61a5b7809819dbfa276762089e1e,
        0xfc89b130ca580693cc8d0bc9136ae1ce34f5e2028d7adee9ca9a9985e3a366,
        0x36bea4179d84e4412b2519e609d6daa19cac439db565ca6a9d2b37e140dd02b,
        0x364fd058172abe3278fdc63e0204c8d0f141cd875712578f09d16abdd65c273,
        0xb5b0a9c6ea2c7a04fcb8f8a25bc1199ae310a572c141e732f61f4ecad2b36f,
        0x625870a1ef7d757cbf5413e7b5ae61d645a834605d44bfe345d1f245916575f,
        0xec9a397ea67b001457a6c11220ed6712c9607f915cd948593d9c17d99083f8,
        0x5c4bcf2af29e63f8e2c1d8df73116db01742162e03122cf27714419127bda06,
        0x3560c5284dd334015d2ec6bf6191c966cd7b69b58cfe1cf263388fbca34a4a4,
        0x783214e1e9b992ecaf6fedb52169d69ac407e190b52d9065322d2ed3c0efba1,
        0x2face6ecc3ea806f6116c9c50484f055231c8d4e02dadc5f9d7dabb621069e4,
        0x4636ab5b477be8c334acdf04e8d23bbd5d3d14f40c836a298e4ae0eba501dfe,
        0x136740c66096adec49dff7ab5d5472b28712951f313f46d17b6137c1cda1ad3,
        0x1637cca729e5cd9aa1008f7f78b08320231e9ade8b19d5c6052afca19e5dd45,
        0x51cea612a7ab5d83670c6c4e3e1d0c47954f0950678784c8c31bb961969182a,
        0x55955bbecb08427c7dbcedf40055a4e8d3c63b3d36f25ccfb4230faa817aed5,
        0x5122ed08caa460b5c3f9609bbf4eb1fdbe41a25e43ee03031a2e8bc70d3000c,
        0x3662b365ef1973e5c75233f7c3a526770748e074c416857d81e8994ef1ba97f,
        0x59439a77a250b1ebd2896bd29d1fb1ade80c81a1e38c388ece056ba18643ea8,
        0x67d32d3acc0e3b59017fa70989772450ef43a041c05e2a4c75aef6cde069644,
        0x32b44a9b9e0f990a68265dc209b52fed17d96696597701310b10441b3b73067,
        0x728272ba92d2c92c40a1ec5bbcd0ed4ca233ba33ebaf8e60cb6f6cb373007b2,
        0x45cfe870d46028b2d5d9f093bbe914a7f78090f29b908cd772b400a5f0e4348,
        0xd716d591960ff76b140067b97638615359137f4779100c1cd4db792fde32f1,
        0x42cf9f630ebf1f8792f09696a977ed9c804bf7372185549fd8d0861fec5700a,
        0x77fcfd5b1314ddfb6c8bb786d412bc3352a7cc6e557d0e36e4cd14646b1f5c3,
        0x28291e56f459cb26fe36f65e8eff8b7d9635949c973ef636741e2ace2b4ef56,
        0x5bf84e7c4de82022bbe36132bd98b5cac6b4f062d71d12e2154ee260d1e0c34,
        0x48040fa7b3374c50a8ed272b82d66d9f49f21f709f51050e56abe5bc261c5cd,
        0x1d6aa08f98c2ba84957f655c85e18a62d418537806601093f4ea3754268c4a4,
        0x7044e171125f3804848b5eeb19bd53a40ea66d9d67a28963f06dfc2eb8d87cb,
        0x31e20a77c422a810b2c397b2c0097affc113455e6209aca0b20d9621d7ade83,
        0x32438ca0f0453978095754a72b4ff1c09da548e0ebbcdd4cc7e379fc1a65120,
        0x21323738e3bac55bbaea676ae0d49d02f644e6689038713f9359dcec0afd204,
        0x2f47c21795e9499476b634b2049fc69d7382040068e9d70e3ab15a283869ee2,
        0x6d9724d82b454e298da212b21e65bc27429ab05f469483174c4da3dc72d4d0c,
        0x23d090fd14ebc650ebe6b14c80514437c41b321dedd7b01fe3bf1738bb2dbd3,
        0x358e738a7e82ea019e5ae67a41fc980c84f7a24fb7dd33e1832da76315bc066,
        0x4ac70ec83180fe92b26f0de35125cc783c620b7d3cc49b771474ee71325ece7,
        0x76733e8469c981801ede31d98c260dad5bff33ec104d58c1f1dbbe052bf8955,
        0x70566cfb316a92ec2c16a7f809742d8c4ae817dcf1d52b0854ce3e6d77733e2,
        0x1e4ee9b0619e72bc3fb8d14e5efd4ee0a641f8ea07e609f7fa2a9b27ea774f2,
        0xb3d4ce8211588c9cb733a71c0ce920dc9f467cc60bc9a4da6e9273dab0afcf,
        0x63e92cd385d414b369af93942a154c5aafc0ce436cf9170ccb8b27d0a5295a6,
        0x27287975800ac59531cbc70943ad3fab1eec46e8cbe1c01460dbd272d7f4cf7,
        0x5e952a1e0f1f4df77a16ca9e89f5f7a422a919d8153a62e2d52c9e558c301d5,
        0x3f31c849fd8ceb8ea61cc6967c724d3045aa929ba40cd58e76b763a865e0845,
        0x38cf7694ffa0d87f06de01f837fb738d1ba5d9abe06cd6627511197bc9a04cd,
        0x7b605eb86ab9e459da80b0a499d637aeb9f337a3c1235b17b3b5a0f989c8df1,
        0x2198109f04801c600a2aa893d91ef49be094158715e4fb8231c1ddad4021211,
        0x1ef4595b97777801d352d9c980df08e79eafcbb0f9899199ed58e9fd2575766,
        0x2ed59a07fb9b9a783a8600fa439236a3a5b6980f2be84ff9d53509835e26748,
        0x6a1e94ce508145c8ccb568b59651b0f63480480426d1528d13b36372dd2f4c1,
        0x17e45e05ae00822925d9171455c892dc4587bd5202b3a118c5e6238eb9c54c0,
        0x69ec019afb6f471c81dd691a7a2daaa6ee61506f26b8d8a7b2c69f6c24a36b2,
        0x7e4a8406d5f4eea1ed63bcd36ffdbc7eda46dfc6d7899abc95a640ec2950519,
        0x3115a08514abccfd672d1965f4fe0440c096a9236a8d60f81961b47bd55bd4f,
        0x3c53dbd04adf85c6a222c366e19e11080c7a1572297ebcdc6f76ac8032ee0a7,
        0x464166cb3f5449c1da82a2d614d4d8153faa6a63aa71a9ec48438a56813c84f,
        0x78e03f58d409686ab9191e565a47b224c8b189670b5e72ab7a640b951b653bc,
        0x790743577800d5648e4fe4265f93bc946589e5a54ad248fbfd0f44c86f356ac,
        0x57d8b23106be5002221cb3021c4650206bf46067bff6c2f603f0b77fc9bfe7a,
        0x164ac8dbbf7747db75a095fb3e2f010762c73edacda7d759345b76f338731e3,
        0x7ea12d1c53df40eaf60ae9bc065db0745ef5246fe3734f3eaa423d51b9cbd3e,
        0x402ea306c2755c3eed25df1a3ab2df55e083eda5466f17a29e8d2e17a3c26c4,
        0x39415e5792222515779cc0604345491994ae5c51faa6c717378f8d05c6afd53,
        0xd400de627538bb6f1f16f44a29c223c05a34a9938c3a247c5ea19c256dcf61,
        0x3f5fbc7590e22f64f066e84b8ec1094298a2698ec5095b323eb97c7066ef550,
        0x370a03ddb3987857a4cb8993d0f1bc28c4857663868fc766c45387bbd52486b,
        0x10cb2b322888c2e74f4d282db71cfc5f65eda81625b39e81e63b6fabd28d115,
        0xea609a3090b664ce7ee2a6dfafa42efd31f1510f6d11315c88be4be28119f3,
        0x33fa825e43bfbbaa9d14e0b1616af2a7cc98bbb1109785c18335690e2142682,
        0x108a6c28e3aed5c0a9f56ff5c97451a92c3ca5a135a9bbf85006e7fc379671f,
        0x219ae573dcca0dd7f3b270ddc242e00adce61799921f64309ac1a2bd3377b28,
        0x7baea15b2cb10692456332d0f2c98e6f1d1b52cbb864f7a32554558601d5551,
        0x76171e2746ad55366c5db13c25edddff5257caecaca09b76136d5d54abc146c,
        0x7328f13716986bc38c69f10e5c75ee1db01052c059928c8b3149cf7e7ef15c1,
        0xb4f86eb134cd9ee4eff933e85356b3026062a5324b04792e956f3dd43da9a3,
        0xbffb23c5662f6e23d3ae5e574572030afe297e9fa19b609744cf9f4afff997,
        0xd71fa24f89d9f24b6f2c7aa8b04aff1053c5426186d35b8abe731505e58cde,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake322_valid() {
    let mut a = shake322_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x345524db7c0cfa9fdcb841841326239a9f39405d1075debdce8e3c6be5f4bf5 + 0,
        s,
        1,
    );
}
fn shake32external_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0xd8c46c856ea532ac4fdd8efba47d8e86, 0x88f2292c3cbf98b85518b54ecdd95257,
        0xcd0644defb049632ac759444967d637a,
        0x67c70be790bfb9f0e869b3f5dd77535251482776603227a291dadd2624b74aa,
        0x7e2478339fd1b820874cb2052acc8795af1be06b3c86227844c5bf0cb822870,
        0x2c9dfbdaeadaf4480c5913fa100d08ddac7de99e15328d6c1d78fb8cd57607a,
        0x3d8f66b77bac8e28bbaffb2455cacf170b32860bc7d5860b6262259cfcd74b9,
        0x404445375d2f0a422bf7dfc1edc61ffec3b8b59bec6f3bf49ebcb45e082a756,
        0x72a38eb77b25d4140ded6a306972c099bd06bbd3f4935afc9da62c107554366,
        0x786016ee614299edfc8c60058afbf13b0a3d6f889ca0fc17827b50baf0b5458,
        0x429627678c71f97e0f4c088eb2b8c0c53e64a0534d7ec87ff068318635a409c,
        0x602bef99eeb7cb9ae8e511198dd1e30ed3eb1f1d15913f67c144ae97704e86c,
        0xc13a38bbe1b2b348938ca346fe8ddde163e368faeb38dd1a224a3bab1000bc,
        0x3fc6988ea934b639c30d67cd95ed383fcb43d58a22b220cc070d47d09175a3f,
        0x59c5b214379ff82337c8bbc7e40e9c212020274a554b0528730f041fbb16e52,
        0x6a780630447d29ee0331a46c4c4586fd9b0317e7a17e184ae86848e843bc7de,
        0x248f710f55932ed0ff1ffd552af590b305cf6ac6294f72c5f0999a5018b4d76,
        0x4bb873c95444017f4e7494fd341253fb254e0ef1fbed742f7dea2914e6fade,
        0x59691234c8e4da80c00d5a856bf80bd45e716d24b534e3aa4abd5c2b7c80995,
        0x6db04a61e8cb41657cbd5beaaccc219eb222fef9080d84187736dda6900309,
        0x541be3e5be78ab613a89c46a643ec76c0f8d6a2632d3fac7729fa4897968a4f,
        0x35104f62810062bdde13b94e37032414cdae3f0229b1787cf2ac1c6d4ccb183,
        0x24f7865d7285e2b2eb35f8184fd12c60837f7073b12ed2340588b96dd906bb2,
        0x59f895cd03195e3c5245a9f05f8975825bf5a2c172cb82b2c2bfc4c0b91f27,
        0x581f2e03a7217c60bb87c34d20e3b329ce86f58f95ce9edd81bb0c4211f4a55,
        0x272e03f419b761acf30e9273f424a8416400edc47dccbe0b8a2296b6939a260,
        0x4f67444f575d1eb8c207f809c7c6e576e221cf87517db20928c08d67e8922af,
        0x3ecd33d9c78a4d382d0c3f0aeda9418d8b891bfcd68bef4ea2691cd97058b34,
        0x2a4dc605141dd11032172da32b0360a1d292c41804eee2fba4e2c3aace73cf1,
        0x25146682fb48f511fa61865b7d87a960d326b77078473d2490f07651e5c2bd6,
        0x6e17552cb1778292fbc074683dbb1674882824f6fcea3ce77bdbdeb83255e79,
        0x526f7d47d4ae990c1ed287ce52bd910e26e380dd0c63d52efeb509f760f5bd2,
        0x6f16d2149bdcdeb5e374eb712fccbbf056705aa30006c53a1a1f4dcfe938002,
        0x725bedc3af645b2094efcf4c0e8c362591bc975ab4ef40307ebd7f5102d400b,
        0x6d208397a62d0bd5ae2b69e0ca6a81c7236ab87fa829fef0f941efe0d595c8,
        0x1bf3e6f0ef0dae0139322022909254057547d3437a2c23e180d67bbec3d5943,
        0x24db27f0ee0e152ef086986a9a24e7b05da66b76c48c36317ece512dc3c6159,
        0x440d12362154b833297def68b246efbe549266066b8dfdd5a6af6479106acee,
        0x7c49b8067133eef2a32371a5f5555d11d675a10d0314c363e95b9112c2d7f53,
        0x446e7f5362d2d12c4a34d4aa7d464172da613e1a0584ed1c3e4a175397c9510,
        0x79e385cc3d4c635add5f70b28cac7c5f601f6d9e814ec56de02282f3dedbb9b,
        0x666777bd9a1c7d38a4869df63de6a08cd3dc6622fdff34722066ee8c227de24,
        0x797aefb887c0d39eab1c422921dab37e466f72bf582236919e2b8b65ab8c7bd,
        0x7656a1753337653646ac1b99f50861d9d1d1b4df4ef16caf265fa66c4370bb4,
        0x31ed5fa90ef654334f513818d366a3622877cbaa7da3c07acc7567067e52e09,
        0x3bc7604dbdd4633e24332ad1794acc8726af9d15c8be47c52238d6a16cc3976,
        0x64a80cca567ba57074adc9015804908f946d51b3e786f260acc07d4d5e9b430,
        0x875fcae404b27adb1b30ea8547f463c207ed3a6e7e5efbb4e67aeb2b1afcc9,
        0x67db50eb24be52cc935f20969e749a55752a65ad071d9b54f78478adb8f23a,
        0x7fb96894a379f8d411f6d4d3da6fcac668064b24f3454d9247d351352995198,
        0x776b948a5481eaadc29ccbe8fc0879b68d1734fa758d67d1812a6eee9e4e2c2,
        0x72c2681d746f3cea65999c87bf6f2afd3d7429ed21eac7c5de73d73acf57292,
        0x2d58acd4e53eb6cb0bbb2e5d7b52239c7def63127f8b5ffb2709eb2c41bbfd2,
        0x5a844a7a172b9612e6c1c7a30444be3b279d458b90a3af4540dbf09937da5b,
        0xaf841116a2e523e6f6bff0598ed126f380c6fdf51e34da319b247f7f57484d,
        0x4cc8e87e6a39c9a2d758694830cb903f3a730deb72b400fa7a3ccc27f062dfc,
        0x461e71cc2d1fab5b58e8b787322f398df5f8a7a93fa2291e8c4d872d565a4f8,
        0x403257f2e1cd3a503a57b5d92bd6e2336b86a03b206355f5778c2fa007d97a2,
        0x442bd12b45ca3d424a9b51f15df312e2b6930a9fab6ffcdf8b55fa22842e6aa,
        0x1229ea027ce8e437c4e93688db550c81afb3bc281efa7d43fa309175dc32883,
        0xdc552b0e9e4923d91121a5fea64970d0975672fa7c7bde3153e49b4729c10,
        0x4dff1b610d4f55e1032fde22cf43801d30e9cbd4e68484c836f9b8616189687,
        0x127182bf4785b00ce55d198a6b543380d784619c9a16b96dc2c3d543dd149ca,
        0x1839b8a98ef60150ececfd10f6ff4a55a49fee2640878020ed3dd1257054a19,
        0xd0bf3915707bfdadd1f3c177e4d0db83dc7e86dc122a50073e746469b5c9fa,
        0x30674988e1c4697bd41123af3ad205a021b0606ce485566ff03da297bbbdf6,
        0x8ebb1e41d829a816765639c5c0374c9cbc6bccf602080d4385c580f54778d3,
        0x7bcff5e2cde27ef7b4411275463a4609da1a11f4fcbdfa0d5f63a971d6ffcd0,
        0x58a0d2dca7059026e95b4ef20faab04fa58b148ac994eb73f5e43947371dbd8,
        0x3e378bf7579e234e067f94faffbb7863413b2f8327d2b6deb44296bb541982f,
        0x385ac0aa7ffd4ff4c4a99455a1a827ded73729b8138d0af47eb4ad7515f9125,
        0x467eb4463d271621a68c1ffc175b1acb5336d485a04c22fd219b4a5f562bbea,
        0x1c2d3c6de3859205f34306aa9737d32ff2e67a3caeb1fb8462649929c26cd52,
        0x550912540fb6fb1965505601d1b21895214ba0e5e82de6f695685401de49c03,
        0x718a0b186303bea502f635574a14c0ffb15c0a8c7f6cb9d2bbd6574aa8ff0a3,
        0x6e4499c5e70b6e1a8537022be719a644e88656fb12d7e0beb53658462a3bade,
        0x596bae621e7110a7665457969591ca7d6b2a44af91acc9015f429f300398163,
        0x66d7dfb69ba75961b396cbea9ab0300f4fb0dfac0a9d36339f63753455888fc,
        0x6805b93798796fa06e280c225b75e00dc7b458868f67f12fe53ef0e9d61b329,
        0x357204634bd5be5683bb67ea5630af2461a3b62c3731692b8b3bf93c15a736b,
        0x37d122153921930400134a6be72d10331de3c6d7a6fcebe178de67a358563fb,
        0x1cee85fa230fd4fb46ba0af7093a39c1373872a5d3e35517650699a8f79de9b,
        0x1bf3a23c85c06a9116844e908ca2bea19e171abe339992b50b2f7732ed9ec66,
        0x49b437c763f2931a1274d11200d5e86fd2adf17dafa27432ccda6ae6a753eb7,
        0x72d9d252db88570ead884af058217eccbf2ebe0644d79fc2ae0ddd014a1c636,
        0x4a73d825bd9145dad847dc3528d1394b01840ac2374f0fca174d707d887fa68,
        0x553a94ab4cead7d0bfc484ff407c6f07df3ebf98852ffa8f799f3b60334db2a,
        0x327129d6974b0ab23020fb68307bb064260ce09bf6454fe9c993102deeed4c7,
        0x1ea370ddcb6f4d7dc9e6c3dbc981379a24acc6958e0f12e9051b517df056f51,
        0x2a8fca715abd259afd3cdc98a1ca77860f9a13b27db4db80ac12cc9ff91faf7,
        0x6e1b7f29dece0ec0c88cdd88983617108f3847b4f9c09ab29b8ceb4204d856e,
        0x2acb85ab2d9d1316df4582315ddc8dcafeb602b2e1adf83f51cd1bac285179f,
        0x58ab39ed5d42337fde48ce1d6f6502fa342d78dde68f92d93afd35ca410cd65,
        0x77e186744bd047049f17562f0e0ddd23d9e21fb0d803d9de98c587769db8352,
        0x3b5c9fe3522fd40edf85f6370fd6993766f0a4bca3d04f7a1d89aec19d1834e,
        0x292199c8925b073f0760e88d0c142bbdfac690574d8ec333e6623ad75aaf0c4,
        0x284aadba12e1c2ed361d801d2ca0bf83302f2d34dbf0f314f3b36e911153f6c,
        0x67c0f72d20764e3767c26a757a4fe465b788c9317366af722ff890d89d7f9cb,
        0x1c9829f851bdf4d766222a9f437f2e6688890ca1ace8fd6ba40a3d25acabddb,
        0x3292006a5b40f7369e08cde38c4dda5bc53e197a311becacc4cec8e074b87d1,
        0x4159694c8f0d8b37eeec5eb8bb54a8a00eebf277d0d90f7a1803a81bb23ea46,
        0x66eb04afa55bb7c2f937e12028ad3637bf66508d9faddd10b2cf16126143951,
        0x5e3cbf4ede8fc9bbf57746be92b87a2ad671013bb57b5612ffb214c59e68d0a,
        0x6fbce2bba98b3dbf534a43af211148944270a573ea7c98938792cf61659555e,
        0x5c29869dae446615e00e53cf2f8084fd5c2b794288b8c2bbb91cb5265145e7b,
        0x54c689fb114146f7a8bdd194463b8f7a7b02d832816144f7e370d5e5b54d128,
        0x48eccdc1938d978cff8d35a23ad23900bf0dfe95b15d6e654b69528e2a19fbe,
        0x55baed544bc4904b17fc0f27b700a012c2640d415f25a0f8e0d4ba8f24cc06c,
        0x502a6864652e18336d0e49b7fcc4039829d9aba4e805a5350c308360335716d,
        0x2759048e23df3d4760f98169fdb90a499f2e6a87fae3cf8b8c139994b633fb5,
        0x60a2089372af0c6731f9cf941b2a1f1c557435c02d6412935b8707d0fb1f54f,
        0x7f0de384fb2e94482dfc34a215b77023b5560ae3e2b4db9c725cbbfb1bb4607,
        0x2bb163b16151f2ea104556ddd433dea9faed8eaa43e5d4ad0ef0bc09df065ab,
        0x160408a4f2ca122351a707b8784caec8a15bcc1f89343bd29003a4eae4546a2,
        0x142fcdc46cf649d95f0f40cdc4256468903fd8a6258b1cc4028bae668793285,
        0x1ca3c0b8a292eab33f505c799c9489f15995b00a53b74a009d5d714c0c90bbf,
        0x1137f531cd6d9c382febaaeeb01eb27ec51d26b611bd0fb5da8f46828633063,
        0x10c8744084a4acc0a614bd6ca6eaeecf3c1e47591d9426aa4c52478b0a1310e,
        0x639086f91d620e0d2d74111e6aacf72d1d2d006c84cc6076c760ebc65c78281,
        0x3818dcdcd33eeba9ade5b43d775ad01b71b3900cc15ee2e706235bfdd4aac91,
        0x253c8026078e7d6e1377e34024bbb1c94f73c7a7c581d36316c1089ecb3bf55,
        0x79b323a856bfcec48d20d14a42ae740941916945e030121d877c97e7acb5789,
        0x2e26bfe08ec86039c4005e80a1d072047db280a1b91a3cca76a68f671506346,
        0x4c0dac68f3cb7bcefeab68a15a6c4bc1d78882c1b4be285eeeb409c0ceb4dc,
        0x7356fbe01cd6ca5afbab525d23322d451d998339835af7e7dee123b43728478,
        0x474abb93077d9e15c76d3fe71d5191b20e647724855297830a0b107144d51fa,
        0x775d8f883354902e71012c8d0d6ec03e230accd0852bc98bda753f251764022,
        0x48274e5fc1b44e2689db56d2ad105efb71a4cab32a1417404ea29f22f071914,
        0x244e6eed3ede86174a0343aab6cc6e0d29c3a29eb2220ffaa3a2d7d87eb915f,
        0x353802703489555dff6e541573a6f81128fec3ea022edfea0d1c27197ee7474,
        0x6045fdaa4ddbfc8e15ef4f5cdb3e34f3387acf8ff19510518bf548ec8ac5c5d,
        0x4fbd612becfd340e94e306c7b0947d8a894aaae370bd4b7e47a27d5a5b6367f,
        0x2d456de1cf46f985837e9609a213a1f2e711daaa0997fc34bf4662f30b3cb3b,
        0x75971150566d165aaa0cc5d5a3d129e59aabb108127bda08566c559fc7f76da,
        0x1f86ebdb97cbc9d9e4e4fdac310b084e3ed75acac2c687e28f4fd25b5820046,
        0x5c100c879aff1a9e755756ce1c88c8d3cb78a63c0fe798223ca99fd7e23d610,
        0x48f45fa460117c3d3c770f3b841ecf88786daeb5c5d3c87c11c5c11b75b1574,
        0x2226df4ac94aac97b11f451856c78728c4384a3fdc951af9958daf709e500c7,
        0x6e7dfa76406763e631839dc85533b832bc10ba373a30d8c9a592c91f7359fd1,
        0x12181afd95d98bf415d923ce0931bba71805461eef0422372f8f68388793297,
        0x3e78e35fe857897d16e314bfab4dad11199e6a2f1a48a462c2df42b110a957d,
        0x22e865a7dae2b87707ae0b0414bb66b4b98a03c0e2eebcab254ea678284b569,
        0x4d383cc145cbf2972c0929c2d16917c043763f603a104b1e4418c98e375bd1a,
        0x5af3fb39b8d510f25e214062e13733d1f0680c8e750a525886acfbe757fa5eb,
        0x71e72d64708ecd8a9994433f31363acee3e9cf09db384b4e809c682f5e0b014,
        0x67766e6e9ac4de679667c305758873da7d325b2469a8d81948edb9474182873,
        0x5362c443fa9b8dc726b875073b7b26d09c94c24b7ad578a213061a1b5c15a5c,
        0x30fe0030f80027086bc65e1d850f282ff4c5226a98f8f9b0a7c538973d7e76d,
        0x738ff90164d71ac1c5c4bf0b5d0c490aeb15bc8539fd46ced65243250e7b1b,
        0xca39d7f96bb2ea6814c5123d5ce19310d7bd70644eb91f7a35a19a40fcb322,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32external_valid() {
    let mut a = shake32external_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x800000000000011000000000000000000000000000000000000000000000000 + 0,
        s,
        1,
    );
}
fn shake32freshsh32c0_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x850f32471d42e52ab6aa00c5c15b5f4, 0x84955ee8419164a067023f280b9dfe23,
        0x266c44d5bbc6cd4eae33f751bda6e8fd,
        0x46d9729efa80c20bb8cec6570c19cdc8d32d5c329f985db16281181ce56778f,
        0x533ead4bb240e573a7dae948588f79bcb5e74f6f9c38f9555c0ac43d7aa2845,
        0x51c549326fb0210dfdbedd61efd9c8342d6c6785970c0080823b5c6f76a5d8b,
        0x487b423528d51f424b603e4b44030e8d783c5b5592e3df578ab7aa6f215708a,
        0x44cb26d48ea700440e1725a643fb371314035164f02eef531cf641ad61b0843,
        0x6d63ad0f9c6a69586ee483651b9f440f7023950383ff21a56e4986519d7775b,
        0x72c05483a2829051347fe3ca23502e8531c9b44ec38b858007314eb39826509,
        0x3157c301f9038627a59ff28252e389c9ac325a8ba45d5fdc748957f940baaee,
        0x49160b0a06710436f05117c7795adac1f9bc3c9e30225868d74ed13f481c1fb,
        0x9e5b6ede24d0151ff431c3b8f9748f5fb2202e393789731b041606c56377d1,
        0x19cd1442343285c259e775db58c2f3ab211da13914760ea4acb7ac9b0906b78,
        0x34e9c9d0be6d58cd8f827f86832c3000803f3206f8cdd8e68756b414d0f4a73,
        0x7ab81c058e4703f5fc4011a368ef13b1c484aff18c06ec25a3d75752d0d4b81,
        0x7221e4125ea0a647e2bd2fce580fe666516e4dd39db84e04caa756da9b3f278,
        0x614fab6e5ef35b5233fc2d5fa7096f11b103143829f3e647cc04907322d1c5b,
        0x2be09da517f99dd21b4cf37590b0c55c79651db87f1f2c9fe0848aa3d1d77f8,
        0x3b2e44c000a3501873987740fbc00bf07a5c7c892c6a8c2109b7c9b634ed5e4,
        0x108751af5fa29890e406fc4970d1275deca782b147f941ca9bb29f794bb5d74,
        0xb2f58d203631c5cb65f1c4a9d3f25ff1e1c0acf021845cfb963626f3d87425,
        0x724f96df9d4baf4c75e4451839dc08231e4680027fcee596c4616f7d4f35359,
        0x60933d046ce7c144a65cc14677a87026803e6f8536e4f1eded186b90a3eb3ce,
        0x7e8f952778d2c1b356ddbc9b58969438026b703a83b4f20f0078a7beb5e1cc9,
        0x4b3640ab124fbc6753f102bf144b99d3d5c430c8254a732a2296aba1fecc05c,
        0x485e383af7534c86dd1de33ab9d8775ddf63ffb3b5b0a24db432bb6466545bc,
        0x5bc3f6961e2f46286c6f71713d5677a03571531d2181030a4fa59118775b338,
        0x7ae5dd77c0972fa9ca5fd1246ce4835016dc2f75061e9ce8f4b5b49104e97a2,
        0x523073fa845159f985769d5a89481228f13a37166bb5d2ce8b674298624bd53,
        0x69457e363a2d770dbb2d820adb667f531fbdd51b2dbbda09fd5f8169af85da2,
        0x3c34bda2132440510046e57b4739c996c4b4ffafa3cec544c962b4c68c833e0,
        0x1a2e42767f860ffc62c747a8da0a97882128732e00a913a8c410dbfd0891c23,
        0x34e0143915cfe8e878c34e519ee4c9c714c3a9819b64203a368733127dc76d6,
        0x31a7e5425c32af04c9ad65cd79d58f9442fdf97df19b2074467faab3609cc2,
        0x4d33ff9665ed55fecf9468ba80dc26d9028e1e87720e4aa872385307e66f4d7,
        0xd7a80a286d7ef29ea8ae448513b74a0b9472406ab293b000f7a892a0f912f9,
        0x38281eaa09874aaf973d51d1c128114eae93488a623105c3b65bfcd46913656,
        0x180078885f62b629298277172f393e3bd099313634a19572cb0e9b1a73c7135,
        0x5ec8f89bc7319d3f2c9492ae1a976654e76dac0e26d665527a3a0cf04360f2b,
        0x6a9c1690e2cd9fd46a0e79e4f022dc036adb0ce9cecd4e0da903ac73d5a6b44,
        0x34370413a9891c3f6f4334d9975ebe327a9f708e6e653a6b8951758143732c0,
        0x70aeecbb047424f52dbadc88eb6bd5529bfee9b3fd8393ebcab2a6ebf7d3443,
        0xaeda049baffa51b030be4396af6920fb0138e3decfed7bcb20748b8a76d6ff,
        0x2da54064637fbe4cfcc35a5899078b650790e8da70bfefb5ed292e4dccb9ff1,
        0x5b51048015d0fcddc56babe5dc0d8bfdfbca204c946b3344441eff6092cee9,
        0x6acdf8f281ee2f79865323617a73800380b5b688485adbadd03f04b696cbe1d,
        0x6fd97eaf641946d7c2fb7c928e6c6662b728fd2b40ae1054f946bb6bbce7950,
        0x28577d9c65f3b042045c758a073d47d681cabb0ca5b4bfea3159c86d7f571ec,
        0x2d8ec0c355b514bb6bafd4505a561f0bb58cf9989cd34a9a93823b001061fd6,
        0x6e71dd3c9b0d27ed4ba9ed2f681cd4f3b747bd510384c3d620d7097a8d79fe3,
        0x2db457c99f969befafb49021e4ef304307baf33874fa07c5a1bf7172458380a,
        0xf64014214a3b7b74e4bbf470215019ca146f1563a9ea019d20356f5b20d630,
        0x6e4f13830a2a128b7ebe3078c1893c2d002c8c6f384164c35f77546da13acb3,
        0x5926cca98ee9242ccc6dcd18812ea0414c9d5e5e301f03f1417ea69d864dc0f,
        0x49fd86350bb819c60d54661adb6ad2492d246198aeffc1f390fd1c0c332a802,
        0x1628ebd9ad26ae3ec29e425e17741209a8e7465f31f461d6d44c4c41a82d28e,
        0x6f69c5c26f39979e275e343be8832dc73a5b7e5e192549d5047963442ce77e9,
        0x4ec13769c7f9ad7267ae0a9ca1e35ce8368fbcd8d6e06f750dfb2ee44fabb82,
        0x6ff4b7a18466a898465b79c2f21b7cf81c63cdd22417f9d8dc49b45aeff4212,
        0x3f43e93b45c847b9cdeebd9a2d9e8d9e4c7adb5e45cad14d976dd42f30ac3ef,
        0x2c28765fafee2f1ec990de78961635bd08c5023868de33cee0f08520283d08f,
        0x63c3ca18564d4d75b29d92c0e0e5a38a64d2dc6a1d66abf6ac32ec201bb1e23,
        0x1c83935f3b9866166acfbae2ec7680a06eeb1488c7deb3486e560d8e877e602,
        0x428bed1b1dcdcb327732d175975befb4cde75f3f6acb44859bc047a610cbb41,
        0xc058fcdbee3173cf3598063650b4634ed4047e3b95ec3277ff7095676b1871,
        0x52d2608692ad3099dfe43bb01cc0a16f94c2f96b092e49fe56fdabcc16d8d29,
        0xd8671b4ad4167d20fd3e95d78ad2e7c84804e39715bd23787cd41bbaa741c5,
        0x3840492de20b10cef5de45fa849408598b31950f04db85b30fdf896afd6464a,
        0x6242d89116efa90f95bbae366ff7b8021f9420e1fac92775b10b622bce37324,
        0x22a2fe807ce86ed81f8edd90bef0dc74a2f5a015c9b0244ebadf3a77b3e0bee,
        0x25744f008e74571a57aea4b66434c0018eafa1a4743c8161297746cbd3a9ed4,
        0x29f43d2ecab835eeee7b601f6064fcf0960ccdb63722049d197b585691c2278,
        0x47a9627e420c6eac18735fbd6ab1b3f4741a3cbb0e72b00213dfa8851a51117,
        0x1843cb1ca7312037a995c586ace864efe6092081294ecdd2579ca6f75c392ba,
        0x7c7e9e5ffbe72ea62339f1def070afa87e392ef3ad61cb6e704787c434eb369,
        0x2f8119bd24a085e73261c2e6959b64721f0e644afe99b5552fc536ba9c21936,
        0x2104cb2a9094c865193bb0de24bcce9ad25b60f1001fb44f0b5492f4fc7b6e4,
        0x1e1cc0207ed2dce481c836580b481feaa4e2ce57bcf4621269d9af6f15aefe1,
        0x20b9556681bb85e25b0343d87048e8a5ecf3118aebd0b86e436ba4b340f7c6a,
        0x7b516093886d082d10cd691650a02915e8b894cfcd1c2e1e447e42733cc1b58,
        0x8a9377c4069802a687a811b08cb3b48bd6539374d42c09405d9c80a0551cad,
        0x32144aea59c57809ea9f36f86e2cefec1d042155835d67badcf2b1c233ec924,
        0x1c95d7a2ee63729c8c53eaa2f2189e9cb095fdefaa250a9e24ed6f7da8ce363,
        0x1942d53d67365017777dbbddd01f280d110fed13e6325e5866c17ee6b44e4c0,
        0x6a6fb48afd3885e79fa28845710e9e4868669aad32325a3ac768d6f4d1a1f35,
        0x3b97c3bd6e2c1634e59801a06604415bf2a7e435531dec208132f0ae7dc6723,
        0x35838be2a5e24e9941e1cfe918b0c94892fa71c0a58098f11fc24962ca5c4d8,
        0x109c8eb55c319831a60d5bbc0e4959e39371e571db57308dea18041e54ee85b,
        0x6e1d075f7fed2758c1bcb03574e3486fe3ad03cfab1effd4e92164de261f84e,
        0x1899c45ece87f861cfe84a6cab93c50b795449a242dc56995a08977f59677a4,
        0x89e40b89463bc98505d3176bd6add2fd4c9ac292b339341c8615f1d1c6cb30,
        0x769eb25d4391f7bf749800ece7267ebec101af5f1371627456897a628825e7,
        0x485192d3c113b49ca16aac58d22026078e6e37e241a9221b10b57b7eda35e04,
        0x464b3184856aa6fddd9d285ee51972be9dbdb420631375d59fcec637c9fb261,
        0x5de0507b09b4e3a070545b69c8467d0613276860027a842099b25338115a248,
        0x66a216aca0bafa9ca3cd5aadb793c218b48f3f6e68ef1dddd78ffb2aa7978a5,
        0x79fb89f2fa4674487fe36de68b457a98dfe3a55bb60f8513722973e2c1d3ec7,
        0x1274a4eec5fdc8b78e03445369955893fe81d4cda6b1da838fbe4e98bd7fb1b,
        0x3b3ce657b36e0479987574806d18fc31bd6187c3ac905e51bd7ab02466df776,
        0x61b46dd8e23a4ab36a8a79b0df2132f51cbfe62041e76a2c41867cd60717c37,
        0x2336a2b937c3d1d679e542318047e92cbcdee1cf62fe61d6a293c0857fb9481,
        0x7835d61c593b7ec7913666a454c78ecfd49cebc6707acd540f9c8e3193884ed,
        0x58d4410ce8082b1ded3e8c1dd7d6357a37715afade02c73b24c55a06ddf7053,
        0x44384bb613f75c3253c1e93391c35aa015c61165df3391f0c8aa5265fca725f,
        0x20181b0764d8f7f22f3d4dbe97f60b5e7e206a41261f7c7822d177dfc407f76,
        0x26c5e2ecb56bb4e1fae917bc69a7d16c4211b541fc0a6e14aa191f795f39c75,
        0xd33cdde7b97fcf0464852ea53002d4b39cd5f9a7b6bcf088f5c685192fe654,
        0x7577651fb893de1c090acb89506dfc8f7987b5b2017faf85a828d0d249d97a,
        0x18248d7d55e5b46d2a8ac5fb744361460d7aa37f054b9b4cdf9d42e588e32c5,
        0x34d649c4477c7f01fc10508f5111dfe224a1fc6153124ebf45d4fa90e81a9af,
        0x5f5365c90abf251dbeb6de3aa354511bfc08c0474d6d0c473dccade2caa688d,
        0x3c9e1f27df59bfdd23cab7050ce06012e008b86e9c93626bd50b3af511853b0,
        0x2e8c0f111be31ae1506263a69a8fe891a090d9ff4672bd506cd83f72a141471,
        0x1e9391e101956f5a4a968f3a528e1a1889e7581f8ec95baa43943ba038cb268,
        0x7fb7d816d0b502187cd8d624bfe81db7b9fa3ecc93dc86a379c710c07944864,
        0x579451ca4af51745d7b202b71e494766abdcb4064cd98fd043e42fd01e6ca3,
        0x366709f04c43583dfe94bc9176e8972be35b9c7a197f654fe00405aa3917139,
        0x5dc6a938696cc3ae45a41052bacbed0b728c0074e60124bdfe0802946cae9ad,
        0x9e0f5f2c78aba8098dcc029eb003d88f7003f9a0d538b11adfa6d3cb85fc4f,
        0x107fb0fbe34cb9e2468b259375973382195fc167a118c73c0a37caa35077221,
        0x72cef072834def7f13ab8cb29c9671ae0ebb23a7525c626f2b14249dbf6c514,
        0x27d3ef6e09a3209abe0c6eced8bbc4d235af190189d99b53a7d22c06ab6dbd7,
        0x210ef78f814afa9cd8701a6dc86d0033ab9f49b6968b81bc989fc61ebb2160f,
        0x4f45a0b98b26d3e46aeede777cfd667e2f1bfa3f62bf08f96ab07ff4c81c2c3,
        0x719424a96866cd8f30014a82b2be2c91bbe663afe67332b3396024f6e012c8f,
        0x6a2fd60daf3c420958e647f92262b4b0f7e4ecbda76ce112eec95be573e1bc7,
        0x2dc85de4edd4d65af50bdc430b889c5f2c8660ff01e59b4b4271d769e491615,
        0x6ec4562be28bcf9b29b2762a5c382f0b484e06f93d76ef35c9d8448aae91ad9,
        0x26fdfd598df0615259fdf901849f4e976fcee297dd19c5c26cf50c95f90e7e7,
        0x743b51e8b334b0eba6e2e0819a3c1a79b6c1a74801aba68ee20b01361121750,
        0x3362f8f337880749cf7ab3012ccdff7686a4fcfe0fc93c0b6ce3d6d7facbec7,
        0x49e0fb7fc58b62d885469fba7f23bb4dce6bebc84b6ab6b6547b3f4ea4cb92c,
        0x4c6ccbce57437ae40802e27ee9110bf086f34b77ae26e8115dbae1fe972d6dd,
        0x6ffebe0d1ef017adc07cbcf0b38ec461b23a03fc5f5a34a5d6401ad51b44c27,
        0x756629046f80be0e9f9727c50e93f5d244330c6f09384c97f683a06d0216f94,
        0x2ff1249e80ce81011a09dc19983f1f7c3efe43b2e69bbe7cab75896369e2be9,
        0x55e560d8918eb0bb5c26429d664b0997fb018cb25f34f2a3c50ddbf1c40caf3,
        0x732022cfd495e296f8c7f6bf426ff4965cab142b114031452bb474d581e89ba,
        0x712cd576ce37f35d2c83715b991b364f4c6e4264bc4f2bad5d94d09e18be51a,
        0x34242f4ed04f01a11ad0f2fb061964ba435eb0fc8906bee72fb5e2420b7315b,
        0x62465af3cf1e0046a93cb1a71da5b855cc17ae3747a06e069f625131c32a229,
        0x5e1c0ba71a0d99c3906442156c1c798df46d6c30f28c9962d148f2cca361492,
        0x44412f14c67a39bfa3be5efb0e39686ad78a6c266f59e6795744ced4430ce60,
        0x555e8abbc926a219d257420ca7c87c2e0053fe1df4640ca9f6ebb50387d55fa,
        0x26d318fad6f5175f407ba46d5479602b7cdbb2e19bf192d94ba103ac56832c8,
        0x24ef1d3cdabc127d65fcea40b827dbc504f55a0a9d7e27cffe7a96a8eaa3659,
        0xd8d88dc39390fa3665cef614eccb3a008e0f9910c962aed3b744fe3d6c5a0d,
        0x20ab14318d198ec0826a9746526e0b0ab1e2dfa697e222c382d1435e290f5b,
        0x1a05e3896ba797d07d8de3d2a3e57a10dd785ea456517c8ee5bef7012a5a49,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshsh32c0_valid() {
    let mut a = shake32freshsh32c0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x15cd89c2d5cb2e1ec2498e82877c4000b63311dbabd1d257438cc63198aceee, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0x7cad2a647798abab904a44d32bc59e590a6535d7b970b3b2df71b643ba55efa + 0,
        s,
        1,
    );
}
fn shake32freshsh32c1_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x850f32471d42e52ab6aa00c5c15b5f4, 0x84955ee8419164a067023f280b9dfe23,
        0x266c44d5bbc6cd4eae33f751bda6e8fd,
        0x254a84e8dd7d02284ebccea46107e95a8d5b7f5d9640bf34679ae3e21302761,
        0x4ea06316156aa8011ce6dac87cf5dbc47c3417b398a51ddd4b3abe7bb843e42,
        0x1731b5931d848634c91b0673406c39d79881852ddd4bcd55cbb01da49908843,
        0x7a70bd1caa74b2a0c3e8f2803150681dc98051dad104f5e96a06c483ccd6824,
        0x3d4ddbe46597a184f68d2b954aa047b118a5a915d3ae40ebb209e46b6d83c5d,
        0x5c74c4021a0a61309367d273fdc46c5b8b00d040eb761757ba1e566390f9d52,
        0x597201c57f27387886653775d7f454621414b60af076a2b29580128f9bc6179,
        0x754a2ca4c04a74c8656a1610a4cf77f300b785ca0a90f62692a175e1b3c68a,
        0x46b57e4aea28279acc20eb24f615177f515fce85d56d88461e474501cde8eee,
        0x2c62f04f5fec258ca5d42850ae1f38893dc03c1f7592ae93cc6a617c8b21882,
        0x51f226208ba64bf490f47c4ebc7510636046cfc73be9cece8b819c233f0d2c,
        0x6982173715caabf359890eddd0b088b92edda38373b376552dfad06f1c0e808,
        0x3b2245c8b8159ece76f493b1a7f76d0a273aa18f26d4f4e73338c4d710ea1d8,
        0x19e1b53eecec516a02e2602f4e483993e1375b32975aa80d7fed287da1ebab5,
        0x3aabfbab864d111140b0329863e98eb138052e42ddbdf843494d3dc38fc549b,
        0x6fb4f9a9f2d2a10a662596139b51189449f15f9f446fa57055dfd5c0f6b3648,
        0x3b6ad30fa81aa78f5018521371d54043c2aaca18e28861c4c05e8bbf0eb8874,
        0x4333e98cc06d558ea68c9e477c7afc4306d95ff4515c7d19c89e71f98e5d364,
        0x11579b1db8eb92dd17b8435675b79b558b3a5f971f5a6f7bbb94740ec03b7c9,
        0x6fe3312286c5014659d24e3c806815d3bbea44df267d2c839f24415ce87cfb7,
        0x2043a77ddc3f0790a74f75eea1d4272a53179d9f047682f72ef3a1155b41eee,
        0x1b78c0e0e2e3df36c60f8b988e2b1dd6d9183b00284b01da151d5545838d8d8,
        0x58fd7d6f619e94c3e30281154c2f8e54298971d282e9a5e2b2f74f10029a2b9,
        0x2bd94a113ece84ac1f9a9a92df303622e06014a4816df53f7d2b30e96801377,
        0x149a61a78414fe98e4a6dddc15d38d1b5b512a096eec6dcf6b55a46ab6c8dc3,
        0x35ea75c947df8e2640224a437e95614b797324189e8c28dffff15214c9a219a,
        0x7b192810dd6790224d143d14998ffe8f3a381109f856196f6c962a4e5c70a7c,
        0x30fa5543c159f81e71d4cf2146b66e4d58c0aae4ab2959cc6250d8cffa36252,
        0x2bfdb707094ff72f1c9ee9e8fbb7418e89da486b1075df560191d3829d634f2,
        0x7f430532bf840839c2062678ec2ae7a0e69442815d37daab81a1a66a08b4172,
        0x1e8a24775bb7e2a8fb03e65b49eba8df6f8824755f75453448e2a1fcb92b9c8,
        0x45c32e726301bb54c3193cd21907f0279cf839a5ac66d717421885b210da80f,
        0x204638fa824b0ad17724c7b1e04c67896e5e317d01bf5c0b10154b0115dfef3,
        0x163c03d1e17f38dda7c1ffede88d5c93e45e9ebbc7be3960aeec024e96d0c18,
        0x4c9ea20902af7188423a59738c59bbb3ee5d7a2945a2054d6ccd55850f4f78,
        0x45b7dbbd611aec7298f9b339819233d5d24c72aebd522cd23c396420b961216,
        0x71b95fdfd5f1fcf8d17343e49833f613dcc7031749835ccba259c7ab9bc76ac,
        0x565e70afd6c2677b3aececfcc2026293d7703bbacdd2b616db67b40dc634788,
        0x6ac298653e7cb2205efe8c069b2a8522a32d1edef93bc41a109ac3515f34a9c,
        0x389492c012d4c0b7e747e9931d1d41d343da6c4b67741f1a621163b781661e6,
        0x78e8d4e22e7d59cfad32d6ec3748ad2de4a468830282a590133cebe69964d53,
        0x215c92029008677772049d700f986a177bab3571bab66a20b04ee473d4eee5c,
        0x4e21dd3aa4cf21502e20088cf31f96452d31733e9d3368374317795e58e78c3,
        0x2920a7034397384ce14c469b7d71a122c591b1cc9735f36a3f02e6822158b1f,
        0x17d182011a9229bc5dabe3f6174cf1885787acaa77fadf953adb27b23337fce,
        0x2ea50953e356a8a35286b9fcd157fc08262cf7267c87a9959be013ea48bc61b,
        0x58e83708b3f0d844a1f61c596ccea514bbe173b6591628b8af19e450d0b018e,
        0x27a18d463e4abc5976200c3226964b86464fe2b66431f6c1c635e6678d009cb,
        0x7666509206877e71d7cb646c6f80c41368fff6367d1b0ef57b901b26ba96e90,
        0x6893fbb6cc8fe7c08cda75838e3275600fedf29cc422c4afc5c6127584f6fca,
        0x625b0ea897e0f6aa5c73f5af727d5e7e5f4bfff5f90f4d92b92504525fb4c86,
        0x1d94adfd19f19d2f5039783eeb4d53c9fd24da832a408a4637f6ddfc99afdd5,
        0x7c8f36a58a19b5b41fc880613db33dadeb366f4d807ca8a4b028ac9b919fe4f,
        0x74c62ae9131e43b9dac026d56ac10eb464fe533863f4e8180b384ed292f1a2d,
        0x6c528c77b77122e64d9a807e6b833068913ba964abefd409c839fbd914ab08a,
        0x5d165c82053e3ee31fb41c038c6426b2822f76d89742fe67e3ac5f8015afed,
        0x1e1461c315d443a71f9c78b99607943d7fa4d5ccb4e3efd091bbbedc9d06408,
        0x332d28c01df37b784d47f447d1c58039342b3cb3c2e866b174e0c8ad9af0bfb,
        0x5b405e5e7642535a93181eed4ecf2246ad5917e9d52c866c0821dfe33c2362a,
        0x433e3e5276ab80db1df60c67ec0a4289ac9f2bc9c7a22735e0035acb13503dc,
        0x35245e65bedeea0e13ce1a26c287e7f2969d0684ef77251afea14e412f47e56,
        0x43ca8945883dba19587cfc0428aa7de2d3473ed316edec764af23633efcfb53,
        0x70fb8522da4415975ecc0dbfdee1942400d1713a49b99117674a5e393615162,
        0x167b045c88d94c77c1a18cfe18e3b3706916c68d60959da6116f0c6a8b38f80,
        0x783464ee69ae262826f1ea18cbc20d35bd6b7b9ea979f5a17cff9cb690ce1c8,
        0x52a677d8dea3592ff519ae4f4cf36c4b43fd258cce30be401034636285957ad,
        0x33cdf34ebea94281172279c604ebddc2437170f9f92895c49a1fabf7bbc8a77,
        0x6cde61442ff5cba19a3876ac2a6cc331426926bc0321d47307f78f510036e8d,
        0x474839a2d541d37e806827078b6cbbcdddce64366a4908dd55858e000bcc2be,
        0x297311a142bc251269bc5c8d7c628f02ab32d5b363e11b15362ad76bcf1d066,
        0x28ab38a247bb20709cce4609687584819a06c15e661d4f756621c05a5a50924,
        0x2249b0602b6c4b2e08cd6f81152c66e8089926a91497656dcdccd874cd913e9,
        0x1c9b2242d47b1d3c1337371e6641f8809f8b14f34e044fcbeaa19e2e1258005,
        0x56c8df2c0ac7dcab01f03c52417256dd43f68f9ed66d5113652d675da5b198f,
        0x7fead77bd9f0ce6d7fdde49260ea198370ea0deb1dfcbc413cea4d44d3b45a6,
        0x7f710f1f274ba6eb4b54d93320435accd9c97087d310700fe617f7af9c7ab70,
        0x3aa6bbc645dbea7444d2b760e62e213d4b364cb1a3fd91ec231d97743065c16,
        0x36a778d00cb96971e3da168c5450a7b8c081e2bcba8617c42b229e1748372be,
        0x664ed50713f396efd9ce4f8756a421b2339d97811dc0209c65bae85dbba384a,
        0x2d738be5024f1780e5b7104e12edb23eaec4096ec77ffde9493e4b5c09132e3,
        0x7b62d0db2e9273db831ffa398a404a9b41da6e422aa03897b6fe44901fadb9d,
        0x5b0552b631e482db31bec87941b670cb45410549cb7c9689debf8778a89f705,
        0x46a5f9f4c6de70be2d3ee60e02551c04ce8b87fe52854b028d4ac698abfd866,
        0x416507904e7461554f5535dc9269a6c14de2afa4ef82931d45bc6e42d9947f6,
        0x45f6c968522e41c9a77b11eb0fa7daf42a001579fa7cc237b423c19fb846d4,
        0x6c3cc3d7825361c450bbb76e420047ee0f8e7d09d5e1931a19b34d96cbd1ede,
        0x31e5c15199f733b5ceed08ae63aa7591a2db841d715df802cc32c1c8fdf532,
        0x12d30b762e2bb3135611da507809326a78cb46619450b2c4c408e9aaf4472a8,
        0x5035d477eb922eaac1a4368b02b824357f895b235a14c08d4396cc79aaff657,
        0x43e5f116e2ed18e0fad7ba8d381258fcc7b5e5c633e4e2babcd9f7370543db4,
        0x4d2c748b2c9f9c2825ba73e39252e9e65406570a299fe7a38768fddb1bf85ec,
        0x6bcaffde531a41fe9078586fbe94508e33d380cba6119ecfeb1357e02a16a9f,
        0x425a8505589fabf0e4fc06b89400b9412ce34aaaedb91f38a365254ab8a83ac,
        0x741f9c3dad7e6a07c061adf58c38d571408dd87057fc51a2da5df553e60bd81,
        0x1906595892646fc8df5c7ae176fe09d55d17ccd8af6fc73c01555861adbfc08,
        0x322b89c29311dda5c545c2b6082805ea139ffbd2802d0f1cb6e8e2f188d73de,
        0x622dc14b97b9d7e9f67ff73ddb9dd94c9e228d4a64ff0f8c30d723c1f68d09f,
        0x8879134786d8d119d9f592e996664e5764bcf5721d9376c9e94db55841a18d,
        0x352982c0c97218935a8958ce36f8cebf4c6712d94523531b118e2ff2c4ac4af,
        0x3bc4a07e8e3e71cb57cb3406702df6b412fe3a6188e8fb933b9429ad1192e9a,
        0x1f5c0f49d5136142249980a3fbf28862dbaee9844f9a87d1c9b7cdc199a5030,
        0x34d995502dc543e938444795d9f8a5f6ed07673879b6ccdf1e88556be7dea9,
        0x144a72b2c47f3481ffeaef341b5d7a99fec768ce97117ef496d62c3a6f75306,
        0x6d496a0e11455be9ba6fd47f76180644f41d184f9880da7e0c257a48a14cef8,
        0x43a157a6b589b3dddf01bbed9a87b1fc05b8a20496b6261c7e5a616387b964b,
        0x2c23c127a80024bad551cfa0e81867f785052084816738d5149e02f02774d1a,
        0x70813d05739923ad337fa15de85dbb7e890f617073a912a84d38f76e43b8b36,
        0x6638c142d7d15666084a7404fdf2ece0a7b8f5cd008db5811ebb94e60e1d26d,
        0x13873144e567922fe425b1ab48524ee4cd3c5880f3a5c6d1de56795ef25b414,
        0x776e97ca2032ef432e934c7f3f84ba11f25421b23f11ae6742385c370cb660e,
        0x521902688cdf1ec3699e07495e6cee39401989455f018fd2f97732ee6157a2c,
        0x2f01c8196719b3bf59e946f1eb770361e44b34490feaa7278152ddc5bded8eb,
        0x8f67eb2b313219485306fb9841eee9c532e4739442af9396197923a6012dad,
        0xf53854056ccd38500c7d6e8a724d19cd1827912afdc9b7d2f2fd4ee232c07,
        0x366c8963e4f35b33ce1434e0bcc11403d19dfc4709d7d1e1bbf0fc6031d646c,
        0x38c410a2b34a9b48cb83ea2311c992c619381e2458eed00ae40285eda1b047f,
        0x86df68e75d1aa41adaa9b6d9575d74686e0a9cf5a9802c6d191fa64534ac2c,
        0x506aaed093330a2a8c135c3c0338e2cc10376fcf5ecb7f2a5d5d093ea9d2b56,
        0x7fba8a0d498b0d8ca5d892ef3a838bb83529619ca8e73383d9fe98b56706097,
        0x39ccc3408bff9d3907c1394d151f1c2b2b71189040b1e98aeb5ee791513d212,
        0x3e5eb5ae3efeaae43679f461cc6e2c3d1162d48e06a857864bcd9b7d175161f,
        0x2b4195247b8a4695f48679b69b118b5f069671e10a6a9c465aa84bf88069318,
        0x6cae8ef4878aac2c421efe14a7aef760e1cd2ded967968104779fee4cbe92c6,
        0xff4ab0a06d04b5f94fc6b913b5db020e3159e32f19363d30d90fec865058a1,
        0x42cd681a29d6317159d171111832478178f6084b139ff9bbb0d77159f6098f5,
        0x77e25b816d9cacd739473f2b3c272b551de3ae54f288f2caea7516411dfceb3,
        0x23c4886dc43de32c401ab73b5fb9855e3da6c6fb10d4b7de480ff5e564ad69b,
        0x7492f9363cc9c0d1d0de039669f1f1709fced4fdbe56b8f4f473620914ae66a,
        0x59cf5cdb0e491b40d26af3855acec7006293806daf56e8d5614558ef0e74b97,
        0x11ed9b3dab2d3cec328e30d8ec28267305d3325ab7a750599abe47bdca091fd,
        0x755d58e04a4353d9332548be08c67594e2dac1864130086cfb2122d18707797,
        0x734a856586bef0a1bdc4527d071f74ecf80c8fa1c58aa8582fb266bb4a9d38,
        0x6d231456dfeeb804d0fd2cb752b4a073647a175eae5dfaf516aa01ecd43d971,
        0x5353c8076f0ff957dfb12e4279395e7093609f7debed4e04130bf85bdbd8fc1,
        0x4d546454b71d151353c51fe7c0ba2d61bf2f69a21d1010816dabfd45974937,
        0x732022cfd495e296f8c7f6bf426ff4965cab142b114031452bb474d581e89ba,
        0x712cd576ce37f35d2c83715b991b364f4c6e4264bc4f2bad5d94d09e18be51a,
        0x34242f4ed04f01a11ad0f2fb061964ba435eb0fc8906bee72fb5e2420b7315b,
        0x62465af3cf1e0046a93cb1a71da5b855cc17ae3747a06e069f625131c32a229,
        0x5e1c0ba71a0d99c3906442156c1c798df46d6c30f28c9962d148f2cca361492,
        0x44412f14c67a39bfa3be5efb0e39686ad78a6c266f59e6795744ced4430ce60,
        0x555e8abbc926a219d257420ca7c87c2e0053fe1df4640ca9f6ebb50387d55fa,
        0x26d318fad6f5175f407ba46d5479602b7cdbb2e19bf192d94ba103ac56832c8,
        0x24ef1d3cdabc127d65fcea40b827dbc504f55a0a9d7e27cffe7a96a8eaa3659,
        0x5aa0336851864d1743929ca839feba0115e5017dbc945fc45438a757fa250c,
        0x4de9bbe68a7a192f71b7ee9d3cdb050a45997b14eb9dda8a92b6579d2aed60,
        0x1a05e3896ba42a962ec3dc3041c987108c23c044d08fda096adcac187eaebf,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshsh32c1_valid() {
    let mut a = shake32freshsh32c1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x15cd89c2d5cb2e1ec2498e82877c4000b63311dbabd1d257438cc63198aceee, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0x6ed59019b32ea16dd315e80854962ec5b362e9c2c88d78de5fb36b71aa73c86 + 0,
        s,
        1,
    );
}
fn shake32freshsh32c2_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x850f32471d42e52ab6aa00c5c15b5f4, 0x84955ee8419164a067023f280b9dfe23,
        0x266c44d5bbc6cd4eae33f751bda6e8fd,
        0x1172274160e0540dd1eec36dad93cfe23edc25428f67fb67f19257275ab0af2,
        0x27b25d6a299d8ee056b6435c04d41a1acc5c6e93e49739da073a3e94630318c,
        0x363af079ee88bbfdec7ae450b33bbf8a5ebef9c57f8089c41688d30422c9168,
        0x1bc4c23dbe8cdd237cbde0372bbf89ac42786cd53b1a36b71ee45cdc8015996,
        0x101007591ab5639213d541bfa9f30a5f14d683c16a38cd066ee6287567893ae,
        0x5b422d0e73297ce7d6639ebf340723fee1157229ee51279c0cad5fadcd74a5d,
        0x8683518488c607e4ad79e660277b829d9ca7cd9d31b1e5ac140ad8c779a6d9,
        0x38b2fe261eb1ac43d7dc63f6db1c265ea5be39611ea5ecb90110e348eaba3c5,
        0x4a85ec7c1c1cfa337de0b47d98e788f317cbef2bee7c8dd0f79733aee69d1ef,
        0x791c2f35e348c5ce1e80ca24a49faf27b01c0a868062fd90e2b729f2da0ef7f,
        0x6751009551be79ea67c0746b32395b3c201c414754453d5e1498000253046a,
        0x223ad317bfe59eb813ca105d053965e37e9323b7b053faf2c4387358aec474,
        0x67c6e48352d1251e18d9d9febfba3a49143a75164e6484150819ea57f38bc6a,
        0x3e02b49c73a2ff33d3691ca0a9d194b3b733f1dedac712e987fa8413e9fb0bf,
        0x879eeee53aab333aa620dc583afed6ef0bab1f4fbece8077cfc93ac086903f,
        0x1664b08a97f2dff7a2eae8da2b547ee2d90ad38c8046ee2b5f70457700ad3f0,
        0x3b0ee5fd40674f73d6d7ef9c6a62748fe9b0426773e0d5ee6c1dfe65aa25910,
        0x58fb8529209666ebbb6a6416c557ca4eee66307cb3996c7415c8e122bc10456,
        0x4ad40158ba06c9a5ef6868e8ec6c483ee88f79a7e2780ffed9c633fd71d7d4b,
        0x5b97cb68df54a6bf372ed4aeb0ea57c75ad2e8e7617105697f48c82c0280e76,
        0x46c995175c1aa1f83b3b8e0c1a33bc37152bf73f7301c978edb994b2499ecbe,
        0x47d702240e165946f3e8dc7fab70722116346017728fc3642fe968b754e0b82,
        0xe3f252431c595e641cbe1cbda21bb2abb2a1c8a3990fb34bb95cb9c84f6777,
        0x45c246cfc7ddb5fe49bde242922abe16efacf2e10b16ee29113007f07d19dcc,
        0x28fd9b2fbc56a37150589d66dfa472e71d270d1130e632597ced53531e10a25,
        0x5292f9fea29107bf44e52ab36793f8f6585f504c0482abe573a093ee0fc6b41,
        0x53e8f1660048c7509aefec08213edd140a8e317d4d5915177bea10bb65417c2,
        0xd664441d474bf07922017432c3fecfa0402e0a3cf8d40d806bd53fbcc08158,
        0xd01805181b92be0147ec3fcc05e92ae6eea16db6c268b07498c524afccfd30,
        0x1aad2313675086545a058a48fdd7f4efe9c8ee725b537d2d6703b9cccc8c7e9,
        0x65bb565cc134919c6d206149fe192684b5ed7ff803eec99a88ecfe9fec2c605,
        0x795f40b20654b64539966d7e15b29db324556f6b22e53ac28f1d78b7f103fbd,
        0x7f5a85c63cd3d81267ddcd8500e8ce5e8897dce261e0a3fc71af13287b6e34e,
        0x77c916a8d31709e3a0e7ea902a0bdfbc8de01e29a094cd5fa0165665e936b86,
        0x5aa2ff296d586cdc3ba1b3f268bf53f7f417a431d838267ca2467f404cbf23,
        0x706a7d43c76d447fc946a43c1872fe53803b040df1bc28441f57b4e6aef2fba,
        0x75ba43769c7a81068f977e5b48b8b5d9d2acda88e437c62719dc3677f09a844,
        0x3517c16b74006b29f94a45254190a4d7f4299708a8bf6a87539590d422c3797,
        0x57e3f941df82efa7104e06dadb5117d418f2f53753645b31131084ef71e0a03,
        0x6dbc9c05f6d4a666d6adbd5997177007c82f1ff20be6497a681c3f610c3bcce,
        0x4a8d096c49f9b6f5c2dc9b03a06d8230124dae8856fe27d433fe4b3c9267cb1,
        0x50579c598473fb9479432e01c77e883439fd0d56b102754cf0a9be681912034,
        0x79ba63127b8b0e3608e0e4490f69d288abc691fcc8d5e73222cad44b4c5afe0,
        0x12301fc849afe43cc6e27ed21c4ffc8a4959355e7a291606e0702ecb10367d1,
        0x1a55da13882173d51f474c526b8b5faf4d2eff76b127085c2304779ae1af220,
        0x67479bb4f6802e02ab9573ed9941b7a429499b6ce66371d87bdb9311168c09b,
        0x14317e88df7df996041c38dead7d61b6aca3391644b92dd50bb69e08aff1c18,
        0x210c8d5c3923f34b54b2206fae223d21cea98cf07a0c5510fba11e5193036ea,
        0x6f521cc127277343426bd177d8aa84797d4128caa4fb2df3ef2def9e031eea1,
        0x47f86fe150b95c6331e4ee9425deb75ad8c505c53e43b2d831fed153d01c57f,
        0x540250faa01b277e4c3ab4d6eeb206395030f0cdef86221e2efe8fcc5c0821e,
        0x7174b7844d9a99d623e2bb91e6ec8ef15b5556103df7db52def45216aa9884d,
        0x4a9406e218bad49aa202c55fdc5cca95585d6c1e0e1ced358ec42e4e9f0e67,
        0x6acfc44626668bc8c9391564ed912cef84728babe515a1bed858283f8654f51,
        0x21802193734096d93378c1bfa5a591fda9596a7c365c225f0cf76ad73e323e1,
        0x550d1db4fd5203a9a902f457a0cab20c5118826cc7b089289e6305731a7dfb3,
        0x2c4d794be0ec73471abeb74410758548a38f9fe6a3dd17ee65bfcab755fd312,
        0x6609f6bdf6011b7b1a1a2fdfe3f0020be40838424a21adb788acd9594e8872a,
        0x33c565ad020b39a27544d5a1521e66fbdb20f23629c5c81d9120ee9bf60e72e,
        0x70846b1833eaf06f548641557728e458471dc0b81b65713c71622781c36f1b8,
        0x6654011aa39f9c1239549aa90a514cba02f76cc23be28444be5a703cf51586f,
        0x5b4581531a83afd28a58bb89c4c0452b4e257c9709bfd8d305a264b0244a236,
        0x3c22929e713b86aaaeb7077bea81736e18fa17a7c2195b1dfdb5d8ef4fbda39,
        0x384444170ab35ac972cfa1a00dd607b5db45088f4098489dc7c2963db17163c,
        0x73326b3c89d2d872e252c23cf832f9b8fe88f92289696b8f3d98a310c466514,
        0x1bcc115a92c84cc450af2d20e0ba96a4336c31d8cb97b9ad3ddf300c9ea2eb8,
        0x6e78eda0379e070efe3d2a7488eba73870e1cc1e905db399698ea8123f447cb,
        0x393855df4d54e7b6abac441150b1649e3385276c9791ff540b290cc953b2193,
        0x549614b5afd354aa4bd990951ca67b04ab98a67bc0b01b313227c01a3831603,
        0x435e33204d6eb97a96811b176cb6fa9a2e1fc8fb30d334b1a0cabf54c42b464,
        0x79851ddd28fe7482a1f137dd336d52d6b8a8e9f3956bfb06597f67a0aac3b9d,
        0x11f8954cd1051cac4313f8e815300952c501ed2782f8207cb0cf9167df6ce89,
        0x4092f168659e315e99278d23c458c2a4baaa23a5457ff98189aa850bced962d,
        0x62be9fe46304ce2c6692637cf66558e57702cbdd5bed3021de9bc0893c09e85,
        0x3764074ab4d4760932a3425c52f71f50cb8d9f1b93481607535930dbc3ff1bd,
        0x30726d9b2f70ad9d75531200d55870e08ce9ce2b5c62b484ad2ece949157474,
        0x634d12c55947cb2737da26271d5cb878918ed31e50e40c964080cce5c9a0fc9,
        0x308f4f2c3aa6132133413c0d429ba6a594ade2bf22e6e9202e50d9c89d1171d,
        0x14bd047c19c23b630fcbdff04f16c1d8b357517ba4cb548e462653868adc2ce,
        0x688a65af8fbd9f8a2d508954a48d54ce56f89fdbd7e65dff6d2dc3d9126a5b2,
        0x64065ef1535b66c02825bcb13cd01fe843fd237ed48bf016661319ea3db428,
        0x4202d64e32d64c45faf4072f84bdf381b102d038c20ae93f91f257ec070128c,
        0x6fa5bef3de020b45cf16410dfc7734a3ced7118521775189fb65c5dddfb585a,
        0x5fc9aabba2000a3bd4bb9b59a287e1b17ac0b5a6aa6c58b3be8e2476333c420,
        0x39470f8be4ebe0f44eb06d23e43340adeb22b56302a6f675005df156e200f99,
        0x35b42f0e28edce2a6485d5a06a3ac9a0f1bfbec07187c232fbc2c70618b600b,
        0x2954fe1188c6d102d656b39ebc20f1686e2a63291f9907223ec852c4b082a10,
        0x41af4a06f89459195f636a606bc82786e46ce556ea1c62224043cb5e278b43a,
        0xa381648c4cc4cc251072a671fc4ae58290e6b018ee16376e4986df7067e8f3,
        0x40cfcef4a63d65ff03cd91c2e3e6a6fc4d1fde63190f758699806fad2172e77,
        0x541e5bc9f17cae1190281764a895ad44836a0f2f36a0684f49f104c46c559d4,
        0x3bd0ffc27dfabcdee520d954391a7d271a56b0eee1eff78af23fbe5ab775fea,
        0x4040b5fa048540718cacf68309bea6d8279eb1f9860e3102daeefb9043dd899,
        0x64cd84a275e75eac47a0deff5b546bc8a279b05e5fc7dcb87e2028c120acbbb,
        0x33f8019ed03dcd004774de5089c7f26270407fdb5aecd38541feb8a8ca0f0cc,
        0x4a5cacc604d435a683fe30ff127ea0d1fd79e1d1b3ca92b427a7bf09402c91d,
        0x7f6846afb26ff986a5be32cf232281aa3be9da15ed4e8f3ca998f4413befb56,
        0x1c65e10c0a9305284abeb88303f698704ccfa32f20e35ebe878c79ea61f8b02,
        0x7a4326e6b856d3272e90afa5b91ee1297e5a4ef10eaefd79d60d83ec20595f4,
        0x8e0fa7e85779584d9d6d741544884cd7c1bf0e5842206823b83c95232e92c3,
        0x118f0b1200ec2d497a8af16bde4c7fd5ea249d87afbc1250a18f64ad3bd935f,
        0x30c4537b294aa409e4a9b2b99b4dc140e459c8c83c871c6060e9bf4475f3370,
        0xbdd945dfd6d8b7f85f3374d810210dd7e6ac6b0bbaa616221b6ca1a4312d20,
        0x748698daecc1d62bef89860a8f1d6ca4d6db6b8c642d9f797614951fc56f68d,
        0x2b429b27780bf5689cba21f3f73490553c2fd4ae701e149920476324c20abe,
        0x45a7fd9c0ef73da3f60b779f7654e055bb2666641dbfb390fd2ecefb8b9c056,
        0x465b11229884bf102009c6f441823f250f42849af5a4154c1393b1690e01ae9,
        0x465df0f6c5d08d81eb33f3a56af68a913a1db7125b9eced3c99d5d3a2c909d,
        0x4b56e38dd7667743010ebe798780db6186089b024759c922e144ff0faac454f,
        0x275ade526da984c6e038f5f53f8537b3db77e4215c5342030212b3a71051dc7,
        0x4f0f61ed15e204c1ead4c49ca6536dd7c57992aa5224ba5e65392ad878ea875,
        0x2d9f5b666d52a168884224caf01ff4f39df310e33b5d92440979720359e724b,
        0x5a17d5f4128af14f28dcf2b148b68473d64f1216c6052a20442a0318d9c79d1,
        0x96df3d9192318de4365c7b5d5b4b171f835c122e4cd7eda3ab05c8c58e108a,
        0x73d6bfcda4ffbc86dd4420a612152d374dc32c9b3ac2fed71aeaf8eb8deb547,
        0x6734d85e5b55852232a6fd0ee8cbc144a0a914193c262389548df34c1fc2b87,
        0x124e3971c2d9dec07d5ea36dd1cf788399ed3d875dfbe238f1922174d039710,
        0x2d604e9720b871f2d869f8f115fcf87eec0f13594b0dd9c01f172a5be990b1b,
        0x491bb5fc53eee330ff0ed697b82e25fb4fcbd31ae6ba9cac0c340cddd5daea2,
        0x7a3a9fc91b810b46a7ae9d54a55ac927df3a0324ec59d7fe6804ca18d6896b1,
        0x86e822d76cba0e7b46bef2dd49b08c10821f0081128a7c6dc701a3ecf6aab,
        0x5997d12e21e1ee439ad01767bb4029ffc0e20d62dfba9c7fab261b60f3a026,
        0x65ed8d9c3d8a1fc8f954a7b0eade4f23bd8c7674d9382b232543a68dd076606,
        0x451292b32092b6f73cd6a837bef24a9ca05a9980517099513dacd773f325303,
        0x699cf27ead779342a88354a5cbb9c38cb21528ef65ae8e4fa1bff35e2b37021,
        0x1fe1a9bfe60a6a5f4cd1139efc19f8204cbdc4baa9156a126a76cd10862e371,
        0x13848ccf8322215702e03753995cb051e39d239e5ead5ec8de295e7d8f37baf,
        0x7110c1cb5a9143db42587e5be6046912a97792777c86b0bfbdbc489c67b74bd,
        0x1ce02bd3a0c5c03d1663deb134ad0617ca9f0455c1610da2cc48935b072dc44,
        0x6a2bb760675493dbdd54a539a44a44bb5c5b41a057f3ae0b5b3714f9498f759,
        0x23b98cccb653e3ca4f22c3ff31b50f16117906f88fdd8dd14ef35e7eb94d3d2,
        0x7aabe56742f47346b297b8c6e5bc35b2e1bcefc2659d5c46edff7aa78e6263e,
        0x3c2ee61b8e78c3e729f44cf7225d00cc16e402d2fd7fbd33bb9a1047330c12f,
        0x502c07097f7c2c5dc804d0b586fe9d4b0cec25372b1c273d8cb5c10e6720144,
        0x647558822469dd916a17315fb2b69555e61df3f1c092f5694bba29ffebad050,
        0x118b719df0b18c84139b05246b94f138f065190ba4e9e400676b0ee9c3b15ba,
        0x712cd576ce37f35d2c83715b991b364f4c6e4264bc4f2bad5d94d09e18be51a,
        0x34242f4ed04f01a11ad0f2fb061964ba435eb0fc8906bee72fb5e2420b7315b,
        0x62465af3cf1e0046a93cb1a71da5b855cc17ae3747a06e069f625131c32a229,
        0x5e1c0ba71a0d99c3906442156c1c798df46d6c30f28c9962d148f2cca361492,
        0x44412f14c67a39bfa3be5efb0e39686ad78a6c266f59e6795744ced4430ce60,
        0x555e8abbc926a219d257420ca7c87c2e0053fe1df4640ca9f6ebb50387d55fa,
        0x26d318fad6f5175f407ba46d5479602b7cdbb2e19bf192d94ba103ac56832c8,
        0x24ef1d3cdabc127d65fcea40b827dbc504f55a0a9d7e27cffe7a96a8eaa3659,
        0x7d8360d182f655901c2a127b9e2c35021be6f93dac3ff4f3d9e54bfc60eb42,
        0x39d3292e2877ac323f47be51c7c1c20aa82b83aa950dbb57e93db8d23291e6,
        0x1a05e3896bbc02aff97e75256e2004109b237489b53dc6dfd81635062f81f8,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshsh32c2_valid() {
    let mut a = shake32freshsh32c2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x15cd89c2d5cb2e1ec2498e82877c4000b63311dbabd1d257438cc63198aceee, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0x571e316175b57923f8a75e3567b8ac3493f00d0338678565e9066623403e6b8 + 0,
        s,
        1,
    );
}
fn shake32freshshake320_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x16914f30c73463b5003b11ccedcbba2f, 0x6df3d835b69eeb9710dbb3c55030423c,
        0x241f2a4e21fd08dab763db245e4607ad,
        0x5c8c3530f50300b04d1d42f86a465d6c854ff618fc45ced47b2cbfb4d2313ca,
        0x6e3daa7e5c10dd2e09891cbc95b2dbfe24353d6dd003156aa340de261493fac,
        0x44f4ef0226701abe1a16b60a94fcd8863bc244d025f2939e04ec96b9a6eb964,
        0x3180beaadcf9d117937edf3357efb8e8de4b49ff2c71da893ac6c2e9524bd9d,
        0x305e28d9b43189275bb95e8bdeb8c3a8d8379c309f0580b71ab61d2a7900a4c,
        0x573f80fb71e266607e929a6f46fae2fbbd6d028a532d0780de14c1e2273543b,
        0x4be6cac297698865659faf4b4487339c8924755658a780a0662273eae5461a3,
        0x2337a92173649c5722a4f802a36c07b3ae6680112543829ae3f489e2cdde5e9,
        0x6f4996fed3696270c963b05ea80d96c26ff4e39345ebe4b7ae51b3d71e9bc8a,
        0xeb6e0970aeb65a8ba2671e8aebc6e7be0a47bdde4d36abf4669c897adf44f,
        0x144c68544d63a7f01f1014db89ee68811820c7d237dc77a769e0331a17e3f9,
        0x6bb8e9e4ed2a9f88751e419846ee6ca51e64100688a4f5b786184a0b1e90570,
        0x473c1cf21e453f096baad87ebf339b96fe52eb2f4ab745f94f4dc037ecd1ac1,
        0x317769c5afccc6104a34226f27d057d3079115060cce3dd9f378060970470d7,
        0x79224d724daaca2ffe52ca89ca4c35a930ac202f27a597c8131375a4acb19cb,
        0x61c59ad20f2b77675b626efa3002902fdec05ca32ff88de7f99c1eda2ed7941,
        0x70b277bbccca3666a6af38059da34e6124a0f075e39e6b1977157a7af7f398c,
        0x660015dde69ea360784570ac4ab83f76b861b007f1129e2809c4c8ed0e06557,
        0x6ccd900b596d2a10f79c2b2338921dfe3024c70b8c2845c77b43619352b95ef,
        0x3bef97453d157ceea90cd373a768e8d502d3a5672bc8516e88921c5bb57e59f,
        0x55d51014ebe455b696cfdf657aacb82f59a457abb0356bef0d73b6b98275e59,
        0x3e74beacef77ca23ac5c5136ff84c8d77fb0e1b460a2f2716617cd6a9111554,
        0x14d9f6dc9defb5a2e3081e5a3efa15c17755816703e12c6856bae3148f347bf,
        0x2e5742e8a8d3852250e7d98d9d2ad74e097909b6de9758bcca0ebd9b0c28ad4,
        0x5b29fc4669f9d64b2c0b355b43a026501956c42c8ece97efd8a23ec0e4d9f2b,
        0x74d24ce251144e45914baa6c5450079db68a9d7cfb7fb19f0d3034f64967526,
        0x4906e856a476b589a13dcb87e3a1d28250e1591daf3fe2a71fce3b37c98612b,
        0x5fed25b8d8f3265f0e359de1da3f4958c3d98632ad1634e4740bc6fae99eb1f,
        0x54b9fd19e6cc1dad5ecaff80b1b9441af40b6392529f252cc1459599f0f9410,
        0x718be4d933f650160b366b40e19640d6acd09a902d43a923ba9c18dd0df7bd3,
        0x5f291c1455370d7c354411bbf699f978526c90fb8b0ab0aa0ed9c5986e6533c,
        0x24c5f30da9faff5003d6bcdf667402d79e8e8661c2b0e94b8975162640d9319,
        0x109a58d0640f271e76ebff3903452b49bc3db6e36c8bae7d303eea4cc27e136,
        0x451cd1079337e9c4fc6388ed452488777ad694d9106646715e6ab7c400e8857,
        0x7611e6df07f6b49b39f7588bf8e1b6f14b8f16b1819dbadd7cde790b97f4106,
        0x77f3fda5313ae56eb19e3b33a580e158739632fae351bddc58a633ef56ea953,
        0x10d43311d94b3ba4d2d73c1af12be91bfd1a1d62c4c0f47f06d1caefee83625,
        0x338272a37ab2f85811c73fee8d79c8152f31966ae69139d47d1974b0f5cfd3,
        0x6ded3f869acf3b7f2ebf3a8ad4606ff677e90c8481e78c113f3cc85394e5eb3,
        0x5af315002accb7d0c10193a74571ef91c2c1888716b9b38ac0b32bfc6aa342e,
        0x5c0029b7a06c770b7f398dddaeaaa88d77e4deac94ee1079b212ed42b009eb4,
        0x715e966344ace50568073bed2ac07256494e3e228615a03b93822731da02658,
        0x51f5b3aeb903d4cb6e41006f954d912939b4e793821d62224c197b5fc9bd54c,
        0x705e7514714dc3b944bf76d3ecceb7c8c3ccb4f7a4b923f2bcc3002d9640a4f,
        0x5e6dfa64cac7245f0163687c1ff5f86b343ed240f6eae62ebf693679872d618,
        0x678c9cf7596eddf485108ed90735669cbcbd6720e24b3361792aab724287f60,
        0x1b2f4935c5e4405b3f690540e4772be053b08fac5f4199c71d08260b424ddf4,
        0x1c8ae928714f4f30d32d93644a4e7126fdd55244aadacb33f88381669faa81c,
        0x6c42348e639b6f280c8e03336372b755a8556676c9f929e5a6b148b4567f10,
        0x1d8a1562b550c0e364b860c463d894912cf4ca2d345adf0b07796f0b6dc5f36,
        0x42e1b9c4da26fbcded834200c0acb37807c6341466ca0ed3b0e2f9bff67a24,
        0x3dde63ebcd8d8f52d1b6c6f373e7f4124c782eb3700193d58b5aebaba77690f,
        0x1a2993d182ed232fdbe4d52cb4fc4fb322e65efa84e858e8e60886907936b79,
        0x2e9b56a1a2c888c371e9ef40a256dca779345b7011c82e95b84f4616fd625eb,
        0x78811480b2ba52b30bcfd2bcb04aae4be137c345a6592f2154ea5ce3f85de3a,
        0x48be703a37f3e522f8973a107a3ec6fbc1a91bca6c86fb7ed38eaf3708c5a9f,
        0xbf6824d45e9df8f04a006f0f1c486a8a52b2d3e59a232f76579e5605c5e79e,
        0x2dc2b790f02d08128bb078880a0f39a4f23e06c9418e813bc1d11e93146eeb2,
        0x5262217050bac21be7e75024d5a220c0462404eeb660a4b68cf66c3ecdca666,
        0x74f844ebcd9401c7b686fce1cfc05ab372545a61f4a71882fe75c9d9bee2cfd,
        0x242c70ac9b7cfd7ff368c88ff9ede5cb8535b12b02a3009de56f1e36d6bdea1,
        0x2135bf3b48393ffe1d097780ae115d8777a259ae6081d7f805709d0cb508700,
        0x7dc186589c9ee65a062523d232938e69f4534d30a6951e3ebcf727c8e7cd2a0,
        0x6af646c76aed80aef5d49b7ba418eb181b864acd09e38e9a28677767141f0de,
        0x1306cb794912e11e4d4b9dae0260d564128c62fa191f19c339a43a9b0a6cceb,
        0x4eae3dad4c6d8924f20e10207e20e869f9d9c2ccf4d022bd2424c85d500837f,
        0xb159e409e1889baf0e1f6901706401c6cea878fc603818b3df119517b4a4dd,
        0x44665d9fff11b33468aa8a8aacb03321548eba6dcba45842d80686223d8e831,
        0x4ca8a7782c7a8f4d831198ea3bf42cd7f92e7508ad7edfeb11579a3381ba9c6,
        0x128e35bea2dc7a8ef98093c5e933b568ad595a3da3daa6e29c0e2369002d463,
        0x3ed2c87dc33f1715a67a293e1a1273a7ae20cefd50080259220c64e27559aba,
        0x6ec969d1cd873a6ada79f9afa2a62320bd515fad62de3727524d201c665d0fa,
        0x2486f1499ee54b5aa2bf3bd1a99f77e26ac19ec08ad9affbc1501c0e2df7d7,
        0x294b8720864ab1fb9642b7cb240164e796e1dffe5e220bf4aadeb5622ca3c67,
        0x2138cda79c6c3ce9a24b586a6901f642b174b3ed0f637ef148dee06ec5e6cbe,
        0x7d504b0648a38ef9d4d58d2f6d5023d245070ed870b05a55da670a159960ef0,
        0x24001af052dde7e2233fa3be4bf12f2912871a2ec23545610eafa28460d83bf,
        0x646da401a46714078533df31f854c1bdce79b5e1c8775b20a64494b05af40a5,
        0x14b2f1aafdd9709425779cee998f5ad123ebec9100a8476d7081e9fc49635bd,
        0x3f6b4ab14ca3227e242658ed66764cf7cad3514b8583acf607a1bd9f582bf45,
        0x6434310639ae88ca0ce79194ebae7a64cc6e9ce9c3bb9cfc66f20f5f79cfbca,
        0x3a64a68de35976602141a44887088e52709849f86fa3fc1a0fcd36c37bce405,
        0x3905299a8b16bb93ae48370088f0632fe3caf73133e1170a4293d2de21cbc0f,
        0x4b7abe7fd69456da31b4449cf4337301437cb42b61872519a75d09b7e1d2522,
        0x3eb734fce9d1c33a5d027dfb0a60f8f0df3801bc35853d8a406e9de375d01d0,
        0x3ccc994f52aa87701a7578cc88b16ad4472bfac518c8fe301d8967bf394fd64,
        0x3d3e7feb92911e581a9f8a50666bad5ec20d47783e9abaa127a2b3302b79eca,
        0x94904a4aea49868553fa284e3238dd16b61058db4e0cd4f5f612de4930c9b6,
        0x5afcb5d51f10e4413401965ceb3729ba46f687635395e9186f2f3c02125a352,
        0x1ed79979b4b3b662dc84e75acda5067b6a0d5e4bc41fc0ac5d0fd80b8c9e3c0,
        0x4d9493d713c691738dda93205be46419953eda41e2b7575d61ce00b78322ba3,
        0x7e38514d805f231a3f2bbff901a187326bdf3c3df66ac51d6cb5e9bc7e695e2,
        0x48e05fbc330076bcfc21a18fa03e0323cd71b9973cca1817d0d8bdd29094b0b,
        0x460ac02de3df4cf956b0517bc5059a415cdd6b5fe9215791120dda7eeadbe5c,
        0xc555c501c19d5de8ce8120872a43e1baf23c6ab5d6ba6ca97fb15ddb13a1de,
        0x32712d7ee70671ac2e8221c2f321db2cba670d966d3d6916785859af1083af,
        0x9951fc3dd5867c9718627c793b3d51a6ee88bb6a0b48a8f97c1e9275d0fb91,
        0x6d4cbc60385014cb78c678b832d94a30ca5a102f13f98011a261e98bd2eff17,
        0xa3382d1cb4d3e0551fbdf3feb9d583aaa4d61b72550507db3a5a4b0afd7252,
        0x6c2560ddb0f269f42cb5676ba1996c0c3490a9d753993c66935294d97a98070,
        0x42852486567abf0331f79fc9169d2e8c06a17753083ba5cbe323f72d1e641bb,
        0x2ac10fd8fe8143a3a5d11866a4a0d7cd86269a00fa4b6c7f5b3fa8c78fd4605,
        0xf5d2eb2c8d5f8d4a2628ee1c404d8cc759509dab6e43a7ed66174d4c3a9008,
        0x76cef6a870da0bbb209caa0b5ac5e2527dcdf040fef7e40bc02868ffd45c064,
        0x22e2374bb6f3639ae368bb1c2f004063c71226bc8e6982c16f22ebc6a4b0f0e,
        0x37bd253a84fda9c728815034664e395494dcfa99064accdeb3183663c69897b,
        0x6b74c5af55a38889c5581a70cb08077a60430c9841331cfca8576a04021c0fb,
        0x2d8c7551a3d6d7c8a33383b98f597ede887c71cb1ed3336f4649d10bee4209a,
        0x53cb63d43b5ea6f54de03ce0732b2c331fa6889dce0ea80dbf29630ad3646a8,
        0x41e860867438c157bf19de2c003a67d4f05ebace744fe4c28bff411dc758573,
        0x4e75bd97f7ac550576c66456d2a5df0d7df111e357cb3ec755d580ed86127ab,
        0x357cff418ac2a459727aa6aee5be0b3c4a254bc1dfcb42af156b2c8a9b93163,
        0x22fcf3d908d9444b6ad05da5fe481c4e2fcd933a863c1f117c24424ed1515f4,
        0x1643017da7de42ee33a4e5357a330ae6ab4ba9046c82c290258dc78ced4f900,
        0x6e14268ce37403fb65d49d11a844cdc5a12a34772d8d358e8d2e0ef82e4b551,
        0x3604d9ca66e8f06c17d03a2b467e00a18b0f398a4cac3a41650ea160273665,
        0x40f33cb330a4b5a64979bed151684a1a15468504b898cd20c917a395fe9fc3,
        0x1d52f3875fe483492e62c3feb8583bcfed80a6fe136d62716729662b7623904,
        0x7dabd85af9b2c6ce5c2384b37fa0775f96e349e8bad0773b02d3ea84f90faf1,
        0x743ceefb681ea8784a76619f0c36475bc6f76d736cdce49b34714b1993a8243,
        0x5111babf58cff4df16a0658bc86551cf233e43a6734666160c151a75746d64e,
        0x414582f0e7dee67bab46f36a253169545ead3f357bad8abd4036d6a6dbd568f,
        0x36aca3831d7a9bf16f015b589f08df8b9963a3dbe02335e14c16bbf0380ba67,
        0x1d5c19e26bc35f6c2bb494b13551084bd3e237d4c88d5541b02cdc34fc02b7a,
        0x738aa9eedf04e45409e706007ed3ed406ced369433b02d7d07dcd13a7df294b,
        0x264d27af13fb17f66447faf06665c535b7460c50316062b8dad40f6b76d5470,
        0x2583adf799281952f14a90cbeb772f6dadc96724fffe7b8bdca9b4a6ae21433,
        0x768e767b348cd65076635dc94752e02a6120861f9e1958fbfdbdff93358c0e7,
        0x3fa974aea8fe380f388bc8ec4ca94e260bc3be092fa67012f5864819b7e56d7,
        0x2fd0f40b1b7c50453012026013c086b49a9f91708af7df6acc8f5341508057b,
        0x6982d3ebfb9d7e7402e098c9843f97a0b8b187d1adfd6b319c4245d9d8d07fb,
        0xa3ce41638a37e24d38e36612364bb2f3f5ed85c0aa78eb57a3f4ddeac1da2e,
        0xe2a42744d8a1b8a995ace1d9d9032ecf2d64dd22e0b6b949f64ac372556e4a,
        0x7b00a1d971f0c6f82eae5d74258c5252c9e9ea1a4bbafa3b4c0175524d0186,
        0x31151ea28e12f3031038a108e5b9bebed1e10b644914ed7c8d1388e50b0cb11,
        0x2c6e00a1305585fc52459b09b3a3d02872e78c0d6894dda5997428129b33b97,
        0x6ef74fbf7d4484c1b787ba5288b7126a0370cc658a602029a2cfebd4b24f317,
        0x7630b2b8157988298083ba2642490cdb6a725da1cdbc0a2b210101b5aa1e963,
        0x73281dc233dfafe3d2539263496426523807973a14f61a0e02de6fd2d0e9512,
        0x799b17b68e195ce4bb90c4d0fa6ec43dded394e6087e65560213d70ebece214,
        0x44c6a5a1869a32c30c55501d5a39db7410d90041a65cd1a159e3aeabbeebbd8,
        0x2afb6ec2b8f9e7a2a9216670dee136683062fc7ca80cdfb1fabbf7561b8f3f7,
        0x4dc26a5368ccffbeb7f1aada1793251ea628d424f2a2a7475affa3a9873faeb,
        0x5d5bd549336eb6784d4d1c54d21c4b5cb18ad3ebe71513c0c20f9c8680863ff,
        0x8d2cb88ba6b75431fa05655793efd700d4fe3b3c89385554294e7e01f0e49b,
        0x8c821bae6b623b7fbe0c78e3d0b60c0a5d7cb6a0b952d284e0e67fd25ff164,
        0xaeb054adbe918df469bb284627cd05107c09c3ef33da285beec7f9b1844174,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshshake320_valid() {
    let mut a = shake32freshshake320_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(k == 0xda3aeff64d02394d953408473644dde25305d77620b5918a1a89b38ae3536c, 'owner mismatch');
    check(
        "CompactShake32",
        k + 0,
        0x483786c620fd69cb11e5dd159f5f31f774a688eb10341382b3813b34fc44fa5 + 0,
        s,
        1,
    );
}
fn shake32freshshake321_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x16914f30c73463b5003b11ccedcbba2f, 0x6df3d835b69eeb9710dbb3c55030423c,
        0x241f2a4e21fd08dab763db245e4607ad,
        0x5fdf9da702fd0dabc9542a5d0844a274a416074db2f645add066335da80b674,
        0x7cf078b9ac783b9fb673c3fc1fde3ce61b270347da032d8ab504070fcdf38c5,
        0x175d72eafd20e30ba74afedf16d1319db4fd0a465aaa50aa2dc36dca2b38807,
        0x654045a1b43f980e049960dba3d755e1ec4bdfed426808d3d66fa6115f8eafc,
        0x21198140e65beb659d096a3ff2d94edf1bd2d8c5b3735f6d8e9abed88063ac3,
        0x54d23be6e723b8983d37dd3d56bd25bd7c5d475d91b3635139ebf58a356f1fc,
        0x220cb1cd54369826938954527ccbee061c40b43c124fc291abd967af68d97fb,
        0x2a67bb1364c276e83f5d12b1b57e15414aa616dd7bd1a0fe78ce873c4def906,
        0x7eba00a38f719cd23ab8b2dff635ecd13ab9f3120b0156634c839fc488b39fd,
        0x34792255ff5ccdd399962d7b23befce187e2afd05599c478b7914d3b14b87fd,
        0x60824f5665b86b868e909de1601633ded13d9cc579b9243d08c0fe17ffcecf9,
        0x59e11f08a74cdac7456309c224a2195b73baefb176efc5fd5ae86c110ad9a6f,
        0x34cb719353cc9ba70b425d083224d2c133499e1d1ab944503376385843b4869,
        0x4437d28ed9e8a63188f4eb62c2ea15d76f77f1b69944457ec7117d6740539a4,
        0x70c235a531273118656ddde07ded3b238802a75aa513bc0294af9fe96933b93,
        0x62fa1ac302b401a26d70e7c226a4f0c7f2fe613245318f07d8dd74059c02084,
        0x45686d19f706a65ee2cc11b7fd8e1e05e54f1df41b5cd583830fcf0deaea65b,
        0x348b3cc42f572ec98c8403cef54073937239e52288f75a41a9d9df23e835aaf,
        0x15cf014b6ea6217183759a52784b475b9e2499e2fb331ceb09d8361e61dd1f1,
        0x9089c8c1dc69a8380e11879636e8ec4425d355cbf409651b06f00e960cd72d,
        0x18c77decc256f35057d3e9868fc6a1281bf50e40289beff2dfda3c2ffa10dd0,
        0x344dac5e8d06b2bc586fe02b2724c60f9b49cbf9a81d1f8539bca4b8704f17f,
        0x619322da1a891674d47499d21b87135f355550160f6c86e5683d5d8f848035a,
        0x1e178cfd4f7951ea1b80bcf011a215ffd1547a769a9434202df3f7aff3b54f4,
        0x588adf72abc69e1728e9eaa594fa66602f3697d52250904377da06508b0f08d,
        0x6c1056728c9fc2db5850b5d1d5c8c092ed145ea3797bc6f8b5681699f45db7d,
        0x39d38c5d7694247ee7e397637543890d78f92c52e54d0b337c359e519f46884,
        0x42902542547927ce87c545d1b26e82b2b91dff382e7d1ee855e8bc2090d39a1,
        0x5810f41453e016168d1598ade6d22a6c8595cef43eaf000f5c85703fd87abb7,
        0x23f5c3d007785f78b68af8be2559d6229f2eab910cab440bf555600c0f81f9f,
        0x388a34da73a987580da046b1dafe6a1efaef74beee21865f173a5c505835f73,
        0x733dd1b313540c8f3e84df3e053f739c46d2e88128feb3f54204b0ab71a3efe,
        0x299751d7c96cbd22c4073a771f449fa422071c86a7136bc216d2aea0540efef,
        0x8018c594f05101b798f12f82707aa7f2e425cb546e24e01d173531a6b67f92,
        0x6f31ba02d4d285b7513bd3b966ab4f944d9ef0bd15432553ec2119cd89aa56c,
        0x295f3a497e95b4ff1e058b3e99bf00cf19212a90f60d72e1e2e616375a1a980,
        0x109f30b91d716f1077ae1ac4cbbc615a5215eb449ba6061fbea0f13919362b9,
        0x26bb79826ade132623904a54385332d5674395e50d620980f99260b2475a2a5,
        0x25c690f05744d8d6f4196c9089f965b002b17624c7ed375f44d8e0e75d766e1,
        0x308650ec5d5e6a3bfdcfbef2652a54050c5cb42e0422651eaf34cd2068ea82c,
        0xa2e13fe5a99394d852ea4453c5a5c5bcf88d14c0acfd08d5c2e12cb32a4022,
        0x3776e8bef64de39785f04032ff6da1c7f322212072f365e2c0fcb43939317b1,
        0x724f9044af87bec53375cb0310181dc766dd0680a1fc1b5e800d5cfdaea3b11,
        0xae3234c3f5410dd8e6c9ae5851e74d4c41213d23a933b6d245d1cd72156b1c,
        0x26996aa1ed4cd1bd8fd0b18f5f0f4af419252060764c9292f0531420a23923b,
        0x32f2c665a12bd163a0f5b77db09c56cd06fe46c54dcb8090e5e7c0ee8bbd124,
        0x310a9e614a11528ecb902132ac355907fff78ce1f02e44b50061664ffa00ae0,
        0x135b22e7ef7cba345dde8a3fe38e4e3e1138c27d6866e29a03974aae983ff9e,
        0x7d0e68896e27c56c07c231df6c76f6038c95f3681a8bb303159ee0855158219,
        0x106549a38ebad897473c0654bdcbba3adcf0804502d8fbfb3aa542ac6ee94f5,
        0x25eed2a149ed6db0edcbe5466c50e70d491a2bf59e3bd852a2d74d6fb980367,
        0x67507fb8cf5719bc386a0ba770f80e4a7f391884740e6ae6ab4d218941a6b2,
        0x4ea2054e506a0853271d953ad0e3cfa28a51046645c522576352e37b3581ce8,
        0x1497a97abacd5bd16009c77ef738a782d69b4f3db3f500333c9af5f8f60f7dc,
        0x4289624d6a8a0fc3f1ba78d64add26d7ac44fb950e0624c732ba1036c112f3b,
        0x51ef4fde695876588423edf414318574ef23df47b3999a9d2fda20f2addc221,
        0x2c54f5ad5f9ecc951e6436b0f3e0a2c324e13ff485e476306d2927179a5d2c4,
        0x18252628b7c50878fe301646cc47433d482cebf78436d7f485ad4dc612a1fbd,
        0x619b44dbc70cc9befb297b612ab835d039e0dbb981164ed332393fe57bc282e,
        0x693f34e86da5b1c00254188865e5bdf5247a57c3a0dc9ccadb79ec7062cf567,
        0x318dc173b031e27a04a4972e32c5f9e7a67cc6b8bc9396c13bbe17816d00c91,
        0x4a71babbceae2d1c9527e87a516ba450acb71356154f82dcc5d6f4453da1d95,
        0x6d5216d23c71113bdce7aaa69a36cd23a1261c5212c4fb59274488fb44185d2,
        0x307c846bf979c3004e944140c81feee4519c469c6d07e82c8fab2854985623b,
        0x168991161b379a9225484046b938dceb0bb753d38f853154d9bed0086ff9362,
        0x618b64156cb8c0210a9600486c513346c2652ae6cefef4b7fb90097814966a8,
        0x74a8d9c65b8f39553797f8656d2fcfeed70420661c5d9a2fa208e3bfc0b681f,
        0x31a88599b10db6bdbc3d82c640bc3369a7df896e9574dd73fe5094f08c32839,
        0x45bf51354649242337cd41c0eb897141c34ae7f46c48f476b40bd260d0a99f9,
        0x70ab22669b0727e2bfbb0bddbd263570740816576eeee4cfc8890026fdc565d,
        0x6a5b66bc9521cc6ff2688b0a7140c864f163f1e110c0f6a5a750eddade13e2f,
        0x1d872cc6d48a58aded68fff6869dac3949765d5764f17784124b5b481221b1,
        0x148923735e374f35ab494cae36687d05c5375b8b968755c00ce452c44b56208,
        0x1b5e63771b3be9f75607ec8a2b1d8f4fab7c1a7cf6001246e44cff11a77c84b,
        0x6c8de6102b598580ec70c984ceb3862f0d60205a86c8e8bd5dd775ec2f52589,
        0x7b9ca245b3b2db8587ba63134c6515239d457b86db407b7e5baaa8323c7250d,
        0x759f62904e515e6b004c56f39cfae6b6fd89c6fc4f239ea0de8d2e8bab152b2,
        0x69ad8ffe331e7c43357a5f7cd2caad7d25fd3761059341d2cb2e92c76a94213,
        0x4021e0718a4c1849f47d5c03dc330e3e591bce06f9d9a3fd930bc598e5ab40f,
        0x6dabd067ae9eb916883b4f5ae1ede6c38e151f12e260fe3e02659f3ad1b8a3b,
        0x386ba7527edf49aa5b9ff0ec58c86818b9539b0de1c3dbb67585c5ea967be4a,
        0x1c9f8e6d18796c6ae7c86000e87f13169b40c0dffe0f1c026ee8778996ada98,
        0x48bfcbb3a2ac478eade69ceb0bbc9ff52fad7f0d805e00f2249276938be75e8,
        0x7e9d2bba500f5f6c5e75b4d60e7a5d794fa6cfcdc15619a7700d0bf55301c2b,
        0x65bec4aa659ce8868785ad341a36c91d6fa142ba525f558df6f14813ace262e,
        0x5860de7325f74ef94338947c85b326b65ffe08dac15e8433d626e674166db40,
        0x1f1dabeb5859a032cf9cc17efc7de943a9e3db454fc3b2d1bc5ef0296a53509,
        0x142ca75ac8ccd1e83871c91d4defa97c3b6912c00cd5391a49e9da77daa1a7e,
        0x7478b52fc13f59ef5a902f9e3030b9403756e098d52d17cfe3f0bbc05dce22a,
        0x4ef58aa6ed022007f4aba8d15258bcdb237bb54dbbbcf5cdd6caab7984fbe53,
        0x61de94d3a06365809656193f00cb7e1fb9e5437bbc661e35bbfff6e7bb23cb6,
        0x7a61910a843c81050b171fca5c4d43b6e2aeff65391badd65cb94447406a0b4,
        0x7951f2c241880af936f5bd3fe9256ff8a1cb2054ce40cf9dbd320e4f2d32ab7,
        0x68581c25e5f5dfe09237d6d0deff595b268a9f2524e1c1459efa8a60cecb920,
        0x319ade22c1c615d6f99c3c47f7c9f7b74a148671c0ee28ecca7e51823f05532,
        0x1e0bfdd8ea69b952729cf889f500d406ee69984ef76cc8ef61852d97d40732,
        0x7c778d547c2e7a10792a9cd8dba06f7b3e7991afe5ef46041bb46e622efbfec,
        0x74d2dad0cea150f3660050a8cb4c5e0dbc0db60ab7f71e8019bcea7b423025e,
        0x6880ef10c6ac9c2d974b3405711712c6190f60e65ec34c7d8ded677d7c8e681,
        0x3fd670d5c14b81631e4dc5312d7444d87e7f5c241b68f3171efec6c79d7c289,
        0x1e4faf2bfe7403f8dd3c21e294e75ff7efcfdec320d19048918c37e2ae2dee6,
        0x7ca1422f4e36b957befc0d56f23a9ae9c812e84127c55c5b16310c61f27b5b6,
        0x348b1a0364202c062a2a683d85c243f58fcb272959af7b1cd62d1f811489a3,
        0x28cb9ecc32aee96fd3e521bc60ae54793df208eca0f6a159ebd32486f0e883b,
        0x809a5d927cac18558e569364153c8126de18a28e217e69373a264116009287,
        0x4db5d90c71b4f8e61780d79555669a21f242b477dddb1eb446832645c23e3d2,
        0x2c99a67640b37e3d990e03f34374dc43499e80f8d532b1532ef3d2e4bb7707f,
        0x1bb83be4891c94ddd10eaef831aa26ede14901ea0aab64568b133d94848779e,
        0x548b99dd98144d33de1730c83fdf854ea576db72d258a8bc316d4743d601151,
        0x393812810927219ee84c6d299ae3e419b47db2066df638314351cabe0b4d1c9,
        0x28511dac0c47188dd0ecc1b42c6bc0eccd5a44663d8ff7f8907e8eec6006112,
        0x5d15e2efd5c019100188a72e7b1770ad2c03b6dacac31bd2ab4c8b3131fe79a,
        0x5dd92c9362ef19f9320c3978fadd9ff471e0e914229e7b5dea6da266247ec25,
        0x40a17cb18d94a590fa4abcd17c3364311699180ad27f832f27339d50ba0e6a9,
        0x7ea47fe8dd03a89dc74598f061bcac3b11a4aa0f024e4725ec4d11662b606ff,
        0x6a2ebc5c60be07fd69b523ed4580c54d73b142c6ca3524174c7ac8d2f4cc4b4,
        0x2be4ed9eacf26cc69c5f3ead0b260f700d20fc4aaebb6c5cb2c24767d241ca,
        0x722cfbdfd1be6c80694b636711af376a1ec5e6a5beb41e6656005f755735df1,
        0x2c98aa17e541add3247739a536b4a80c269af90465040f8f5300cc95708eed6,
        0x387b2f483300543d58cf65ae91b73aef40342988b00e916f75748837a6d19ac,
        0xb0151d6675cd94936e47f4b0c60bd32a9c4ef4e2b205d5459c723546e48cd0,
        0x6b1be4403f32f8f2caa086eef97b4c9c43bc8498943d0186516718866a3c809,
        0x4a6f96b8a8b82455af46f45b3fdbda735cfc054d8512617398d889195684a81,
        0x533749acc42aabc6dcd404bf374ed4269509280825bf551bc8ae3cd5f791838,
        0x3fe61e0b53d45fc9923d3ba72200b7718b82664fff064dc8bcdf3990437761d,
        0x127b96c7b5c7924f15cc20766cdf59e33ebd83530201c8fa90c02b791e5c720,
        0x5632c0eb732723ea9e805e774add763e6222ff4c7f653c7b6f91cfb1d33f46e,
        0x7937cf73a59ebdbcd1145734b311cb7e1fde0bdb1ee3487eecc4202110e9f9,
        0x777b961ddef69138e1025a2c35363d0df17fa0ecfffd4c21810c2fbca61ab80,
        0x26e2cd364d92119a70f15671749519b815907ea2ffccf76e1e84ac495ac6f2,
        0x4eb4ebb1316d9cebf7daf43b29cf2494565c7d07ebde791954cb587ac3709ca,
        0x588ee52b67c2b6cd2b06422bb996003773b4c7221d38e839379d2007daa5698,
        0x9619b51e4e82a297376bca03b7261a2febc1f2437167d98a14ba80e188c0ee,
        0xbc466ecc7e6644d14f47256eadee575e9176411e961c26555ef251f99b0453,
        0x8144c71f5a72d339b59fbd5aea1ac84e572e1a652991a6fef5bef80027de97,
        0x2c6e00a1305585fc52459b09b3a3d02872e78c0d6894dda5997428129b33b97,
        0x6ef74fbf7d4484c1b787ba5288b7126a0370cc658a602029a2cfebd4b24f317,
        0x7630b2b8157988298083ba2642490cdb6a725da1cdbc0a2b210101b5aa1e963,
        0x73281dc233dfafe3d2539263496426523807973a14f61a0e02de6fd2d0e9512,
        0x799b17b68e195ce4bb90c4d0fa6ec43dded394e6087e65560213d70ebece214,
        0x44c6a5a1869a32c30c55501d5a39db7410d90041a65cd1a159e3aeabbeebbd8,
        0x2afb6ec2b8f9e7a2a9216670dee136683062fc7ca80cdfb1fabbf7561b8f3f7,
        0x4dc26a5368ccffbeb7f1aada1793251ea628d424f2a2a7475affa3a9873faeb,
        0x5d5bd549336eb6784d4d1c54d21c4b5cb18ad3ebe71513c0c20f9c8680863ff,
        0xfbcb89595babcecccec69837c333b2011915494d020e434dad6b2e9a5977a2,
        0x383547414f5d43fcc319e0676ebbd00ace77b22d8762b835f2e601278ddcf5,
        0xaeb054adbe933c9c29156f74b406b710bd65beb1c4a13cd86843839c398baa,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshshake321_valid() {
    let mut a = shake32freshshake321_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(k == 0xda3aeff64d02394d953408473644dde25305d77620b5918a1a89b38ae3536c, 'owner mismatch');
    check(
        "CompactShake32",
        k + 0,
        0x7470f66012e9f671c476fc071714e45b9a58ee0f18ef3e36dd341657726887f + 0,
        s,
        1,
    );
}
fn shake32freshshake322_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x16914f30c73463b5003b11ccedcbba2f, 0x6df3d835b69eeb9710dbb3c55030423c,
        0x241f2a4e21fd08dab763db245e4607ad,
        0x2677c729ad6e10f6eee813150577f061f72c3c426b2e1817a7d08fb7aac850d,
        0x1d2d912477ab6aa74f556bba1c603a398eb5e2a2ad9409cf5df3d68ba152633,
        0x1bd243a72bd127e7e32c5287c06dca9992c4ed4706f28506f099f6c14c25d41,
        0x327218d54005c4b774a1650ed5181868d23172245973fbaa11e5f6b1c7ee72e,
        0x761b2f0e3a787cab869541376bcd2f2aaebc3addbc917e70454f276d1fcb3da,
        0x6c44a30cef3e7aa297cec04776a08d9ebe30c838dd918347606702e5d119876,
        0x36f61de1bbdb0c91d56ced9e382e5c2e7e70cbb9935e715bec262d0d20a7628,
        0x239c5f9a17543bb84d6e5eb322ecce33c13d777f98056cdfc38f64c672685e3,
        0x6260c3607d89c0b57f8adae1e0e585c3394ea768a8f6227324ffaaa3e214976,
        0x31012330b47aa4ffc4aa252b4b44acf859445b2442e0194da9ae50470444d3,
        0x26fbcdad985ea56e3c4a9dd656750130459138100bccee5a4ad02b3c4d4ddee,
        0x19b5c91a27c3ccc6b44caebb6acc3f09d01d45c91d475ec14783993636080ae,
        0xfaf401d4c3c022198c58f24f93be33caa9e592cea563bc5c54497b28a2ea7b,
        0x4ca9d21bc9c6d8758bd261f0d7a0222416c70881137f0782c9d1f8544c27538,
        0x247b3550147d896b844b11e4b3ea1f2887caeb6af2ad02cca9cb66d3ad58abd,
        0x7b4968750ddfdeb2fc270df64e46b361b064cb2816a6a8f67a41a049ca7c598,
        0x1d875360587f14eda15cf0aee2cc73ce3c8ca5b9381466f579f8428e09ab2a1,
        0x7ae10f0ede40a3d1682d6eaf1d8ac3af332f26c8c882138959652a89aaf20eb,
        0x60941a2c6f4d498464d2bb4fcd8ee63033fc288e9367dfd22a29132f8481032,
        0x7ce85e3b3b42a10d24c652e8a565bc5e134362df7ba090d3c0dc6ece04eb1df,
        0x57d27c8c8411e962c9e8ee34dde6258fa99412f90175620fa4c3b11d0be45bd,
        0x6c625be6687b619e6ddcdfe8e9560e0cecd5706b4de7c851da4f9a2e4ce88c9,
        0x1a78d750e8de0db143d17e946993c350b59c77f1757d37562189339971323b8,
        0x24f094827348cf4640917cdca967cbdd8dc00bd58b5e2446c2e8bcbdc4c554a,
        0x509118836175b07ce18894aa21632dde09956cd2358834e435f92871305e040,
        0x25c2027aedeae2423e977356e72ed0dd6475d9a8580f3e54cd54724058388ed,
        0x3a2cf92cb6764378b300aa55b4d6a0a7e901a62906b71ce55689a5039e36d7c,
        0x699a428c03d165badfe843b2f228e5ab6602abc454cda9443a17d27b241f821,
        0x73a7262c47b4c54d0df78adf480540b85f45d85b8bbff8ef4192ac75506a693,
        0x613039aa76956e5541e16f68c8fb59eb0f06f412510b65adcc54f440cac0c03,
        0x212093a36c1462f91034cb401d9cfecf69b23ae264d82c61d4f5d81bfd1a387,
        0x61b5ef4953127570c1b3d9c4b9d1aa784ecbfec729e492eb71a5ae6e7a56841,
        0x17d833cb325b4a22ed10bcb5ca1ad5943c0db107b4229b88455708bd0c4fb82,
        0x3247b113540d734331b01031e6d2d083cb42d6cc0795e412a28b86c95b1c097,
        0x774aaaa0a93e13a396252b9baa11dc1cae9b5de1f0ab188dc9aaf088b6e7e3c,
        0xc3794b77de580f82d569e8af4a5f4b9ef5bd923115ea6c366355ee35c1eea6,
        0x5f1b827dec2239524cf7185b233da488aee38a9735c533cbf5f44a204a2b574,
        0x4e2384d907966adcbdafefb2fef6ebbd226b5b2eed7db40d7fc874c0c69edcf,
        0x2aabf63129db1998b24d440b30467becfc0a491e3833e1cc10e49e85757480a,
        0x1986247eb13c926241ad6db365332caab5602aaa19f448195a586e69a87174a,
        0x7002a3e982754fdf2232cc8b41a335e7182a1a5f2b5f14fb1df189fff8688d9,
        0x4067a67306211498f6decbf4afebb6f489d309a75eabb979fab8105d8b661d6,
        0x1f1901c74bf594d01f819fc3e381183ba882fe8534b9d4ee0a520e3cc3de938,
        0x3f9157191ac0b44da9e285003ac3e3ddd0a5eb74d007a2600e31349fff4e5ae,
        0x5e0a0b0cd22ae3a335c06ec6c7f80d8b3c44ccaada2db4fb496e1418cfaeafb,
        0x265192c2dec186bf033374e57eff6ee9344905af81813da2075bee420e479db,
        0x514bc3981dfd32c38b69c2ce7f6b5802977e07919be67f02339d470f529c391,
        0x29dd92e85183289f881f2054da5c0a8092897b8c18b6c3515b4ade066c05c64,
        0x78669e1de0870985df4df0655c2c14d047481440ef348eccf0ba8166d2216a,
        0x482975a64564af57dcdb1645aa7e9d43f2cf6bdeba5143063e41a9fa32be3ee,
        0x64bf45aa93406c5431d190355ec24604cb300f03461f803e799697576e50494,
        0x1ac6c3c3c208f5375684b0ab1874647ddd9f5b49bf2a5db073ebbedbaaba38b,
        0x76fe67447abb1921fa05f3b5a1f56e65afc6139b87508dda874af62c4d10a1,
        0x28e0ef6d0daa462b805693e099fd6f185575438d5bd6aa8911bb81fec1f4ef7,
        0x74ce403e84e84221cbeff2c0d5d3d593bfc8cd7b29985bc14dd14f7792e7d2,
        0xa4abb8191e5aeb655d30d812034960d3c355b5a8c45bd81918e99af78f603e,
        0x7835226fe62b3fca9f645c12583df63e974072c4f7b4445c0388c39cdc61046,
        0x569b521b56f1bde78785a621e3c63d4c20ecfa9620e927747c0d7462303de47,
        0x66983ad2346baa3da68380478ed46e8383540bdb2f4dc30680f60fa7237b9cb,
        0x453626660f013fc74b2697e8540536828b0aef66d38245912220df3cf4f7bc3,
        0x73f185a7579f40f33a6b333e3df66226f8912ed5dbfaaaff25f9b156372d404,
        0x76b4c27290465a377f3a24f719f592f60e6bd5457816e6b8038c87f8855e302,
        0xa983ca756d11c6a913b81919095e21c115d1dc9c5251d950b9b43b40ecf0e4,
        0x3f1e123b63b1b555d44497bd441c612a61ac7017b78aefe1cd058e505d95032,
        0x18342c44c6c5708f671299f52e6756842626356d08d3ba8e96a98d65509c741,
        0x7592a7d4344eb01406ce1479426c50ceee4b336729f5020980ac8e8d92cf4e,
        0x2998d6420e8263394b369fca97f096d02730cdfe8892151847fba24c86bd204,
        0x7b10e37c48de3216546e069156d279e2712c53d39a6e655d8d49f05f493e0f8,
        0x7b0889715d3a36bb57765880f2b4944fa43dcd61705e90168cab62217aa2089,
        0x70a7839b9c028194ea32c75309b5f629afe66d96f926d3c286112fac80d0261,
        0x18dbf3228235400bd0158072601c997690612b4ba24d0d86d58c733384ececc,
        0xc27355b226411a03d8286f9cc88e92bc620d61f8b40adddf71f1513e8c5fe1,
        0x547d56e4c2286ff6a7d4dbd1daaa24906a4525ede6df120b9a7053a369eac72,
        0x6a544074e1c84759bc861c4e273c869fc197d758a26b21ecb3481de02adacb6,
        0x2223d8db32ec2d4c8239babfb087b6a3212938a2246f5e98604cefd058e8042,
        0x5385626a74317e79ff974512d53b13f386e652a5d97c843e9f4cdb111ea43ff,
        0x50ba31340761a2f5a40b9932139a1f6a1d122bb7844ba3778f8a87188e6ad0e,
        0x1223f8781e9c061e66d8e6e355717b3be556a32f60f25d06b745faa8ac06cf4,
        0x1869a067c070e98b41446b4c1f33436a34036b07606a47017d3192593505e3,
        0x376e579b743c4f070b99dbec621a8301c14636791b70c1051f541c96e936905,
        0x215ce3a1abaa8670682f0b91ec6d3c26c2c5a07bfa51f64ae6f468b17a6b677,
        0x4f62d0c472cc04ca8f6efee49928e89518dc2b50319c53ad5b4dab1485741da,
        0x5d82dd95cff045a9707f96be64e995060d053641e51495ab30adfafe41312f1,
        0x27740d97815f83ea4000af9c58d9c9cedd270fc982f9c279f9b815794124244,
        0x13cb5ac1abb7f415f919c8f4323f91de01b2cc5e2195d83ebe750da0ef5b1ce,
        0x7141cd6cf391e7c8ff1e472c28b190864b3a045d81e29204776405da5b98219,
        0x31f16a116bb88c2a14333941d21617237703021fdebf40dbb88da63c0528f8e,
        0x1f875e6f20b0dcefb7303d1eeb01274606a1e9422c36accc29f5c4f9abfa888,
        0x6b2932246dd04a91b560e131290b36837cf7b1e2cfe805565c71b38b93e7abe,
        0x76bdba3a5443383062655af17db1a978f6b900e24d3b06fd5293430699d50bb,
        0x230c603521ac83a25ce1691af52f00ab9d641e088647043e8ef673a3f073ff2,
        0x6d978f793be50beae5a48c01ae58d415febab88874856aac6f8674bc3ede00c,
        0xfe1f535cf5851ba55ee9a80cfd9683fbf916c8cc2fa212ade65255de42ad5f,
        0x36eee6d29ba0d9fa21ed9e50ebcadd7b6c2dd7a5001b4cac8510f19b2ce210b,
        0x58f66206900dd2dc01090c063b29a8fb36b6d677183e89bed9f5204c69235ed,
        0x3cb623e2fd24d615542e287c11fd4e90c6e452b27f7fa087db9c9a59a4f9a44,
        0x3b475ec413507866b1eeddb2a788ff8577d833d0cba19da7d383c1cdd2ef5df,
        0x4d02b54e0b3becccf69d0eccd99020903f69e42b9eabe1b65ea901492343ed,
        0x76c865af5cc5c13653fc16892488081a1388fd270d38e16dac8df70ddc1e0d9,
        0x4031d7ece02d095baf1ed54b5c4fd52068aedabce91c36cba5b0059b6dec957,
        0x71c872ce9be9b7a5b7bdeccc6ea2f0cf4a6524723a8eb2d682c5045e68cb1bd,
        0x679088f820148d08da88b18c786d898bbbac6916be48a523e44ca45c3f044ab,
        0x5d54765bfaee85e9e3d989431a9a06ff9127f82df429d13fc075dac3957112,
        0x1c3b7fc408de7871340b7ed7ddfb4279f7408a46f5ce43f4688255640f6f0b9,
        0x3e4ff604e922c5f818e8728e5e06a9affbc66dcb3781b60b158229ff9931cba,
        0x788406d6ca8011407f5203ae21285d6ad7f7b0d093bf6210bfdf252c96181e2,
        0x1e2ef9d2ff2f3ce8bfc81f4989b9f98f8589474c407f53e7670130c44092a05,
        0x2b1acdc6ebbb9d1b259e2755b20bc6d6aaead26c70105060c0fa80b950b34b9,
        0x1f94afb3bbd7ec6d6ff6529a5a418af680b405c34f36b836c1b2e9dc76b2d2d,
        0x59138f5f3c28765d068d7f3a2378aae47827d435ff38754c615e8a0eb606fcf,
        0x114b3bbc24d3cd9fe985979253c3638b9725c556ef5c506956e83f4ced4a5ea,
        0xd08be6dd24ed2475c8b2f3fd1d10edd31112a86b96186aa845f41225e2d276,
        0x5fec4a9f4d4177744680a57712824bcf5acae3ac12ff4439ef2782a8bb8c887,
        0x2a9382e4b7a667af47fc4c7317c5313ffdb00393d9bf72885f5461de1452c88,
        0x43bcc4eac09f786024de8ab3bf296f457a204106c78f2630c902686562946cc,
        0x7bff4c811b5b909600909a43929849ea71598a344529a52ddbd1e89f728f126,
        0x14e26f48ec5d80b9021452b4b69d252060498fbe76bd63ed3ad6c107344e0c1,
        0x43ce89bae60ae97eff97d740ed99951688425e85ea9fc21287e9a445f5f17d6,
        0x173355029844c30ed5ea83ea0c565ee11b099995cd7f9285f176dd01dbe4d83,
        0x5d9625dfa622180023a749bfd36973b3bd53a6a142f323d1b1bb693264c0c53,
        0x52aa616e83884214e5622dc603e185440be950d88ec2d7451e0855236a3a17e,
        0x165ac29a662b4e55dffd3c934d660fc5c88d4b8e6cecf9cc5ced8337936edf8,
        0x24643f734614f85aa0c56af0ed702d6822038e5e34f732d73e5853c81f1a26d,
        0x1bab5d5e8b8a3d6d3e7727587e900edb330df984c0974e81bf8380cf084c24f,
        0x60fa025606dde89b452a68c0db91879596c5da8534922af0014e8a53a9cfcad,
        0x76324e8e0d3e643ac4ff91d0ecac28a594b34542402811311bc05d210c861a,
        0x2fbc1a1a537dcf0b83364ce56098a63789a9b8dfc42c3422053192879cb6c4,
        0x5ee24c7361745667aa2d852a8c0ba9f17b0464ad4d31e439e96d11a50d28786,
        0x26bcdf3d98ae9d253a581bc32e9079988ff1b9affa1f26adf719140b5cf69d0,
        0x67d20b2868a9e94e632de549466e18e1c097680ad07f0cdf5078de52858e38,
        0x11a49cdcd427de5e83216c40a94b5f39c48bc141ebd4fffc3e49f799cf74261,
        0x127cd6944839a5e5d8d0fc9357e1df0d995c153b6b735f03ab5d287abe87af6,
        0x2291415c126ef0265ae50c01fe646ae146f4a211971b39d4fcd712803e45ba3,
        0x2f5eb6e9c74508b5f937c1a2d4db8d554b0f518fa56e9fc89a66cb32fc94606,
        0x4c1a153f7f0bfaece4a10ead1aa39475dec19cb2897d3927104fd35a87088ae,
        0x5e4a81ccef7cad2bbdaff7fb7bc4491e4d15221162c39f091631b9be011bd09,
        0x6ef74fbf7d4484c1b787ba5288b7126a0370cc658a602029a2cfebd4b24f317,
        0x7630b2b8157988298083ba2642490cdb6a725da1cdbc0a2b210101b5aa1e963,
        0x73281dc233dfafe3d2539263496426523807973a14f61a0e02de6fd2d0e9512,
        0x799b17b68e195ce4bb90c4d0fa6ec43dded394e6087e65560213d70ebece214,
        0x44c6a5a1869a32c30c55501d5a39db7410d90041a65cd1a159e3aeabbeebbd8,
        0x2afb6ec2b8f9e7a2a9216670dee136683062fc7ca80cdfb1fabbf7561b8f3f7,
        0x4dc26a5368ccffbeb7f1aada1793251ea628d424f2a2a7475affa3a9873faeb,
        0x5d5bd549336eb6784d4d1c54d21c4b5cb18ad3ebe71513c0c20f9c8680863ff,
        0xb4a53dda2289f63d0240a1f6050cf8025ea347b528b23e66229a542b29415e,
        0x92f85e0d9f80702581ecdbb28251a00ad3f08abbbbcef0577718629dbcca51,
        0xaeb054adbe0160407b729a535b2907102438051ecbf6f1e0bd5a771687a185,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32freshshake322_valid() {
    let mut a = shake32freshshake322_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(k == 0xda3aeff64d02394d953408473644dde25305d77620b5918a1a89b38ae3536c, 'owner mismatch');
    check(
        "CompactShake32",
        k + 0,
        0x52737d16896bc6d0965d2ec48c41cb5fd4143ea22f36d5d013d234d90846057 + 0,
        s,
        1,
    );
}
fn shake32live0_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x61a8ea55ce99fabce0c131d3bfe3671e, 0x76f9592f83565b79a22e6058c498c1ca,
        0x24282d0fe34b7f49a922f2eb68617af7,
        0x26b86dbca3d0d2a724ea4a3738e49af5c364971a9d080414a86b90981fa1b07,
        0x4959b9dea855ad911326e62dc5d27be9a8380e8ba0c03bd9f42263921e6215,
        0x521cc72d3da75397bdbed9759040bed2deac0b8320313245279be89d369aba3,
        0x5a1ba2cdca3f6b7c19de214ee8062f3adbda2c70994581bbca76094682000ca,
        0x7f17ca2c22c72ef99e05bf43ce3253de6229f9b17521a8baea2a12e7c3bcc96,
        0x38913005e146c1018eab0cabd81f71d164200c51a0074427c1af88efdfd8a29,
        0x684680ba77ec4b93dbbcec23809cdf241d6725b0c2438d6ecb69d52772224fb,
        0x2f7fd2e4fd93ed7949e9684c7dc887bfc5b41afcc6aeace9d7f7371e4bc09d6,
        0x44fa0e57b823952f6470d0f36d6405b1a1cc0e61c9a13fc603c741156bcdb77,
        0x202d3f2c98ed16511a6f340ca0fbe4b86166f3551fa39828f032457eaea2cd9,
        0x2b75319f12e439e2f407a0adec2e830fc8fc47e44545917d6628d40bf06d556,
        0x45919960d88940bd066bc5b782a8b3aaf0de1b9100a0b1567fea46fce4cf38d,
        0xe9de610f06e77dd419cb5444fa0bb2aa845bfe2332abaa660cb844cd357d3e,
        0x7d335e827bee73e32c5577eca3dba0f923d79b4043b7b13811faa783f31964b,
        0x16d2dcc6d19be1d41a6af019ed111378a27367786fed1c90377c5cca80a62fc,
        0x316a07fbf1b80feaee9c750efe942fe473a39c2b8bc50e317f15bc0ebcd77c3,
        0x3c793a9b442733484da71d9b56e6801c679f000119f0794f05e7e15e3e9dd0d,
        0x117329508f96d53b5c9410d9cf3c2f717a8a35ee558a3b22f96e0af2116e4db,
        0x541a5d94e66f99c847ef208e6351be50e17182c9fffccfde58542e8e93cc075,
        0x6ba5b833858b486afc0252fe19ec9dc5dd73a3d7868c3dffe10ef11c8a2d963,
        0x682da4e04af47bd7e1ee62bf0968e0019923b82a2c9f7fcadcbe757722ebc2c,
        0x316bd63ede4897e4a63f58d5de27309cd0cbb53e79b9a0098a719ce6146d301,
        0x56a70a8ab2c3b8aefbfe640af6711af0a6d71a8d73b992cdd076b86debbdcd9,
        0x31adb2a3fd1eda5273336be887fb811ae1bf0cf742d778e25f0a4b131d97770,
        0x3d6c56926a6c127dd91ef89ccac164f0fb41998228b6eb4a280e26cbc423a0d,
        0x7ce9f1e1d94b1075c17e115117fff1a841a73c8dda06974b0adadada34fab92,
        0x3b0442b8b4cbe335ef29aa8ab99b97b991d6b13ddc67409cddeb2542460ba67,
        0x6c6815cda5b4c539b33d8b43709d950c9d89e972cefa0c1e425fc84871a4720,
        0x2035eb630f8140318afc171ae08e782aab94e0b281e62d73455a362bbdfeac6,
        0x824952733d78f929322c37cc02e32aeb00ac1998e8d02dae4427327921fbb0,
        0x367d8b3fdc747c54fabc2f7ffc8f59956c933f5a189d9fcd382bd7a2b79edd6,
        0x67330d9a8c1f684fc7233ceaf36b8cf1cce325e8def98e6d4d87d1b636431a3,
        0x44ff454a19bdac53ef2818bf48f1cf7beb8fe979171c1fecc4f03d26ccdb07c,
        0x46dfe4acdb174d2acdc2a25a2fb79db967fe22bf3fcee3772109c0b4cc4be9a,
        0x7d1258202431242dbee568ba06ca92c39098de54636e840de8b4f246fe0d4f3,
        0x173622bcc4c81420f5ed816951a0a6ad699abcb345058010ce0607c1403539c,
        0x6027e97076fd66a9899be8c8a68aef46d3bbca38e87cfe99865253a2d7f1c18,
        0x5b679b8492739745a23d2924f3b9cf948b86ae8784742f4c54908a7efb59bf9,
        0x59ac8073b5641080899382ca44948314d8c006ab3b83e48a0fc2e5e061e7a19,
        0x377a32fb23d6458c759d6a11a7e66a4c39a7ae3283b0446a3ab1d50dadcddc4,
        0x1fcf0d52a9e4b24edeac14d7974162a8f537a4c1583b8d7a1f8f71387d4c8b6,
        0x3649030d4f5aa3b8523f73d1aca944c3dc3fd9073bb25cb6cfaad94c099ea45,
        0x6401efb3e4eda39f7b8aebb85701921f0a91c9c24b76d7348d091bd333752f4,
        0x33d17751daf01f97b6fa5f084b520e1bc70a122c3f1e10ee6df8e62f3724fd7,
        0x33c2cf67a1ff7591f7d45845edde380fa5855986fe2a7940afb866afcc37165,
        0xa99fe18b761efa0829e6c7055d20b3e127d9d2c9216477964c463ad85ef7ac,
        0x498255320dc4affaa1d3e34bf9f0a7cc19ca31e8ef489865304b15df8c2d691,
        0x6e0b1be0efa285edc230dcd15169374defdb41afed643d09ec47cdd56c595b,
        0x58475b17f902b8234604a9088e39bd36ad22beee0473ce73d1c9b132922bb3f,
        0x4314ff8b583693a1b50ad15efc9e2a5cc969584257fc20d99afedab45526881,
        0x4c4c5929d3fbfa385f3f35704f7acc5b360a512a56f3bc05bacfb8b23c8ce10,
        0x4b681c95c785644a486834a2ccbeb886ff3fbad13c49bdaca65a2c1b4c897f8,
        0x6c374675237b53891f5aded4f3ffcf070ca45e191d452852e7f836aab39860b,
        0x215db4dbf4c7f8e16312227e9f3d753df42bdf5496e09e05b8f1a6c48c5dcfa,
        0x4312d832a629eb44413b81c24147eb9c9c64308b5978d51f85925cbb2f0efac,
        0x70cb68e1be946fb866a3a17f4bb1f5491fd92c3231a0e2cce1db7292b29dc5e,
        0x26bc271d0c16ff010d6c859b92a57ba3596413229a308a8cbd25cd9064c90af,
        0x119cc471eedfde5859678d98cd541eb456d6129e59f5eb6e454ed7ef6035b60,
        0x117fc9e001678cea7cdeb0ff1b3f533929b77f1807b23caca4e8b38d9c0a50b,
        0x64fb128bf0e16aba93a33896df1ce21ecef8d9f70162af110d63bc47b1175f3,
        0x556cb101878883d982e47df5946b178b74639a010cac61a099a65ecf577ac7c,
        0x2aceffe9be859bb0fab03e384ff88820b169f66d6b2a38aee082a88d43a7bec,
        0x6de603e41f2e0240992833c02c0e024901083d89280a2eae977d6fa4efe44af,
        0x404151706da85e80b663c9b73a91a7a29e6e76f761fd47a99aae11571c449af,
        0x19e0e2c65c468b55304b7cfd02a70a6959b0656bac1fe91ff1c92e63202ed8,
        0x38a299fbcb365703793c77410c35d94bf99ecd6fd2f91a10d5975ba319bedaf,
        0x69240b8cbe21c470e94ec75d588877cad7b96a2103a4c6c4fab864fd9bcbb3e,
        0x1e22368e61647071e6fec2a45d7d55a0fd4009d08ee34502e3823441bdea439,
        0x72e21ab69dc491865aaa0108c8cdda9e3b5d1cfeffc0da13b5c80dcaaf08137,
        0x48e25fe8644dadb55a8ed87152ff58c52e796baf54a3a589409f1653b93480a,
        0x78372ae18843f9e91198ba5af87affd93b40ff6a6f5c7145ccc4765f594ce2b,
        0x79530ba1b29d0cb0481841134735ccfde333d2b159780e2ae954265079f1608,
        0x4465e7548002f63a0acf436d4a6b20bcdf9da6c4d0acd75fb211673530a03b8,
        0x5f6906726d277bb2b5e34f948cf8f6526d1338bd6bb1729135a3f027f838e41,
        0x76f46d32e58ebdd05bbc99d5eaaf55777e86fd47e6d5be99c0dd4af83c9802a,
        0x459ea07943877d557698f561a4859a1dd3261d29364f9acfd57e74807596744,
        0x1ceed02add337a3b0b7d3573b1045551ceede7c351c88ae1ae77c4664b6d6d4,
        0x7f1b28d37cd521c96fe070ad0987572fb1c2086b61ea52a409b093385de69e0,
        0xfdbe3427307be420f66df5439e9f82baa077dbe54a96f3b1c11f1b1546683a,
        0x7b632d298c644159d7c683b25cd7e7cb163595daefddc04e9229b5cd6492db4,
        0x3d30cae48bd55f170e772eebf0d061d306d34017a700822d4cfdba4dccb5b1a,
        0x7d0e54bd0e919b92aaa12539f4e5cc2c32454f0117ea30f7a00d434dc8507a,
        0x3395fad0bd1a436b3664ad0dbde5b7e54558f7eb6bf9e453ec48018b8bd3c7c,
        0x5ad258eff42561a93947acc983155dab9946b4ea696762f978b9b138fe56390,
        0x3c8f9fab996e03ce933255ebbdfdf3609e816e3d2364fcf94845a8bee27fa71,
        0x584ed8186a1085a1b0aa0518698be847c71e053939faa0364f1b32b81f28c56,
        0x6acadc5e4d7a112d61e15b79a201a7712d8ef32a3cdd189d19fcda7421b2311,
        0x6c1db617b3b2db8f79c06c6e4c3c4713a0e47e82d40f2398cd968a42e385c8e,
        0x5f7ec066899d90531e21174f5c3f72716b5feeae32802f95328edd57d6e5aef,
        0x3b7ad2bb0d3ad1ae4b1935b25a6340e0ab6b733439b3761ec240195a674389b,
        0x2dd8a827c04565437296d5aa108caf7f15948f28847bf1d04c0a55935f9aaed,
        0x3a25b36ae869688305998137ec600cc1a5e8934573a9ad58ee2bfd277509226,
        0x81bd17ced65d69901cd1def44b12a935742089754a3333b54d7eeb1713fc02,
        0x5222b8e1eb2052451d12aefc69c681f844021a35a31c0627c78e9a08f48e98e,
        0x6d36fa7c64f3c5bb5ba4f166124eaae67db0e984d6036ec0428be015243df57,
        0x41bc52d535d3f02659d113ce10ab6c9956a7d0dba774ad4e22cd883204a3ae9,
        0x48d944715bdd20699f547a851eb176e18d6552441be0f81584d51c55197be25,
        0x24bb51d41aeddad049ded190225e208c83b8f355b2ed08acc03f10f69228c3a,
        0x79c8e904249f1f816989fc358444ee55e4bdd7ec0b6d36dcd3634d6103f8d62,
        0xaba4c4ad9106b00e4a5f7c6d480f199e668335f632e37352c1ca59368a8685,
        0x69958c289757789e69af197f980bd3221daf3638068a230f9434a3a7ef89c17,
        0x7bc9f4b83798f7f78f1acd3312c416d27ca92ad6aa1287e3bcc888801ccef5b,
        0x48e2547e28bcf7b5526b81f0bf247fb67da3fa984417bdca54181608674c31a,
        0x5a4020b2946c603ddeeb2e5e6b28512b02310f8db5551d04d2aab336ae7a844,
        0x4f3eac2c392df13a90cebf9a5a207ac96ace33c9dcbcf71d09b9437e1f6461d,
        0x139fa0b1c183e61aadc1f7ce7b2911d035eb5a4aa2d447496f70fa3877f0d0e,
        0x6552d5f968e555422e94f2b9051f62313fe96575ef6eecb2db687954a71cc16,
        0x1f6281a5e3842b56b4e5a47ea99ae984e9f98abae42933da46bceb6bd8049df,
        0x5326511a00a6e4d31f55f3dc10519b1069a0eda9cab84206971a23f3b932c53,
        0x66400b64e62753808a1c487921ca562d250bd183b35aba0023f5685d2360d45,
        0x25cb2ef58e4f1c01eee44734c31639a2fe1ca13d669772168535159a3d64183,
        0x3a82a4279b522bda33a325a1226d81735f878023a0c23d2269d071e34a88033,
        0x11a490bedbaea2a500c8fe664ed1575324a56cbf48e10bb313df116c1580125,
        0x1198db73a4e0bcb8ddecc6471eaf20dc83be85996327d95267c3390587fa0c3,
        0x454d2930a07d26e2ea27e98857b90791b48dbefc87d74fcf1c6a668988d110d,
        0x4c2056ee181215be8ed71f4ebd63f04d968fa278d6826beba7a234869329d06,
        0x699b023ca306f0ed69e8281e92d9476d47e0911ff662ff0cf6796f9ee4ea7b3,
        0x522c5d84499a6e2e01a5141e28ffa4aae6b189e2e95b8dbe18272d59adca3ba,
        0x380db44face038aa7fbac834884d461e5508a8c0c719b894f0a5e72d99186f6,
        0x10518542e630b80b9be5612bebe007ad11f128417926a4efc1effe7d312c51,
        0x3a4dd99b33e2698fcbcb74d6e6c10f0436ae140779226bc70d417e48ebaea07,
        0x3c527347e086c20170b4e2304c8496d11152c1bc779996f8d189b66c04ab3c,
        0x1c126442609213f09f02586be895a0d7ed637fc8b8b32d9e1c95539f000b6a3,
        0x5444b12c2b5f8ec4de603cc54867b5700aed295bd9c75e422653fb4be7351e0,
        0x1711234d78fb8972eeb37135a744f346bd68b8afe9f8ee3c3fe9eb5a3bfb6d4,
        0x7b34b88256560a79491e6e2803b11f455156c2c8c9805bbf2d14c058c3fc95d,
        0x4f30bdf933c9f1ddcdc3194810943bbab59410ff479a9e9b8c9e55292f36af9,
        0x2549d00fa1a3218e0039e7da288933b03a12c92c076a6818c75623d4db037d4,
        0x1add9b56a8e45a8ada4887b73273cadffa6f56d5a68c5c987b8d7141956b858,
        0x616b51ff992227d0c464f3ba551b8666cf0d623cf86144d7bf90a3d3d131af8,
        0x4f3e5748176ae8a91bee258b5352b582840167d247d948c3c543ce2972384f,
        0x6631b49cb9446508463af520df84e6fee6dd72a6542471bd99bf2b6f7c64a75,
        0x2753fe5557d20c920d62d19d588eff196cb743220d0c7616fe9828a8d861b9a,
        0x69c8d234f650c350c08aa33278b4316799bfbb3e7927a6d97ca20e2fffb8f41,
        0x96d05aee01b30ee8076f3e67deca9a6b018270fc4926e67a19ae722ced67c9,
        0x1e095cea34b71d50795cd5c6c48ef5510c83cc9ce4753c1f2097e031dc74857,
        0x771685430b61e2e72a4b7b495bee7ca3d67a858b5ecb3f730d1cadb03ab860,
        0x535a4bab5815ce8b1b9e0a61eb28bd47734c62fc794b50052629ceabb36ed97,
        0x4c251275a6258c8806b7964dc1e77b3252aff4deb179a78da991a4c551d4208,
        0x2f8e4c20ede197752441a6dbca523b16bc5e031e015fee295a4d9797973c70b,
        0x731a5cee2881a8489ce53e2b7911af42477d22d8ae08cbaf0ca65948c8e3343,
        0x3bd2378758a7b93e426cf22ce2b2eec1d5017999cafcb803fc87d236bfca438,
        0x6621ce76e491e02e1e0a748f3770744d8bb4f004cf757a133ec3cb3d7bd3a3f,
        0x7b814d80d6fe0fceffe794df3653a7eebbbb9b124f094ddfd880382333fee96,
        0x76f72232856031a578b2930be3aa7f000caaa0577b88f6da14f8d803b014ce,
        0xa787e0911e7f1deb9e5ddcb25b7d870ae307fb46a148f6b80b2181e2d8fbd4,
        0x2f8ef1e3e02a79fca28d24d596902e104326ff3ac885d8108ee7ab43bba5b9,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32live0_valid() {
    let mut a = shake32live0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x2edf8fce116f722239c92db6136d12f65baf296419df518da2d5386d6734fb7, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0x72a8313c0662e9d59f8842494eb4ed1cb1459ff8273598f6141bbfa3336ad34 + 0,
        s,
        1,
    );
}
fn shake32live1_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x61a8ea55ce99fabce0c131d3bfe3671e, 0x76f9592f83565b79a22e6058c498c1ca,
        0x24282d0fe34b7f49a922f2eb68617af7,
        0x1c5aea885e81804122f284d216d6872a320042222bf3ce2b751a4271c306942,
        0x4b4a174bc7830909d6156e437622fcf08537f824ff52a708269a52659a003c9,
        0xebdb16f6472ccfb37dd45cce24d478b4e625725e286352b23271e4bba37f72,
        0x52c010ac2bc90326a1f37f7b68231a3784af1da584cc2ec73efa15e2502a57e,
        0x4e5bbde43e9ebbcd4e4291035e0d65a89c28826eaa80ab55e4cd2cd573e71a4,
        0x2ed66413060cd3958e5438f38425d0c4351956d317a4e9a2d2d552faa57415,
        0xb37bd43194e018bae3b33bfd6537b80a304cbd86e77268da71be1f9cbad85,
        0x166c2a3ce3a3ddbf187db2c45891463e5ee867c418230c51ef3db9685e80c61,
        0x1699ae502f37b3ea763faff92d1d94bbf39fae6df0e23d7e8d2c5f92a93eb26,
        0x766e911257f54a5d440bef4b6e7fca27e4bae074e50f039fd0c6b2e17c9bb6c,
        0x3c9060ba03ca2e8cecc1169ca1cca1fa2a71e84e92edea23de2a925fb9b7921,
        0x62496636236c24dcca4d875195a5b48cae382e78220d1fb19bf6c198b8788a9,
        0x45136a3be7d1afc92fd79e2778cf08c71edb3f55c7b93c6d24cff915faba540,
        0x51a9ce75e75ec597b728f6a40d59ddc1eef14e44c18ef2ebb3fe29fe75e6e13,
        0x550556eb1b19ef1a7031553de24c7656592341f042f74e946c55d3e1de345d2,
        0x3670cb12c2fdc72bc1fa0ff4ec477a32152f86aab312c73892874c7375d67ad,
        0x99f80807f95882f559148b0dd4fe41657c3980fe73d5b82acf4a2d3036d49f,
        0x17df794461791751cc97809efe560e7e2790db969f8242cf00bd6943a0c9217,
        0x342a137afb132b0a3fd9b9f9c50f0bca71654b87148867a6d50e78d705c0a2d,
        0x338dbee087be0a912c262772f3d91eb73f1fcbd57ec10737831896d84e2399f,
        0x7dccbbe9f66d5c6a52084e7bc4a4d16da5d1a8457bd57c2cb9fcc086fecd1bf,
        0x5de5a4eba44ee858d71b5841a8bafd975fb1563d1ca7ed8ed1e7a49eb8dcf25,
        0x33c072f3e70af15475fcc318a3a4fd1f2e818d5302e64b8ad0dde4652413b09,
        0x6d0ce4fa2424c3337130117c6df9194aa8ae9cdebc62b5762454c9ab27a2a9f,
        0x1adc73fac99ba87c8a1fa90e065c6a598054c89538acf3d3ec47ba95d5acd49,
        0x776512e8fbfdf3db66b222d7122ac95742eff9e3058c636fb476cf0a1f1b1e0,
        0x43fa4eae7ac809262e6ba3f833da2214aca19d42c39f4239740af93d3c933c7,
        0x4097cadfac4a12ecee2be42764c18e2beb81dca39782e80213251d4b28b850c,
        0x63ee5173071fa500e4fa70c3e1cbd99a146b7408d5ad78e5e302cee8190ce4b,
        0x488b59f91152ba2bb75ba299902601d217003f81682f63f02ca8501b5844d17,
        0x70bd9f08345534a686397c162a49a67a3adf8aa08b942f04cf819fcb8511256,
        0x22ec7e8a6f58d5119819fec36421edb67329b5661af52eec3a6c5a3c700fcf0,
        0x4dc099275981aad9bf454f24a1cbee227d6f20d53b129c4445baf71e5cb5bd1,
        0x2a9e1d03c60575ec058bab552d48ead4d1f53c90953396b0c2735a60b96c795,
        0x53621006d04e30221f6ceb0136dc740a3a4ba1f6e8185c0dadc4817876704da,
        0x57bc6f5e88b2cad7d18d8840244d9384ed59684c2da9077da06e16cf4ebb901,
        0x739c079d1da33dd4c12cfef7bb9cc746982003f355887493df6094f4d1a8066,
        0x65ad0a53f1d8ff693bdefe762cc2cc5fb2dd9c82f139c0b8ba329b600a2e680,
        0x70fbed94a14b4a0d4cdaacee1b150ae2de717d194ab8cd7cd26aaef5cb5093d,
        0x539a82c1420930074bb5390f242335585228256b22e9dba0552ec9046032ef,
        0x4dbae7f8ffdab642329e3af9f58ef42090439304dff57bad00be95311b153ce,
        0x1228a60dc9f57a5fd84091cade1edf5123a4bf00ef2187495331d34d8b6c808,
        0x11bdb419c9bd40676b1d894305e41617be85f6d2b683865ce7845d6866f9b45,
        0x67c610206d6b981a0afad5131187594d224417df9e4575aa2d7d9e3b65b59f1,
        0x70b7e57f98fb736dc0f469d211678bf7d50c56c4c087a5a7fbb1406a0f446c2,
        0x4fbe9e707ee3ab78883629008d1e73bef495b48af7507f8fd1831b5d3695782,
        0xdd57158732d212ba633a028f8b4858f4b5e6419aee38b6ca6f3fa34639e083,
        0x602f7c40ecf6b45705f7c677386bf82daaa08b72fca96495b3d998e4be14d43,
        0x393981954d70d90f2b38eaa794072396d96553b20400bc61828556b2b22283e,
        0x395a71b98cec0a23cd281da6ba0c1bbee9f13d7568a1e60279dd1dd203f4dd1,
        0x524a3876fc53d7c44cb28056d3c1e7f799f4ddcca29c968c081f0db120f8548,
        0x7c8855a87e426822857a89ce2b839b4c271c097806451b290fb87fc66141349,
        0x5bd394acb71deb429a2b665b7f02967b3cca2a5e82068ae6c28a1b6ee764214,
        0x19fa453534f1f6b394139003c1fe173d1924f54e67a4ab34f53555e3c6edc0a,
        0x49bf729814433a5295aae9f6d1ca228a8da10d5395e308c9cfc8a77cd2a5e0e,
        0x5d83c8470ca4fa090e39cebe7e9cef3c77b56172ca3b8e9c78245b7eadb6890,
        0x1b1c28457bca778635a15da6cbd8863477b2d39dfdb3fc16d693afc4ed3ba0e,
        0x46b00bfc8f371aaf0f3ceea6f4fc14743af606c8416d70f89b3ad733ec2d2f6,
        0x65cc92b9fcdfee4b671d754a59c6ce2234a2d5756d5867c90befee29c9b594a,
        0x3291091d9d603fbe96680621060b79b659fb75c0e012a34a7c3961b98603dd,
        0x4eb893bc7a8f83e5e63540684f85edf7bac022113b9a890c9d5b100d43fc507,
        0x2333eccb77698efc355a37251dcd89e936125ad24cd8592a13233dc15c79d32,
        0x37a5fcdabe46f414af6f0e2459be155896736faac48fac0ce2dd99c8eeb31c1,
        0x774e2bb5c829c4133827769a7c393f030dfa40eb9465e3fa131971e702d7875,
        0x1c32ec8add8d124dfe538a5c7fec6ab362bc423b2a33221b767fc92d1af0ae2,
        0x1628deb6b48a9e31f90f2aa4c05c5311111f475021a2be58efd1a716fcdae08,
        0x177046eab3cd9251b268f25234a826fd8f56fbea317fe1a8745294c1d999e16,
        0x1534ed3cd8cf93cde8f09c68aa4f58b146b949f07088f7a8f91a0f87bcf1941,
        0x6e74736ada65707c17f3c043ee83de4d5e2cbf73b081d6ef542875db022b5e4,
        0x4394549e835614e516b2141a06a1f64f40db4c3624f920e2896258383da34,
        0x613692a356225617e7208128dc59ba112b338e8a824e9fbf05dc3db44cca323,
        0x2706626cfe9f063d1ba4c65d2e100f96f370912e5ae09182a7068b706fd96cc,
        0x2518fae0bfca373f2e2d681ca2ba0a828b2f784da117530899530a30a5a400a,
        0x179dbc7600fe87aed4e1d64a6709c168f4a3d654b0c53e2c9b8d84c7726ae1d,
        0x7c8762e95f8732b14dc73c48a2ce88ed0650cc1cc79a0c587d163547653fa9e,
        0x62afbc87718e8051184589219a5eb26b82e49446990b266ccd0d089dad27a85,
        0x537970e049186a83ebe8dfadc0b13a4b013853b965cecf688a7ec22b47f2f7,
        0x390932ce58a603d868b7c3fcac41883292f82a8af7075c999b94de52420a51,
        0x5944470d1d97f8b684d1c8ae3b1fea7e4521a6627159bb31f296d88fc75d717,
        0x6531aaff43173e4a34e8a9ecd5304f6d393b6045d4e5b2ed18badf8748465dc,
        0x6af8546e6f0e82a8b7983e80eff3e91c1abb35f31ac008487723168a051545,
        0x74cc5d5843ea48601c1ed43030cd074c578d54eea2dd27cd03f4c652d747c03,
        0xf7ebce73f8f1ed2393c8782590c71878aa04032cc351980569b906b2178edb,
        0x227d743ee6ce2e5582f72e1894bb4c078cd72fc0803a04518e3aeb36a692a6a,
        0x138654fecaa69bf5cd586b2b4b40621b1944991984010045e9a663f6901f2f3,
        0x504406b3c458bfc185771602ef7fc90ff9775bec259d94880fed604b758305e,
        0x4c19a41c55f9e1cc77172bc2b0360d35a4519acab550329d29873ff8d3a9573,
        0x79ac8569cbf23b89dd2c63296c8633545cdc57287a2eb5eac562c210e3ca3a2,
        0x19ac3ca2e0236a6d21b046272f5089880256ba6e34309e3cb7e1a4a8a218194,
        0x1eea2b32feb5aa813f9de4f03ea2f4a73ce4fd035919b273054ff7b1ac21d54,
        0x7dfd821056c1d372bfd519444147377bde439953f81719f38689be90f7d6f1b,
        0x4c6e5ca6703176ebfaaf4ee4c4377f83641ce4ee3bc490babfb6bcdb49ae6d0,
        0x6b2cda810a3154e0d6575627f0c029ce8fa2ffc9c1ed624d739f46bce1a1c8f,
        0x1f33fe9ac7ccf4413984f0c440beb0ee03eb2e5b1d5ec992a63cac9faf10ea5,
        0x51d8b4c6c99687da32804d062a4cfdd3eb800fac20f19e59c19d7d7b6edccb4,
        0x706de878a0e4d8587a879741c6e3d81f81c0f1a33fcc11cbad00c1efdd6b78d,
        0x31b5b42d50116dd7e3d9e885b231fe41a42d0575c5648869fe7525f6b1d4d4e,
        0x6167d461814354ec00ddd691f0c5ab669b8cf86125e5799906c7d12cf10e941,
        0x6633b542d75de46b371392ced4df2a446acae8ab138415fce5be3b2ed6b6291,
        0x7fc5c8c3ca58053235a16ac5e1a7874d988c9f63c57c22a9f49c256bd334c99,
        0x36746178311a0ba5535dc548a559e6873e57f0fbe27f8af4ebb551ba68b9df,
        0x7371ba6f3c4e31f006281b390ea7ccb317d8a10aea61c554d3c33554901a455,
        0x4682001802dc6aa51b162b494a5be34da56bd04c0f2d6d3dbb0ed08d2982054,
        0x36306564182036a5e539ef0d9a23287ba6767fca1f202d19efd95d6259e596e,
        0x1cb424c08fe15a453765a24201136082449731dd996103332e446f8a7fb7a11,
        0x57640efb2ad0278d90351501aea0ce068a8348a0f405fbd6ef0985ecaf3c840,
        0x306fb8686ae80df32923d64b9f97afd95ac011c9adaf6c10f7c3dff352ccb3,
        0x726b7ea7d5fe66d025469e3700af67e1bf543a9cb10d08a05a33c85e722c393,
        0x497768f9830ad8ea60788b4be3a938c2b18021893193c34bfe598404e64d39,
        0x21cce42b2b269fbe0dc9874952b028fbf40aef6f1b1648d7310d3911aa53689,
        0x33a13dd776e4f203ff3fbb0fc9aa2cecf4de607761478659b8b0f526f04956d,
        0x45299c2704a78024647b885b0edbf60911eef3873bf763ee4914bf8b58dc118,
        0x664181b71e27469a33955809969ac4b36a998e88fe38ded277efa9ea1221415,
        0x6acb11a5b8ef8da95ec93a1ca1849eb7211a49307cdeb0f7db67729b6e4487,
        0x655ec15a11659d160f4667b479ce3446a3c5a4a605291fd5a1d0d8e77158fa6,
        0x5c3ccfb922b89ffda8e71acaf83f6982d2784a6ea186a25ffd0d582ee631811,
        0x6c61513b9f577669b59e978819cd1c2a91856b6932df9464f5653369e0966b9,
        0x58bc636fea36d46bb9f7273ea2ad5c1996ed21446fcc810b09b1bef44f1c229,
        0x4ede58048282211ab5034ecf251589c37d517b617f923c70e87a2e47a2d9240,
        0x21ab5ebf685ff63cd2cfb7234938b06a5b0d2e2e31b0b140be9ef6e73292203,
        0x5f731d96d8204aa6cea7b3f3d2c48f15f116379ea446c0a443f4ce35db41890,
        0x5a8712859972e25bfd3686183f4c20fa163daea0d66c98a94ee03588a8d013c,
        0x2e83e83de025fe73a8da791d3612f13b0adc7afe997676da4bc542903731e36,
        0xdac94dbb092262a5b39c9b067ba50864c3eb97045b048734b1e9ba13467c5a,
        0x7c1501b412f578eb45f2624b3efbe9f61a85ae71c481aa9e4743bbad4cc8134,
        0x7b7a2103d8d5389d54895f5fd06dfc7948dbba7ab998f425d2b409fb60c7312,
        0x480d5f4b919cfd62a6807544515116d638c788522a12749133151abf53e777e,
        0x6fb87a29aa459c545b8016e3ce17dccfa82185c344be820c9e9003502df6f51,
        0x1044bbde628ba3d04a00cd6cd1708d42b34d4f80b48fe25cf6db02698f7073,
        0x39d51daab4a84746e4b820b75efeb139b5f163df50ad56244f4e56502b93868,
        0xee2ea4e90db074c92c838c3eda58e54f1d39def55825a3c70e65cf2477445,
        0x4cefe9275ce271f1e9af998313425619dd569311d8cd5b08b1d22cdb1f75d47,
        0x126b97d985d29738339abac96d01ee1f9511c77c6af73be5a4ac372e2b025f,
        0x233e28114377cf25a69c547bbf14eec36c710a998b6af8c9c6f765e834a8459,
        0x6fc078d6cab88df87d0ee7530375db32aec22dc444102eb4552077bd2f067ed,
        0x1e095cea34b71d50795cd5c6c48ef5510c83cc9ce4753c1f2097e031dc74857,
        0x771685430b61e2e72a4b7b495bee7ca3d67a858b5ecb3f730d1cadb03ab860,
        0x535a4bab5815ce8b1b9e0a61eb28bd47734c62fc794b50052629ceabb36ed97,
        0x4c251275a6258c8806b7964dc1e77b3252aff4deb179a78da991a4c551d4208,
        0x2f8e4c20ede197752441a6dbca523b16bc5e031e015fee295a4d9797973c70b,
        0x731a5cee2881a8489ce53e2b7911af42477d22d8ae08cbaf0ca65948c8e3343,
        0x3bd2378758a7b93e426cf22ce2b2eec1d5017999cafcb803fc87d236bfca438,
        0x6621ce76e491e02e1e0a748f3770744d8bb4f004cf757a133ec3cb3d7bd3a3f,
        0x7b814d80d6fe0fceffe794df3653a7eebbbb9b124f094ddfd880382333fee96,
        0x4be3d2fdb24e710f4469a7f59027201ee20ed05b141b95caee45bdaf05595,
        0xad3bc7cf57c6a29d67499a22cb0a510a3c108880a2e1b99501999231f7d04d,
        0x2f8ef1e3e02daf4a214f05fbbb9c921015ff82f64bfd51c406bd68da198e8e,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32live1_valid() {
    let mut a = shake32live1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x2edf8fce116f722239c92db6136d12f65baf296419df518da2d5386d6734fb7, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0xdd04767cdec88c8a09d49294f7d83d2ddcbcc7b7a2e7ba2811aa54c2cbd8ac + 0,
        s,
        1,
    );
}
fn shake32live2_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x61a8ea55ce99fabce0c131d3bfe3671e, 0x76f9592f83565b79a22e6058c498c1ca,
        0x24282d0fe34b7f49a922f2eb68617af7,
        0x592c9d01caeae79dbae134cdcb0184ba9247856d9148c54ff462b9a5c673b5,
        0x16f5f4c13ba50dd96a660d929b5be8b16f84657e074f63fc0e97c9807b9b4ce,
        0x1992f659267c1b9683553428e7545970d545321ae3ed4303a9556130ddcf51f,
        0x3fb69f9e74f2bacbf207409ca3dec8e2d0219f966a120a9d636b3d8705f4067,
        0x4485d2d7bf3e7b6edc0c49a4dfeb36e20c32d1d723144bb39d64708bec3dfdf,
        0x5807f92ec1fa2317171d790d0ec90c1b43a205bfeff9b517b9a3d4d5381dec9,
        0x5bc5acf45ff49a69df471afd73e268a97e84937da62449ccfae943119a16667,
        0x41ecbaad9262d9e4f95052830a1aa3a380e2a2daee54da93fe28814d04f9764,
        0x158ab06416115319b7f86ce32b8b91f2f38bf928477e67ae211c213c6189ac9,
        0x778a31bbb454225f1fddc129fcb9b0cc1d3224dc11d1e12398f154183613d91,
        0x52c6f6e87bbee766bdc458c4d401469dda039b0ced545914119aaa67035be61,
        0x41d82ae7c3541f80337abf4eff2a3e640e91f119263e7084b5b33e049217b1b,
        0x3558613cbf907a8adf99f164481eae2227fb411852627e34588dbc2ef48072b,
        0xb67f8f3e2cb6f7aef2dd746895c498c0d351802a1cb89c6e50bc6bc4b5a715,
        0x1f8267af7075d031383fc6ce031607d29b11a3b408f80476d63ccaeafcb32e9,
        0x20cb9864d7e86c34b69cd813c319deba144fc523bdb2897a05f58493df44887,
        0x3139adae924d461d4df19ab1c3abfaf25d86f9efa20bbee828fb9f54c9f6c1e,
        0x395464c551e0e86881d7ddbaa2197200dab0b0876b7e3f5f0d79ba3259f57d1,
        0x2651aa2c60ba774b3a966260d921513807574244230e3e075806a140b44033,
        0x547b60db0ef62c482aa3e63e3d888a53d5d110532a9aec5e6cd2c8aa8d9f81f,
        0x2f99b00adbd28395736baf563bd4d5e5e162340e93f47009c395455412e8b78,
        0x3a90faecaaea2966c4ef708269edcaeea04c554d942e75e691e3bdd3f30d925,
        0x24a8d51fd8857438630e957a86e01752079a828772d8bbf55e651795444c44,
        0x4b984f96792f655cb907ba2c96a525f01464e59118a8e7fae2190913c7a7c4e,
        0x2697943ebfb9aeff86eda647fef431b0a4fb424d0b8c91fe3c2a217816a8ee3,
        0x3556fb03c8c077b40ad60db4af8b7a44256f85808d98fc16eaf3e7f030de54d,
        0xb128002a12d8ba98475a12bc19b3123becc65ae5cb622e96750e0f73a83912,
        0x4d537e59cc38d6090bcb0c127ffd708e8ee038da03df350a77a1041195b48dc,
        0x2e78a89ca32bcd75f68525ae757875126afcb40f2fcd8b325d344c9ffc3e82f,
        0x2438aa99f8104ecd95ba9ebcff1353e6cf8eaf38b82c10caf1a063d1d5c81d5,
        0x5c33aab91dfe84328deb2706162d0e705ed3514f587c155cd287c919f15d22f,
        0x79e4ced53529fb445295394727fa88c7d744649a6b73086a77e9f18a8e5d57b,
        0x3acf7c263ca2a7e53f8553ac4cbac6ac8ef5a24aaefdc31ee18de9031815cce,
        0x683b58f98d5a616db36d628a3c1a884d51303c7a62141aa824417e45041996a,
        0x2e41baf6f7fec93812a758ff20649d956e5a7ca10d27e42ab4368c324909411,
        0x67f8d9ae2b821e609f59574fe552f9a9b6a89f27bf421dde8e616427d1d8326,
        0x42ac18e390601639fbfba720b3b350e431c962b48dd8fd84e78537f16ef2dff,
        0x78a56bb52622a114b1bb8be1e5654a130a50349d04c8034742d522b33202130,
        0x39aff1a4ee92d0c784578ab4bf648b510a4e585abe603a6870ca3fdb5cc4c93,
        0x79197976a4bd3849496e9e85500a371da78456ceac0aa38484777ec995d8f62,
        0x72451617bd7104d50d9231de9d30b42b917746422a6df5bb761d1fd0b3ed3a3,
        0x252cd44a839cc7f3a0861e9ef34f02d5370d8228a5c592a510ffd77787c49a1,
        0x7a7c5f0f01f3cacdac8ad2be20823226825032feeae3ed6b6653d6e34911ae7,
        0x69103143fd68c40e56ed8d299fd449c0be8b685612067eb47157d0ec417b8fa,
        0x18be2b2f6301a402cee3cc90558bea190be5c519d2152bbe63d85ec1f25a6ed,
        0x42506d44b9c16d438dc49a370d4e731feeecad0f65b41bfa19e256a37a5396d,
        0x1c23b9ef9655c26ce872efa969729ba4e4a1c1eed4b0981200aaa0e3a25fb43,
        0x335a38a88b9933587d00bd236faf6c8524f99b278ae2ce4935490b3a77e0d8e,
        0x43a8678f256fd3e023bc9d4afd6763ecb593085a5b1238e4d1d14390095248b,
        0x17d5809ffd56ee297eb14b47cc4ecd4d62d73a5ff21360a0f71e1b7aab348e3,
        0x2b2a4523a4f593b963545036a5ec127ffabe6151a569bbd6d24db96a88e2698,
        0xb858f3c8bdf788600355cbd2d3e295f8d833ba071dadc26ac70787d5ca9b72,
        0x4280d219930104c1a997027920c80a2a51638cb298745cab15326ccd4cb98ff,
        0xe3bf21c489f36851f2c3c6c98364b0ecaecf2db122312bbffffa6bde8c6ae5,
        0x517f0e91b4fda9767dd3074f2642b8ff181fa58358265c14b7016cd55462bd7,
        0x233c587a036c91a8fdc4072c61926a994903ef44899c6273bdc9c3ae7fd0831,
        0x42c6d5bf1aa7c0405012e451349d083114083189e05e8d113e7122df9db62dd,
        0x4839596bd992cafa153e0470944cac4c53a8e007c102faec4315b0e40bf77d4,
        0x47f17ba0694b7856417b99f2c9aa582ce0fe995635e5832a279932eabfbe895,
        0x6be90fe4b905ddcc01c825a26868a695e480be15d394c36bb51632509333562,
        0xa1bcb9318c34bd0ac138896f4e5a32a7e21961eb97248ed849c2e1c559173e,
        0x33696b8fa93dd67bcc7b396e5c0ce204cf4450046f82efb82647f11ccaae461,
        0x566f5a4e8a78d3928c5871d9b426e93c1ae419f7791e2cf131f6f034459189e,
        0x5376a94e9091c1d18517c781063e27cd6f1c492588fbb79e5648ac7a69981ef,
        0x85f6e6b5f2db0db194c7ac0ccd744fa35a72a6c32c3759d178fb7fab9e675c,
        0x36799eeadd6eae72857ba0daa7c6b645414cb4d088d58d59db0b0dc27c98846,
        0x3ec791fa2b79dcd94014dd6cc9f4514da99ee4f0e629206f23dc929c487db27,
        0x565c234c2ddbe616533419367bfc87c521b9f247843896a2302677976ef11f1,
        0x375ead145f6d29f4ee45ac45e338349f847a4cbcadae3c3b8f8739f1b3b75bd,
        0x3697b0acfb9667a55b9d101d84ac41ead8f685c81e948049beb2965cadeb6e7,
        0x690b7f006a9a75f237fad3ddd4e3556c58a92365ff4a6a87cbad85ac8c2a5cc,
        0x6153e46f86ef3f05bb76513f5c08ddb29e4767d4ef28d0658d87b1d276db492,
        0x592944fd5e2ae15ae7ad0eaeff0d4cf3fa68e7165c9043e3d7d5e587dffec81,
        0x53c285c1111a05ca525ac251df2f368bf2ed36da179d2b09e4611af590d5a6c,
        0x14e90bd76dbc73ad3931e01cfd01838c093688bf1571fcee75c86defefe7371,
        0x3fe6bc1ed5ed64b6ae6472855eeb991ca7b3ea6c3b4c271bcb3e0684fc0b882,
        0x1697d44399bd4794d03277664fc2fb6b9803b0716e1c3a973fb3054a29e95e,
        0x1acd760a66f2a13a5ae8e7471e3a2b42330292cc432d0ed82efe197a3df7359,
        0x1c3bcde0c37cb243cb7f0397e59f063705c4075895292cbe4d122ddba92bd3c,
        0x72e67fa5d24f94e666576492f1e518490a0cb5761c0f6170fa02878d2506fb0,
        0x78b1d2f0fa0ecc0777f7b2f66fbad74d7e9a3186fb77a7d47144cc2f98e9377,
        0x3054aec97de37664093f0498954f365634e43432bf860beba64e2102825f764,
        0x6acd384e21c6b4e3bbf41674fe4b95edb05030aed49872652fcc52277ca2b13,
        0x2ab5b6558033f23d39081505d156b327020e02cd65d1de21f44fa7d0e99b072,
        0x3e9079405a81f1a453ab79048e877154813bf023d56e64fccccb4caabb8606a,
        0x2789326441b9e2fc4b77cbbc3d1fdc51e81c6788255c4ebe69665004d5dd771,
        0x692fd29ee15eb962c3bbc02e229304608252b6b35103fe089688ba712126a52,
        0x66d7c8043dda055cc1d2719487ec130afb9dda0fe322187a7e4cdb3203e4dc5,
        0x6e392c29dac05f7db8c01a21121cf66daf9db29c92408fca973f83fe42a7181,
        0x21829b003b9656474dca765c604f0b28cc611623f1b91441e66ac412ebc8de3,
        0x37d897e762dfbb3862cc830e66fafa875e87d87fc58acc31f4cd0c5c8c4d203,
        0x71468fbfeb4a0c33232daf39aae925b97aedaa692df4dd103fe05d0c225838c,
        0x45fa679fcbe34e467d6e4700d374154d774587aebf7cf5d5a054e9c1e77da47,
        0x7f96b917646a4eb08a8579eb7097148391127412fb4e1bd4e81877813e5aa01,
        0x1a32883084ca9782d1b51895db3588ce488ef18211ebe764291646523e36384,
        0xd4a657982ac8c8fe15e93c2747d291e5ed021003a33fa5d24c4a9643a324b4,
        0x529c16a3af70aa560cf766c57ca345b63c55cec8b44739f103aab37591a2e23,
        0x1fc1781573756c17fa0f5523570c3cb18087341646a87004870db3c4192166d,
        0x1ddde344cedd7da00918c88616e7a05f7be18e7970194d9fb8fa84a3fdaae5a,
        0x1bfd10381346265b9d350d0e22b327753bc9617b33b5bd1e99b1dc34d3eed09,
        0xd4dfd037e19870b2d12c7bb393f9b7b98cbdd24a4836b4e962cda7aeda824b,
        0x85100cd78b35b4c91ad65872e736d4aeb7af126df883d2867fb2c7917399ac,
        0x5fba67a1dbee0d6a13a76755f8bf1958ada52ed4a41611ed29dde75d402af80,
        0x5860c56b52125d384b5464aaf201ad5d9fb3a5648890d7e43fc4959e76af143,
        0x658d2105d1137ea5bb6bb1d31cf896604656bd707b00d2b61afe92085c22d55,
        0x16b52316ed325d357f0f6631652e06f0c2abba232f0eface4b324036bd02c49,
        0x3381adf176ba156bc003741f14b12029929fbf1154b851c3a99b2032606235c,
        0x664ddeeb85e10f1c090e05194d4b6a982b9f74d30446324c459e1081e06b90f,
        0x77d0dfcec3a8a9b673c3fb2fc097474948f7532e8d7fcf757a1e2255e75c6ff,
        0xc506723b186aed868da7a0c5adff3df05076aaf4e044c3da847f10b83720b2,
        0x652cd2fe650a1d8b1b95f8bdf376faec80cb67a411d1615d5f66d9224916dc0,
        0x2b51d5cbeed6ceb432163cd3bb4226c3fb6461ea9ef55efeda5123fd37833c7,
        0x38ea7e38270082055b011ee02b55662001dd53f03d2169e8ccf22f3e3f4f58e,
        0x23104f485586560a80517060950d05aa010f5af663b6feb058dfac1d7335421,
        0x4eaa3c45742dd0e540093547d9052548d148dc92554ed1f93815fae2dc2b87e,
        0x263271df292a4d3d7d411f6c3673dbf6a73eb829793aea8168d4cd90598108f,
        0x4d9363a1756979d65111739f1126d27b7b1a861626f5ba51b887b3199903199,
        0x2dfade317ab34336b65abbdae7f6375d72e158e67712dc0f180c598d45ed9ef,
        0x47487c8d207e26c3c8eb5d81d44f38df517e51c797181cb246472510791626f,
        0x7dcc269ed388b59b1d10dcb59d17805b4ed50b3fb60a0acd998366027569a7f,
        0x7870e7f9256ef53d01f255640a538f03a6a0acf6e4853beeff145097e5ef216,
        0xbb77d46ed48c04ab51bfa483d82664eb1340c5191e096a148d4196aa16645d,
        0x66e7357b6b3df9b8469084ee24af18957a9e22d6a957f68c753bad57be6cb11,
        0x5af840b1178f9e4249d122cf842294a21c852a9e8dab01342625bd15aed012b,
        0x57e5b4c8cf0c3bc7cfb77667fe5b87ea4b02396c310d694348091ce6a362d6c,
        0x275130ed2b16e363a7746f1dba1a69c1326eabfe4a63ecd8028f912c2994258,
        0x569775580b90776467ac6aefd773fdfbeb2da021120584df6e8025c940d8bf8,
        0x577350921854aae2e1cb9c00d0dea9dcc7b5aba6c231ef3533fd502b2d695f5,
        0x3316ef72cc634398a1a166772a85b11e1c754b641a9ca8e1ea3e646e5078072,
        0x5377b23f637ded0ae9ba9aa5eea0d1cbb77ff73c30f85e7e297bde6b22be35c,
        0x1603cd92a1b3f034435ffce77163da2020588f477129c1d51d42c6074c71a9e,
        0x4b73595ceff6fe151b0a26acd86e886bc7b7c8861587516cb2c8dcacae4caf1,
        0x3ae50dcc648b736ab5671023773e753000eb6389a4a0a4d405d36064abe80f5,
        0x449de8248a570e1eb25fc5681036b069add80d215418213e167779c67728561,
        0x6201861e3101405562fff49a3db02f82a0b2d896fa22d30507788a69600aba,
        0x5b6ba0eb7d7e6cac23c7e31a84ba41cfa26f05e1db035c0dcb17254e6bcbafd,
        0x771685430b61e2e72a4b7b495bee7ca3d67a858b5ecb3f730d1cadb03ab860,
        0x535a4bab5815ce8b1b9e0a61eb28bd47734c62fc794b50052629ceabb36ed97,
        0x4c251275a6258c8806b7964dc1e77b3252aff4deb179a78da991a4c551d4208,
        0x2f8e4c20ede197752441a6dbca523b16bc5e031e015fee295a4d9797973c70b,
        0x731a5cee2881a8489ce53e2b7911af42477d22d8ae08cbaf0ca65948c8e3343,
        0x3bd2378758a7b93e426cf22ce2b2eec1d5017999cafcb803fc87d236bfca438,
        0x6621ce76e491e02e1e0a748f3770744d8bb4f004cf757a133ec3cb3d7bd3a3f,
        0x7b814d80d6fe0fceffe794df3653a7eebbbb9b124f094ddfd880382333fee96,
        0xc9b90942952ce920ee17eaaea19ca1028dfc790e34852fabc97e587fd52b1b,
        0xd7e387d3dee614cef04478a45505510a92df090e6c440b14d65636ee210dea,
        0x2f8ef1e3e0fc2e0ee77e026cad7a041082aad9c31fce1ba73497af9183ca94,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32live2_valid() {
    let mut a = shake32live2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x2edf8fce116f722239c92db6136d12f65baf296419df518da2d5386d6734fb7, 'owner mismatch',
    );
    check(
        "CompactShake32",
        k + 0,
        0x1a4c0eb926df1500d29ba5a7ede62808daabca69db52310f07770a4bd3816df + 0,
        s,
        1,
    );
}
fn shake32stress_base() -> Array<felt252> {
    array![
        0x10, 0xa, 0x3a2d3bb7de65b80e1f44038874daa34c, 0x31e06c7daa77d112275989d6e2961b6d,
        0x55938608541e05c7693178e9d697972c,
        0x4ac970c3494bf9cdac6441fa1de345c9da8e19188f74ee5b9e7cdaa0c4f6b43,
        0x2d6b1468893c0568280b8f892f9dd859d79af6908dceb959eafddb3411caaaf,
        0x6be285c926ea0bb1d66e86ece21fd1aceb75d759ff0e97b7841671848a4504e,
        0x10ad3c5b344dc3f5a497560f9942622c5c4c8b27b52017ed1aa89b1c39f97fc,
        0x4ce43ad18a8eed7f1a0ee41439e0d1f50de8b17c087aa843a972a4cf807f724,
        0x369986efd6b323a25661efcaa4cefb307d79af338cb94bb5f3d99b1d5a7d14a,
        0x287a8b682a6379fdb85ac06a86bcfc9297cd72a89b9052d85aa5169dedbe8a,
        0x40f3e494ce2a9aa74745d6627845072151b5ae3a9bd532080abffe108445e49,
        0x215e8ad5ae71c46304df83584e1d9cdfd4dfad551d02447a662822d478a0a23,
        0x4d88828b8eb5b329885401b61e9fed9928ead6409911228d97b15022df6e6c0,
        0x55327bb6a47d3442d03f10af62febd99b18c6f8af4dd9faa4cc26e70fac0757,
        0xab35489c08aaedeea3ecf0647e4552cca454167c7e0482b41c38faf1066d99,
        0x31d21059971d61c3d0d7a0a0bebd7e7dcc817e4c919cb73341d73a8e6153f18,
        0x58d8f07671716d26e78e3f9e095697d1071920c0f5afea13d2f3e3e68cb22e4,
        0x4bd2922ae59b7075f86b13fe8bc9e66bbb0135fc928a398cce69646b0b9b9bd,
        0x48614ccdc34d548deeafa79cca8e96f8fd27893604d6015330c5f07ccda968e,
        0x3d463e4b48e777087caf28a037ebfc5127e12cfc7dab92f0ccb39b01edbac28,
        0x172772edce3ebf15bfffd7f9d5a105f81492b7bb5a55b70ae6d7e26cd9c5704,
        0x48acec1e2eea82f7bca2d01575a6c7a8745c073285c0066185d2675b8827070,
        0x48ab291c4bb11ad622a031a92f55f1f056f7f8f9291fa916f907f4e4533031f,
        0x37bc8fe35b9d4803aafc97f788e0cb3c27e9453ae6b03e6d230adfbdf2f9907,
        0x3337d22d0b88e26a8f48cdf79a27712ec6e5a55a8657f860f2eed27ee2d7cba,
        0x7eb69e0fba53efe27108659994d577033c01eb776824ec04efa2e650defd4bb,
        0xf80a0771c3dd356e02750d00131f1c7bfb81e008c3f4a2c8044678c6fbbb8a,
        0x5852044db9d77359b982e89873d5194660ec9b6e9e6a7e134bbe1b7e23d84b4,
        0x732b8c90647c518825aef55c9615e3c3fcf74f20a9c056022dd1f65e9fe98a8,
        0x508d4c5f6cf89c590831aca82d0b4d37039e9e594011df75fd8c0f0329b9766,
        0x3296ba224290d5c177153582d17a53eae71c66290de04a22d8b2d4d807ed2af,
        0x30f36eeacb2ffc54aa60b283cf9688228cffb784c41d416e0ff8ee09a315182,
        0x51b4eb10df52f4323acb53a59e68b6ce3f05e64ac0bdc0afb6d3c144027664e,
        0x6bfbe14a8d7186400b96b5c61ac500b7dbf7d8085242b9233f5da5d309ffa67,
        0x4621e32082b6d571c201fb162f77b47cda6c75858f36567748514e7bc810d3e,
        0x33b93b5e40b5b6c6642e78cfa0ba6c2ef077158b2c663614834a4a7245c36c2,
        0x440035838a418c93220ad7af8578f55364b43d6ac8e5d4dc342961f8b6a3988,
        0x75a445172984c076c0e95eebf600bb3854b0c4aaf8cc1581dea83fe0da2738,
        0x1090b8ab2b9e72bf0dbaa049cf88930ceee83732b97d08c0fb61ddba5b057da,
        0x229f9a3f5804ba9470b79109cec08a8aae6390bfa4a2e3bc3d1e66f6cc9e7e1,
        0x68c13578f5657c4d9ae761f6616921cb46f1a163fff9bfc7c79ec57abc2047,
        0x72717ce663897ca9b18f65840530f3c83b4b218465e0f3b2390c21421487850,
        0x2d374b6976df3723c2a5b8a61615218d6f1fbc2bb24ae8d4701e9a07f369a28,
        0x68b5b090a78de0425effea2ec74c18aa432006f2300293f362a3509230da1af,
        0x420acfd33efc93c34b42ce6cc04ba932951e73194081a636a0d7bcbf14e9a3f,
        0x5bdd2a986d240f84eed41c24231d33e01fad040610741ee992de289f697ff20,
        0x19f5397c613f330a2b9a9c7365acb82e95056907a35f9553f46ac27432d9149,
        0x54eec234e59f374db2ac036c9b8a7e734cfd6d2e5697d9b166dddb7eafb5354,
        0x3244db01df53c73dcd0297841f0d93c571579d8d2da927ae8c489fbd785dd7a,
        0x17bf78e3c54119c1b6a52d8f687ce451b1c752954595f6f2181ce4c0e9aa554,
        0x6e7eae3620dccb6d8d0363994d98f5befc6d6e7922dbf6c119f2263e98d1524,
        0x117b4746185860a64394f127158edcb96a077462439a5379697a9d1d4f52e48,
        0x44dc299b1594eb27b5f072200617eca89e77f1add995e4c56c428ee2d172e9f,
        0xb7e9e8cd438602fc7e7c745717bf9817c8842d124d8f02bd0505eee3102d97,
        0x6a537971f702af9dfe5b187fa56290df04f3226dd0b13dbcb78cf2fec6b0141,
        0x28a40b91414c634074944dfa2f06ac668bfa66c7f5a1ef18bded0e37296e834,
        0x1d2c424193ae66ce585413a89c591678d3b5164d6de8d047d6c0dbe1e420b4,
        0xe104bf2045cbe3b8ec88a0cbd139bb0671a5a036a726205185f3e800108457,
        0xe184220a2119b4f9b4dddf5f4459970c487debeb55ea254faa7a4aabbd642f,
        0x7186ac3aea79035ae1ae286ff66e882c8f75e79bbe3623c5fc912e3f6ae2a67,
        0x15196742603d6c77af18848f541950dddeb0bc878a0bf6f5b407294feab9baf,
        0x6dbe7cf68928ed7a8cf59efa8d0e71b36ffc94a33c319b667655dd8941581b0,
        0x3a0122181bbe17edf58efaf07bacc4cb252731c6f62ae3896c9f2118b8c909a,
        0x339df510841d7ae4b8bb31369f39839f4a2f41eb25bac149a54a40737bcded3,
        0x12caad2727d1b9b46420a17316ceee295a9713220d2362d8ac0e73c77a56844,
        0x17afa479cafa2e5f360f5884b446fe71975a5e85f30a7cb4c69417bb6757e6b,
        0x6b0cc591bc62c314502f2d507241525d2114ac868860cd47a9d24e789858009,
        0x4fa7a7e3b7302bfb58732692d2293f1c62c000a0d6f64ee8c837a3447b995d3,
        0x1a50873aefe705b1ea18c3eabf7431b55819821d00d36389e5be76111fe9ee6,
        0x2df7ea115a6d588e96ab8026eb7b1b40ef220993d215e091aaa6ed44a6e31e1,
        0xc1c07358f1d3beaffec35d0e7aa0219e81b2b8eb11fa0cffe7a25362cd0453,
        0x797b1da8b4e05478ef7f6e2ac8ee5e48ee032b7326fa433bed9cab1320b2767,
        0x7b2d6324b12937b0e840b0876b121c5e61ec66c93718799050442fc087fb9e6,
        0x10e74a40fa0f518c3c56bb25e5d2498cda03584cb56e2046753722fab929e59,
        0x69c9b5c805576fcb5446bcc66ac6df8b57fc2b3fec8fc39ff31b262463f8b5f,
        0x494705b627632ee9ba58ab3829cc602408a0a2cfa12d672873b2cefee58ec38,
        0x6a46a1f24d36f6e6f7ba354a63556be939b084801604127a0e23e1a2944a87,
        0x4fa0833345f4f62413b04ccc6ae049b8b198bf01edad3ee7015b2be917e6041,
        0x76ee3e02ddcd0de78bdfce1ab19206ffba687e76f7807330ba460bb0e71d30c,
        0x4caeca1dd7d043035ff7ca7c264cb04252a211db6510535cb15f65c3773b1b0,
        0x61c7a13b0e529880f5e0efc57f1ca086c0cf6d721c04b1be6332b0247b44c48,
        0x6b6fc06bb47646c7355c009a9e370e9eb6cfb1e9b6f4dcefcbcaea43cf14e7a,
        0x50d24ee5bc802e73677ecdb556f9f50c58f694c341dcff75f1cb99c75a6cede,
        0x136f5f9ee920c1c196811ed9f03357beba21a3d5dc54a99d51c60eb803aedc5,
        0x5cd4ce9603323f496ec938336b1a843fe00b4af5b5589bc440dff3830eec5d0,
        0x2f2fedfd79e9634dda75aee8ffacbc29c63c4ebbe12b5c42bc1a99486169875,
        0x35e761580cf8938016c7365e230a31e617fcb8279b42ed7f51c962dfc6b80fe,
        0x48bd9f806b5a1303aab9cf3499de7396caea79738e4afbc082708065cd1efc5,
        0x78e6304df68ee25772bb9f5e119c6eb68549db41d94b123a53981bd7d330741,
        0x57de57670a77cb01fa1c1d8bdee08daac7ef819c290893384e0d5a025b55ae,
        0x10e65a7da834cf25ed1fb6af96ef052f364711c0479a00da0b5173833a67c6c,
        0x153ab946c71b94e42f7ea1b5b5994a57cb70e10315c70b4db079de3929c5653,
        0x633829de720e40fef715904f382da460978cb959deb3910d3a4eb6f5158b513,
        0x2929c452fcb02cf0676f733931de0f947e0f04a2c13aa839492d0ec2ae911be,
        0x18ca96f2c0a076f5579fd3261aa80827b6876aac193fe106844c98c6df28e5b,
        0x3cfa284e2380006873f6d2136cd504c38a0f778313e2c6e6127856927c7aa94,
        0x4b6077b4919757c89409b4a92506a6f40d9a046b54b23396f67890812432bfc,
        0x5eda0d890813235b2392963d0e2566019f3ab97c78248e464089fb3631a270f,
        0x7f521cb4d7788a356314ccc6662ac4d70e7faaeea95d92c50a77043a5ae6cab,
        0x27e17373e68ab2743774d975ec831f9b9f54015f68c3c8b5b863698cce18826,
        0x9aeef10f611bb2a11d80a31b1d367f542c272f6885984666d45e547313094f,
        0x4dc4b3c78c4335e16d8d908c7c06a7901cf6f2fa2eadf6720d1338628c2ea1f,
        0xe7952f8d114db7fda2a342c6a4261bc8bc35cc6a43b5848f646fceaed4fed3,
        0x3ec1f060bba3b2cd0f3fba6e6d7fe84d618e1d57cd50652815039420d04d8e,
        0x26217a79432328b8dc24c71c000aeb1a74ca75f16c4da45d1fef776fab6d872,
        0x3a6d3fc6ea4fbca9538e626d321f5aabcbf5fee0a0aee36f7243b35e5490d0b,
        0x14169858a631a8fe3357a86a830a9943c56ba6eeaf3acb53ef7c96107dba482,
        0x51cc2eddd5f493eb989d46035ba913c828e4cb2dd57fa07237e323de26cf59,
        0x5055e415402c61ea5c8d16ef1e464a426197808867b401264da8207fe94b89d,
        0x6e23fa7947f9df17e6bec9aa581c7885c154b9ced7514b720fa5f807328e4fb,
        0x7d91b04366de81fcea31ae492af496d84864a6aa2519e5e2db049d5df14f7a0,
        0x6186a66f8ba36e5b231272e1e67207bc75af9d801e698330ab1898c42656891,
        0x106d60662fab09af1613479011798b19ab74c93e89c29b942c408eeafa89eac,
        0x2b1e2fd2f681ba980535a90231fe491c7b31777b4bbf1f27a81d0328f811e95,
        0x18493beac306e0965d889b4820b9e9b879b444ec574690f4ddf16a4bf9250f2,
        0x5647174b9ff0d5c798db55137378f4dee355954b15b674f469461b76be6f51f,
        0x382b4b72c1c12568ac6d91a1930ac5a4a3b53e06f04f868dc5f02e54d831fd1,
        0x1f6e7ad6cb5f57f917318c8e128dd50e4b9ac99739ac1b5560604f5cf47b466,
        0x29e468dd86cc95d3bdebb76dc2f2afd5295d880a78def67a3f5333d547a7b94,
        0x2349ab033df762f99d61662186a2dde37d172af11337d012072acf4742f6e30,
        0x58dfbede803317d457d6c17f3bb77a57929bc31246d9643cfb1e0ae4213e986,
        0x2d4a52de1d7557c9da4fb587c87f087ac1a4e42bdb436419f1788bb39201b6e,
        0x5fc3a4ac1de875f2bbfee905b6323fdc23cc54379b80be981b8bb3c19d351da,
        0x13dcf0a8edc55f9b2196ca600aabc7d0f43bccb3a285b3471b608fbf76124d8,
        0x9c9d7ed4ac2a15da5eb2897b6598d07da860a2c8ab5086e1d7242a7ec7248a,
        0x1d427a7cbc9ffd14e544d63cca22daab06ee7e64321c51b32b05aaf8cd44e04,
        0x635a4ec925db511cfc813249f11ddd3ecc76760ca426fc002c4bc27a5302883,
        0x67aacc8c80f7c7527d669bbda2892bb5ec57af773ea101444650500a4f6534b,
        0x97c672ec28167787a70ec26d2345f16ea0f10fa44cf8fb31ab21c4fa8ede7a,
        0x30fa20f3f7addf7b276f339d439ef0570339c760939be6d65f5773f635edd97,
        0x1a9c76c1dc4230eaa64e7b6972e41fb82cbd70dee9a3134345dfec1428cd5eb,
        0x6cf1aab5c29f51cb3380c515c896748e5362f6b232e4172ff313fbb2bf7ad4f,
        0x7dfb5856b4c06a8e415f435faf442678c476712bad172757f75a5b71c6790dc,
        0x725e4ffa10762f905502a9629ed1783170d3b16b1e92f648c5647ddb3c20ba6,
        0x62c90ff99d1c290b81ce50f20eb0cf7e04dd5b66bd964d41ad1ba3a80dad512,
        0x122f594b887341d3f70339cbff68aa37279c4edf9f001fae46e012c663ba5ce,
        0x7be559d95dfc5cf69a70f423267719e1f4289eca4230d0a51be8f8315ecde8a,
        0xd24e83c0100e92482f4df90f0a7914d61d8dab7a9d7528cae73c7259c4d09e,
        0x6a88e8e7b30350bdb2bf5cceee3df57294ac2ad151c6031704b420eba4b1eb6,
        0x9b57a6549f3286c90c63bd7662dfc066d4d07513e7444a909a9018b171a2b7,
        0x2d66361df8382911b9dcbae38b2f6fe9b6b83b1ce4699c2e181210f6d80ece2,
        0x63abe64a1436056feccb67ff0c56f31f223c42455d8e8fb1dc8a0fcf89efcff,
        0x793e98adb02fc0e639c590ff55fff9a9bfe0da817a4191d2f76edf8a3d0116b,
        0x3ec856b714df9d9d9d5cd025be780e5468d81e5bbb24832b233723cacb54648,
        0x8412d16d2dc267b6afabf98a4e8286dab43b710266ba20d351cff58c981725,
        0x4c39818c8236f4c1d392d034baec85c0b070a290193abca7826d5be76a6ad68,
        0x2cf5d165bc2f7f1114b4d557bf4bc92ab1ebcb3dd6c6ca59032730644603a28,
        0xf636c1396175e6fd3fc6d3f292a0800a8b4f699fc5297d33a868efb0498d7,
        0x879ed1a4096af6d40c761a398c30b60a3cde6a481ef11b1c8cba244c48964b,
        0x7c78c58a9deb3e9e5c080ba06c760d10fdeb8b2cacc9ab456da1a24c788bbb,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake32stress_valid() {
    let mut a = shake32stress_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "CompactShake32",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        1,
    );
}
fn shake240_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x1235a4c203cfaf1f6791140bc956aeb1,
        0x513ba387e3768541396e19eb16769ff214988b45d83976d0,
        0x16530dcf1dbe121c174f11530dff77340002366f9cfe1a3514c55db81f08160,
        0x753d6a07b970cc517d0b001ced013983f6c05414754fae8fd4035f7f73474e1,
        0x62def9f667e6c8f8383802fb80ab9d4b7fa27824ba6dd435d0063838aae21e1,
        0xaba2883db88878e6ca91168576c4212bba1aba500eaa753ca82e0ab3f7d43e,
        0x2639b9898046a982c21d7574dbaaaa4817d85f3ae38c0d536359b98c61b9254,
        0x42f5ffbcda0073a6db473eef9cc87d7f2a97b7f85c6764b6c5ad90beddeb0b2,
        0x5830c266ab4aa9e301aa4f4ee9fb34636038ed08d75c2093a97414935b503bb,
        0x778511c6d7c2e5d4b4525246c69350515f724ba3054f1e8392ac97fc73c363c,
        0x4101ff140a5ca0ceebabcf0125c3c29ce75e062cc8b59f4105c43a540478d19,
        0x4685ef5868523927c405d077d6b8ddd06fbbd403a650b38d2c4e251c1397ae6,
        0x2b7a3bb0a02bf0b45d78a67f4b028317473fe25cf4f44753aa386693036891,
        0x1ad0d73db1e329fa99bf83abfd1e7076c9c0e17618a453ef278fa50560f2fb,
        0x2eb464441837c30dfe63d42823b83177e2790969ff08afbb8f3997aead48905,
        0x7870fa0c6d50f7d16c36c8e3e85848b7301b3c355ffc43c7a05c1854431870a,
        0x506d390769e0c7d29448566a9fd6a96982b43727c9d79e7b057dfb1094ae9f6,
        0x7c438b0d92d2f21adf4f1b0e275f120c47f2ca0930d93c15c7c04de3bb56f7c,
        0x4767b0348001137e506c8f3b48ad35ca277ae16421494a4d1808efff5517f4a,
        0x3a5f0db8d4ecd035435b0a69b4171d74ef4d715e026fd70f0b970bc7d57a7bb,
        0xa6e521f45d2291f3305f065f4a90f700a286d0602ad82a3ddf9589a3acb8e6,
        0x76b0c83d3b81a7b2f7febe92e31a50ec18c8dd16884112730076fe916757834,
        0x5221ce810c63a9f7261ec2fcda7ff4c3fbbe73b730759644caf2d19e67b7119,
        0x40c1c4103111a68d5d8181b97b4c327ab71c222343da6e0ab5c756f3c95ccc8,
        0x57a92316a29c25e477bafa7bfca46f268d0f739a6e3715609f070299366870b,
        0x64ae8dcaa2d0c32f89e4b7fdc9c22fb63f537d0429c64bdc7247149300b192f,
        0x42173406ce0fcd16d770e94d249b8bf4e3711265297a63d2e1a630b9786e636,
        0x15511796a342f0361db9f8a5809e49867324787462267e3d5867ad9916d9e7,
        0xe59cf89d1dc998af3a02e97e857a73d0bea1731f9e34a9b7dc98c0f8c0785e,
        0x7440af0357d0c82cb60970aa7e84d751be9478f7d37a67806493f4d36e1e883,
        0x5bcc176fd43c49e8d446262f307e89003f1af4432aa77087ada7bf8b4c2e6b2,
        0x3c1e4c1e3ed36d7fb1a029b5b9a9f1533b37c0bbbdc78c109854763c5efeb78,
        0x1358cbcbc0031a1096629684e39fc078ce06077e8371f47bc0c5ce2ebe48887,
        0x5b7267fe52be5599f3647d02ae67d84ac265bb79312956482a3c0f0d94f5d39,
        0x2ea70e8f24184bc0b14d960e6bf6d4b9476d3ad6674b287057583af58d1e144,
        0x2c38d62b0c11aae5357e9927901e9d9abe6c4af404996f846f7feb129119c42,
        0x18d5bfb87c979d95e02dc90c01fd8208ef8acccbe78d6111e561ef2cb19a3a5,
        0x26b6978abfb0885c1eb864762b4dc3feea8b79b59e72c2c4aa6a0c183eb80f4,
        0x65393b1197ea86e436a98abf2264ac580fd2564f2a49756dd92a0ae3da5649d,
        0xb77bd50bf1c87b2f915df0249a06fc1f40c789dcfa6a2f8e009afaf64c6255,
        0x3b4b348ddb8c60b97f7c6999c54b1f717401ef1c87da3120152a619dcca490b,
        0x5fac52925c824c7ed791bddd2aca42bb6040022a92dbc676d05e4256c56164d,
        0x4a3b0ad48a4e9c93f83b1452750e33078b04070ee89aa0d362213ea389c1da2,
        0x15aec054ea9b8d6a1acc936d50db4a50e9a3f511cb72dfb398604c50b469e49,
        0x3c57baab4f3920aac2038e4f141a1c34e616eac1cd21c1b41171b7fbb29f213,
        0x1d72bfb4b397bf2e4d477f0cdc64759d1babf4372b71739d3e1d56c827a1a09,
        0x11a8ea7f453705d5ec7496fbfbb230b1a0fdfd55f6fc1240e550665f219d138,
        0x33d9091a79ffb81f754d002b83aa063a4a5ee0be7998e8c7c97fdb5014e0fba,
        0x36de10512f255f361a7f5cc5436cd9bc7e5882cdb748e5d61a13b880c21ba19,
        0x1961bfc1d78bb25dc725627fbed16d8d31bf8cd603ce6be11edc99a8fbcd31,
        0x2c23db52c05cd51ba933253d4e1977fbee95d39749fa547368ffa4c1350cf91,
        0x68a0441fd543d7a7412b1965ad0d571941e9273a98af171a2eff67f37dc9743,
        0x7625ce42f857b86b726420b93be97e6a2af104d67ded508dac263a05bc99033,
        0x1a1d71cc733a1451fba293c5ba85fda9e561cb1541e77cdec071b3f0df1d9ae,
        0x3675f2d2a8cb7d5543f52408ee51aca2cc87c40fc22ada7a7d4c12b6dec427d,
        0x6845202b0041dce8b9780ffb394e3afb645bfda37f2b96bbdddde63d2cb0a52,
        0x1c96cf5528add5426940bae31c9159eb0272114df75b1cd81d23cb8b163b2c1,
        0x2fbd1ae5e2b5d3abf8b5a80ca45cd8e7af08f023202b8c3dd78050c89a330fd,
        0xb84911b0a6a46001ee7e2661951be656f473160a976bed6876389973934ecc,
        0x3b8781571f7ddc59dc5f02d9f59ab4e9f694408237cade75faed22c5ce238a5,
        0x378764eef3d163b5b44d4d12dc23bf5ecb5e3966327a303a032397f7eb1d953,
        0x679761e141bd52c0b6a67d88e245a298c57e450b3d88f708c344dd25d27bcc5,
        0x2870ca9423a19d1c9cab02e9b84348e7022f940059cb81d4902c22a83f94603,
        0x6ce1d330a68817ed3cf1efe9d98b698fa2921a16f8563df3fe673958e76485f,
        0x600af36c9c890c20003a6f2d2ed36cf9db820bd30b0a3ff94fa5ac9e4d299fe,
        0xae8f63dede38450fc34c55fdf3523c444ce8e3b3fbe223431ed6af30ba55ba,
        0x1e4096f85dfc5f18c943d2bac89ed36521f84cee08e23b08f76395b889b517b,
        0x4ded7ab91dc55ed07533ae7503858ed4e5a67689df6d5051c4a6cc2fc807512,
        0x449106e24867ac44b13d26ed25792e3dbfbb935c40ffa54c64c3c3b30e6894,
        0x2a7533474727d56e69565ebecc0c7236e649cf046b7c5cc2f09415613d9a4ef,
        0x24ee3710fee2a6702ac3a64b115638d2cb246c4fef0d04ed44b88f4e68c2c94,
        0x87f8d0df692fe822730a6b79704d4212681a377d733e8b66e402bdfcf4da02,
        0x3dfbb8ea23b3ebf2180a8a727c88685fb4e0289ebda82615c4e07a345c4b8f1,
        0x5183e034c9d9322238ac9c8380f607b31a6b35a88511ec92548077adeff3c47,
        0x3f642e1277c1da0b0c8ff779ee866776bc8e75ea2d680a248004ff1c0fe419c,
        0x59760d736b0babed0d32311f4ec2e772e18729f90d7a4e0055b7ca75ac8b27c,
        0x74dca6c1843caafa308b233d9c630699b14133135bdf7c9b4376abaae989ddf,
        0x6f40943b49c007cbc6bb2d0f9b92b0e1e266936bffecc7b9c6bd640ccd68bcb,
        0x71712975764c929d272bf66a80be2527e1cff64e25d7e86279177230458e7d6,
        0x7ee22d34d2582bd4f29ecaa442bed3bbff7d0a3c4131c396b7918db896477f4,
        0x39f58d2d47b76f0d8da8cfd0e22aa9176866d181c8a87602cf1e9e5de009fd,
        0x57fdb0b8b7e831d4d97bdd598a95ed59727a30ed2ff13eea4035c42d983127,
        0x34c85bc484241e3ade87247274eafd29fc37d1a279626c72754c6a7989b37,
        0xb8bd7be2dae5190a3780f8a566b9b13467e815414b3ddcddb42732da8ab5,
        0x2d1ae46cc8f6f04fb89cc0ddc45e6231c9c6289be454abb9a915aee955706,
        0x201f37ad04a145e48f833bf11ea5f1c8db994a2d4e5d998c7f49d8f031b7a,
        0x326119f68a8682b17d459e4af1db226280c5b170232022ce4ba877b302abb,
        0x337bf5ed0d370da6d152a8bab323c2f87cdf722befbd2947d58d1f1d42,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_valid() {
    let mut a = shake240_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_message() {
    let mut a = shake240_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 1,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_commitment() {
    let mut a = shake240_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 1,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_short() {
    let mut a = shake240_base();
    let original = a.span();
    let s = original.slice(0, original.len() - 1);
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_trailing() {
    let mut a = shake240_base();
    a.append(0);
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_root() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 3));
    b.append(0x513ba387e3768541396e19eb16769ff214988b45d83976d1);
    b.append_span(old.slice(4, old.len() - 4));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_id() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 2));
    b.append(0x1235a4c203cfaf1f6791140bc956aeb0);
    b.append_span(old.slice(3, old.len() - 3));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_type() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 0));
    b.append(0x14);
    b.append_span(old.slice(1, old.len() - 1));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wide_id() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 2));
    b.append(0x100000000000000000000000000000000);
    b.append_span(old.slice(3, old.len() - 3));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wide_root() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 3));
    b.append(0x1000000000000000000000000000000000000000000000000);
    b.append_span(old.slice(4, old.len() - 4));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_c() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 4));
    b.append(0x16530dcf1dbe121c174f11530dff77340002366f9cfe1a3514c55db81f08161);
    b.append_span(old.slice(5, old.len() - 5));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_y() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 5));
    b.append(0x753d6a07b970cc517d0b001ced013983f6c05414754fae8fd4035f7f73474e0);
    b.append_span(old.slice(6, old.len() - 6));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_oversized() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 4));
    b.append(0x800000000000000000000000000000000000000000000000000000000000000);
    b.append_span(old.slice(5, old.len() - 5));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_checksum() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 40));
    b.append(0x65393b1197ea86f436a98abf2264ac580fd2564f2a49756dd92a0ae3da5649d);
    b.append_span(old.slice(41, old.len() - 41));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_auth() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 79));
    b.append(0x6f40943b49c007dbc6bb2d0f9b92b0e1e266936bffecc7b9c6bd640ccd68bcb);
    b.append_span(old.slice(80, old.len() - 80));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_tail_high() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 82));
    b.append(0x39f58d2d47b76e0d8da8cfd0e22aa9176866d181c8a87602cf1e9e5de009fd);
    b.append_span(old.slice(83, old.len() - 83));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_index() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 89));
    b.append(0x1337bf5ed0d370da6d152a8bab323c2f87cdf722befbd2947d58d1f1d42);
    b.append_span(old.slice(90, old.len() - 90));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_ots() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 82));
    b.append(0x3df58d2d47b76f0d8da8cfd0e22aa9176866d181c8a87602cf1e9e5de009fd);
    b.append_span(old.slice(83, old.len() - 83));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_wrong_lms() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 83));
    b.append(0x53fdb0b8b7e831d4d97bdd598a95ed59727a30ed2ff13eea4035c42d983127);
    b.append_span(old.slice(84, old.len() - 84));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_unallocated() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 84));
    b.append(0x74c85bc484241e3ade87247274eafd29fc37d1a279626c72754c6a7989b37);
    b.append_span(old.slice(85, old.len() - 85));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake240_overindex() {
    let mut a = shake240_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 89));
    b.append(0x400337bf5ed0d370da6d152a8bab323c2f87cdf722befbd2947d58d1f1d42);
    b.append_span(old.slice(90, old.len() - 90));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
fn shake241_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x1235a4c203cfaf1f6791140bc956aeb1,
        0x513ba387e3768541396e19eb16769ff214988b45d83976d0,
        0x7b63d3a4717fca57bbe7dd3bc780c49226447179cbdd2982593743b8f6dc30b,
        0x512523beedd10f4afee8346f00af242be47fd17827ed8f85ea1d28eca31227c,
        0x352ebfcbe3f68e8ac2734961c187cb234b45213fcf7e1cef3bebb5bff1f256a,
        0x6ba95ddd1fcb9f5399002d56dec0a35a9a748bd01512442bd503fdc6025a67d,
        0x4b56bfb338043cba56716503dcb3ca492533bf4ca7007eb95079db2dd3e429f,
        0x3741d6c3770342217ad424c41f96ae261ff614c81e206d29e5814ef2d709cba,
        0x2744bc3ed5aee8a9bfbd694620ca5993df076e65fc7ae7c0115d137e3d85101,
        0x5601fb9cacc797a98e848b128a3bb192670ab173372a5b444801e1c441eb66c,
        0xdd08fe8880bcb670a6a1c2b0516241b61b75f8f2d4c4c334aaf53566bf7b79,
        0x4e37617381061c6e744be7ed591bcd3580a389de31e54d46a66aeb3359386cb,
        0x3a225387d9bd0e66a064717e75e3bc1ad21b68f16ccac90812ebdd8ffce272c,
        0x3485e659c43eb848bcb75dc8ea15aa64a646c02c72d2c014a57c47f71eb02a0,
        0x46b478a4fd3d596e3ecefc9a1d28c485000e6029952148666b4d7e1f1e877ee,
        0x64e8fed1c2cde6d2a6aca1bc49bac603f3f62a0c1442d66ec13ac3c33c143a8,
        0x3ea128a3aac5e2306bba8d801c969360c1ba9d70d5058f903775863d3531587,
        0x6ce5e37addb72d8437961e893c3af71b1685edf439ae38c98654d28ff29c923,
        0x6f1f1eed801feca78790464af2e1b4a4d0c9dd76a27ca20d28eb86fd449477,
        0x39328d441818d856b2565c10ce8a74356fbe87d0752e3e2deac634361571150,
        0x4dbca2c01b15889b7f89b95be18524d2ab5db38d9b627f87e8f4ab9d8b86fb1,
        0x2bbe655527bc2749929a5035b75a7d1dd23f2e0a7252a5c3a0275e6a7f4ee5e,
        0x16deded9f4ec4fe5e05166b01c4309a9472dd7794080ef066cfe4f25f4519a8,
        0x1f9357ad8cd757f766570f8f07c665d3b5a0dbdb656a90f5a2b4dcc0233edc6,
        0x62ac3671cebab99e734296ffddaa90bcbf373f7bfbfe47f80cf89290568dff4,
        0x401ed7114a03c7807e49315c14d29e732b50325a9118e3727957427102918b,
        0x3f05453caa89691cc0feb248b7f3a5a37ef15463861d2beee00f902107cda59,
        0x3913737dc3d9591435b3d17e2bc77f80dc84b9edcd3e6089267a71a82d5676c,
        0x1538f3271eaaf1a3f6c7124e916811f4733caf86750910b85dae71a724a4462,
        0x18e70371926f729008711719119fdc9247ffd38d1b51529b6d527a2265a8fdc,
        0x56479dbabca01881525037eef07977b512ffbd43dda2baba626bb6c2dc5e6f,
        0x26c263ad40f0846b846773dc019056f2939d08f94cd5787f62f86db48d96a59,
        0x3900da31332e88b4dcbf5f1f94b98839ea02b5b75feaead062fad5c940ae0f2,
        0x7186acca5a9d83cbb605b30c9c64dd4374f84d800788545787fdd7c5270f6c5,
        0x9f6d047b9ce78cce2305d50bf8fbd063d895ca0028a3a01b81f6c267e1b3b3,
        0x1597409ea437df1e23e0d43a01e70b3cfab9c284dc63d8765c5bd4b187ddf9b,
        0x36055540653564ea536b0cb8c8d874cf99ae19d29e4020656bccd8aa82a618b,
        0x2abd0ece96dd502cb2f353f20156b70ceb1c15fc87485f20f6afaea80f24c3a,
        0x53e6309991be23849a9136077e153ba20a52b7e838ab72c0d36e042ff32f889,
        0x258a2d118d1b13d17941da6f715e02548bc2dc1ce81edc0953bb16f1ac9a98e,
        0x63ba2ba700c284693c6fb388b4f84f15e9d2dd809a3dd8ebd9fe5adde49b184,
        0x6f4209a8a68a0d15eef0108dba459c497ace7b60568e6265b1343039795e4c,
        0x38e30615823fa88dcf60c6e712efb8b3a38018e4044540ad38260f06eb918b6,
        0x3e1254101c5d13b6b0686958b43387c3e0947c36c6c348f202195869d6d1511,
        0x612b07b9c9e515d35c27c38381c0e1bff298e600c4cbe368acf38fc04584620,
        0x2e232552da2c25cbfa19174cffa33eb4102d96095c8574642e75e8677dbdb25,
        0x7248169628afeeb63ec2e086dc1109052b270f83da4755b43627cfcc149f69,
        0x5303041307708459d2f9508c1b58270d00be8a5546a34ba79b46a4b3d16ec18,
        0x498ae7fd985af7b36f5c072d020c36391ded9f6deb97fd16ccd4f157f112068,
        0x51ffd19e2e812ed66e7d02db90995a08b086700b9e0f0b97b72fcc3a52fa707,
        0x1e6008d92e29d9b22be0a9c05919243bd4ca8c9c7a5e7e5f0d75b9902f32c82,
        0x81557ecdf9abde8ffc3bbdbb1bfd10953afa3ce727d9798b7f82240b5993aa,
        0x290269a830919c7af9dbe8d2d677b53ba2c8d2862f4a4e43145aa4e6cbe508f,
        0x1a1d71cc733a145f0eb238fc783738eff7f99f9c06f58aab94c061fb2710dbe,
        0x3675f2d2a8cb7d5449d26428a41d00b8a825434194ea43fc1b489e95bb70a73,
        0x6845202b0041dcebed5b75547aee74cbbe7ac465b10799e1b09ed3e2a8387be,
        0x1c96cf5528add5416d74a6771755e518bf92fa0d264fefa116d6e2208e2f909,
        0x2fbd1ae5e2b5d3a3470d9e83516beecb5ac13c3e3c43443422dbf019de750a9,
        0xb84911b0a6a4604b1c776532faf3ff4109b0b07de022e24e6f6b369272b542,
        0x3b8781571f7ddc5570e7f5b36606b0e4d20323d9b30e52e0aaa82b9fa1e98b2,
        0x378764eef3d163ba82089e919152d1e28d9cb4055ccfd143a2d4d851964c82c,
        0x679761e141bd52c551736ef19234ace7cbad1ead8268dfd9a5ac40d18b82705,
        0x2870ca9423a19d1ca0b3f6d617eacf554f94d7d27d6caeef7ae5a8ebaaafd4d,
        0x6ce1d330a68817eba10c249429637853fc69d1446ba0db7f78964f96fd67381,
        0x600af36c9c890c2b9a8282b700bab0325f293f13e5b606a80bdf6d1f0d47e35,
        0xae8f63dede3845935c0ba843874475e16cf46e2eb53bad3d108d4def7e4284,
        0x1e4096f85dfc5f1b754b08c973c0d5eaeac3f8e60daa8b7e8d4dd354a748314,
        0x4ded7ab91dc55ed4562306890d7c35332ae83f5978fbc20eb41d7c40ce4e9fb,
        0x449106e24867ac64a16b7d06f624eaaccd70afbb040f4ef6d6c633e1a3e503,
        0x2a7533474727d56eac4de7154d22ec8f11750b0f0bc2cb473cf83aaa0edb9d3,
        0x24ee3710fee2a67470524c313b71bea9c00ffa2993ec6a3b545a020b3c35a34,
        0x87f8d0df692fe8151e5d35f623fc414e8312d641d4169de196fa4926ffdd98,
        0x3dfbb8ea23b3ebfb73e4ed6ff61a8d9a56d93f82438b7213ba9896bb4ceb8c0,
        0x5183e034c9d93224babcdf5d2eb56358ed521b1590f6704c76fab3fe406c9e3,
        0x3f642e1277c1da05fcfa2e174c3a4c228d1e8c737a50a4030eb5dfa9e52c2b6,
        0x59760d736b0babe11f2e90ba789c3dbb2b6559ff36a3751c44e7f68495a7f17,
        0x74dca6c1843caaf8a40426fd79040f999ff89ee30c07f0970a0639305abbc66,
        0x6f40943b49c007c3ec591810e96d068991d61d3ec00742262b843f607a2a758,
        0x71712975764c929b3f461c99e1fa5af9e8e6b644e71591107871e7a9077edab,
        0x7ee22d34d2582bd82158abb10a11ff3518761a01c6ef1580e1b0fac7d09ed81,
        0x3844f5948bcc5329d4875b817c38bc5e6b7772da6e3f281bec8f2466d732ca,
        0x57d5be702c1bf37f2a6c126c0bd704dbe7d6287da798ffec668524a5b5d192,
        0x22b1766740fea62902329e2b333d99b902b181c599d3905958732e734c5b4,
        0x278a5c12c530b94487b76efc972abfe73fd07b2f465c5304ccc39e437e940,
        0x808d9d15f420514d55723b8a1658eb30d1d79993e808277d2fee568c612f,
        0x201f37ad04a19bfd8f4be4d01c373d96e42c49dc700f5a11b1327c8f9090a,
        0x326119f68a86822839bcdc19492f319f06cf050a65138306998c53759de1a,
        0x1337bf5ed0d55a2d423d39b0bcf780b8eb1907737d7016ed0d1aff81aa3,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake241_valid() {
    let mut a = shake241_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x206b355fdf0da536f91bc1f83513fd6920c06d3fd6dd60ffc063d2d9f7d115e + 0,
        s,
        1,
    );
}
fn shake242_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x1235a4c203cfaf1f6791140bc956aeb1,
        0x513ba387e3768541396e19eb16769ff214988b45d83976d0,
        0x50fadcf8dae5b634ff2a91f3e8bc3962a54ad28543976d4b5e2f01ae304362d,
        0x3b37f944cf2ff8660250f1fa722ab516ab503d038dc3ad95952b56165a4c4d4,
        0x1bc15e435a0098543021bbfd175f449eb49b136cb8b4d1a605c98b5317a5cab,
        0x5d6a391a909d292ffe9a84ba555fafe58afa9a746959623d80c2589fd945615,
        0x36ad399886ebb0240fa2bc4e759d6e2287c8f272a63df63c83be7ea365a92,
        0x2b68bccc540df4e416e30288c3fc1ef05180409f1a4e43bef436bdc56edf5c0,
        0x319d1187c74118095b382c65748403779e601e7dc9a77315399f75fa79c569c,
        0x4a299598fedf546ebf8fd4d400b6c96afb78566ed3ece5adb958ae8906eaaf1,
        0x33f199962f56832e069c38c3689df591a26b4089c8a17f53278c1e791af66ef,
        0x1286bcb199f6c8fe4de14ad2ec7bc3dafde8d3dd51e32a97978cf841846aaa4,
        0x25c26f13972fd852cf7893f9b7e124dc8e659a43edc2c09d10e564bc7ec4cb5,
        0x35ffd12fb9f9050e10c56831d79b465e8451d32cb80a0208bbd9ed00aa3d2de,
        0x532ffb7acc1a8b1326bb65befa7f9e71d086775a47b133be15ce17e7dd40503,
        0x5a44628249d35ec6980ce78dc06f3106dfebcee38f36b2294df913e65b5a882,
        0x7433df1dc024625537e652285c7e80af1afd39aad6e3ecd51bba1d388230446,
        0x5586e575d853bebc632a30851d6ec7b072e9f5f908abb30e87167c8a17d7658,
        0x6ec248822ca38eddba0caedd6a53908b5920bfefd26b8c3be9b26993bdbdb37,
        0x57760c3a8a6f4c5337142c45ebeebab8d91f2ac77395d8a11c98c4c84c969de,
        0x2136712adb28941a336215211355ba397c1b240d8db39f65a3f661c537ee340,
        0x3e0c028786ea24f8e0fae210791abe02424bd5a8e7ababacd8cb26d03e49071,
        0x1cd8bf190b1884845cbb7c6257d04e5228955984c904683350ba7ac617b20fd,
        0x24fa5ddf1d483edc5c8cbbc48310de2fa062895799a5736e20d60e6fe3b6693,
        0x3dcc7a4837d4135d9eff2086a46a4d8233031fb56e9613ed52113ca37a1fcc4,
        0x32448851690191ee33a678f15ae89b44b26002656e742c70cb5063dbce7ccc3,
        0x77eaa5234d952fc203e87f89d385bb330f036fa352366233bc2d0d0bd918cf7,
        0x19f7517f76b1efd0dee89635a0be05c3fcc7879bb3d8821ccba7807ac729ee1,
        0x7b1237d5af5f6cd1357c8fd6fec404af150eb259d00a469c1c74a84eef906c1,
        0x7ca30e6ff3c8d64999cc3ec864e5cdb0d829506eaff6550cbce493905a857c7,
        0x1db2690842ea22f53bef7352df8c1d8312faee742a81d99dcac4877b1f77566,
        0x5d1f8e811072dc31375be9f539a924d53aee37f2e26614f3446bd550153d74f,
        0x7778fe4abdd370bf7913dc0d4d4e577d750b5aeda141c94f9ba0f567cf6e526,
        0x19b89accce508db99f7b2d0d3ff5f39a304019863c92f65ced1078fbce8def5,
        0x1b5223af125cd234aef2ee1b2f45fc740154d579100de45d2d7ef21c5a6297c,
        0x3ef7bf90d9e6b9e3be415249cb2a4cc035cbacba8bbd036f6784877535dfc06,
        0x23d03343a1c895f590c0e190ac65afc2a1f5a14598aec9d513a56382bfa27a4,
        0x6493c9c2bedcf7b7311d01be7afeb20121e7289531da555d817ac3b6a729d0,
        0x58cea75705755bb0466df96cfbe717ae5281a0d77d193b5d5cc577ffbe6ed85,
        0x17ba73550183db1b4dcdf07be5d6de940ea8154c6560fa498958f7cf25004cf,
        0x13f544d0c2dfec72f3c9fc7753d3a29af3c832f2fe8c5fbdab8f091e201abd2,
        0x3022439da606f0a8bd9b8e22202adadb169c1006655e1787486acc826b09b4b,
        0x2d22b461d84370f6b4eba1a29ac9abe319f5ef762003391fc46d6b979754bb1,
        0x4846f5ba2b8fb54f92e6155fbb15824f6e01452238a57d9e3067fde35abf68,
        0x28d3ac58ab1afc19b7c524bc4683c0e70de672a331a5d91a23ef28388e0b72,
        0x677a589fcd4154caf84d1b8ab4b93667e37795c94c14bbab6f40960dfc9eaeb,
        0x741f1869a92bec0c929ef4c7a9267b2e11962f2a1840c8f27968d95d2519985,
        0x34b6d606ed349a7029e0dfe99e3e65b3f344abb8d0dfee40aca100d41b623ea,
        0x4593995f06225722a70a6a19044304bf7b89765f5b75c30f52f314b9e61ac1f,
        0x4ea0547e4075caedf132a597a5e62bb6b7847d63e82f739847385a197d464e5,
        0x3719dddb76ac84a23e7af98b9ab9db15889a9436f5f0db7303bd28fc132246c,
        0xbcc9888e570400c8c59b2357b88dcf72e130f9ba4ec51269a1822196034e59,
        0x584c9c961511d1379021c14eead77befa53463e8b918ab16969df502f6dc97e,
        0x5b7773b97b6a2f1c16300bd0686765e282a0b42a6e943f78f8c847771f995a2,
        0x5edff8d99f44bbaec72a46079be7a99c5ab6c428f5fc7e3d76720b3186b6ddf,
        0x32504a660b5ac2926745a301e96bdb0bbeac0135137573fbb1e02b9629838b1,
        0x1c96cf5528add54da3bcea0a7ea7cd3dec9d7a72138583232b03d5d8f09c554,
        0x2fbd1ae5e2b5d3a652e87221ab5d91ac5d290add6ffbc469c77611de5ab2f6d,
        0xb84911b0a6a4603a566ba9f42dabcfbd6e96da996e6e9d19381e59fdbcef2a,
        0x3b8781571f7ddc5fa942c8bb9d9f0691f3727b8fbaafdf21a3fe3640c1c79f9,
        0x378764eef3d163bb0f402e2aa4546f9ad52b3bf786f2822aa678bcd52ccf4a7,
        0x679761e141bd52c936f124dbb803966fa5e57776e3e3f383e48bd9ca0ccb486,
        0x2870ca9423a19d15a2501b7a33ff4e1fc6bfa0cd48ed1050797cd9786c88686,
        0x6ce1d330a68817e414a6ba27bffb1cb55dca631466de0cfeb8cc0d2f6bf0371,
        0x600af36c9c890c241dc19dbc21ccae5a02d566e3aa9306913e9003ba07c4b99,
        0xae8f63dede3845c0c9efca7c205fb506b62764355203b4f70d81d351ba659e,
        0x1e4096f85dfc5f165b2a62bcfb6808b12b9e76b38fb0b8d0e70762f0ea7b73c,
        0x4ded7ab91dc55ed8c5e8164fc1843edd217b29d34978b4d73d721965a077065,
        0x449106e24867aca190dc5476ca66a03cf4ade1fcc47e888264a7abfffdad6a,
        0x2a7533474727d56dd41d60323427301b60be409503ed501a715d3a640dffde1,
        0x24ee3710fee2a67a8d110303daded07aee5dc3a237688c42fb0ae3ca7c0b275,
        0x87f8d0df692fe8d924b4f3c5211b1c2f34e6c6241cae02b59574a38f8fe1a8,
        0x3dfbb8ea23b3ebf198af440506fd8c0a0616af768c21d913cf261746144c2ae,
        0x5183e034c9d93220d81922e9ca361b07bec17b0f97fe684e12d43cdad8db3f4,
        0x3f642e1277c1da0cfa4dd69229f2af431fa479ae9ea885a26ae9f3ea469e80d,
        0x59760d736b0babef8a7089f84e03648f0aade2d2afa414432d3059ee5076cc0,
        0x74dca6c1843caafa0530956113d1100b81d38742f004ec0da034da3bbe2f6f0,
        0x6f40943b49c007c02295de90c35f9896c47cb64186c13e78e328aa0a3288555,
        0x71712975764c92907e425d60a02050f22d0248c3706e3cd0a81537a9229090f,
        0x7ee22d34d2582bd116133963a899c489c0843bdc0d859bec650db1febf7fbff,
        0x3b6cc99f1914d2226935a007a2ae910565f495cf17e787159d03ed2244b9dd,
        0x54270de3d2f9e4be679db40fecd94cb00cbdc77e9378219187a148e2b6b28b,
        0xce51f5d8ec3217ee5db19885b5f027e3a5f42456b070122b31035a023034,
        0x37cb9c475cc8e04e5f35cc47e5cbb4e705052e796477d080a0a9805043a77,
        0x3221847a4a4379d3affd005a3544d9e2aabba9b43efa2cc18aab4d1c27c26,
        0x201f37ad1d72851b4fb75953394371d28ead97eeca05b81f8626205e2c695,
        0x326119f68a86886090af67edc0666fe4247ea04b94de6779fe3ac1a8f2041,
        0x2337bf5ed0d2fdfec28c9e29297a425c8733d13af8f5b6b80ccd4a896c1,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake242_valid() {
    let mut a = shake242_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x345524db7c0cfa9fdcb841841326239a9f39405d1075debdce8e3c6be5f4bf5 + 0,
        s,
        1,
    );
}
fn shake24external_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x36def69c06d2886372600bda01bd4ab1,
        0x98a5e6a81d732f33fec59c0f1a43b249203c4a5047f7708c,
        0x26e20e83543ce203a728c2d133500b24b0e876ad5ef3b5af01db7cf79a8a64e,
        0x25b8c0ec6850f7e2ce2bfd005bf440c2537938eff7410fd686a6515391d078f,
        0x4e0db2ff07fc30e9adde9f329176ac0b05f0f9c5788b0601a3cf268afd9d03a,
        0x18762f2caa6dc4a32c45463fc8f7cda6aa99ea954d8fdf55c28cc497e6677da,
        0x11c5446d357a34026f0226692ec11ade83d8f381be6da3f5d6c173ae52046de,
        0x1c4953c881983a42b808a8186e1212f96ff1b36b647d920a28587f11406dc16,
        0x77ed77223cd1e723702430e9eb2b6823d33d4755f96c91a57830a4091b3858d,
        0x1c713cba45c97a8d76d8a479ca29a59284c6e83f2234f2cfa85831bbbe1a919,
        0x4d27113086da9f8e80458b4ce3da564fd88a44ad21690af47bca1258af168a,
        0x2de949bed7a1fc5524e8877c6cde5c54e677828ee34dd6579b0f14689e85817,
        0x3fe3a82825b0cbc2aff75a6ca8911e0875df2bb390a5ae73d1bf06c8d0f4621,
        0x64cd396653ac8c40f40a1f3f3e1a291106fe79288b3fcb3f325d3e45dbf3ca0,
        0x521a508f04af1b3efd6529f0dcbb3af47d0617ca592661149e77cb335e2dd60,
        0x6ae122080c0cd99bbf9b5ee7731b323cd1e90dd26ee9e0100232bebf2acd3b3,
        0x23c5b76fff15fa305dbe735e7712581d1856ce34f29e19f9275f29717f1043d,
        0x72cd992311871d12926bbb327fac98290f328aa356223cf542e6e2b27647fe4,
        0x7c88dad8852c87abd88654f113f8216fb8474bc57f8b35fad6cd56e78501b0e,
        0x53828e8cc27268be4f16c2a4dab126c8dd27be31b20079f46fc31e628c8aaed,
        0xe60f86ec1f23b2873705a3dd9c06eb2ffde66a35c403e77229693ec4090ac,
        0xafe1259dacd03f20f60da84cb62e556603e4c90fdc904c99c8a4382083fba2,
        0x5bc002d81facd0f986878b77043eb527784ec5a9cbe28814d55357fa14f62ae,
        0x56ab4524ad85b2171813e4cac6d3de7bbdc4981f183c88e477d0b8ba553797f,
        0x1d786e6652f7466a19fdc3522738fc00f5b9e07bd9ab3f4c499a24cf1027a2e,
        0x5af647174734897d8f446b8d320aa424108979a78778e8c932870fe8c0156c,
        0x72d0a88aee3c642163f917aedb23b26617ff022ff4498455bb047a6ee88ec9,
        0x472866fef497f5085e7d05bf7e2a592abd5101b64400f56bf11e90b0828c67,
        0x1e74169ee65a20b3545be56e73bbb2baf6d85e4ce431bbd6f3d79de6fe6b5ae,
        0x7c7d54d61fa1ebf68e9872161b2c0fe65217eb8866b3b28b917e16f1b03698f,
        0x5e4c1eafc10077ec7cabba6ad5fd78cbaa97fd28375057cec197b95f557877,
        0x32f8f3b46694f9c8d003a0d724adcd754c433462f1b1c2ca47bc513a9b499bc,
        0x24ceeeab833e42038de628baa8225a9635fdff203628618a5822aa9eaf05efd,
        0x77fad9a67ba696e14d265ccc36357d31b3313bfbf4b185d36dae29bc1d84abd,
        0x1228802b2806ee0c5a6017d2d068a91e5c72e8c4800039931a5df79e9b322dc,
        0x309e7c282e7dbcf510fe7e2d3d81f3b42a4edf796518c5b31a16eaf02d317f6,
        0x66738776ba8f5665e6e9276c2a56b250e1e826f3d9f3c824df8d659a9d10990,
        0x72438a7f91542bf214a26e7a0f5fccc23dbbd5e78b69aeed890c00c7941e8dd,
        0x4cfaca52dec941dc83263d5302e7daf5b81162e1e0fc469e64960e6a76eb525,
        0x4f8ac6cb708f937a30c64d0b417bce5c423bcf4ceb12b0ca48b0ec36c5c9143,
        0x4fa8d4cbd1bbcf310c4c3245efa71644fb82ef99309af9eb7012d2b1b41b404,
        0x675eebafa5a64325ccbf80ef0176f99393114c82f514b54f07926340fef8ff6,
        0x3252a83c0618d6584a1162f0d3bb0c3d718602276a3eee798d9960a86340b9,
        0x44c311ae3d689aa1e8165fe9b95f74805333fd33559896e5ec999ebe5c711ba,
        0x50e767cf8d470f18c4b429c03ee0afa156cec784dc4abe2ea4fea42549a389c,
        0x718e927539739b95d4c306c120556b2d012b45ffdd471f4d4b303354956dbc7,
        0x14b98129cd6e267a6e0591572be8ea75d4d58fef8ac37e925d95788b04f12d9,
        0x35aa87cc1bddcf5d912cf8086247d79d68d2d40273991bb656bf00fa5915a06,
        0x490e95ac45120b56b6ae014f93211144130e0e377b64e00ba3d58dad131ffa3,
        0x12053be22bd73a0c1b3b04f0e879c94889c1d72b64cebaad18d2cdde75c9c35,
        0x60919aac1bf432abdc6e24482a4fb2317e1fed55fe4e9ab1d42570165187458,
        0x51f5e5147b9fc06e010ca67ca2675ca06e54c116718decaec308511264ec691,
        0x686358943ff244e9633942fa38b3c229e3e980106b9dba26a92eba97792f5ec,
        0x6d6aa4c9b33965f01c7592f948c79a46084202b25e697c6b11fdb922740688c,
        0x584c76bde2bcb9d1cd827ae75185da3ac60c761bbcdf541caf0770735f6d314,
        0x6469e2fc910cc1e20fcd17113b0b4a96b703a33ae3367a42539126963a18904,
        0x19509ee352caea639880b5f6e7161c54472822dc1f169c032c67dfeaa181290,
        0x2fcdcbe0a8190b6b5ce4e5b2a3d454a67df1fe41a8839eeef039df2eea8f903,
        0x5f9e51f9a60eabe376e05cbccdcd1085908368ec0a468f3eab783e85c4e10ed,
        0x1c11086cc07065814de4547f249133a9cf09f0986192c5fa5c5bca75e8d76e3,
        0x1752f12d8fdea2794410b237ff4bd18dcd7e62bbe1e361a9965bf2565d62865,
        0x3f13181210107acf49e51d64cad1141bc18bc5c746fb645446855049ef91da2,
        0x1af7500ee962475cf0a0b1b7ff464c0bb371c49d81338c6a286117c6e16ed99,
        0x6b213c9a01680322c39e0893c68be9c6d662db404ee303882bd222be2e6fcca,
        0x3d65c20d4368d38279e9c4ff41a86b829f5513c8b619382663814dd7e1b19b9,
        0x35ec41016e246761cbb310ec85564d67fb98fb42af360dc929756ff43ec5184,
        0x6ff9fa591d155f69e95a2cdf4ce64028110611b83a2b73f0720b213fc150c37,
        0x1789513eb54b8b685ae730481b9771ec06fb8edd31bbe39cbedc6d6d2eb9bf9,
        0x7c22ec7c5765cf0b43a7e23b0910f04311d8fc28af4621a5b7ef6aed95f154,
        0x6f330d6b90de06bf7bd1844daee66086706d7ac6b8ac3abb3b3b6be66f678b7,
        0x716b154cf8d8691fefbcbbb165d45ae2cdbce85ad56e15f093de16e300a81d7,
        0x1ad57f094f264baeb6c81b2687dff7588643aa72b2242edaf6436231679bc07,
        0x756a0d6a8f7abebd73d9a8391c85cac70e948955b111b46c82e7e1ace3ebdd0,
        0x2ec5ce494632e86f46eeb0d3969d474859e0d512d920b6a7b4c25471f8cd90c,
        0x377e639ebf37035dd7cb2f79819cd06f13a1a4029993a6729c0bdd4b474c18f,
        0x6c19c35ea8824c3774bbcc62b16d3540f1cc1a311fa21327dc18c0911575ca6,
        0x4f84668790d3f415ab77eb0b3c1e7b8e1b9e5dfabed5cca4de77c44576c5915,
        0x3b941e015b955f65ade7ad8c73a74609aec810361f2d50226917dd1977cca4a,
        0x3f82c4b07731513a726a769b24e8b57c660fdb7232660c3f107cecdae541d31,
        0x62d4766475dcb1a7411121cafbbbfa5d1f39d3ebac1f4e24e434fd369de11b3,
        0x39035386cc77865ad76a2d3adae7a50359f78ab316bd2a5ac6ae68bbaf590c,
        0x5500eb6d49fd5d2edc3f1f42f7b492cbaf780a531ca8092309f8d492b43951,
        0x10b8b78dc35a17c30775c85540f410648f6d2f3871d509abdf12e51488b33,
        0x259d41bc2348b56e04cab69ecdec0c86b05220479c9c1da94d5eb77bdc07f,
        0x2caa634305dfc2864b753e0a9ecc4aa670b7bccb4422cad1cdbc96ec48d65,
        0x10f7758891a124361c65f76b490663f1eb7b7f4b95fa074e867e6e9a03a33,
        0x104cbad812ac9b882a436bed5764d2aade613dddb8669de4bb3cb0e79fcd2,
        0x3ffe90d1982747b0dd1d525fe9eca39f6a98ffd9267c77b732797ef2ca841,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24external_valid() {
    let mut a = shake24external_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x800000000000011000000000000000000000000000000000000000000000000 + 0,
        s,
        1,
    );
}
fn shake24freshsh24c0_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7d6cf7f15f5a54b2dfb36d2bc12e65b6,
        0x5cabe0f4d2670ce5fa069b5944176a8e47eee68cbd7d8666,
        0x74b1e40d97f04d403888797d747d39709f801b247ba39cf76cbc3c1f188c650,
        0x46881c3ee98c69c44b48e4dbb2c1efb18a848326dcd30c213e7e632635fcfc2,
        0x32b633b0b24567a76b1362decbd2416e4d1b76100b94ca68a5d4bc676f28d3c,
        0x5838bb05d39f80362d49364f478dee69235bb18e2390e5257bbd5d659e4e318,
        0x691a888f632ca56e24dac55607fc4a347ad4cf6fb659753d7d0b5362dc6e7c6,
        0x620df412470032b81a9f3d2322d93eaaa45137d432eb647df3d401c51b161f7,
        0x1003225e18e619ad74b018b4b9cc4b1f51a08007131d83417bba3ce40a7ee18,
        0x8724237769ae8d727052e5dbcec043e393d4bf34721e4bfd001049430796c8,
        0x34d437cf4c7b07dfcd4ce3d589ad5a3d3f4ee732300dbebb0ca0db2843afd89,
        0x24b7c3d4f8d2437767f0068a2dd554eb30e25bb03fe8229d419874e9631f23,
        0x487c2a809150e2a21d6e4c15bb41a67bfb6540a048598224dc410c943425ba0,
        0x7454e188ffb29dad11b12511dbfce9d25d03dbcacecfd057e66998e3e6461c8,
        0xdb0c4170d5495c17e4be39141f999ec89ec71833965c8dcb5d3feea42f15a6,
        0x5614dab96771d6397178e66e2d8cbc40a799fc84fbac7f42a3ba1a4e81bb135,
        0x4e6438becca2123f741956ac41b6486c7d5a8f25bf3726cfab2010436a481f7,
        0x155dcb8f28ebed97d5d71e6c11524db397a990eab30593f29bbbab750f28153,
        0x5d7e527752ef18afb10c7995df2889b9ee87569e2dddb5c6758eff785c33faa,
        0x50b5ab18dd74a1caf34d79142634e997ae4cbe9e166003eae245491f3b595ba,
        0x4ac64ffd825b37e245b614660208151a0cf490ba26bb456fd7cc1de2faeb7ff,
        0x3abd209652b3663c6bca824f8939951bc53671d743462bba7dabd54bbd09d05,
        0x3530652301ee3e217befe007d55fed0b9210497c2743909912a6263901f5556,
        0x7a8cb91f82df416938d17ceb817b772c92d17a35804689398f8649edf34aef8,
        0x476c6ffe616c726a5397553d43e08489876877817cb2e150aefd29037ef257,
        0x67980c590aab029da52bef4894aff891edf198586a841bab651d4ea258ea9f5,
        0x759b4bff8d77abf02a41d9d9bdb7aa9b7f7700c475b8886b46d273b864b77ff,
        0x445a547edb35a54d3da822889458ccf0f54055a1de89b1e79251a26f8096100,
        0x5e9bad242641849b35dd1ec9328fc5dc4abf8605722fb4c02b6119ca9bd765,
        0x5a4e0996af6bbf92e0cd4a88837a1a7f52e5bfea89a0a02e6c7f1f74266b88d,
        0x2daeb859843224c4dda52b1c7ba9e11aa01b08fa2280223c62b88d7c6cfefed,
        0x2a1a551340bce854c7f772872bd815c1114d13165b93129db8b51386c891519,
        0x6653ac4dbed90e78910b018cd3207171fd45974a9f756f2dc5303cfc032ff28,
        0x6a6f31fc6be970ba436312aacace95f826ef010bf8271225325aa7fa490c144,
        0x627fd404728bc6ed07ab1a600e78e5b4eb8c33e08fa02e8d9d16e5d4b082039,
        0x7024f4254232cb07d187627e2288dd6c007e10c09cf55589dde74e7c7ad10d3,
        0x9bd6dc73fc8b02ac09270cd5ca794158b62be472f10484e8d491bbb08a8560,
        0x56eab5ba58766dfd343c8888de7e2fe9d4600be4f23820f27d824416ebf431f,
        0x300f2c0bf0ca3d29407c422b006b64b0cff6fad156fb467a68c6b999f4e3634,
        0x4346a45c6eb3c06814cd344074a71f745befda91d22d33ff3f264eb8bae8723,
        0x261a28d7184a1f82697a43ae98e69f336d8501401bd4a4b45ee83ca0cf5f788,
        0xddfa23983ff2ec622db59e125a21f67e9cb443d50e3f2e1a26130e330193b3,
        0x666f5ee3bbb83eb86524868cfd8f15bcf3d337c559f7e992d5c074c1b8efcfc,
        0x15125b57136befabed71e7b2de5a4c55bbbf5b7152ae8f8703b930af09abdb6,
        0x46d9a9f42c19bb7fabadd96235d15f8e36fb6605a1d5c3ed66b139452554fe2,
        0xff9f469d8ab03fd93b545e466d9a3e526cb4ad5200579251a36685a3ae68fd,
        0x98eaee19b253a9e1c8d5e06800a40d2bc83154f5f6de631a07f1486b44241d,
        0x6cc16a4775bb9b735150cffb51202edaf2676d139b5b3b878bbb7bc2afea372,
        0x57d6d391a37d6008e8b07d46c0280ac5bbf37c993b350f844f1dea509eb2dde,
        0xcefb55497eca297068bea0dceb1644b167012e9edc0f73fab304bea979d5a7,
        0x5b506229f6ab891397f5f0eb410d2f30bfb67711c3ceee51d4fa032c7fb00d0,
        0x4f41c62fa3fda505374781d719d94870313d2bc800523b319fc1f7a04993a32,
        0x7220ecb8821171b8ae07e0007cd9a06d8071e719a878caafdf6f9085064d2f7,
        0x710b177d204dc9e90698e3ef2e1e24313298909fdd85560838a44e589872daf,
        0x65924ef20f5340e6d44e888b2aac6e1cd02b5213378871b96f3c8278148e469,
        0x745560665a5ae36e0aa2fa1ab46b9c1d35786b60b7f9cc5ed2b47f41416b3cf,
        0x740e5e56bc4aa9d2aeb3b4d32af18994ff9d09aaa4245d3dd26690a8257b612,
        0x5ea5de8764b16fee766c698a038835c8f354404c091f682371936181439595c,
        0x34f5ffa168897710ec8aa69470ee00f4c5a8d037bc0174a9d5a6004228c5258,
        0x366954a51ba3c4717f24ec5a68779e2e6605ddd3423353615f33b43026632bc,
        0x393f967da7ec4262f150a9824600f9b6e8a1130466ee3be29c550a800ea87b,
        0x8ebe4ddd11c73b157317f2dcd9ed8e2e69836f2468cb1329a11bf34c5c27a9,
        0x61905de26f4593e8b8efab870a4f92d44ba4c16dadfb40aa959f027e3cb0690,
        0x73cfffeccec7ecd04fce4b5225afc95be700ae66bb2c9c4a28c066cd230c0a,
        0x608fd263b952b1a800effcebe8008505fa02f3192ada9d2534a8af5cb9bc450,
        0x3533b05564447cc425fb384529f5618ffa46abb69e73ea7f80f39b84d4980fa,
        0x6834cadc301d45c3461351846105710e556dc8e8b9787df4ce99d4d5f87966f,
        0x17e88698c40408096c57eea4ebc905edce3880093cdf4acdd742537a9910736,
        0x7c6fa957552f751fceb0816b40b2b76169093112d3059d42bf9c1eefadf8a37,
        0x12c4805ac00fdb0d38e980609b7a4bc38aceb32baa9048f36958cdd9df75b0f,
        0x603d89d5385c74b246675fd176040be0319f36f2292a7bd335934ba9822729f,
        0x4bdc4b9c946d16916e7617a147100193c6ea5efe0dae631be15bfebd6ee9512,
        0x4acd410b98c7329bfec74951f50f1cb3a548d9638c5c03342fd02a25cfcb5ee,
        0x39c8939e27a7322081c6a0189e8c7e8e258ba5665bfad267c7e03c163904286,
        0x6f3f39be9fae55ea68891d6e22aacf1834f6b406af9d9eef32ed97e1dfe53a5,
        0x4a3a3b93519015f220591bd2558c707f0fde843da341f48715af20a5d300b18,
        0x318b2d205c4158e46b02ecada25643349991b606ece3a0ca941d700d03f509b,
        0x33d7cc1d7f19e5db9e44809cccce7e4e6dec53c896b82048b7f129129b874b2,
        0x2128db6b072596fbb36deef44fa63ac44df6954d6ae42a8a8a90364c33600d4,
        0x350540350e541ea91bb75358898ecb620f2274e1c65bc405d9a1834772630d2,
        0x3bbc8a98c48123afca1efbe2aff68da9348eae1b48c243f6e5afacee32d4ad,
        0x5524a8d54f48a594065512cd82da81c28ae1562a50ffd2e273fbc855938879,
        0xf0e64f3fb3ef1b191bc7b12fce08f4bc20302da8e74a9a878c81fe9c193a,
        0x3665e1e0baff9cb9dd1fe358feb973af5d2a78d43df1583ce1361419a9acd,
        0x179966f60eb2ed631bd7b4977aa5f54b6cc869fcd17ab8b779e909ad1e67,
        0x37c746e760d0e8618da85d62f1ef70376940f7cd6347dc87eb70b73197c1b,
        0xe6e4a16e88700caa76cfd6ac9242582ddb1db95621f43e1869a9bc6b7af2,
        0x8a039159c0e87e4ace2a374f4bdd5caa5905b71bf13008c48c40371c7a,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshsh24c0_valid() {
    let mut a = shake24freshsh24c0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x6cc31b5f172cd10b3563d72351feffcc4ad7d80f649fd02240747d1423bb07b, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x23e5d0c33ebe8dc60ce33171656a032fdaac6485ea47c2760c5fb946020323d + 0,
        s,
        1,
    );
}
fn shake24freshsh24c1_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7d6cf7f15f5a54b2dfb36d2bc12e65b6,
        0x5cabe0f4d2670ce5fa069b5944176a8e47eee68cbd7d8666,
        0x6eadd67e231d6c29f8e43f2e3c8de9d344ced130fd69bf3abfcc1aed71b17cc,
        0x119ba3fdc0633d6b93924478c4ba60f1ee7c760063f3d3523d61b8fed829def,
        0x3d4916f4634edb63efeae6d3219d06bc4c0dfc8e93685cfc452054d54867e0b,
        0x112e5f568388eb98e310db0eeb3a57cd8824a70b196c76270e07f29e1acd7c0,
        0x69c73eec2d1bdb28a955e4068328768ff914547d984d40ada01e188aa8c0542,
        0x5be8f46985fe851461246f2bafd7e5121cbf131b6f02bac884831573bf42ee1,
        0x3be31feb417f798de419f884228d54ae0fdc9f75be58422c4125c83d8ea89f5,
        0x36c41b976dc27d9305ac5e6964fcaacf087be6f3835763b9a79b47db176ad61,
        0x5da8019f013d381ace56c21d7e225f4fb3b1178835cbc19532383ca0b688c7a,
        0x67f224e5b55f848f35561494c966b1d62b155d576862d5173dc706142a9129c,
        0x30a3d7b338c3d5305b1bca61f8d4aa89d7d7b6d9cddbb512793c5144682b0f9,
        0x7c4ae3e4f1c2870ffd901555af679f85131da2258128a5c9b2439574f09076c,
        0x52f2e013c0cd87618d3b98c4838e8f6218bf798d43392f533b5e55297685308,
        0x444ac6f8c80fdf83b914ca66b1ad93c5527ce4a2ad9ba4daa6952b200f052cb,
        0x51bdfef7ac756197137dc23830a9e281dc29831f88789feb7f79a2b50529817,
        0x709f90ec1b17de9420c0b627f537714066db641c7deaa18ba4ffb1bab09c0c,
        0x2f230daa29227b4d21afde4aac9f7b1057b2dfb8876f4441ae221a7b5d68c31,
        0x85919de8f9a3ea19e105180e4c487822c02f04dcc8a141a9892b1e8b2b0ec6,
        0x69821ff5dd6c925efce4cc8cb698eff9e94bb56e15ad5f7d7b60494bd7c2e8a,
        0x428d20de7aa418e42813490cdb76f45800de3780b44f2d066efc336fece5002,
        0x4d04904ae83ad7ebfaf9b8115104fde9510dfea3524cd03c38fd5b1c1af3073,
        0x76d6408f932e5e5b45c60d80800367e78551cb56a13fd1835bef31c5d2ff2cb,
        0x6009763d6175627cf09cc8b5936f5cad79d49946068d9e6ab24e2a8fdc1f667,
        0x119ea17e307edd37f7f3be4576e85d3bf9cd58bf951f9f6d314f189cda18139,
        0x13fc0e81b31714c445ead451ee64ea747003f69217c580b171a63bdf66c89d3,
        0x446f16dd6fb7863bdfcb094b5084dd181e8896715dcef3296e23e823f82d6b5,
        0x40aa30096a516fbcc13778ef57b0fe72971b38bfd33a59f496c50ce60b1792c,
        0x20619916973954489e8024a1a8096ab428354f5b405fb65b8d044d6d5fec8ae,
        0x317629d62cc571446f487bd40e528584a89ae93d01465ffedea9982686d91be,
        0xb1495c4d8d89e1fff31587e342dd6185caab356bc5750b37cb4950a4daea0d,
        0x5f1500a2aee579c63a514b9952013f1e945cd733d60cf2fa5703d659450839b,
        0x72671daff696c088b29bdcf7143da5abf3bc2c2e7a35841f38330544a1e59c9,
        0xc886a62546d7e98b6c16877b60537bc03e5915776a4958d59c45fec0991d5,
        0x52a835329aa29721e1f237631afa489f1ae3e459e87ef9a1128ca26d021ab86,
        0x558b2519545e5da13d634b51ad5bb20460b552616a4d6d454195d7046b0199b,
        0x4dcb001fa15a549d32d5c95d1fad7b83c4f2178e17e42ed2a0a5c7ffd692084,
        0x60a30eccdf8409127f0b42f2d098746a8c03935449512cfaa2427d4a1650ad4,
        0x27c19235e2d69d050a98a9472962ffbbb77b67fbd2370a283901ba6449d61a1,
        0x8e00dd44f1d1a7d56cb5b7a031a81df05a4f1b3667b871db73a779b5704dd,
        0x1987f9b6056f6d85a7a88700631a3c5ac53644b731f658f695654aefa51829f,
        0x65700851186b53b3d162d57b71f45fbd2baaec07eadd75dc605be01cdf04cb3,
        0x465fb3fb73530930f65338a3f9ab9626da0895a520a5a8f94949ed1b431f500,
        0x2c606eb2bc7ff781aae171fea8701d8ff733e7684db6f0b43bfdf5e1e83534a,
        0x695b71e22918f65b30454fe320b5cdf57ed2c77bbbbabef3235546ffe88f186,
        0x5a26e6b721179de2d68d864045a27e370b67c24e37f6891682f62babc7d7278,
        0x7343d0c9c75bad369726d8f16a1e6a1827cade336fec3e47105ef8b69f3acfc,
        0x760cc035e8c0dbc17918630044c96f0a488e0bc4fd7b868387304cdc50b7160,
        0xff9eb20f9b622c9e99f4770de179dfb51bad1975dbf3b8bcb33e882c6f92c5,
        0x663124731a10377bcb69da37c417af5e017730e3d8431c4e91e68a4fcdc6fc4,
        0x33cc9bc89ed704500763edb55f595f1dffb1504da2cbde28061b057b1e012ff,
        0x7401f9cd54ef570bb8ce1605bfca26b7b65ed182dfa7555cd4167de017f86ea,
        0x710b177d204dc9e340dc9fdc3bf301a3b1af540d13c902e716ead77648a331e,
        0x65924ef20f5340ef610b3225708be117bd4f271f9e3da4c6c88324f5ac523ba,
        0x745560665a5ae362908fee7e1ad13cf25babed42605ee3ba987465f94ee01dd,
        0x740e5e56bc4aa9dae4810bc522503f686195f0b627dd9d947517b65170cf6bc,
        0x5ea5de8764b16fea6958964f38d4b01d88bbe6624fd42e563dac1a8f84acbd6,
        0x34f5ffa16889771bff5854a3fe2fc2895c4915fda1ea5be2f12eaf16283fe2c,
        0x366954a51ba3c47c7959450d5e1912f0f86668a0b55cd9f37b65a326e69f217,
        0x393f967da7ec42dd8a6bf9d67107260c969146924263e5f6c4c55bb4683d52,
        0x8ebe4ddd11c73b3e843d57b4e3167d24201822b52f9647d1a72fe96728b93e,
        0x61905de26f4593e8e9a48c63584b42f1e0c1ef98d4c6acc6d98669527286a66,
        0x73cfffeccec7ec73bda8c5489d239ae714ce096d6c1738f32ca331586335b2,
        0x608fd263b952b1a4421dc3571974493b1b42bbf544004d599f68355762494f0,
        0x3533b05564447cc8eee5a8b63dbb32ef9a1f85390952b0656c67ece7fe378c8,
        0x6834cadc301d45ca0d3c62e7460cf61847305653660d88bdc67cf1d84a17064,
        0x17e88698c4040806c990beac16c642cdc1618b2222dfeb654c024fbc95d2f63,
        0x7c6fa957552f7515651e756fe93054df6b14d5749c9caa4b68b77ff78107c67,
        0x12c4805ac00fdb09c9036314df8ab1a21d801cf3de1eb078c8f02bda9f293f0,
        0x603d89d5385c74b1ea57c6c8d8cc58a30d05b5d2e204b9ebe3883e7b0e2e4e1,
        0x4bdc4b9c946d1698666adfb078ca61c6d296293efa2c9aea253c96fbd1f0148,
        0x4acd410b98c732970fe691685b3865dbc676849cbf89437d038bb82945b3720,
        0x39c8939e27a732298e851e93dc814108df6f4c7240b0dca5d3c1002a698419d,
        0x6f3f39be9fae55e3524ea9f706ce039ee1280b8f69994f2b1c494341d79b8ae,
        0x4a3a3b93519015f831835914999dd517c1ae5f5bf6be65151c4a3e1766e5cb7,
        0x318b2d205c4158ea01a298c7ddeef41429a8e50d2ba68e943f62568015f8ab9,
        0x33d7cc1d7f19e5d5e60591fdace9df8b8b54e70689b1e61a6c53132227082d3,
        0x2128db6b072596f5dfe3461a674ac5c2cb00a53df45b39062d61f253d17d65f,
        0x350540350e541eacd786a1d51ca4c69d1e25ba5244a5c424fa2966c9d31b48c,
        0x3ae529758812668f7c3357e1e2faffe5555c2eefbc6555fc0f580d3da25a2c,
        0x55bae62b1ec289781776ce87ef4b548c11306e7a7b34d005bf33a96c4cc743,
        0xb8d746280c79f6d514c1930b7101ddb7743ab8b2ebcd8e08c32582022b3b,
        0x1968191772beaeb87492142d342c0763155186465c044a5d3dcdafeb4d046,
        0x1158bd2e367aeefdfa002ac295ba0b96bb1089e50589a143e8ad5466f4d0,
        0x37c746e760d04558cd6e69d207bffbd9766e275eaa8966185edb8721c987e,
        0xe6e4a16e8870c039da6f60fe24ba5f67866e5c27014d40cd411b8eb56517,
        0x18a039159c0e9dc0256ebfcb086e7d9e7b27b08c8195781d4c0a989dbaa,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshsh24c1_valid() {
    let mut a = shake24freshsh24c1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x6cc31b5f172cd10b3563d72351feffcc4ad7d80f649fd02240747d1423bb07b, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x12dfe3d95f5f4f648d2f710212b01531a23fd4856d2ba23c0ea791b11ae6681 + 0,
        s,
        1,
    );
}
fn shake24freshsh24c2_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7d6cf7f15f5a54b2dfb36d2bc12e65b6,
        0x5cabe0f4d2670ce5fa069b5944176a8e47eee68cbd7d8666,
        0x4cb7e46cc3a62643a7b72d04b6cb99041878a24a68b77c670756e21037ffe3d,
        0x1f0882dd88338667e5a7f4a7a383bb818bb9c841e9d1c433cbab5e1ebadd519,
        0x519f17e05b5ad00ab45402c42115a2c047cd02619f9cb892873fabff1e9cd35,
        0x3dfd5f8707fe7c416ba9bf3c56a25b8f54a1b04758811fe2cf9649ee7f836f0,
        0x13ac80058ca9e101a2ad30039147f86d8155a67aaab54c6d9b7410cd26b86bb,
        0x421e8b16689b63ad0b66add941fd1d586805ada2e8d1b0a2c4df85849101d0e,
        0x2fcdf7dd984b7b91b645509fe15e0d3e4ea1fa26961bc5358dea7ae17ddfde8,
        0x33da294b76b7fe466668a49e410992cb2e7fbc90bfa10ed934374db0691466e,
        0x759db5bfbe235fc91dbca86ac26aaecd5c58b6caffa1661161d3f1c2dc690b7,
        0x5b0e661f25f999d0ab3838253310bc8fca50df45c60df9a32e9362d57703b72,
        0x26d44d251af8b3aab73a8eb2f40463b3d372a564c9322e382cec0b93b24ce10,
        0x1282e522cfb611c0c282cbba8351b3555f68f51ac0c315302924ff867535976,
        0xf2deafeb0b4807c2fc7841b6a5e53a182156f4cc1820da928d9e42654e7217,
        0x5c0ef2321fbd20f87b797c62d2563e7f042d8553cf83ac1f21169a600af7d28,
        0x60a5518b04921b4a3f567fb0dfad56c8d99255e596d688d15a7498c63df8a91,
        0x4b35480dd66cef63df841d63410500f2b34f18b58d1232e67cd7bc59fffa552,
        0x6c22049eba57b15b9cffbdb21a89ae545976e08201b1b6493711e871d76e324,
        0x6f7219863a2c3b1a48458e195aaafc349d013f217f0c4c3b4e487088c6baf10,
        0x74efdedca1c1548f8afdaa1bb3b7148e62c97d66c3edca46b27d55bbe8becba,
        0xa52d211e186d6311c5936c18de7fd09ba5c74ef3e177424f99e6b25019b14c,
        0x7d7b56973a3b89bd68fae0dc944a544875667b643b0782ffbaf65d60aea38fa,
        0x4e1fcac62aad410fd9bda48a1a22cc3e849005b7af47686cf2461751b4b5cde,
        0x34d0edbb452172b4aa9db404908fe7f7a48e5a99b8f0a391c987e60a4e5d569,
        0x58dbaf621b756fde67ce9dca784c7509ccc14a1e04a1543d8dfe34aec6db826,
        0xc253cb91bb13c3142f7dcf0dd1f1e860440ef07912e9aba4978c2a1e28b39e,
        0x2927d0c376059087f5e9d0702ae1a7658931ed605a1d237e1379d3f7d6cf31b,
        0x7a5dcac98cecd3130415d53f537a6ba58dc1c8b47648fa75a1a32ba9352e6e8,
        0x1154a68fea513ca7707f2fb2e5c2c3de5e2271716f7f85945714e8ec600b355,
        0x5cad6a1a0ca636671cb5c8fc83faa4ee6445c0e51be66276cd1f69ff4587e72,
        0x2c1540897956c25be5ceba2eb5905c064022f11356dc5e8add5b88c518aaf68,
        0x70f5e44f07e7f04ad86a9985b082fe6c0043275a57e9c40851374111160090c,
        0x7674d2abb3b83f87fd507f85b78a2be3972be1e5f0da4c9ee02a0828c17c254,
        0x699405a1f36e91616b46bd12a4d9d8abdf2f5cc6d3916abcd1ae65da0b8a96b,
        0x6355e4d9665ba6d00e62773e82936d2e9d7712c68ba390404b50d53c62c4d76,
        0x894f6ba571d0ad0b3b08fb74c7f64fb561348c983ffb962d76b1026e466d74,
        0x4b5eb8e74981943d91d1cdfce7da5c41b9462ddf8a7a2f750403869a3be2eb8,
        0x11ce632d80d92027d7880ad0d323dd27871232ddab296dd929a7d0ec42fd4a9,
        0xf5d2ddbc7141b10f5c44e45eca1f71cdc16d230863728dd8eb8fae652a0cd1,
        0x29452a973083a21b0df4ff92062a46aaf2a13a4fd53e365eb23c21daa1d082e,
        0x3a99d43cca7ea66dd8d7fd7c58945f5076ba8759bd0f6d72489050c3af50050,
        0x1503750d64b8c9d9d99a6705ac4c7cd3bdbb2e648fbb3096ce1f365c4a04a6e,
        0x73f08e7556c584b58f86a4e0130e3b87fb47d0a03ffb10580f1d289529c9d58,
        0x1be3a019f8a560e36365d58547c580baae107e20d07629eb07fde2209dc27a7,
        0x36443da8a1d83ad59029f63f03a0fe244bc6cbc6beb2d37595e9543de31517a,
        0x19833da21c513863d536d489d40ee18c402341685d04ca090e0f42f56d8b27f,
        0x493cc88bb67f3dcf6e71994f0728e43aa3084e424ae9ac972722c754aa8872b,
        0x2e083fd621a7fbd07923643e4fdacb95b4ab3bd2c4f43d3f427bc35deb19597,
        0x66b554aac571c13f37dc1504a3c84929cb11e36253e69199ff336504b48df02,
        0x701ed28661ba1922b7e6bfa5eacff9ec5198427119b9452e711e49bf4f3bc3d,
        0x5821b5cc5f117f521c052d40f46be8a47235521a53cf543cfcf5a9aeb3d749b,
        0x1c905454f6200a64ab1b742fefb8df1d29cd1fbcc3b83063553e5f528d86283,
        0x1611562d7f02198fbd2bcc2d1e47617c209bb517d746549c043e3ba06ee011d,
        0x771d87dc0062824e8586b356ef7e8c79ad1ab9c7afdea0b8eee2c9f84522805,
        0x2caa0c0bd816a2dfca6db49c23022c7cbae5d21442360ffdfab16d504b951ca,
        0x740e5e56bc4aa9d4dccea3c489c19ad4eac5fc664ca0e7dc955c83100df64c1,
        0x5ea5de8764b16fe6e6bde3cd8e458b54c772b1d27f33f3369450b0c5f5d9f88,
        0x34f5ffa16889771ffaf9d749c38a5937621498e6cab6d3b3195f296a44f220e,
        0x366954a51ba3c47339866bfce653e12da8eaedc500dce498de63ef4d44eb8cd,
        0x393f967da7ec42ffaa6947a5d1119d0cbaaf2222d26100b07653e186a12200,
        0x8ebe4ddd11c73b35533a7e5dc8f6f34c93d16740ebb9839ef62ebf0d09392a,
        0x61905de26f4593ecabbb14d1b712e5587d77955523aafff94d643c9bdccdf88,
        0x73cfffeccec7ec3d0968449582097de86370dba49f9f7f958b1d6eed83760c,
        0x608fd263b952b1a5f776c1127b0c4d9997ea9e13a88fcf1029646268bf3a418,
        0x3533b05564447cc6a9382552ec66e1157ff29d06478d7f0edc4581735f7c037,
        0x6834cadc301d45cf4394a41c22f23a7d5cb65553da9d6833f44ba7e16ac219c,
        0x17e88698c40408059efc442b924dedd0a09af98e82369f352a743cb527f4c1d,
        0x7c6fa957552f751a3e9b6dae87703b4523ddd6b02e2e54af7487094116268fa,
        0x12c4805ac00fdb086da0a3c4deb5851c3f928bc35bca202ad6ae1a51081d4f4,
        0x603d89d5385c74bd876f3f8c68f12dccdb1a5ffec7cc462743dcd166aa1a4f3,
        0x4bdc4b9c946d169131f848875fa7c15701602132ac33e30c75e1f52f4afe039,
        0x4acd410b98c73295978f8bd532a2235380bc813d265034084f1df9700400766,
        0x39c8939e27a7322dcb9d5dc0284a85aa3fb673abcd57d21b9c3710cde275026,
        0x6f3f39be9fae55e64fa4c8572b40b1d7f0aa79aa5865f8fa08b9879b9f55f9d,
        0x4a3a3b93519015f7f98fb552e836a9692a1ef58b4cf10f460237876ddf4d323,
        0x318b2d205c4158e3d948ee8df794fa87642053d78c7b46437b27f2dd1b10bdb,
        0x33d7cc1d7f19e5d0fd384591306042b60624c4850f7b34ad861ceca85a10730,
        0x2128db6b072596f515a58fabc127507c4b28efbba8f36f3df6ee2c111ff1391,
        0x350540350e541ea3a614a060ac64b283489c5639e8aa37af56689b9ce7676ba,
        0x3be7bf53b1a53119d8f392db3139dbb46481358a63cdd77e22dea3c084f7b8,
        0x5669edb1cf48d9a7032311cba0e15e7ad03e87a4445bd6d5c7c0864ffec1a5,
        0xab480a068a33dfe24d12321fe352c190e5983a9628a19204e77dbdd6de76,
        0x1a779d0b17841fb012aa9c7c69e7a0fa8f4715a7049e825b5bae0816f585c,
        0xadaf28e2dd571d8f5cb77758c983bf2692468c32898d662e577b39071d10,
        0x37c746e71f1dab804ab17f77703086a52a5d3e8927789f71cc5b7d5bb4f73,
        0xe6e4a16e8870071d3bd3af3632c15877e3062733f6cd096806ba9283ad98,
        0x28a039159c0aad4bd7b4ca9e64d88597f17abacd8a406a08bed3b9efd7a,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshsh24c2_valid() {
    let mut a = shake24freshsh24c2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x6cc31b5f172cd10b3563d72351feffcc4ad7d80f649fd02240747d1423bb07b, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x30b6b48fbecd02a8a0bb208fc991f8fd77abd574a43c498d52efe34c9542135 + 0,
        s,
        1,
    );
}
fn shake24freshshake240_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7a6140ee77c07b8326fbd2f553dcda42,
        0xe297a49305c38ef703b5425adb7733f436750e082f793af7,
        0x350481257a81226f8161468582bf7cc6de6522aef074dc0c988a14ff1fd8dce,
        0x41448cd385f2c1a2ecdf19417d61e066f8f423c1a076bf0c092353b835dbe5f,
        0x2f6eda830bcce2233351467e7f2d904e26f86acc1166e81eb9c1058f87f717a,
        0x5b356c2ca38d7e242bf6da6d8a479a71089b79bb566e5b604a44b4d65bb7095,
        0x74225f75ebf45b6a7a8133c8380cac8288f69c8ca7a2bbb349eb6660ce34499,
        0x1aeba38cc27ddb6c58fd6d270915d9beebbfdf1965ea30df42f6862cfd4cf3e,
        0x40e0e0647f874fcb4a1f7ad1b369136e1a3de822424862fc379a38058c243a6,
        0x6c648f4e9917ff85eb27f5e93d16274b6fcd522a24f1b9faa5237bbbe2a3529,
        0x32011b44061e57950907e306187e90211cc00bc8e1738155bdc76a47eef71d2,
        0x5ba787d5bca0a36caa5c04a022a7fe8b77e73cc4fe3dd5fbbd754d32b8bfa5,
        0x6192a328da7b80d6a131ffcf6044b9cd0fa4d385d2c18e2a89219b9a5dbbf1,
        0x5b083071fcce7db9c9462f50d5a39805f5cdec56af8abcc2d8c94d575f1b5c0,
        0x2260a54f3753445b31081fa8be6fbc7fac2cf37c14e02aa5de5881ff1783097,
        0x416846985d5045562df79d9735bac48b52c8ff1443c78c5bb11f53914352878,
        0xb44d260365d7dc7cdbf9ff85049ced06c90963887ebfb5066fcda5fadcc10f,
        0x1adbbf065814ef9b2c6f42b1c7b61ac7d8c67711337fe483924d429110f1a1c,
        0x768f8eb4c39852386955c26da1c1cd381ab054fc503f314c6655bc76cf17918,
        0x4f624e570e6c75ad26c4c5ae0a99391296dc72b67ca16ea64fa58aea5d1a90,
        0x44892bad01ff0cae2e0ed8d0823c5739b5c0052034d0cb40f6e7bc48a0f2574,
        0x7ab140b0fb415473cfd706eae4535951fa03aa8cfb727806afce7ec169b7325,
        0x638b608348f34a89a977f8e719d72148257ff96380b4380ca81e07e491b0e89,
        0x4965c60e9f03b96d595e9c0d1a14effe51b9897421c039094420c4d337b23c8,
        0x7af13517d59048ad0a0e095d284113ba5d97110b8afa917bcdab24ef0dc3411,
        0x4b35786b32d157781ac20e2e805c270252da5e2123d1564311be47075455191,
        0x18ed52048e76d87670ed76b1021454a0042f637de43eeb3d3e5b8ea185753ca,
        0x3f7bc0d6ccc1881d2ba70934c1c9d1df032a531e758b3201e2889877d4e3850,
        0x17bfdbf0e8e76ab3700dc3c2d6300c6dcccb77e6b9537a54d0d396104595b7b,
        0x32284bb623bf85a7b9a788b6637fd0305c7b5ccc5e688230260ab953a831531,
        0x74b148984a521a62d543acda6d783d3d17166cf52b2cb3fb269ce8f2ea9f562,
        0x4b32601a6ede160a672091118c87c90493ae213e8e4a5d65c545644f2c9e826,
        0x4d9a1dc693cbd6e72edfa418f996171719a337c10d10761ef2817770b721ed6,
        0x1a2f384cb3f4e23dee435d7e25723ac843e479066f3309ea4e96f972ed4dac9,
        0x23e2bdd8b46c9684c0b4cc173bd0cfba7591769e490ebabee575efab0b876e9,
        0x74ef5d479a5a4aaf706a4054d4b61cf8c0e5909eb3efc7dd25d25d02faa0a0a,
        0x7042257ebeda1b13be2644d83a5a98738d2b844657b6c6edb7b513e2a67a381,
        0x1b435fe178a97eead080bf5ed22115efc6692ffc18ab4aeca5a89812b6de25e,
        0xad50e2024dd60459a6a3091f598b85e8fe6fbb39234581593fe972a3655e0f,
        0x57b258007d5505a5a78d5cabedcdea806f62eab6f82200d8a0fcae58aa6faba,
        0x7ef1575217d47adce7b41518f3bcf00eb117d1bf6f75e77e482683166feec2b,
        0x10b20ab76a5b81add1bfb350670bf125fa841db67ce429011ea9132c17fb566,
        0x32c59869dc566a2b46ebfab7715fe5e031a406442396b1374fb10fd3d56b566,
        0x4f663cfc32dc6926d99ff9073460c74752e1ccda1b0058f9b604bbf03b5aed3,
        0x12cdba1e3ab3c5c0d38f432c7010f56ab2905a32649474b119a5641cf9b3ed7,
        0x4fb0b55ea142e720057172d24ca36e1152071069a360a729434391f8ee9bf76,
        0x1f407e268d537278e87f8b6ad0f49d2bb407d359150110dd8a40b55806c066d,
        0x725ce3ae72e0269cacecfef113edfe3f39c6296c89e8e9e30e61e93f4cc7b2e,
        0xe051bcb6203f1b9d238176875811e5a4e39378d2399db5a289f3de80a79ff0,
        0x4df44b09c445f935153f86f08c21978e158e7e7bf3f3ab0e8dcf48ee63b849a,
        0x7b05d244e8bc27480fc342ccf188842e72a47757ac1f0b64faec2887cd0b4b8,
        0x2ad959d6c89be8b8ee119ec9f6b96a64354bd14da3e4f2016907d8af97f943e,
        0x46c0947ba102b1143af7583bf666e34c380be6ddd0f08c749b4a07040f5dca3,
        0x1723889f3364bb738194d4551ed23ecb5947ce01070eb80a7ee5e95e287523f,
        0x3e94461c90ab953e0ebb5dbbe896dd5d52ef593e6f9619ce7f788b185dcbb83,
        0x518347c8b3caed43469e71adcf0c60605dc3be3d8abdaeeafe93a1eafd4e1eb,
        0x52b5f2936eb4e4a15c828898297dc552f1ebaef35fba42660d8a01b6c81a6b7,
        0x358c7df1076086a87474982b68582e2494c446a76599a560ec9ee6a1f44ee85,
        0x561c837d928b053eb88a140c8e04ff02e9a955ce472495c6b0d020cdf9302be,
        0x1eaf0d033a500df73357ca10bc76afbc1c277b1ebbb47a906c19b03dcb1736,
        0x5674703a9d3e5fcdb2bbf408fe643abc9241b4c0f6fe924cd0f3ac432d0368b,
        0x58398ed2ec51e2b1c0e534569da3424c0cb604da71a2017903f463004199600,
        0x3c886eb190679bd416b292fd4cc9c17fc56cddadce1dad77006d0bca98379eb,
        0x75dd0ddebd282d2649dc22c4185f1f8f059f3bdba394ac009b2fb2fdfa87874,
        0x432cf8f501e978ab2d9d5a674b22d903edd224d51ff3d0e8439dd37dc22f6e3,
        0x660aab17c6758e46662bc91455927c34d08f60e205a7c4fbc01d6b21c0dbb30,
        0xfcb06e03de8670c40310e0f37133e7b6a00a5bdad388073f81381417ac9e58,
        0x7a4998d6cffe5dfd319910bf5e8ce57b26cb653f2557d9b5c6edcf59be1742a,
        0x5b1f4f6330d93bdcecd89df0929688368569d21edc92a47ebf0e149becd70ce,
        0x3faf1c51a5f880e94a17182e59c61c6d4dccf6a9b512fb1c59b9ce65448bb2f,
        0x3cecbd954e4e9ac1548afd6fabc7c13333dfee40acf3b55fcd9c195cfc27ca8,
        0x7fafc22543f14485bec29d9672db5e2f1cbc465268d8d4c1f9153a3770a19a0,
        0x51c7cc5297690ad17baadf4b5cfa53c1cf89940b3a1af6a03dc00460d97bb7e,
        0x30f4ce9afcecb7e0012d9869b9eb179e0826526ed9ccd1673083b6e09a5eb26,
        0x23f9ddd97b0f5b56ff30d677470db1beb33f9fcb815e761899345747fc40d90,
        0x3a73e7837636eb903fe0f51acc64a02eb433dec34185fbd34140821095cbe08,
        0x2297be1a787deb7bc4071392793d5dc25e9a702998a01678ad39f18860c2c0d,
        0x5df97b1d8fb2342b00343f377298c2174ab28ce86d67e86d749154630b6ce41,
        0x199aef07829a7bbb7686823e1a3d8e7a504efde069c6e39261c0c932ed10bbe,
        0x3ad7cf350d572036d71ef8447e5d05239721232f7a62811c6523c966e47c6df,
        0x38472b8c35e53316283ef1cda944997a9f1d2e67a5c80defda63fe1d72ba83,
        0x54eb172cc7c67b9656e6fc0873821f99f01e4ba882c1de9debd958a337f1f9,
        0xbed1a4e5a7d63a40448360ea6be0e36d4dca91e2c3660c4db59b251056b6,
        0x48aff8d6127f69780c6d0b983d5abcb9b24df8a1ce75133e7df13fb04541,
        0x19a190e05a21afc428e068b5342359aa82d85dc9a5909452badbc7fcc5d10,
        0x291812f093f81343d10466ff4045bfca64d27cc1c4cd6a4f4b9e386c3ff1a,
        0x2f96f4a9071ce58808bdf4bad43ed02a928398ec0e8bdcaffc73e6e7f80bc,
        0x8c6cad837b59520e55a9110c7eb8bc3f78dd55fa99c7cac44476a14317,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshshake240_valid() {
    let mut a = shake24freshshake240_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x7c90852d580bdf1ae10e947d3a3da2cc01a26cb80e23df94d8ad1538236b3dd, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x74dda24fff6140c935803a551d560f40df3cf381d50022d68e54f2dc55d67a9 + 0,
        s,
        1,
    );
}
fn shake24freshshake241_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7a6140ee77c07b8326fbd2f553dcda42,
        0xe297a49305c38ef703b5425adb7733f436750e082f793af7,
        0x60cdaa42c56fd444d8a52c21b9cecb81067bebd63c1d66e372d17bb74446bae,
        0x595a75485d813a03c5c216cb59e85ff82d67f893e51d6f13ff6470b389f61a,
        0x7351dd9670a2db8af5faccf731b78979e96df6e09244f716e4f67260b833de3,
        0x5610015a5031a6f8eb6132f45fa8dd848c256cb48e96dd1c47da4a7e4c523f8,
        0x856c364fff025889da3a15622c88bd27b7e62ff96b07fbfa40de60e7d4d1cc,
        0x6fe8aa1c4eccdf8904e59cdcb604ba4a7c66bff273761232fe8ac99b888c660,
        0x20b882c6d3345bc41747823cb3466d9c08d1cf2d4173b936f11a99803326ccd,
        0x64759cd2624ca9b95a4382312c2237db0c7ce17197e90df3b2c813a06bc99bf,
        0x5a4df3e4c68aaf90e352ee50e7e57460d4009de1082ae195b311442c15e1ee1,
        0x489b7485ae40b014dbe1f5be5f8533049fe9399e4c3d8f39428daa2075a118e,
        0x2141eb6d01c39aa6a39c3092a51d2ab75f7b2ae11122f0e961986031815a64d,
        0x7bcdf2164216749b2b744a384efa133f50d9f011af2d6ee58c44be6074b74f,
        0x51ee39250f376223ca84649c85ed6b0f5648bf98ce2c36cc6a86c0c416f40a0,
        0x1e6c8fd9ba63184f66ec1df67d4cee4a73ed70a5970199f600b3b00dc89b317,
        0x68ff35bb48a7288cfde42206c2e7dfcbba1f0bb972697fe541a7e779e0e5062,
        0x472d9ba2e0b36f96075be667364fb67eae8c8667bf3fdf66b5f24e9e929fc80,
        0x11846f336aba5089144c943f4ed856049e1d01efe708686df24fb6c53657cff,
        0x6f4b47dbb4d4093322a11ccd5042bc78c02882a2ee75083509e4bc21fcff3,
        0x631c8203b748c32571014e5bfe182976898b99cf873a8cda3cd59da1aa9ce08,
        0x41bb5cd7b9d1137fbaad8c7774fddad5857bfcbb40868ff357527916f6c5d25,
        0x2be29acc9a0a08bf07f2f1d6bd90d2ff88cefa3c1df3885bf6c814e007d8c73,
        0x1a80d408ed3aa846cfd155bd18699a73f2c3b194bf116ecbdeb1ce60ab6c7bb,
        0x18d5483d9834b937184521604fa46dd5b3c8d80d078467fcb21b23a9cfcc7af,
        0x70e71889e2e0065adfa95fac103da87c7078bde806debb7ddb3ea09d6d842b2,
        0x58003a833eec9d3735b5232b35355ad73b20bc36696029b24d3698446aaee78,
        0x3186e7a207315d83151c7df248cac782a9ff97e219690cdd7511c02f264bc39,
        0x1d81d765cca0e614d7158b0a2d01cfb1b488de815b98fa75a9d4b2983a8b03b,
        0x3d219049ec711587c7bde427c0ba880b72774262f7344c5ff8407b529cb34c3,
        0x60f3ad8c7db699fe8bc23c35adf69d55c512fcca35bcbbfaaa8924c0603e12d,
        0x6ae846134e78b016cf6179f089fc5a42e5d6d3908da0bd96089ef013d28fb8b,
        0x7c5bf48171b2bce45fcb834cad5889f35165ad3fca887e1db9ffbd1c967d615,
        0x49e388b4669b4bd2837f49f6040d0c2007356af13fe37eded3f3b6d7bf4fda9,
        0x1dadbc689ad328e6b4dd7da1745122ff3978d7a62a6f795d98710f157865016,
        0x697a982f8ea76261ae8fc1213f2f510f5165eadd98a77d7af912b4e063e246f,
        0x476aa82e7aebaa4235040de13649546e97dc77b0c952d9fe0518be41c72c33,
        0xd3d7090a4a9a140aaafd1d8524c01500376e6372c3b10f8412571d6bc4cf64,
        0x4692ae58fdcb7064d7a7f0cf80fb12ee4e91beb69512d02b0b0c2860e6b5213,
        0x7fe0f66ba9883ccdfab89ede777b3f4a4fd9bc6a943c9c8720fc76b0f7441c7,
        0x3abc33fbdce3245e86d9b200723ae07db9439bdc06fce768fa028b5d6ce010,
        0x6e3f0c24279db8dfd986bec436658dd4fa0cf101fbd8b0c84204cbbc0a3c0ec,
        0x2b7c3bd6eb6b764b4eced2b4b726132577dafbaceddc4a9b1be21f7a4cd5e26,
        0x6812d10c5f86c817e657d460d8c475fe56f6400fd89b2316028c4babbda6e16,
        0xd5099e9cbca85132ea36383c267cdfd8f53b992a830265abf47b21c87356ff,
        0x2a88b9128487c3a44b6bd4da90f40a8fc33ca664a1d9dedce810b2e45d27786,
        0x4f56b1a33d6b758d9f56f241b0b0fa02436cd9d0b0e7b5cd5f2de1fdd692fa6,
        0xd69e0ffb71964588775a280b0cc982bf378f2be30ce35b2d6b9d1ab53d7fd8,
        0x7e1c43f230d11b56a679cec0aa016a190158c97c132b2dc475b268b47116024,
        0x3fc6dbf74a6b82b5599f6a4c06beb3c69474b7f821eade6f5923b9f721227c3,
        0x3d3abff4ceaaffd134c9d340617ce288ed78d92d52634850663c020ad5cde34,
        0x4f7ecf971746a4f5402a7c656ce4a715a5918a1fab8f78e7956750956029a9,
        0x3238523cd12c07a961e4881b83061b032feb08a5033635dfa4899484759f75d,
        0x1723889f3364bb78c8c8db6e69da9313b1e5c91671eae2f8fb04670eb179812,
        0x3e94461c90ab953ef2af27a5fdb49272d3612f30921b651bdf938678f8ac8a4,
        0x518347c8b3caed439b0a06662a3d7053065788e5e6664689b39d53dce5a8926,
        0x52b5f2936eb4e4ab5dafbc3363fc92aa925ce740fb3c4bd3cda86ad9453730f,
        0x358c7df1076086a804d131d5f854f0c521a4a556f289541ebbc89371751d21f,
        0x561c837d928b053f355cb6f29eb9f47bfe0f64166d7a2037298514937f4879e,
        0x1eaf0d033a500d545f5a7f26a449f53d56941b401dfc0d734a21316587dbe8,
        0x5674703a9d3e5fca67939de2b3e5c46d4a6a217f47520ba918c78349440f702,
        0x58398ed2ec51e2b57f586c54cf242c5e7fae34b62aa8eef9d4a68bdc12c2c4a,
        0x3c886eb190679bdaccecf9f47feebfe9aa0da64c22f6ce82fd7adb69fb17495,
        0x75dd0ddebd282d20e8a0366290ad796377d46d86c6b656c909e38a1f600a54e,
        0x432cf8f501e978aeb98aed477deba66849ec17ddbb4bc8c7e4ce81461e72b2c,
        0x660aab17c6758e423af8556b85ce04d35cd35cb05e18702c14e6005b950c911,
        0xfcb06e03de867091c2dd08fcf84c2e8ac5a3e47fd9a2c613184b221ec26841,
        0x7a4998d6cffe5df06426cee55aaf9c60e674d573457fa1a570da8116d9f6557,
        0x5b1f4f6330d93bda398364613f0cf4772b1f96ec3cb30acebef767c3faf3b56,
        0x3faf1c51a5f880e5877123f0ae9a27990711137c5555a1cfb5e9448d1ef2845,
        0x3cecbd954e4e9ac0ccdce43cfe4ce1816ebf34b8fe78952afccd0f8284d49f8,
        0x7fafc22543f1448aded4b39dc7a68e6ba22050ab39ce96f54fac71198bc61f3,
        0x51c7cc5297690ad744fdb9a1292266f2f8df3868daece013e12343ea9a3acd6,
        0x30f4ce9afcecb7e51d22a42b0c55b2f8111c0905bf4f39799fba7115d55cbbf,
        0x23f9ddd97b0f5b5f1e7abaaf731013912c11b30a5290c44fce0838f68387efb,
        0x3a73e7837636eb98d39ba3e959252c8b77e8106f1516626590894ce5c9e91e1,
        0x2297be1a787deb75acf3f8e70937d16fbab496ad23f24a3fca6636998a36552,
        0x5df97b1d8fb2342f1b80e6aab54c8c3c7889599fae614517c2f6f047302795f,
        0x199aef07829a7bbb85b84cfdace9c4b32381815ac9c38ffb143a4e033109afd,
        0x3ad7cf350d57203fc286ade8acd7ee57171154d48f878c87d516a30049b0efb,
        0x3beeb53ecd1251e17915655d18f261de9ce4011f658c62875e89ee81949669,
        0x567cf233b4ac5cc401dd8794691db4ce4484268f252be34199c76ea3a3cbf9,
        0x1a8a1e4a3f120614e7cb4540f7bd629047c5bcff7aaa312db66979041b3a5,
        0x7eb428341c26bfaf4c041a1d2721beb950a8dca368ac5378d080c266b6e8,
        0x9620990c9a08f7bd16ff877be4f5b8be166df4e6558e75da45a88d74ce46,
        0x291812f093f96bd3b918ee8881e4152822245931c49c078f5eb1e3bba3e28,
        0x2f96f4a9071cefa82dfcad7a3b86ea7f1c2a4bf2deff6f2273ab1cb123f66,
        0x18c6cad837b41b2b45c919efcc85cc2c80b83da1c86d2b7b1f4f11b9fcb,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshshake241_valid() {
    let mut a = shake24freshshake241_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x7c90852d580bdf1ae10e947d3a3da2cc01a26cb80e23df94d8ad1538236b3dd, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0xa35f712a3254b9c8eeb47efccf14bdd3ea3a6b76cf4ff51a2979ceba84f4f4 + 0,
        s,
        1,
    );
}
fn shake24freshshake242_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x7a6140ee77c07b8326fbd2f553dcda42,
        0xe297a49305c38ef703b5425adb7733f436750e082f793af7,
        0x41db116d44d8967ff3e12ea6fb337119f4bcdc203778705c0639e5f297a0048,
        0xf9941824b6eed40710f24098f284f827b1284cb713e3f668af1d8b8285b5b2,
        0x56eb91aaf9573ff1c83041e591de1cabdd95b00740b4d961b89c40a27fd1c25,
        0x7fbab882ecfe1473ae0848f3ba067d06c8f885b3ad82676389bad3038512bc4,
        0x53c4d86c20e753fac45c4f82001cb28b2b146c17f257cf9f515561d0566db2c,
        0x6c7da5e0a378ee86f29267fda824e46a69a995a398568dfb7afa94beb6f50a9,
        0x624478e3af92b27d7d279dbd24f14010976bf598900c016a1049fee548e074d,
        0x19ac7e0274438ab5aae03acf7bec66e55d2b2be81899f92251b7f33dbdf7401,
        0x287dcd42506aca44a583e00fa00a0261e34270abbc6b7ccedcdc7b22652fe87,
        0x7702100f96f7a1683aa248a15cb04246766bd106bcc141c6891043a223196aa,
        0x2b0aee62ba9a78562fba73211f7467dada38e96511793c17cc41d96920f6fe,
        0x7721503efa9129b40ff2b95913ba721a647c90d050d1e4083f6cac268202195,
        0x72b5b72d8db87142e6537aea05777d4e780c79f086631f4563ecb181a068520,
        0x42ab795fb5fb28c7b64687cf9b292cdc84e8c8bace2581e47a7d27a7ab258f6,
        0x3b389916a419eb1522a69b535b81c862c6e78406f0da1936c282958f4f1a0fd,
        0x64e28d7ee04598e6ac70569eebb6c12cb1050bf263aec7267408b0483607861,
        0x6a1950c19dcbd5add796567c7e1ee747ddb95c193c49b95fb75194747da70f7,
        0x7c0aa2b23bee9f5b25dccbdcb00cfc960e50714e9f3a8c4f700ff7d13d44acc,
        0x2d2a55c5611424efd00849c31648b226da4ed39f50e9bef4792c8e93a87222c,
        0x163d378a6494421b19f7485e34b3aba45369f6fe165322439bcd9b9437d7d44,
        0x1ce013b7446464731c990bd47122b0bf0517cca4a74752c64d3e1975520bf8f,
        0xf1fde3de2a4bfb67ae297c4e4c51b94d7b7793b94a9d9f421f45d025d68f18,
        0x1d2837012f5c8431a71881494c3f332adb2fd221b6bfd82ddc8f26aacb576ce,
        0x164eaa94c9e2027c3f9cfabec7f601905f95bd3eb38e8c487b1f1d846d470c,
        0x1353eaaab447db120944d75b0da32d9efc51e34ed10fd53fc123183c7bca914,
        0x4a3269971da301b27e59592e8851faced1d883cb5013105e8b8d9a485f1a88c,
        0x3c16058f41385326fc0d694d7bb3af700da9d3dbc04c55421e05725434ff4c8,
        0x22189489d4f07fab44246d72accc0be9791b7be1acdaebd02b1161910be65a5,
        0x1795ef6bf6dc849b73e33c51896cd350541dbc626725f0b02709e0b7be7fc30,
        0x57836d4a1e49fcac1f953ecc4d0465da0f09e7b32d807b2b0f9da65aa306af1,
        0x1fdaa105d564372a2fa7d7719e126d48d385adc24437c46b23af1340ad6b120,
        0x510088acf01adcadd8e1394b170b09905f89ed9b48ea5f6d4583d55278bf84,
        0x323c10004b3f33d93e107570c42b97703367d11959ad19f1a48beb3757f0249,
        0x6cff88b8b0426204db31f8383e82efad4eac38bd39258996765ca43774dc12e,
        0x226c04c6f30f7b19938b98fed311e85da7d0db35c57c243f000011a4b7d9a05,
        0x413d24e65b34830cf9ee8814f604112d0ea4411399a5b25cf4404daae448eb4,
        0x4c8d7556ba995ace0f85580eb1e3dc8a234a53dc38fc48cb2aca65d9f427b0b,
        0x4354209b6ad965e4520da7b7af9dc9c240b1622387353b8a7049b52ae09d3e3,
        0x867e7a3b7609e53ed051fffdfba2bf3919f51e17a5e48c6dbc14493267f017,
        0xe7e5e18be4c5830e7278a637fbe7efa92b2eb659c4bf422d9ad34c4518c78,
        0x5843b8b26466743829086f7fc9ba78f36af815f895eeab8481826b4cc19acbb,
        0x4a6120f6072f54957e93139f6f5649d7bfb69d6e4c61f1261b06e5d154355bc,
        0x4102dc4da1371b25a8d4a130c4dfdf46cd63708521a163847317ed9dd15f94,
        0x9a187db27645c1036c7b89f8eadf057b3ef538ce973fc342984ae8311f1c2a,
        0x10bf0078b79b4f34af89328aa3454e44d50e192fbbed9c8b40df304fb43ae33,
        0x221e0b995536cecda763d810d4a56a783ad331feb80581e64a8d1bb9ad1a512,
        0x2568266b22595c5587a4fb712e9f6baca975a00f3abb8abc2a23b3a314dcec2,
        0x7d3fe06a4d4aa07290538a931abc9c15574a38fc98aefe9d75a92b0edc656af,
        0xb18fec146ac1a9956cbb84cdcfe908e9968c68e224a36b28a75ba474ed91b1,
        0xde49733fe1a05a5b22db2a47faa0060ad9af50c9ee2f00a803a725ab709fb0,
        0x7eb6e7c2ed0ad2fcb0dc8dfcb77b34f882f097a115112bcf9b5eaf3522fcc60,
        0xc66fad372256688e0f448a094534883ba2dfa0b0628390642d4e93f96b2002,
        0x56a0b74ea6e2d0025940b3851c05972b992b9e9debafca14334150a82c91386,
        0x590c045f643fe2ff138d52aab98dc10fa3e3544339a0cff19f5e9779ad2d926,
        0x52b5f2936eb4e4a5a30694686698f14ea1da68033b1ba7ec10380364e5ebb54,
        0x358c7df1076086a931c0f26d9f1e21873ea85a0a429f2e228d409c57f7b7d03,
        0x561c837d928b053057dc03c172ead1d50032c9f26a694738d1b4efed2e5b006,
        0x1eaf0d033a500dd665d43b99e13c33e09d2746192203ca3da7d1299a368ab9,
        0x5674703a9d3e5fc428069ad45b0b21b732ef44c9f8a28a1cd306098ae052fc0,
        0x58398ed2ec51e2b9a26f2f69789a8fcb5a5f4009c4f7c478ca6b8ff3235092b,
        0x3c886eb190679bd2532f7bb2d7609425ff70d4897073417e9957cc9d8f13ec8,
        0x75dd0ddebd282d25551d7158244c92bb7ecd90f3a96a0d156fa1e8009e0d158,
        0x432cf8f501e978a78a6b9a6328555e7382a7840984823069cbf8d393b7c6ea8,
        0x660aab17c6758e49789fa8765de9092f72798facf0927deda46bf6b7295dc18,
        0xfcb06e03de8670462bcb286949869f0e3407b6d19d3337fba1d8c92c718763,
        0x7a4998d6cffe5df1aa76cc2eeba3931e55e1d284a8925d7066d50d780985c80,
        0x5b1f4f6330d93bd7675945ce1a18c2d18c402943f9f7b249127dd2fb8795a87,
        0x3faf1c51a5f880e5a83260be21eebe16f7155eb181f0480a35104c86cb20956,
        0x3cecbd954e4e9ac50bef000a78072acd36a1a142972d56f8cc325be83cb7d2a,
        0x7fafc22543f1448ed352aaabe3223c0b5af11b2e05055ebefa85072dd3b4953,
        0x51c7cc5297690adf7257444468e7fd042669b77764e1cdf158e810434a3ddd4,
        0x30f4ce9afcecb7e42855b12b1914968dbfdad024c20c4b75e80e98f9cd615b5,
        0x23f9ddd97b0f5b5eba641711d8931d0687a536d3f67272d9d3d4edfce252cff,
        0x3a73e7837636eb9f9aefd6c11771735c963eb96de771ad3692dcb5ea484638b,
        0x2297be1a787deb7d613769cadeef0787331b5ca5d2a193a902df48258f08f5a,
        0x5df97b1d8fb2342f0ca112f628f5a6522640f40bb3e423bc9551a8cfaf7a410,
        0x199aef07829a7bb71d98be035f0f00773b44da76bb13ac8bc083f25035ffdf8,
        0x3ad7cf350d57203586d809eeab8e4b9af508b85284ad543e1ff64567bf9d73f,
        0x3b20a3e2d87387fd0695c672c875d012cd02818fe05990fa02e0eabb4e3416,
        0x55032dccbcec2e9ea9d55ff2d1e645a0653bf9ae12d4f9303d6c5fed71ea27,
        0x10bcd44dfe5f08a3f9dedb4e9a4bbc51c8cdc97ab73f435959c90ba49ef34,
        0xf9951dd5dd35ef49f9ca0bfd7080d16043d18693977a8944df63c4806f77,
        0x3afce9d15d5bd8fec2b1286efa216939fe1174b8eb9a8e13aa642354cba3,
        0x291812f0920c82bb472afdce10f83cd39232f3c151f11ed7fad734662b9ad,
        0x2f96f4a9071cee2a3f590885f61ebb497369707f36e1bae24e869d5e784f6,
        0x28c6cad837bc66ac78dc1d9105e3f803d36d8f2e4cf3f4d58061e7f4df7,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24freshshake242_valid() {
    let mut a = shake24freshshake242_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x7c90852d580bdf1ae10e947d3a3da2cc01a26cb80e23df94d8ad1538236b3dd, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x25e81e9e8aa68728c1890f353994f06227c9b4ad79d4cb014582096489bf45b + 0,
        s,
        1,
    );
}
fn shake24live0_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0xb6dd5fe33a6274c8dbcced9bc39bf506,
        0x765948433c89fcda8dbc647e378d81620834cc641146a279,
        0x61bb9eeed1054068f8a1de49a75a8feef816341a5ec8b7ab87dcc92cc4fc5d1,
        0x372a1cb72960466214f65d180969f8d6c9d4afaaf7d1307709b46d5c24ed255,
        0x61da6c8733cf65654cd4a6e6e4ad3078ceec9de99068f0022746f62f542d82a,
        0x33c7f424611341df32c5ead49192fab556586bb1107b5e54cd8d3128a00c48b,
        0x3d693878f82127efbeae90b8c72a5ec164fb41adfca26c63daf29e16c8f9777,
        0x184bc314cfef9891983a087c2a5122c3f124e21229d510cb670c2da40bea4c0,
        0x153acd59484cf5e0588dad5867b6042e0e0fc5a8180b39273b66bb4c3df0dc7,
        0x4979948224939d405452f23b08f4baede7637d6b641d04ff2c79b7e4c2a7eb2,
        0xce111a4f12714f93d26b75e9251225f56233f5a7d6c86084c89269b271d155,
        0x1693f6cb3d2e6dcab3046cb755888945eef66994db5587768bfaa28abb61c7e,
        0x7bd76fcb02ec2731bae1297bfd97c735bd546c639317704a289e4e2b01ba3b1,
        0x56ae158006a712a8acdfe3fda321902a3a4bed4fc29677e0b36ad7efd9da098,
        0x6febcbc05cc3152cc4cf563f84f15dd670371f2c193f1cd4e42efe124a7537c,
        0x203a1d0f3caadf2a248174b74af545b81db630f582bb7b1826d59d0b1cdd9f3,
        0x5b057308ae2d2b1118edf5ff3bd3516077f8efcbe686c652575036c12a89f48,
        0x6611202d27993182e86d9775871ed334928646263314896b70910b4a441e0f6,
        0xb5bc513f8170ece6565e41c1f5f394c8587206947d5ae85c6909819455955a,
        0x2fa8a82c8872a575ec0ef0b2fc1f7396fb2ff6f6446034d3081a3288489834c,
        0x3c880f5f683f09cfef4b3193d734af916bd01fa0b7c7a8ae6f418f2b1b50e94,
        0x4d017f3a5126b7e0409a1867b32203d00eb6b3c2223d9a361ac3aeee49ef624,
        0x90f2e73608d297dcd0646e911c3212871f51356f0e495e2a12201b444a97d,
        0x3ee559ac136c9e18b43ceda938a393ff7f6d85273d7c3da8afdeff7562dad29,
        0x29243455cd0446ca762d11cbb4ad7f7736da101886c52bd472dc3a55f098e75,
        0x2d2bc32d4e1abf193edef09400a789940b57cb1128e2f2c79ecc9860357494d,
        0x25b2bda2111411e7b918040a51b84647fbb574faac18023610b68df5eac3d7c,
        0x36eaedd2e7a8675bd81e49ff224d2d31f1ddc44515f75f4ff41ecc1308fe3bf,
        0x288c14d6e0f36ae5b6b978354e11c326c7d4da6a74d3024be0b709e03fb06d5,
        0x4489954df1f870df21c106729576ec23bd99f75da45841afefb58152cb97a47,
        0x18c7048fe7d5483910eac63c46bebc6e0ac9c39293afa38a992bad4cc3da26f,
        0x73990a4cd1a5c8e2920b846905f0c1c178b868f5d3b0722fd20619f611f6068,
        0x4e0d762524063a42490f1ca92ae5d2c64c19f2d10129ea764e7bd20d55b407f,
        0x9f50a8191eac4ca5b7f17c988c4cf4d0fa7e700b651118ec3bf53af8884f09,
        0x4e88fd53d45a98c6e966350af71ac1e3374460fc535a12c0685b2ebe4bd117b,
        0x4828bf905037b6102061e031bf3d1c50f57ade10989289febc117e1b75fe4c0,
        0x1f3c4d8bd54e1dc46db3ee0218ebff3b1b28aa73fb8516d419a83294bd79545,
        0x26b34298499576506625041e0f316d489becdb9faaa55e3da661a0e11ceb272,
        0x5ef2cdef21ebc15daacae98b63982ff5617cb6727d935a2a47c935f89076e77,
        0x675d1191748a4786236df05a05a9f1039a4f9d7f43329bbb638cb8b5fb54cda,
        0x19d9507c7f10ddc938c37727b76f2a4ab5cc2b210cda597799e5ceafed5c498,
        0x6ea780c20c15cc8c8e6f755a8d76246cdc3484d0e9dc31c284dcc635c130648,
        0x57de02b5c60f53fa1cb11762013b525dec4eff7b19efa52a605b6376fd66c7d,
        0x6ca4cdc85412729194c94aa86e324ffaa07777fdebccd2649978e502f2094e4,
        0x73b5e2cbde841aa716067d67c0122b83b96d581b1d1120909ce5168163a2fe4,
        0x2c519dfe79c8118603229abb384aa92d610c1b941346c1743fd02392a893ed4,
        0x32bb38e1ba866f805f7063ec39b62705ffe14bd756839ae34b876e395f00112,
        0x62b35b07d401cc0f5854cb9bc77cad6322915e2381968ecb2c7e4aea2718b25,
        0x185f68e7d9a8720dbe9133130612b1f2e691ba34f0c7f5408b7928e250d6c1f,
        0xdee607c65b3c86a21c34cc008cb9f5e1b5a57abe308e7152285ef122f4f25a,
        0x7bad1b7f087609123192f78b0743e47c3f70e3f56b5bd3f4d9f83503b786499,
        0x20ed53e16f3d78669a853ce7dcf827d786f76cfcd511d424ddede02cef768c2,
        0x59212ef57c07d8b97528d89cd6373e2e4e19a3b8d55bdefc9808af3e354db3b,
        0x56f64b7ebfccf84721197c7a5c6ed1c96ed549c4c07758b74a3865cda415624,
        0x428191bb83fd8d1ed6fb789890b49ce960ebcac751c019484885b5dd80ac961,
        0x6bcdd0c3743774bc59944319b79166c6550d5d5a554414a13093bf64b83b599,
        0x5cccfe1750b46d3518dc035d74f9f374b21cb75853263fe4875315f575a6992,
        0x359644df81300f319f52e2852735dae8c3a80f7fd4cc6573d306d87990176c3,
        0x3eb34b6074b9a43b5ed3ad5e3ceb57f3d0bc5b1f0438dc8e0c6482fd7478434,
        0xe6995a7b23538063f8cd5c91a15443639ca4878a47f60353b2681f49d5eb8,
        0x70fa82b388ec9be3f8a2cd8a02c3171f3d9a514fd28c0e74489f32f7f17fcc1,
        0x4104bf84a0f1912f0f9c3b126ccababaa8a0f49d9f1592135843b30ab8b1229,
        0x2efdb39a4624f50d2dbe2fc026770509d7a6b09e7996c72df512e8c1ecf48e6,
        0xa018310bb1819db27ac6f28c95e0586d86b26c7b12166a3dbad522c1af50a6,
        0x31ba59ccdd70f97e8470885dcb19f6ef409f18b6dc5b6451c9bb148042e0247,
        0x39d9a4dd57b5bf1d68d4434ffe585c0ee322ba25e32b1e74a6e4d1ece883293,
        0x15c83403e8458a0926ce71a35f33f33d66dcd8e3430aeb4ca40c0bfcaa606fc,
        0x1e14b522bfe8e88829edf5b8a6ffa73c12cab9d73ab56344c37ab4effc16927,
        0x4dc137a97871bc75690e7205e912bcfd60ed3ca4cd876b5749c192ada53a511,
        0x6930eca615281ac387dd325bd78bd7bd9aaddf8ef652e5ab948425b4ee56ef1,
        0x7023fdf9e7ca9c819a1dc8417200af0d66adb735f3524a21cb7480bb7133141,
        0x116cd37b27a61175fef03e6b36ad337f6885275e21a6c5f44522ed87603d9d4,
        0x3eef50363e794dd09dd6d8621ab055858cd0fd14881b8bf7ca1a1a669fde385,
        0x4eb2daf0c9fece28167c59514419be8d878a89d4864638f253a84e7ce80bac7,
        0x66b546429d10745e30a9e4c649e59077c219d8a543c42b3efaf7220c7c716ff,
        0x34ffc271be30d13fe0611f9236da3a8d1f579919fdc596f007ec058abf4a1a5,
        0x4e5acb58d7634cd6bccaefa66c782408d254dfab52d6094bea07f676726158f,
        0x5efe8cfe80b12a00d1da58c2f8cf60d17ce3ba3f880067ed38a01bdf3389452,
        0x69024df043b40a33ba7750fdbc4d0e3c22d38463231adb6b0e0a093855b25fb,
        0x621af21621df35c5bdd813a61b9594af28d8830e5c3fc721343dfe1acd7f15c,
        0x3ba1b9140f7b6b7a74274589ce716ef5d0bb18e68013f895f7e129f66c88d3,
        0x564560b64f29ee8c7afbe29c289a16fc2e6df8d8d8000e4de57bfe12b57ab2,
        0x311ebe0855dac6b648b0e62cf1fbd08f5ba6e2879730e84fc8aebd8727551,
        0x142398344fa2a17a51388961b7b21ba0a3f26b835d6da716514d8c91dcf61,
        0x2e8e53c207a495a4adeed5e6d3fbb1fbf602ec47b2abed29178f79e1e154d,
        0x2751476253872776dd7023fdcb0485fa3330995b7c58d2f465b9236a92890,
        0x3fc523da6e7b15a8ba2c493ad3a31d4b8f2cdad9b1bf1d9aaf9cb4f8885c3,
        0x355e9d14b8ab1c18c32f73b792f5a556c9ce0d5999e84ca11a6ab09462,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24live0_valid() {
    let mut a = shake24live0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x700c19cf773dbae35efbcf5fcc75e7cd50ca483d91cb09e18a1ae68eafd6112, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x22d3ac7bb8d4ca232d6e97b26e1cfd8b077e27a163ea43de988a02417fb88ec + 0,
        s,
        1,
    );
}
fn shake24live1_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0xb6dd5fe33a6274c8dbcced9bc39bf506,
        0x765948433c89fcda8dbc647e378d81620834cc641146a279,
        0x50b8fab427701d5bf5ecaf33aac0c5d71aa26d6967f280a68c1597ecc6daf37,
        0x41d5d6a6022cde93b0cbfda985e4ea74db1a43b25e4229ed4a58c50689ff88,
        0x1d5971906db8f6834f3bcc328d28b41e5d234c4c88b55e83b6323fbce9a2ec0,
        0x3c8330fd3998986351fba76eb82bf78cce803863afc9604e7a3f67a63217581,
        0x479792d810c394ed6162d5c30ac9de5acf5d35dd7514fc97b001427ae10d656,
        0x739cf3a28908fa480acd59bbdbb67ffe172121c801821d91e36222167d3004a,
        0x3065a80ee1f67fc738209e765daf63ea8805600ee8ea9e3c026919562ad37f2,
        0x2806a7fa99422f1c875c151b850871bccff20c38b7e6e5a9a97565042ac33b7,
        0x454cef8af888a54ee67c222aafc77d5138340cde1d8a7e303b686f83ab6c66e,
        0x1da36d72012ff3b499630ccc6be70c8d17747f1f4045f565bb71afb22779246,
        0x3fb30407143392e2272a0ae5990b0a2c7307cf45ca72217116de21b6cc2625e,
        0x6f29ada786084b65d4914ad34a0f69657692c0fd8be9201a03761c47c24a289,
        0x5c124826a468d314b4ca02b2cc32bf2717db6e72282885ddcd4be97921eb715,
        0x1664c937a297e00ab789bae101bbcdd0c0a1ed1a2579eeed5f5d0221ed7a3d8,
        0x3024299c97c34f35ae240dd5d988ca772964e0bbc94e4178e59a149b6a2753c,
        0x2940857a9afeae12c328a203721b9067b3f5d88571ff20b4fa5bfd1c012e1ef,
        0x730477d69e12df10acab81da8f3518a29cf8b75870e632ccece16b552f8a08c,
        0x48aaeab910bce8713b422655c8ff1e441cda5dba038d7453ab8ef565785566b,
        0x39e84338004fb0aa167b89dc40f8f7745c7d712a1e28b0cbb1c19575c71e110,
        0x23c9db483b0a391344534795aa86f0591eca0a194f5f981ea1aaa6910346c5c,
        0x27dd4e88c6acd701861aa2edc49cb25e5f84acab5a8e0bca6d4caba3475f7f9,
        0x4080165e166fbeaa132c52c5f5218ef43b9727e11e25fd54b330966299a9f78,
        0x4a194c9a7313b1ac2bf826895e66c962bb282c7edad994a5ee128a60be88a03,
        0x7b6774123a5df11d2a0b571a636482a630d913011689bea706ce31c9b95aa2,
        0x5ba7ab51098338940963632986c5f9ee5ef8605dbdd23e6f6db0da971b783b6,
        0x6d5a375fa320f715e6e365fa22024ad1333e4c0a679af80b422eff04eb87ffe,
        0x475ff44ba282942eadf524375e162bbb48d069fa2b855b9b3ad24439f1d6850,
        0x1081323b26c4a5e2673bfd9a2af3333e251e8806c3ccbdb238c8b3adc11373a,
        0x3dcd20c2e244d288b0673fcddd5d78f7ef8116ad23a343d4b921edc4c297fa0,
        0x5366c692cc8ffc3168075698996363d8d091feedf7cb1c6b6031eb9748da346,
        0x66097d8c17bd96ec0569f00efa05b244494a74f4f830d8f47817f135f78fcde,
        0x25c4c709840f87a48c3b8edca970a7195ca815af2e609c782b980b48430991,
        0x2482552de8cc6adfa97ff9e976f68c238007b7f883fbeb72f1e24e3ead9f844,
        0x7dd5cf97c9df004661125f6550f518502c206bb0e43193072b2afa21e24422d,
        0x310648251a4c5447bc2d4d2c6af96fec376f30a54d24cb24dd3b502f6e2257e,
        0x27fcc6b2f016304e9b8696305c3b7e9a56092c5f89ca4b247484f983377b68e,
        0x44aae50ffe1b61823b7645537362b40d6fcf8fe23de999d7084d22a18b99b2d,
        0x308279b168e42d94836b9b842778d921ea21086077fa486b4dcb847e22845dd,
        0x4321f5df8e1ba5cd46977163d94ef0b472cd77cc7285a2082c4ee51f00fb226,
        0x1488ba0bdf1309d7251568cb60f4f759c5af10bc8a7d67f043b34889f50e58b,
        0x22e7d3e6e42b120f147360ee08e8e9d673cad2e81de9167f90f74f1844a5b5b,
        0x60c8e2fe06d5875ae2f234d7cd0778862c18215e36104859b28a661d581d084,
        0x43fb7e592af0f6e8c4876a675a262d43a171c9e83153a5d2aa2489d9af39a08,
        0x377f7ce04c60ade02868ec96b5cde329c823367db24f683d71680b4dedb7f24,
        0x740113cd119ca21637df114e7e798dde604093bd91af7d2c6f8aa25ca868258,
        0x48ac08eead88a3e43ca343b0fbc29b7d84776664b60ae5e4a3234bad1b3374a,
        0x38e6621853d3a90f4c8691d808826fecf6acb7d42bc70378d6c543998f86eaf,
        0x6f2600718890b68a1ec7412876614e6b521bc0db55b3f01ee882a82035d528c,
        0x7fea55068fabffe5c58ba9426d2ce8af4adef1d7577d207399378c08a92942e,
        0x81760e0e9948054a8375116b736eb28866011cc434c7a64f96d8a5e6ca700a,
        0x71c5e3de6615f91ea485eadc8da8508225e0887aac2088e6bcc17258ff45b6c,
        0x56f64b7ebfccf84e01f9f5e0340948660d8f17168d5ca03dc024522079d9001,
        0x428191bb83fd8d176df76af9189e553d48c08c5aa3a8f0a8c50606439b73908,
        0x6bcdd0c3743774bbe56134c1292d672864d13569b5a8520f6f4cb1ebf9745f1,
        0x5cccfe1750b46d325afb4072f22e87a059ce2bd422e191890b3251334734d9b,
        0x359644df81300f314e397cc9565443ae3bc47c61d47280bc4c0718af6a3bba9,
        0x3eb34b6074b9a4388aa354528bebab5ae62cf818a76c3c165322c1af5394a73,
        0xe6995a7b2353869c6e720c248d2c75adc2409f04a745cfed36fd2f87c1175,
        0x70fa82b388ec9be69b875b5aa5c5b21b7289ab028f58ff2219661fa72270385,
        0x4104bf84a0f19124cf3819597185b79f76515e8df11730fb4cf9aa8071a27a2,
        0x2efdb39a4624f502228136613fc03580dc413bacc6f3e0cc22ddbb184370e0a,
        0xa018310bb1819de0e2ab16d81d35f9e1f2a32bbb26d4d968f280fd637ff11c,
        0x31ba59ccdd70f97c00154372855345df061799a1c353bbc073c405490357f3a,
        0x39d9a4dd57b5bf1b735ebebeba9b7598cb92f72d362d3d76092f5390489af35,
        0x15c83403e8458a0c1a0570a65a41ec9593cbc38f28981f3eeaae74200575aad,
        0x1e14b522bfe8e88d97cf411dcc38ff13748b7f81cbc3678418e999d3d677f3a,
        0x4dc137a97871bc73195033184035f1200c3d18bce264e8d36739a4c7e2deb82,
        0x6930eca615281ac10a610bb2978263676fd54e0e0ab33b462efdc291e9ea950,
        0x7023fdf9e7ca9c8e6d1ef08734be383c3310d577c8f57edbf517a4278a739b5,
        0x116cd37b27a61173087202434cc57fdaf9c1d2c028e52fb64afe6604f0435fc,
        0x3eef50363e794ddb8fbf9578381d691ef7549b729cefc934f97fc309ff71cde,
        0x4eb2daf0c9fece2de4c8031ecfb9a0a59c7848403b26f5bd74888785e711e58,
        0x66b546429d10745a52cafbb9a6fc3f8f137b6e36991a8113082023a0394f6b0,
        0x34ffc271be30d1353cade30b1282aedfd501f535268fb322390a1ab64f636c4,
        0x4e5acb58d7634cd06b45efb8a7638fb908cf3dc235b8cde76ff4afa957ebbee,
        0x5efe8cfe80b12a05a70dddb0be4454c8fe77f4696fc45ae1152578a7c3727b9,
        0x69024df043b40a380babe9f1f93a18e7b6550addae1d14bd279a6e0f940021a,
        0x621af21621df35ca0d45ad6d64bf7367347c85c744e40398d322198178382ac,
        0x3ae1608570818b000fd8c1f5fb024b13e1db1c0753977c8616f472d08abe6e,
        0x54ff0697d23c9b85030d4c777562dc220f4b8ff6dced31af64d130a2a7b819,
        0x796f96df7c2a4a6133627f5eddbc2dc70a04f0e49911fb3edb831baa3a12,
        0x3f504e93340428a355f55f575ddc24b811331bf73f8a9c3de2e05cf6f02a5,
        0x3a4072e27ddded54a30f3fe4213c0f4a0f3c5b183ea1f0a07227493979e5c,
        0x2751476253873b480db35fa5cdd69b4d85620e7d630d6e92756efec625eac,
        0x3fc523da6e7b13db64e445ff8bf405d887fb1e828cc88fd35ee853a5291da,
        0x1355e9d14b8172cb5b181fe831e564261050638dbc2ab195ed755840998,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24live1_valid() {
    let mut a = shake24live1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x700c19cf773dbae35efbcf5fcc75e7cd50ca483d91cb09e18a1ae68eafd6112, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x7191984f7431ed834b5b93d4f782c62ab96be988a83c0e12d9bcc8d5d7266a6 + 0,
        s,
        1,
    );
}
fn shake24live2_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0xb6dd5fe33a6274c8dbcced9bc39bf506,
        0x765948433c89fcda8dbc647e378d81620834cc641146a279,
        0x5fedd922405d0f47630e8992f492d0b97b25706c6ded5a42900c80cacaec7b9,
        0x4aa69325d88ec51eb55a1a32bf4834e4982e4c5c8cd950fd480d24783736ea2,
        0xc4819a544e93aa41ec02cd084af30f5a510094bb416b1179a7c4dafd9e8957,
        0x33c150e4780af1ba24b5051e3b288a7aeadf12e0819f9dae983059bd77a8599,
        0x46da222872293fdd821b8f9e4fc92707f8dd715a02e29699c2f1c17061e1f8d,
        0x5730cb4ec6861394d1b9cb78b7363f4589ee07a6ceb223ec6bfc01cd8c4e2c6,
        0x6a4a9b206b8c6363fc9d65558086bd16e2f72892a50573c575beafc305b0709,
        0x4c2e4d362875bb4c56dc13ed49371be3e368ebf6810ea0eea4f5cbeb6b08766,
        0x7902b1e4da539d26bc399c6e285781c8c02089346254013e7e349f39a79328f,
        0x3801b0134ad3a875cf35d48deec6f8fab7bfe527c1e38f1dce7f8e1b8c9f529,
        0x3c86a5b16a7776ca88c2e31c02bd27e6cfc3827c0659ce87c722695a125374a,
        0xfe345acfe6f2f7e6e6939ae058e338fa106eb686399742243deb46b3190b08,
        0x110296b932ffb0788a4d61b8853c85e1246aabb31340c9a2319d2612c4b18f7,
        0x55a0c6c867ea8ef8e6ac720780adffa2b6cdae5fe3764be3092dc50ed58bb78,
        0x688c25261113809fbe2875de09a78da08eb7b97c7040d73e9b81999bee74124,
        0x4f75e504dcdafacbf9d92b630d572ae1f260bf730883afa9de3ea941eebaf98,
        0x43e4972e6778106708b534519f7c049639026080abca78f821284b36ae85c67,
        0x68a70a013078d0d20c233ec4a87d44fc13da4b6fdda1aeaf430d474067f5dde,
        0x3362f7879cf8616b3e28722ff075c108ed45e2cd874c77a96c891ebe5cafd8f,
        0x55d260fc1c31f3ea2684d316067413f528be425d7dd1bbd58a17b9a8fed6be,
        0x7b0e376cd8a7e47f284a3fbe735f59764860f0903cbbc47fe28c96bb58328d9,
        0x776030a890c5671533859ce8dbd3d1e66a7498b69ad7436817cfe2a4be6a440,
        0x51bcf3c5fcd7915f72fd840167c386a474538e1817a9f0dc2a12e55fde5b666,
        0x8125ea2c222833f0e9a9a4fc8dc73a9418517625bed43226f8b9397389c55a,
        0x14acbece1248b48c7662455e2dc8726e005822bcc1934ffca665fafc24f1cb3,
        0x57df9359ea67edc93b300c7f2cb309125c32193f012693970ac3d5c5b286ee2,
        0x7c623a22f21669177fa89397131a91b4e787225274359083a83dd99ac605cb6,
        0x5eea2e4a339ec5a10823d4d46c098d9fa7ae964c6a7609c83d4089931e3582e,
        0x63a78706108750e5f86b3d4377dbb1573f1868b85555b04fe112ede73132ccf,
        0x2e461a3938be6755f9de7f2c3eca0881f9ae2c2f69d217a17c38b37125d305,
        0x77d6fd53b52a3e639dc743912eb2ab2f70cc85de16ab051e918825b6e41e05f,
        0x7a8e8ac437975f8c554d326a13b6f08e45b2382d81bbe29800d0f5daeb73e8f,
        0x28ae959ed5d492e045dff1fac1c94f4c9e338e394c0b803788840a938c33b2e,
        0x62d9cc65b2ea2daf304d44d0146d08674dcb68dc9e114b7d91ca88e6bfd66cd,
        0x5ba8da81edfc074c8e2a32df13bc230b47da5fcf9b5c53818c9cd8bd5be525b,
        0x2553589578c9a4229761ad4ce0180eeff0c899e1ca217067c29c9f9f7f29ad4,
        0x6f6e7c3b322fa534836872aa559256d239138b68c0f58a613681f574eb5883a,
        0x128fbca3ce79941a173e7be27e269e75e4c36236bb4d5eec5674ed6534e6d87,
        0x1150bc0e4c1c2944431cb51ce04ff49cdc01f1750956e9ffba28269a8d3d001,
        0x58bfdf969d59467e97d2b0d7b8ea18cd984e8b0f0fd48eec077bcf131754595,
        0x58ef26f371cae7a9c35eff792ed24cbcf872467abb06107652b6d93d49d690d,
        0x6057e4a8475c2aa968705eee0d029261804af9d22973a2b1db6c1dba205356b,
        0x5cf6d2c8fae986e4cda50f6c29daa89ee404b87f77c35e029b15c21b2e77202,
        0x1dd924f49de77f6111f3fdca56dcd706beb33132a337fc31c629af2d50ec323,
        0x2357c02146a9020bb04caf6e29812911683ebf9eaa6d97c1d0483c34076ee36,
        0x4e3b9dacd6c278a0329c45879bf23a46164b4c04ec75b8de0fef673e72fa69,
        0x2611e31e3ab3f9e5b703d3c6b646d0418f6c7960fc1e9769686da02f6c4fc18,
        0xeb47f2b2c2929107ed83a2891393ad43c678b140ad1d0fb4088c651cef4a9b,
        0x5eb6a777f7133c9020a1e9d6e8cd2f3b8524755e80ba5ea380e4bc5f2c6ae7e,
        0x242ad212432120df940a3d46dd15c1fb0cb011705eb9be50c6c1bcdb22d4476,
        0x1df7e5a11213ef37ce296649f09fa7315d615a18823874fa3aa1cae1312dbd7,
        0x617724716a27aab600964262cb74a31b8fa769af6bfc8f56d26dfbd76a5e814,
        0x1364f0bf2d982335b92ca8920bc523b782975bc0c47a85a9a60ee87baaa2dc8,
        0x1373864936436f3b5cddd56d5a3e16833f6939234aeea2b53ac5a0bf70a22fe,
        0x5cccfe1750b46d3711c7c776c8fcfc93e98413c4edad92c07b71c826a0bd89b,
        0x359644df81300f3b5a99b0ab997531ca86bcb857d206dc8a2f53125d0c6669e,
        0x3eb34b6074b9a43b0711c2935e8e1f9eff6a69f362625c2d756b393baf2529e,
        0xe6995a7b2353818e690a8f335faebc29fd3ce31d2f62ba7c0315eea0af3ef,
        0x70fa82b388ec9be913f81751ab8cd0f7c4388f9c53be142eaa48acdb98c9b58,
        0x4104bf84a0f19121b1b1f627f3fd08fea05a16b59301e0d6b32234d5b9018b1,
        0x2efdb39a4624f50f67982995849c34b6531082322e351728248e8133e5135f4,
        0xa018310bb1819daa4ffe4e11a18f11145071820ad8c3f03d9a2b1d4eda5067,
        0x31ba59ccdd70f9722b387a13f7bb9f40666677f0b8b2434fbbe2e65dc3dd764,
        0x39d9a4dd57b5bf12a34b6a34448b4a855cae973220dc78a1441a5433a9a883c,
        0x15c83403e8458a05b41810ebe0bb09c0358cc9fe1d19756caecd2c7afd5c78b,
        0x1e14b522bfe8e880ce21b0fe93af97bbc00cac5dd6f42c86a96557893e4f241,
        0x4dc137a97871bc7e217d6bb2f6d39ab200fd6f90c93f11f95945e4b0c8615ab,
        0x6930eca615281ac2f12b5eac0765dffcbe9447afe6a1f25e29578d8bca74f7b,
        0x7023fdf9e7ca9c8658a56000f2c72f4e59bb82e2ae674abf926a4f5244d4d18,
        0x116cd37b27a611797aa6bc410940af9063842dea34371c22ae790d961a247d5,
        0x3eef50363e794dd0d6ee9b795f46bfe5528832b4af4a854cf2548dd6e19f450,
        0x4eb2daf0c9fece29416e3e277deafa319aa06277cc30650f2f036dd41879c0b,
        0x66b546429d107455dd058e9993643ca5522c2a80791d4be4d6bf43e442447da,
        0x34ffc271be30d13693fbb1e1cd0282e944b17755bc8430a62136e385c54202c,
        0x4e5acb58d7634cdc78480216a54a188ce33d45e4284edcc84c4d76cd0933c94,
        0x5efe8cfe80b12a0cf8b2e1ec3bfbb85cadf219562eaae9bf1e50b41ab14ef5b,
        0x69024df043b40a38362e527c1fbdc32cd672cde8648b6d47de03be42c649415,
        0x621af21621df35c487ddffbbae67f28af59bcd266a6746fe534d9c4bbc02d7e,
        0x396cf9fbe92060f78d3163f4da1f6d34a284f5ae6f131ad5e2b561bdcb14ce,
        0x554f3da4b1d34c7a5608ec1ef2e053679bc60fb8b7c42ec9cd0edc481d454c,
        0x2a795723873a6259b650903a60267a8a1716f74116248c10f562c08a631dc,
        0x5edd565d22685862522f5ea4b045e21eabf7cb9b6eb0788901a35d4a3370,
        0x3baf5c1d344c3d8a2e2f7513ff4d97c6ec5d17e0bb2edd01464f159250008,
        0x2751476210986e18845fd7e12d090d8d2fc5d2973b7135d6b06830882b191,
        0x3fc523da6e7b1c730c91770b203eea9bad584a2ea850e33981bc38bcb9189,
        0x2355e9d14b81d6fd731f71d09c027112dbe0070afeb63cd0526619d1a50,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24live2_valid() {
    let mut a = shake24live2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    assert(
        k == 0x700c19cf773dbae35efbcf5fcc75e7cd50ca483d91cb09e18a1ae68eafd6112, 'owner mismatch',
    );
    check(
        "CompactShake24",
        k + 0,
        0x789e50f9be96162c8710624ec08ec638e283037f1d28fa7ec3c85b277e0271c + 0,
        s,
        1,
    );
}
fn shake24stress_base() -> Array<felt252> {
    array![
        0x15, 0xe, 0x74bcb3f512f10f4bed22fdd50e3ced58,
        0x1a1994bcaa3a0cc638beac87c76c94d5862bf843d34ad19d,
        0x1adc2ffbb44b4a2aa36bf4a7dbe30b86537b854a6da6329c4fece45dbee575e,
        0x46fb878ac52dd2688e5ce79883740a17a6c389f1ddabe2bebf0101a84f55ab0,
        0x213f2fa220a0b4018b7e4d8e16942314916d4af4576869588c0e684a7868c59,
        0x25f6b440c0749aaa9fa5f50d1b1cd5b9a717b0b65b9741a7ed04d2ea94700bf,
        0x5eab674161016ee383fda1ef8c98c4c5f1afecb78d8656c427a8f276ad98806,
        0x48139c173f5a5dd3ac12eb9fd6119972661588b54d704da7f1eb699897adb04,
        0x7924b7b23eb20bcb8883835b778ed8cd36c8139c7bc354d5fe333e4185c3c3b,
        0x3b498ad82541633b39d39d34e2517df7ec575e7c44244d50c833200a29121a3,
        0x738efccff96d85c9e942d3a33df6e1d44e992cbfe946d636bec85bad429250b,
        0x1904fa4f4e75ac9d7056a39391d21a86f6b94f075a72e746308238e0b43edbc,
        0x4abccd39faf951df00aad8594ef5e06e94d206f5feca215241ea8203d4dfa0f,
        0x595e932b67168a0f262d0e31345c43e1411510c63124787c2e0a187487f305f,
        0x7aec28e25ae57d6a0908e592661ae327520f67c161bf7980fd36fc7b3d68243,
        0x4c3c96897c53eafa42f2aa7342d917beaa30a3b54b119fa1b8ad4275278705a,
        0x67b2981f833725547a82a01110d7a420451c85e279c1dcd93bef0a070330688,
        0x4dbaf89c7fdf60b2928157859ab22d0d19a48169c43ecd1f2c35e9af3539739,
        0x6a059f358cc2af16dc44e70f08143fd7a95fe276b6a182dae823de21b271a90,
        0x62bcf72003ed3229a545a51e3cb752406563139f55c86a648b13a3c659e00a7,
        0x7772ba0de92861f8fb4f0a0bd265c86887b4005ad665c9a4d58b81dc68c9f5a,
        0x4f6f9fd965984dac5ecb557eeae0796e95684effd5ba420fa1e10df3db534f9,
        0x3835469729072f93b17bd3897fe43f4bbb8ed48070fc21f453ccac353c6d527,
        0x6e94c5f05800a106070ec264f06331d935c7e12ab588c60516633f68b17b458,
        0x681c1669de57aa789e0ded28686f318d422ad92c93ccf6e8c206f8144f78dc2,
        0x47a5d8befaa9480f0c56add69ef304902867602f6568fa9fe1b2d9df81e8848,
        0x86cf474b9177b4405304fb747ca4ecd92f62aac81b9ec6c3609f307fdb5183,
        0x5a6268963d8deb72cfbf69d400d643ad5603e1a071596bee91cd805434aa0bc,
        0x111191a7cb6f4b403ffe872e3fbaf06d65b8b072b0d8da6af1a00c8161609b3,
        0x48c18e8d0b48a08be14fef8d1004093e1bdd9b00ad8b968c5df9a5f2fc388c0,
        0x3b650730f9cb6cdaf3da4032bc5d6cc3d1488e73c41ebf1d533eac5d7768122,
        0x6787f7fbfa648f286b2e17ea8ec69e7117d722a93755ffedcb399f2b9fb864e,
        0x16400420134dd519694ba01e93ae7c3e2bd81c8f60c35842e94cdf54a877f51,
        0x5e1252b8bb544f5a580c1c250d77c1ab13fb3c4aefa68de3b30887a6528aa1e,
        0x17557e244f01ce80f0edc99ff964a99829897db37eb23b90873404729437263,
        0x21a94661bc12daf8a8065e5a1245da190c05cf5b199cc372edf46639883288f,
        0x309ef8e9f7ec811e81f8d03a329f786eb8153b5fd789903ceb00b41a31236c4,
        0x1e576fbf2591c16cda4781eaf4d512eadc7c97bde0c5310b8ef01d8961a8b64,
        0x4afbaf82777df915a7bd12f3941f86fac742520ecbb016f0533b97fcfa50ead,
        0x264d30b532c60d9848a3f5e3cf00fbb1943281177cde46cc6f2d67af0fa5,
        0x1a6a28c6bbc76728dd3ca0e562fe3ade4737f7f2b83f1d578e5247706b420,
        0x2b1d165a577f990aeb2d1ace696e29e4407091960ae340d0a1803ffdbe3542d,
        0x216a38cce8d9fe4046410e33bfd2cd50860c1f51fe16e8f843ad8198d62a93d,
        0x1d6036248d84abac61540eec1f2285d9ba97cb23119add6778f8905f35001de,
        0x71861e25b4eaf5de34f15af34b3cd3365ce36920931f1d59f21b1483bdb343a,
        0x75323bc7b513efecfc3429e1f32afe6ca925a59a241a5e8792772454ba084af,
        0x3b19c3afc97896c26b62f90b3439b054e3a38aac0f1f84904f8fbe694e931ff,
        0x31f87467e4c4188f672f80684cbaa2f373c83049078a2d17b0061c6bc3bb05e,
        0xac2a31cb10f62e05ed920d0bde80e169b99061b5b10e683f8a901c1beee4d9,
        0x72e12f9eaac82e2301200a1a1f34335463d25d5b6a422a9c6ea852e0ab3ed2d,
        0x18d1d839d683889063d832b4373575e8715a197a9ece18b2c0b58322792bc68,
        0x114afd347c61738ea47cc901d1de53c9f5012825df95b3e8bdb8b409078717c,
        0x3dae3b4dd492b7e2a7cb7b780e85d6e5902aa5702ebcec7485e68d2525ec718,
        0x3cc359fbdf342c0eead417bcd0192bc4c494033b4b935ef47a28e9f39851dc,
        0x3949f6f59c87a7f46f7c3d9a978e6191ded117bcbbf5a7e3c8827e6fd9e08cc,
        0x13b0b566ce93a775a07b2e6788e615760a74718be9e2958e5e32534c3c1c128,
        0x1f2ae75c1d6aa6dea9d15108e53e3e059d2fdb16e6fac0a07f9c4ec3cb1c3e5,
        0x5d52b5ede90b50e7cc238b5cff7ff63640f2840f10b87f6ba847436968b03a3,
        0x32f13a745fb2f69f11d990a1546a55000fbb669dde5bd519f388f588f03d883,
        0x4e3c820f1ea23565955e1a03496e6e5fbd094713503600be0f8193c4d135d6c,
        0x5f8c6ad20c2f437fcd8b2fc4825713732909a4ce7eb3790b35cf976b2ab4eac,
        0x4b61bd5c688747713afd58edaceed2a61cb7dabc9a1591c2724228d6db1a1f,
        0x197d3a7c78c537a33a659710b27aefebcd09266cae7f2547d1f279f788c1152,
        0x76b9d00275eef4b7bdcac8d9df003ea0aa6add00305bdede2bec46328985b31,
        0x5d74aa7639c9c1274bd3f1c47917ce892ccc371e3c8ba6244ab827bb6ddc3b5,
        0x70f547b7711c68cde2a5cebeafb6c9a1ba39ea81b8e52a7d060d3b7d4d74f62,
        0x1ca26998c10167374ad3ad4c08246d865789770ca106b6f16bfed480ee44d17,
        0x4027b1203d2502419995370b2aac496a0b22258d95b089ee62332ce604910b4,
        0xc9aa4954a5282bfed627cfc42e2f9b94a377cc867057e85d23e182e2c6072,
        0x6a0da54e206143c32d0a9fb36aa2ec6a6eba52ec9056c2865b0f05d620b66dc,
        0x769740d60f167c215c4f3c5fc933c87d249c4f7bcb20fe18877e7cb891ab25b,
        0x87736ebd478ab8950ac34c11ccbe29ea266917fc3007388471637c8c26f60b,
        0x3d221e4ba82c2d4049839b26995d2c54adbe7cef797ffe1ac107c35b0579338,
        0x5ac99ed140aec00124172ee81a56b1178d69d8c0b2b3f58408cf0ab9fdf49eb,
        0x91c2c8dd54ccdff31b052bfb8013504024bd68f81d94dc47cf0f688904db16,
        0x549ba688579837a13106ab45ce46c0c923ac40b9c9e8713f8b1db640743bdd9,
        0x4388405f4e9725ece442bef7707cc089ef79e745d66a0c7b2a2ddf203425ed4,
        0x7c9e0cbd03ead1e5394cf31589729fd58c64fb2d17929a11bab2f09c6b47d5a,
        0x3eb487e355c20b6d7a9cec8b9da8293893bc67e0ee177c566b23fa21ec7f8af,
        0x3fc7edec6f57b1ad4b15d93545d4661069460cbacf322259377280589b1ad4d,
        0x3bfdc818f1a008ec011ece2400c493241f336ece4476a518b870cf43dcb133,
        0x5532ebc1c82cf4db155151ec77742907ce175df7fce501cd7bdb3e13ce6b96,
        0x8a750fba093c46103a29f3a25cbd09e56c9a970d39961d4b4360a95f471f,
        0x2b44ac242875018d9d9c6cc76744e2dc21bf88c63dfca4a409b4004d93a6f,
        0x2652e478f5aef87f1697bbf5010580ac868d4e31c3412474b385cde3578d5,
        0xe66f43fe7203c1a81ef73d9f4c53d41b069f4f379d324c6068a033375950,
        0x20a570ba47fb17c72c318cfa1d62b5a10faae4de2df4e79073bb2902d6936,
        0x3026b51853eabeb7cb69d561fb5a38acb8cea17368fb0605d941bca320,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn shake24stress_valid() {
    let mut a = shake24stress_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 4));
    check(
        "CompactShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        1,
    );
}
