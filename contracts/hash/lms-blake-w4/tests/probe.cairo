use core::poseidon::poseidon_hash_span;
use snforge_std::{DeclareResultTrait, declare};
use starknet::SyscallResultTrait;

fn check(name: ByteArray, expected: felt252, hash: felt252, sig: Span<felt252>, verdict: felt252) {
    let class = declare(name).unwrap().contract_class();
    let mut data: Array<felt252> = array![expected, hash, sig.len().into()];
    data.append_span(sig);
    let answer = starknet::syscalls::library_call_syscall(
        *class.class_hash, selector!("verify_falcon"), data.span(),
    )
        .unwrap_syscall();
    assert(answer.len() == 1 && *answer.at(0) == verdict, 'unexpected verdict');
}

fn blms0_input() -> Array<felt252> {
    array![
        0xb4e2010a, 0x62cc57033f37f4ae7749c631f287cc4a, 0x3e57ce91df11dd519c506440e2fc90e4,
        0x80e9627c5d6e95f44d20848cb38af10a, 0x0, 0x175865cbcc8337cf2e6ad5206caaecd,
        0x466e91f31bf99437621e6605794458b2, 0x429178f4b04aff3d6f203362e093f0be,
        0x44c22ce811ad23739e48a79b23f447b6, 0x8cacbb18e5e31167c0f61071214611b1,
        0x81b03df8542ddd1145dab22e1c90aa5, 0x62d2e3e0168bce5e08cd9dd3b1cd4ec2,
        0x83fda2ad81b368f4f6abf6ac27ca0797, 0xe4d16aef1a46594c9b94fa1ff82926a3,
        0xb754bb2f7ecfd2d385642cd6576a6d11, 0xe39d6645db50da9d701b424b2cc12a1,
        0x5b566a7d387e9259bfcc764caf6c4cf9, 0x96bb22227b1812614c4bd7e9e19e04ac,
        0x6cefaac911ae42199a552712f49bc23e, 0x4220a37fd015153d9158e61f092a2ac0,
        0xf6f8578ffebd5aca6fab9644f2faf2d4, 0x8af6d0d708468a466f7691236ecd4ad8,
        0x60e9ac30aba9f3b8e298510457441fa8, 0xb566234283d2a3534f0bb6d031be6b27,
        0x14d5faf3f93efa9796b7d697f7b1c6a3, 0xe2da6dab793cc5fdb53908bd465fe625,
        0x4a2d972ed3582633ebea3828cc5f0cf7, 0x53c8bdf75504618b1c2b99ddb6a8a610,
        0x698f19c1bd4b91e680d1cd07b9b3cbfa, 0x3892a5ea569f965a79f507cf85a8b34,
        0x6b1c3d57df09edbe97403762866c65a1, 0xcf50df37170654494c118722949678e6,
        0xea92d865bae6b966fe3a0d7c73585106, 0x609b0a4a7a77449580a74b0d625d220e,
        0xac77e658697310366ae4545d011fb908, 0xa47befb87cd795d39f0ac7c1c962d177,
        0x4670808c80547ace2fb1a3f019f874d6, 0xab72f9a0300e6152a409efe21dfc4984,
        0x5bd6d751387924b1a5d2afc335100acd, 0x67b9741d8ffa768868f78cdf83413a7a,
        0x7f37aa9979e82a80e03687b4f0c751b, 0xbc0d9a0ff66a8b164d5da25ef2c2e82b,
        0x81d6157380881203cd4d81abf80ce475, 0x962c8eaea31f8cdb278aecdc874599de,
        0x5fe68daf2a88936cc088915ac228d0e1, 0xcfd051ba3965e71e87539c2fe1c557ff,
        0xde3cdc5206d4e7700a64768090e0265d, 0xc60eb15a2f190286617b59c7d3b84a2d,
        0x255877d5920bc60a1e5078ad90746149, 0x4d8eeac428b43e94b6f5b4feea4652bb,
        0x41125aa4ee6d143d2e026ac0d71aa58a, 0x8bf9e02d93fcdd9cb124a1fc9dbace36,
        0x89c8a5390667ebc8543acf916ca541a0, 0x64eb68b7a721f0fe166c05b11c81611c,
        0x52a99ad4a179e5eec98e0073d3808a9e, 0x245e028a7c3144f3d656b766dd25e292,
        0xb459f022a1ad2eedb1904e419442f0e, 0x2d8878f2d89cce3f8a97f2b66bff398b,
        0x84857cb1d847aeadbc4f6f83b631c7b7, 0x188def09d7fd7126fbadb070a957106,
        0xdd95c3742ca42904ee1a5a1afb13d3ad, 0xbc79e63b46f86892efb2b688c792fcd1,
        0x142ff3e6fb798b5335b50c73a0a5202b, 0x296bf944c83a76148195e987bf2cfa63,
        0xe12113026c02dfefcb34d40e29a0cc4e, 0xf54841e32ad10d098992590aedfdd990,
        0x5ad5f93205412e0124d5e261ebd3b1c0, 0xa2bc90470aee0649b5bc5ddb7b746f70,
        0x77d429a5f697038ce53a3f1c3a3f97de, 0xd710473614bf20f2f106348bf921c05f,
        0xf9fbb6810858a34d53198ddcd6deeddc, 0x98c0f34d6bd2e82031ab5802952e4312,
        0x8f3bd842772309e3a19ef7dcb17d1747, 0xe030119ed1f2af6d06d5fc744a1c8b95,
        0x8adede28bf942c4a7908f222db04339a, 0xfed83acc0f60defc2286ed79bb23cca7,
        0xf837ae50bd9e91bc9c62716cf6e255a6, 0xefb4c394d515c1db83a95fed66136e6a,
        0xa7faf1f1217ab3142245077f08fab7f5, 0xa4ba36296498cd6b17ae293eb03e93dd,
        0x7c23213040111522dcf4b0e034aac4c0, 0x64669b86b02314ce79ba1f8d0ea1da34,
        0xedf485da80943b68665566bf982ba938, 0xe231f58d179864b2bb47989930095f4c,
        0x1ed9c5f416da7e210265f717bd0cb620, 0xf7b9cd1393b243a08ce35e58003b493b,
        0x73bd53c8ed145dd2b976b2595e290db3, 0x4217adb7516e8fd56ac57e5c105c6534,
        0x18a33a4f2a1797a423e882df47b92a01, 0x44a54e380b17d6176f6a159175ec52cf,
        0xfc7ce0af9fc426dfd050aba070d3054e, 0x75be35cdf05667c610d6603e4a483459,
        0xc6c3747e3247cfa2037f3faf93af2b27, 0x15cb06f22e50d1bd83518abb85aba925,
        0xaab30a6924235b28dc4b7a0783fb9a7, 0x311ef76dbcadc0acf6cf07be12152728,
        0xdea84bef19d559a619b67643c8b00c2c, 0x286fa7c0ad4c84224274b0f2a6cb2993,
        0x424c752bc1adc4303283ced539fb7775, 0xc86d6639bb04f41a97907e0c52949f6f,
        0x4742ab1d263c17b2aaa5789f46eb8e94, 0x2c7ff445390c482e296ac4efc68c962c,
        0x97af0fa12315fa97e2bcc175f32bc9df, 0xca7f5bc3aca88b97b8c7d369a6aea8ce,
        0xf93b81e7c92d43d24f7ced5ef5379c11, 0x14a1712a4c76a34777f83afd5583b4f3,
        0x63f57e800f853ca854ed599018422c13, 0x3ff8f5456a61c79a9dc0ac483008b3b9,
        0x1799c00c29bd3474c7820e8d21ec92e9, 0x8ff0fbca916ff150b8fd2287def54b6d,
        0x7e4ff77fcfce5fa7d8f6b85d56540c8f, 0xd77159abdc859feadad6aeccd7345a9c,
        0x4a59bff9ccd4a41c5f505f4713a62ecc, 0x48a6b7db280b9ea8912622c7ac2bf639,
        0x99e9a177cb5618b37cdc8aff7461f460, 0xfdd1fdd61819b36adf910be0bd0d3ce6,
        0x7c035cfd2db8d5366d09a5360fb21ff8, 0x41aec75aab5181ce6967eb16ea504f41,
        0xd7d22fddae6454441491223f2286419b, 0x1d88085df86294be72914d545a6dadee,
        0xc172b090721346cf8d1f6a2f7c594703, 0xc335307e8d963efa569bc60d19fdad54,
        0x9df2e51f23cc81a82929c4c7a2bba1d1, 0x8bfeba60b84e82c000233eb625126683,
        0xc21c6075f937d269015cf57530b96e06, 0xeb7b63aa795625c9f64554356aef64c3,
        0x440fedfd5b273037589c78d081d4d331, 0x876af0c4362cde975429b372b5f9e4a8,
        0xc9e1921cc373c6de672def7e66000bf4, 0x6d1558b92c4de76fe5f35ac6376b1a5b,
        0x227f552ea0feee03e40e84fe187b9c2d, 0x9eb1c9ab4ec28c5ae8efe5b915983898,
        0x28550501a1806ab7d005ae4d7ed30608, 0xc001ecfd2a537b0cb46f55407891b0c9,
        0x34f62787feb8daae3f6e80c25008a1fd, 0x3ee9dd89d4ab5bff59815dc5d3850c31,
        0xae10d4f1cda6f70d832ed98b5365a0e3, 0x128cfe137809e8287b3857caa604c86e,
        0x8caef8b60e58c4e31be382eb71909f51, 0x7cae9e361af075319d9c3e5c38ae6c1c,
        0x895bac763bb38676e937428a6140fbcb, 0x2607d5c56e45cca431e4889a79f55cc9,
        0x9f2b80fb6b4e1683439e81bbd36f190, 0x32430594f0ed9422b2fdb1fcf028ea39,
        0xd033c226bdafe13bf61acef1b3934015, 0xaed5b94e31f2a00c8ab65c7776f924cf,
        0x60104ea936a5ddd3a34f5ce89ff375a4, 0x2ce333ce3ac7c2463bd801a83a0a9ae2,
        0x4ddbb362e6300955b750d3a1149b242, 0xc521db3a79fafa50a344b0dad56f16ce,
        0x12db51aa97dabe938b025898d2e1be56, 0x33b420a481d8ccfdec6b3c99f3c2fad2,
        0x39052fdbf6462e4d83695bb781dab063, 0xedafe089d5bf75d4ca003d89a3f2477,
        0x787c2a829efaca727f8ccee5af057d6d, 0xf0d6c6f28505d2ec1430f8c6e4b5d9a7,
        0xe5abb2194ffd2723b1bb12e30ede4922, 0x9cc16990398d34ed1147d030f631272a,
        0x3a043fd6d48595dcc3e34bfef9f6b320, 0x1cb9c4935293544928228797879bc8fa,
        0x2ce56fa8662fabb3a4bcf566032a9447,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_positive_0() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        s,
        1,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_msg() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 1,
        s,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_key() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected + 1,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        s,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_truncated() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        s.slice(0, s.len() - 1),
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_path() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 160));
    edited.append(*s.at(160) + 1);
    edited.append_span(s.slice(161, s.len() - 161));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_ots() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 10));
    edited.append(*s.at(10) + 1);
    edited.append_span(s.slice(11, s.len() - 11));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_checksum() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 135));
    edited.append(*s.at(135) + 1);
    edited.append_span(s.slice(136, s.len() - 136));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_randomizer() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 5));
    edited.append(*s.at(5) + 1);
    edited.append_span(s.slice(6, s.len() - 6));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_index() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 4));
    edited.append(*s.at(4) + 1);
    edited.append_span(s.slice(5, s.len() - 5));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_root() {
    let input = blms0_input();
    let s = input.span();
    let mut edited = array![];
    edited.append_span(s.slice(0, 2));
    edited.append(*s.at(2) + 1);
    edited.append_span(s.slice(3, s.len() - 3));
    let m = edited.span();
    check(
        "LmsBlake",
        poseidon_hash_span(m.slice(0, 4)),
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_id() {
    let input = blms0_input();
    let s = input.span();
    let mut edited = array![];
    edited.append_span(s.slice(0, 1));
    edited.append(*s.at(1) + 1);
    edited.append_span(s.slice(2, s.len() - 2));
    let m = edited.span();
    check(
        "LmsBlake",
        poseidon_hash_span(m.slice(0, 4)),
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_bad_type() {
    let input = blms0_input();
    let s = input.span();
    let mut edited = array![];
    edited.append_span(s.slice(0, 0));
    edited.append(*s.at(0) + 1);
    edited.append_span(s.slice(1, s.len() - 1));
    let m = edited.span();
    check(
        "LmsBlake",
        poseidon_hash_span(m.slice(0, 4)),
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_wide() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 7));
    edited.append(0x100000000000000000000000000000000);
    edited.append_span(s.slice(8, s.len() - 8));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_exhausted() {
    let input = blms0_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    let mut edited = array![];
    edited.append_span(s.slice(0, 4));
    edited.append(1024);
    edited.append_span(s.slice(5, s.len() - 5));
    let m = edited.span();
    check(
        "LmsBlake",
        expected,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38,
        m,
        0,
    );
}

fn blms1_input() -> Array<felt252> {
    array![
        0xb4e2010a, 0x62cc57033f37f4ae7749c631f287cc4a, 0x3e57ce91df11dd519c506440e2fc90e4,
        0x80e9627c5d6e95f44d20848cb38af10a, 0x1, 0xb50b925892d8a208462c8a2f80bfaf43,
        0x2c227f64f00ab87b391e4da0c214c2c8, 0x6a552db2af8ce6046f3e916ca3c43714,
        0x5a44f298e5852b1a35553ed953d16c97, 0x3ecd8cd593606678cb1e50d90f95fca4,
        0x381511e8291e2eb3b3b06462d24e599f, 0xc26cf4e38be4f7917bee201d519496b3,
        0x9187fca5e40a739cf178dd5d4d1c4b15, 0xc5532d7b6aa97979597a80cb538572c9,
        0xcabfc49494f70f5b0d854acac15762e3, 0xcf00254fbca5b9097d595adf64295c16,
        0x7a178e6b7676cd5e8ac55c4137c65d31, 0x61d7acb97fcecdc46fdbf8e3ee3671cd,
        0xdb467b4e2cad8bb0a2bfa2d4569f943a, 0x3bd26a9dd2e54e531ba336871ee903f5,
        0xdf3ec9779ec38116dc5b7e2d9f9f5954, 0x5c5b919acee7d4cec66bcf5bb94c927f,
        0xe78144babc072d2a8bbde979befa8f52, 0x2f90b650cdba6305f553c15703798abe,
        0x7d36ac512b76dfc576230efc5aaa8aba, 0x941b6bf41ffca18195f66913f5e58b8a,
        0x56eb75b4dba783521321e7312141e43b, 0xedfc3c36d42f7ece7444e3541ca4f38c,
        0x480736249c0a4ccf79af72f627447217, 0x2148bfe89f99e8e3a26dc875245f69c9,
        0x4c5deaffaec0202ae0c2e5453e13522c, 0xb810254140fd4729dea93208f9b70795,
        0xa501e64d0e7fe26d8218cb0f6534070b, 0xde6eded4f96220a203a895919b153e3,
        0x73ab7cb62a513b9f35f7a7bb7b09a9c2, 0x43f7a9f087ef8e5d609eb6d139d195e3,
        0x1ef1ffa53f3da6ad3485e974e3cf77b1, 0xeee80b2a76f80dc1cfa63270d47ee14,
        0x7adc29a87bbf23f6ba8af3c6b6cdbefb, 0x612178112cde8953a437b26b894a996c,
        0x9fdcb944fa589f1003917e82a971baf, 0x1e11505152b3985f58bc6d0b85f20a3,
        0x2ab8d1030e386e53d254a4e40a52be26, 0x3eb3a8b5c59d90b1ad1253296d01e4ca,
        0x2fd0720ae1becc84ef83d12d888bfd1e, 0xa1a471955e17ddb6897d4036517b887e,
        0xc2bb889559cf3fde7ee38ba89b7f3330, 0x31c87d7eec6ee65562cc4be1a65d2dbb,
        0xbf9097c7c223bbb661e178e757480463, 0xc79cae19879747479124d68ffbe6433e,
        0xcd597a02512512a9b83b11b7b3aa08bc, 0xf17f70fdb735d3c93e273c6b8e487e2f,
        0xfdc6f3791cd609318d35c621a70dca25, 0x887590c55611daf506157380d498b9c0,
        0xc2150f76d2ee7b0467afbbc11d4cf916, 0xc7d78ef7ac57f2a3a66c4569f0eac275,
        0xc8a109d289175d2b945ceb30b25413a3, 0x21f319f237f18604556737f65e7ca547,
        0x11e85af2643002ca3490f537f30a8f2f, 0x2e3f763ff038a3c20c4179e0a08093e0,
        0x517fadbca06799938736eaf1bda0f9b7, 0x835cae6cad0585484565f711f68b5871,
        0xb1887e5bc8ffdf77bc2726286cd0ef9e, 0x4986ca9544a60f2a55a0f32126483f35,
        0x3f7d39cec8ff3b7fe1ddd831ab83db8e, 0x19efdb9373df862360454a438154a8a3,
        0xba110b2ff65c4e52ffda5e000493acc7, 0xac4cbe0debf89ab87b78be7864081e25,
        0xa49350dfa1239d34ece8bb7915e67a95, 0xf7f564c5772ce8e29dfd85a0e22db195,
        0x918bc58b2eb24b536ca6699c269aac5e, 0xbcfe584355a0ece95bbfe24db2880a51,
        0x7242004db25568642fe5c1fc9e948714, 0xdd6b8a20b4e67bf51c069e16c7155ef,
        0xc00892e854a1ce78b31617a147304781, 0xbfff5aec101282fab1b625606543928c,
        0xced9c489f0b570a51634ffa3767aa081, 0x548fc560ce0bef697a722111005d2cd8,
        0x8bc12b2d0aa9aac4a7ced0f33bba90cf, 0x22e358da6ae6d78879b22304df7c8667,
        0xc772df88dfea8d3e8fcfc10004d59bfa, 0x5c6c02c6261a2bafe85987db4a52602f,
        0x6f1cd8d0a19e3420b3f37766af530c93, 0x23d0b00b8f61cda2d38d273dffe0ffce,
        0x7e4daeb3b63458340603a8e82c89758, 0x7a09b94e45a01440aff13ccc4026f740,
        0xad6518b30a134448dae78b1a4e73700b, 0xac565d78b4b6a272878fb4786032f15a,
        0x393a84a7b377c27a1358faabf1aad38e, 0x4b41e6686877940c9a0b8759e67f16b0,
        0x26210ee2dd3ec9946d68fd058cdc0eb7, 0xc296ecb32c7e2e20366dadf64487d668,
        0xa9d376c322d3269dd6d5c04408cd14c2, 0x491794112efabef72bec0e07eb28d174,
        0xaf860c960fdbe9ea6c8531131d06d873, 0xb7329bd052dea2f24faa92aeb8706f80,
        0x2e3134ba8ad2f885bbd026807f92369c, 0xd43d2c683dcc23b711cf47026318f64e,
        0x9fbbdf3bcb3f4c038f01517f091e75ba, 0xf70b0da659b614a468295f89d4d6c6c5,
        0x251f6630b945d873656039481edd4935, 0x2ab44bc23c8b693d8781b36fea2bff7,
        0x53d2ccce7c12fd91157f11b106c261b, 0xffffdcea312c6f98af21b10f27643834,
        0x577de2d6d6d2f371d5aadcad8c185621, 0xf633768a05a4f0aae7141c97521130f8,
        0x5691c1bcb61febc3148f716d7d221916, 0x9fe64bbd9efbc084051f3c87ac29174,
        0x275e2b55c9e3cfa456b76a3e011a1fe8, 0xb3827b1d6599bbe885b5d24ef25ed6b9,
        0xd864b855507965d015626a0918d9f197, 0xa260e5fa9d9f53233081c98907cbd1f9,
        0xdd9fc557647ec6fdae9de1c681f475a5, 0x5d67f8ceae0d8349b5666f02b19a0695,
        0x4f6fe6e22f00995a88bf5bdb62c3f0be, 0xdcf85becaef6367a90ee4fe5b665b7c,
        0x70ef645c7c273a5766f3e24f941cc9d8, 0x2b7a7394dc2e3ae58aa53fb48a134fbc,
        0xd3747660e47f205d8aaf852cf1c6a4d4, 0xf04643660580cfef9fb54dc3669fbb46,
        0xdd0b77e9199e55d67850c81c4299181c, 0x1f14a0e70f8cdf0b1753a9ba01ad01cc,
        0x5931817d7dfb1eac4f87da1800cf6fb4, 0xa932dda81e2ed81429d9fdcfb7844c0a,
        0x30248996ff4dac4a34cb847bb114f6c5, 0xde89eae92b149318ee43fbcdf5b2ce69,
        0x25513f3a9223aaf948454d56ff62ec43, 0x6eceff08a3d39e914e18afce3dc561d9,
        0x9053504ce4d4b0a6613344e79f7c7e3e, 0x57485d0d511a8fc4821cdd7ea89a208d,
        0xc0174a05013c768f94cec7e5a96b48d5, 0xfe27827b7f0cb1319f3adaebb2f6a448,
        0x6ba3023576ed028b5f08d54f5b35ba8b, 0xc95de9d6bd4e6089a8e42fb7358b4a2a,
        0x5c61c67d23239118df4cc08b176965da, 0x6f80d094713663fc65913978113a7bd4,
        0xe13b6ecfac72651ca0f04cd7fe18cfb, 0x4fa9c79354337b051a01a4ceeedb4b27,
        0xdae2c3f296661ea2862684b463d29f16, 0xa181dc43dce369c1419baf79ab8a4485,
        0x30efe805a3f88a1698dd8455bb6253c3, 0xe855b8bb4970c19cef744faa45df5ab1,
        0x3d9281354b66be0eb2d0d5035a6c6c99, 0x32430594f0ed9422b2fdb1fcf028ea39,
        0xd033c226bdafe13bf61acef1b3934015, 0xaed5b94e31f2a00c8ab65c7776f924cf,
        0x60104ea936a5ddd3a34f5ce89ff375a4, 0x2ce333ce3ac7c2463bd801a83a0a9ae2,
        0x4ddbb362e6300955b750d3a1149b242, 0xc521db3a79fafa50a344b0dad56f16ce,
        0x12db51aa97dabe938b025898d2e1be56, 0x33b420a481d8ccfdec6b3c99f3c2fad2,
        0x39052fdbf6462e4d83695bb781dab063, 0xedafe089d5bf75d4ca003d89a3f2477,
        0x787c2a829efaca727f8ccee5af057d6d, 0xf0d6c6f28505d2ec1430f8c6e4b5d9a7,
        0xe5abb2194ffd2723b1bb12e30ede4922, 0x9cc16990398d34ed1147d030f631272a,
        0x3a043fd6d48595dcc3e34bfef9f6b320, 0x1cb9c4935293544928228797879bc8fa,
        0x2ce56fa8662fabb3a4bcf566032a9447,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_positive_1() {
    let input = blms1_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected,
        0x206b355fdf0da536f91bc1f83513fd6920c06d3fd6dd60ffc063d2d9f7d115e,
        s,
        1,
    );
}

fn blms2_input() -> Array<felt252> {
    array![
        0xb4e2010a, 0x62cc57033f37f4ae7749c631f287cc4a, 0x3e57ce91df11dd519c506440e2fc90e4,
        0x80e9627c5d6e95f44d20848cb38af10a, 0x2, 0x866b3188815e33333c43f83a92d926d3,
        0x55f1a04221a0e29592f40c756a3b8d6b, 0x733ee4d903f546791d8770ac40ab8f8b,
        0x623c84fe586d446d46ade67dbd1f3604, 0x61fc70624cdf74d458e1463cc5b60fae,
        0x9ff6d2303a7381850a4d585d838d96a9, 0x7de3b1121032eeb395ff1d7cf49c9929,
        0x7783766021cd1ac23b2ef592431a0ea2, 0x8519121672a491be9b3c3448da70d584,
        0x8e809f4e5b81dbd23f37bc08198a04b8, 0x2d6cabc36ce50cebab68e3831803aca8,
        0x9887a50096ffb46abdfd4295179d1747, 0xbc1875d3d6983b8f88052f468714c5ab,
        0xb0023bda591289a9bad296b4b6f5bf0f, 0x514bbc8eba035ec4886e1a21f6ad370e,
        0x7bc59b73afb7099a0f03a0631bb818bd, 0xc7e336a92471a63a1c1fe31c1a7ee77d,
        0x6c34be307769f2240468e64e1843d7b5, 0x50b5747fcccb0f5211715f997cd4aee5,
        0x355cf9efcd15de9284c96eb7ea89288, 0x9d5a16518ad26b9d2dcafac04d7c442f,
        0x12a2e8d505d97fd21bcb31adda4c9f7b, 0x8d53ddcf96948fe13112bef501869bd,
        0x2f3b8203d73204cc61431b0e271b3bcc, 0xe1dafa4126a28435c78c15a623c16987,
        0xefb2ce189c706f2f198baf795db8770c, 0x3a329417f5d54d6051cc14b67f5f5fe5,
        0x832bdfbe99a1034d2b6b1941844870fb, 0x2d55317bb1afa6deae23e01937d172fb,
        0xa239796ec0cf0e8ee2bcffee85cc159c, 0x478c18e08b7a37a5746991b28c08f9ab,
        0x127668d68a34a50e9f134579a8d9adad, 0xddad96eda71102f420250f29deee6acf,
        0xbf9c56466b07122a84a096ae1e1ee86d, 0xfb0978d7d6480db800b39d66827af66e,
        0xab92980fb0ff60ef1d0dc00d8a47bd1e, 0xcf5a92f61a16834dcff57eaeac058e1d,
        0xaf49c5d5b888a3910a21a2c4a1e232d3, 0x2d2606007c3dff7f152caedac7e251c4,
        0x6e44f328c22b3d33dfe23e3e90ad1fcb, 0x228d09886e59b2283584b21786ec9af4,
        0xf6bc40520208ac6c727febe428a1519d, 0x48628e38644b623e5a52538f24fe940d,
        0x231f9f2e979b013f72f325408f0603ea, 0x26e071122647a1a30218caa784ad350b,
        0x7880c483502abfe2aaf3fc123e55c96b, 0x2a45fc6ec7215059aaeb5ad1202801cb,
        0x28c8022282e7326d580d9617b0029010, 0xa9565568d33bbdbe94621b6a48db54ed,
        0x1925df6b8eb7dae42d37f9807bff730a, 0x7d79dcfdb98eea72708211128e90a4e8,
        0xfc98a7c31d87da619081f7c0c4d75d3f, 0x184596918f382b3e34ec017144af8801,
        0x3a55db2055bb2d5f74c015957cb3ccdd, 0xef612f658243f803dcf1df3fdcf69686,
        0x7a08379318db4c7a53bd8156534bb65e, 0x8bc9b9fb8a21dd07080b0e1ec431d12,
        0xb7697c65a2f510714d4f50ad6cd5a0c6, 0x7c5c1676f53912dd5c5da7ad91696ef5,
        0x6f3dcd0ec478ad96b6112a306cf27e40, 0x885796d7354764c22ab21d8e5be5c7f4,
        0xab373436d721120d61440190f710d128, 0xbc9137a0018380e28937409265cfc79,
        0xea6d251fdb9357bee66f7eef87d4099f, 0xf95fed51bf1911a14e65f8b2a9e89cc7,
        0xd64fb857c337f03c96197076f30015a4, 0x8697d0136a367d9907b2f0f423d31d49,
        0x62d6e50831c711f4bd17f4a028a8155f, 0x395f189b22bc72368ecf27662eafae53,
        0x3751cebaba08a950b5f32ef33c155098, 0x4a4290ca7e9f099a8b4089f1cf8ea650,
        0x2e5de957f544d8033e780fd0aa554fa8, 0x26845c89b6dcbc0d8ec45ba2d9feefdb,
        0x28025ff5bc0a45ed0bab3d1ce401be85, 0xed31e30eaa376c68157b904e089965f3,
        0x1a6b304bd2c7577ce95e5631acce9aae, 0xfc4f57a473bd07845981217bc7ee1731,
        0xf892992e8485b8284199e744236df163, 0xa7b6bcfea3465666f3185fa3e3d2f6b7,
        0xa53d1b147dd62caf368e1a7c59fa69e3, 0x42fe83a5260e64a54a04db06cd9ebfbf,
        0xc028962afb3d429b5dedfd07c3a5e8ce, 0xda6258f2ce1edc066a7b93921e3daa54,
        0x5fb4fe29e083df52f49ab2549706127b, 0xf0cf94cf7128e82d0d3cd753c3c53587,
        0x575381b7820005e1018eeabfbaf51a77, 0xa2a88a5371ee7d55f6c4f6dbc4a929c8,
        0xa3c62b0991e5b0c7159e7111cde0aa71, 0xc4047bf68e85adffa3ff84471e7b2980,
        0xce6ace2cb637ce49ccc53f85de04b541, 0xfaa86c7a75a43501e5075c1bbe388a7a,
        0xddee5e9bfe7fd0d369f644496004138d, 0x3ad7f8e195340eba5796a0ecf8bc760d,
        0x6a6c0d77d17364582c7fad1445b494b9, 0xcb64720e55ce609f50be57005f55cd6e,
        0x3a3f44bf6570912b0e550c7d23f6f301, 0x4a2c1e9fe64864f68dd190b9a3ee02eb,
        0xc9ef64c6d9620c8da7beb0488ed72a88, 0x79ed9ab6cf23ece746c6a0633d892258,
        0x91f76ad0e01c4ba89c1cea103b6498b7, 0x65c91fb3e888b45e03edba2a886f3341,
        0x3f055f2dc42fce82e41b28727771c8f8, 0x211fbd55826854079914ebfe49ab1808,
        0xe93cb7ef6c8f62995636b1fca21ca52f, 0xe0f85030e3192886ef0b4ed6c5a735a3,
        0x184cd28c993785e0b5c4f8d459b8c692, 0x15b88ad267c503456dc635889d124470,
        0x5d981a9431974a8f3b83ef78e371587a, 0xfe511cc7e274306883ce1cf70fee2c75,
        0x4d26c7426e380712c814134b42a84437, 0xf113b78e0abd5566136a3dd4c069c835,
        0xccb18e95c4ca7963fab5ffb6644e7d1a, 0x232035b77b5ee2bf60d1a8168b1acdf5,
        0x958e021d91efe0922570ecf12fff27c1, 0x1f6af2c61ec758f446452a01545e37f1,
        0x414ac3b8406774fd7020a46c3b228100, 0xb10203bf0df99bc6e9eb15aad85fda7f,
        0xcd88da48168030c57b684d1f0b72a299, 0xbc38d8015aa3ba22432d187df1c68beb,
        0x3d8cf850532ded2b145e615dfbab0d, 0xc64910811a52066bc1443e7523a47564,
        0x1a38ba0ba34a94066ff69d99ff76ebe2, 0xd3697eb6f072a9624d7b280d3af3fe9,
        0x2662566adca066501468357f4b25ea59, 0x4cb51d779e36d9435a0ab5f23b5425d,
        0xc538567d19b6f697bee9c6c5634a6b25, 0xc05ed3aab85557ab57541f86b23d4188,
        0x915da1f6d0a0f8a2fc6a368cf35484f9, 0x33533b3fc410abfd2d6ffeda68b36da5,
        0x68a0081824b1024c3ce864dbea32101a, 0xf216175c7d57da76c83c20babf06266c,
        0x15851052c9614dd0249c6e47e98178c8, 0x59bebeae74c8787b01f2827934db46f,
        0x1092c790269fb6daf47d2283609ed8a2, 0x170dd4e7633c6748f61879b7a5e13ae9,
        0x4ad18b44f38477f2bf8728866460c49f, 0xdec4aae2d24e430887fdc28192b01fea,
        0xb80bc5ac029eb48c4faaf415081f3a1a, 0x18e1d4b94f7bccab7fd4fb334aab933c,
        0x9e76f990e0959946675d9512db9b2b12, 0xaed5b94e31f2a00c8ab65c7776f924cf,
        0x60104ea936a5ddd3a34f5ce89ff375a4, 0x2ce333ce3ac7c2463bd801a83a0a9ae2,
        0x4ddbb362e6300955b750d3a1149b242, 0xc521db3a79fafa50a344b0dad56f16ce,
        0x12db51aa97dabe938b025898d2e1be56, 0x33b420a481d8ccfdec6b3c99f3c2fad2,
        0x39052fdbf6462e4d83695bb781dab063, 0xedafe089d5bf75d4ca003d89a3f2477,
        0x787c2a829efaca727f8ccee5af057d6d, 0xf0d6c6f28505d2ec1430f8c6e4b5d9a7,
        0xe5abb2194ffd2723b1bb12e30ede4922, 0x9cc16990398d34ed1147d030f631272a,
        0x3a043fd6d48595dcc3e34bfef9f6b320, 0x1cb9c4935293544928228797879bc8fa,
        0x2ce56fa8662fabb3a4bcf566032a9447,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_positive_2() {
    let input = blms2_input();
    let s = input.span();
    let expected = poseidon_hash_span(s.slice(0, 4));
    check(
        "LmsBlake",
        expected,
        0x345524db7c0cfa9fdcb841841326239a9f39405d1075debdce8e3c6be5f4bf5,
        s,
        1,
    );
}

#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_live0() {
    let input: Array<felt252> = array![
        0xb4e2010a, 0xc5bfb8edcfb37d2798cc6e46c11e69b, 0x3e67650310c4cd0da8f4fb615a9b8b3,
        0x3679aded9b9e8de0a457d0946cc1d021, 0x0, 0x8051993c8e51491f13c975de95eb162a,
        0x82c4b87c626b5b765acc4f82007d4300, 0xfa26c5f8580c20d6a9e016034b396d8,
        0xde9a5d97c7e4b75f3df17b8f4305221d, 0x3bf330afecb9f427851c94236a42ba93,
        0xe57eb514bc673bcc62cdc81092d94854, 0xd6119a1ce36cb4a2bb6c9d76d2ded84f,
        0xe69d1ee53c5b5f526748457971b0e59a, 0xb810a21c497da713f0c27d5b4bb1f662,
        0x7eb9c91ba9ca628706e9ece7b6d4ffb6, 0xe9c1c70528a8171cd223e874047492bc,
        0x2e9da2b4ca372733f345af2b6aa34e95, 0x2dcf0ab6fd3e785767c1bea6e9f6b3b2,
        0x9e7d2db4127880b27698e7c1fb9f0ee2, 0xba64f3b9fc294e0f9a269d3898f6d579,
        0xb447404eaa75c9fd49f8e42f9dd3c47d, 0xbe2c0af3a476f97ae52f1474e5dcf1d6,
        0x7deeb575831a488f89d65a6d35606ac, 0x313a599929c888f76b24700440ca03c2,
        0xc053ae05b3b34728541ec097cc27593, 0xf8496d784c04896c00b0334709f4ae92,
        0x34059436db67f220d287b819ac564369, 0x83d02bd0ead7589f440503d160110d53,
        0xe786f7a31b4602b57c0ea53f29259402, 0x3b4a9c384c520bcbe1a41478fbde6dc9,
        0xf332a13bce4093b5584f66da0630751e, 0x7217ea74a1e9efcb9204cba3de4574cd,
        0xa10e18d640ae1980a6d33b68fa2719bb, 0x698af97cf37ef18088336e06f403cf46,
        0x45706db6606d23fd17386347214df070, 0x6cad5697656aab06a0f343620bae6992,
        0x70323fb0e3c444fb8dc9d99890f1c4e1, 0x4da9f863ba2d101aa5064195c58c628c,
        0x120ce7c3d489efa25b0f3435f3bb5438, 0xcb9535987ec89aeff7d773d208b6649b,
        0xffb3b9375ff4c6849ff9b9a81bb5d174, 0x2dc55abc0512a3a38b149cfd36bd4b03,
        0xc8a5fb501ff76bef0d402d0b938ca071, 0x6871b58187a9bb9e1661c256a9c6d546,
        0x613c47f2885b8aa637949cca7cee52fb, 0xd25eb6921ad9257176d3fb0cb2cbbadc,
        0xff9654076ebdcdb0bee8d980bea0b630, 0xd6b6da4f4230b7834a7275d890445349,
        0x747aac6f5b0b56295213e9160e69fd2a, 0x63ec1371171bc1703e900ebdd264869e,
        0x1b772340a5ff571c054e2c18ca100835, 0x6963cfb8721685f271c6ea5f5ebf6b72,
        0xbd8f57d7cdbd100f76384aca5836abb1, 0xe57fdeeb3e440d1e0cd1926a70699053,
        0x773b2a8e7c891023487d39bf0c85d619, 0x5c7d276304bbe76f37dd2766b7b7ceed,
        0xb89ac16316031d2079bfa2eb454f2dc9, 0xdb459892128bf0e78d606b53cfd4f6c0,
        0xb91e1f7cf09f63eef8d57478d7f6c930, 0xba2e7a0c512484b0956089c54697b123,
        0xddb3949fcce418a405252896da27fbee, 0xda6bdf13a08dc256830dd32e3ad53de4,
        0x2190da4f206a9bdf4d734f06bc268c37, 0xe8819ab3983d124caafca30345189d93,
        0x3c75f01fe8e5174b168c63fe8b2f096f, 0x9213b93ea59d552fe9172c96f94c33f3,
        0x9b1429fe2d84231df97848559c5b8849, 0xe757bc3657df63b07a3dd090874f36f7,
        0x2c0d062ac62b1b9a2d3d0696d3613b10, 0xcbb4731ba41e10f4539d10bc81cda0a7,
        0xa6858d610714a206f60091369510f9e, 0x42f8f8da1d357873de890e0b4ebf96d6,
        0xbf647cad3abe1bc02260fba44eb226cf, 0x43752810a543dc7913e9c6713dcf8135,
        0x65f3e2fa7e7aa6fd96a3ffc2211b9fba, 0xfd16ab56b30299ab73f3a7d340188374,
        0xbe6694f217351f88ab5432219f68360d, 0x6d7e73ab0030c837eaf87e49c0740aa8,
        0x7b829b041c1e530377caab9c571fc82a, 0x327d7c00a8aaf915a3ffcecdb6137067,
        0x26f895b00c9a964bdae8cb7b6eebc0e7, 0xd895289b5811ae5f010f042c39c723df,
        0x860377b494a869c3a65c1a981bf2dcbe, 0xaaab93371d97bc31c8c7f661002e3b7f,
        0x154352728d861f55e1568aa75772a1bf, 0x77f465059d121dd76dd48604c6abcfb1,
        0xfa11fc84dae10f8467a562c152147a63, 0xf854ccfe3854def131c88ea8e2f97da6,
        0xe7dbd2412fef1ad6b8f994d53cdf8d58, 0xd226ebd6e6066120f4ced92c238e2240,
        0x52d1cb15670b01c04d1d43c6c3f63fee, 0x6950a74771fbbb38f488565d75b832b6,
        0x703df16e010f5d734eadef2c3614222a, 0x44d3a09ebd608d6b0feffbfdde79f77f,
        0xcff348c49cf276dcf2a1dc8541d393d5, 0x73c5ac17c9dfa7cc7791975573f64844,
        0x5fd92727ce72bc74e24e8ea312be2d52, 0xf4477f56fc6251fa3c3455bd376ea7f4,
        0x88ced75ce7564f866dfb47f977b2d676, 0xeb10f0658ee614d786f9331f7d7cf25a,
        0x9cbfabd5ed21d42f99e728d87713d05e, 0x9206256e45550365fc870e681594d018,
        0xb17d86ea93dd45c0161dc64022d83647, 0xf26fe9ef97d0314d7f8568f424799bf7,
        0x13954f72a38820c8995dcba508402bcb, 0x2451ad9a2e93eebb278d552de2984e0c,
        0x23e4f1b856019d231018ba7395837b57, 0x1a679cffb1310774019e38ca52f2f928,
        0x51713eeaf9b2ef6b33e2bfdaaad17ec6, 0x4f3d92311d1171790442d96fe176a50a,
        0x3392f69b9e57b709781f15ea23e53eb8, 0x721437af8017de4c7accdbc56c4b2072,
        0x90aa6fbf32df4c877cb859f3149e0129, 0xba848a830a131a78d144a0523473549d,
        0x929dc7f2d6c998d5212ae54b94388a80, 0x908b95b04e3caec554e691ebc1c1d492,
        0x8d2cd2dd5c3ff6a9f87bafc262996ee6, 0xb3ec4fd56fde58ee82a81948cf2c77f6,
        0x792f1a56e60db7221ec2e8caced84345, 0x9713d66a1d473a59ac4ea5859aba9615,
        0xba447cc926f712c2a0d86940ea85701a, 0x53de91403bf8df95abf9ac93024c9890,
        0xa197560e15e31bebc36eaa9a30416714, 0x8117fac96e385081742fb0ba0877be32,
        0x4c3abd00b923415780c7f413aa8b1994, 0xa18ed6638f5e4d51b6584742d8962a54,
        0xc33a63c381b75bbde0c6475465d00f9b, 0xf140a098df6b1e02223e710d55f7d363,
        0x3965ee825d22355392ae7cc3753bb858, 0x2881782a30b61ccbf1c79db92edec507,
        0xc1a6487af12986a9c1163c6828a78560, 0x917bafeeb999ba5e94173b9fa30a04a9,
        0x51bfa531a67c034e2ce24ad4b3b6a5a3, 0xb1c9bc556b3c3c5ccba99b0e1afe85ed,
        0x6d11dc6e50e86335c294c1c70e6f16cf, 0x63782a6594ad62a1ab4da2c94532865e,
        0x6b0290d72152577f882e19d3fda50db, 0x6236828674c22450399467cf5ea4ec1b,
        0x5db179bc897b210999da6199c49b12f7, 0x83e371c52b31d4b67c52fec5e422d529,
        0xe6e5a7a1e421aed43b37e182d40d0c95, 0xa5d80e69c08ad65982e1f6a18ac6f18d,
        0x50141d03dea9e6506a1d576a9d13107f, 0xa6aebdeb68487f1a0d1ebfd34d0df525,
        0x4364badc5c1f34f41333546d97913fef, 0xfa13062e9f150a07680e411e90b94c9a,
        0x57fff58a887798de7b25a4eca5efdc50, 0xc20d7a9a798744cc6c17445ab975aa7a,
        0x55b02591aafaa9b857a8b342a1ed5c79, 0x442bf3b3b1cb178df42d7fad7cb5ae3a,
        0x7b040f369d83cf4cf3a2b0b0a6f597f4, 0x573054f1bd7f68c0676de2b173adb5e1,
        0x4edcc93954b601b7ebe697ee7850fc23, 0x58745e73782461731b25cb7245001e2,
        0xa9220ad3a420bfa13dcada355400893b, 0x179af07952cf53dbdd3b3d7d9a444f6d,
        0x9aff93e8480252a486c9daef1462da60, 0x9a3da595663b4231b3aca456850562d,
        0xb151ec5937b7f4674e66e4495e603b74, 0x6a2108150dae158e96dcef5b90465f50,
        0x63cf73cc3846961c1f086c2c2a781f02,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0x444e5d2d81ea59cad9a89580767fe3a76162b18f4c51fc6352062f27b6342ce,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x6a43c15a4dbc591a09174de76550dc80d8fd977f2a028a284389af145b34381,
        input.span(),
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_live1() {
    let input: Array<felt252> = array![
        0xb4e2010a, 0xc5bfb8edcfb37d2798cc6e46c11e69b, 0x3e67650310c4cd0da8f4fb615a9b8b3,
        0x3679aded9b9e8de0a457d0946cc1d021, 0x1, 0x4ede01fa2ca827ada89fc9ca7e55a4d7,
        0x6296a791701d15b62e1432359f19d9, 0x107bfb6ec0180dc53cb2504c9b3663fd,
        0xa991b71044e05eea6ab5bdc44398489c, 0x3155ea6e17bfb5e876d19651773143f9,
        0x8acb488862dd5f5750c7e41c6e403f6d, 0xa8d69e8d6c202fbf3376f69d72f5a4e,
        0xd5af799eefe0d4094f025563ec9caff0, 0xbdcc5c70ac8ac27f2fad3dadd021626b,
        0x2585e247f9873ba29ae75dbf32b537c2, 0xb6b682510afc069f7edb4e931962b823,
        0xdd55493c1b980216f72a7a947dd58fd6, 0x1accb36b47ef0230d101810b3e33561a,
        0xb8b80b7581dc1d179fd6bd2380996890, 0x696f069892916200aea1dce1a33728be,
        0xb47c0bbb4b2727be57809eade053b571, 0xbf7c591c30cd301d793dafbe51eeda91,
        0x65975283b37474b1a27958a9ab75c581, 0x1d92c99f59e982935aa1dc496d7f7967,
        0x384197d33c17977f465f38e4ca02ea22, 0xd52564fca9f2bfc806d454273e728da7,
        0x8e9ef78beebdd583986a12174a1c8df8, 0xa30f27043948c1b944aa24691459fb2b,
        0xbbc5e6e34830a7d315251ffb705fe1d8, 0xdf399eee175ee57112e51cb5f6068129,
        0x8bed44898b451cc959426da4cb77f491, 0x30c77a65359218adbc204e145b5cb1b5,
        0xfe153d416a46ec96bed181056b84279f, 0x3ba1a0489fe23736ffa48bc8d30dad1a,
        0xe330db540536d8c8e0179395fe68f77d, 0x5821b1e2169b31947ee25a4080d33bc4,
        0xd52d8b664e90ad88a84dc3b58e43a48, 0xc32e24f1b46f16bb67f6b30dfeefa54,
        0x3961da55b659c0b2d31a9fb73c193bea, 0x63463e19eb3917f909c1e31c713c0d8,
        0xc795882b3a14784a05e2b602a0927ee5, 0x1371971a2c6400fa9cc803ed3a02ac1,
        0x70f47a883fe32ea8adaa35e9c5445fee, 0xd3f34a8454cb63816af77ec0fbd97edf,
        0x43d3682a106695ca4779df22c20b3cf, 0x76174d05fabcb374bdb3767da05df92d,
        0xc5c488c2cf098d23cce9258bb07d2b78, 0xd40109b21e91715bceb705b1c52226bb,
        0x28b8922d2d8662424701d49f65bbaf12, 0xd876d87ea9496fe55f1d81b842f67848,
        0x8c40f01ab7c70fe726636b8ec011d991, 0x6becbbfbb0e8d1e2aa52b764dda87aa2,
        0xb60a2def566739a3f68569fe5d2902d, 0xd3d62ea91d54256efc943e915946739f,
        0x85514e0a6d34df7cd214bdb11ab2f1cc, 0x7bc9b60c8fb20358ac919224cec18dbc,
        0xbdbb03f2c5aac008dfe34d4f5ae806b3, 0x4b620eae7c9cb1570e2728d4bb439cf9,
        0x2f00e15271be0873fb5d1b03a3987ee3, 0xa54da36e3492dc96565421388b3436be,
        0x274e8fd692b21113f854ed365d03654e, 0x9089fcff5e2fad1eaaeabbaa30963f1f,
        0xb5b5141528bb4b171a14518ebacfdd5e, 0x25fd50a52b2c80ed24dfd38620c54fc2,
        0x9544ce7f8ce3d33b1bb72914a9bc3f86, 0xfd978bc75ac3dc64978accd41454b0c,
        0xdca0ebd32b18f5282fe61da08ca8589, 0x41b50e5142a7d84b022456966b9dde66,
        0x2f6ce7888b4902b9a21e85ef0641d7f8, 0x24d23f96f682382a8e23ff25646fdab1,
        0x5b20936831da2e8a96d24776aa65d1b4, 0x40d0692b2d50a831fad022d0a5dc3bb5,
        0xbcc91ffe877c21545c4831ca138a2734, 0xb76b3b3a0a88525ff84e3ef60217aa10,
        0x87a8b440ff90dd5c5e4d6a9a5260d938, 0xa2742fb201b2e261c48e9767d37c6ecc,
        0x1c5df05eae259ef01f4675e8d23e5605, 0x399fce78bffa76b1973aa0bff7d30045,
        0x5ce8eac3fd4d49e2fb4e3770fb625e82, 0x429d35907387398dc8bea27f04e98ca8,
        0x3136442d96dadb4e496055b909f0377b, 0x3bef7b107dfeb5896d4c93e265d2104b,
        0x9f254f4220d4d00993a8f5da30107c9e, 0x3c8b84becc05ccf4ef7387e41daabe43,
        0xd318566e9b1859afa29ec221fbf959e5, 0x1b3e3770d64ff1d4c8f0fa3a1c603126,
        0x33139ffc682ca9b8a14b7d94f14d2c5a, 0xd28c07236a0dbd476b3ccd6180ba4de,
        0x352909768874c6cc4b8aeed260b8c16f, 0x9f32f34c07c49dc128ae0f5410a01bb9,
        0x28efa8f795eb6bf244f538857ff0dc7d, 0x1404e4e31eb297bc5bd9e7f618fe3047,
        0xf7c2875ec9732c1ad189cbb5c4924e8, 0xf9ce7e9f116ae4512522182a70f54867,
        0x114d172419776cfe437d6d74668604c2, 0x97185db37ec573213e3d429dac130923,
        0xd291be06a7f1967de433da9319d302b6, 0x3f9011ae51fde69b7427ffec21cd8bfe,
        0x482ecc3a735358a53d016ee575978477, 0xdeae54a8baf07e389d9cce5e2664a993,
        0x7b3ef5c0c7bdbebf4521376bed998076, 0xaf858832beb8b94a2a82efa665c448d2,
        0xe20021b08e5d36e3167cb0df9f6f7c49, 0x20629dfa9541f2cb1b17bf4f39d9acb9,
        0x36cd4cd38ed681b0b401072a30820284, 0x982dceb62591a6492c09b8ee0ad86c0f,
        0xde49b467e4ddb8c321240872c7dd6c19, 0x478fbd8301504e85f486b0f28f813358,
        0x4dca91779544aafe9b3a59a3e96be09d, 0x3e19b13d637f37a35ef82fbd804e50fd,
        0xe81d8bfb5abae144be76f370e74bb76f, 0x19c4e7999c7aaa0daa2b2a918d5bcb27,
        0x72b335684d601ecbd72a92019c3db856, 0x8a1ea1e266170c07ac08c04516e0260b,
        0x727f503a44f6318a7c18b52100fd38d5, 0x51445c7022b9f328608fa6f2e6076816,
        0x7b468d93633d4e7e03f78f6c4bdc7aac, 0xec7e1e18f5f04fc87785100348725d16,
        0x8d31a57a150c855a7c0add0a11d57a44, 0xe238f3697a273988b559281373894c11,
        0xdb8439cae9150e703bd19d9a6fc2876a, 0x92545808d8c0ac677cd92b983caa9720,
        0x9063ebb0e12dadf72cc1181b8bf9bf2a, 0x60153038c739291be735eeff6415271f,
        0x8f944c7dbcc715dc996a22628c556f6a, 0x4ec50fdab7480fbf0f9984358570e027,
        0x8971c46287e0f20b6ce699e891241769, 0x9db7d2bccdf32f4d2c89a262ca6a5a4b,
        0xe564c625a1665d434b75408722a5c4ac, 0xdc4589480dcb405ad40eb52f11985898,
        0xfe7a5d282e660a5dd306ff99a6b93d7, 0xe4c1108349df591ef06722f939c2eb3b,
        0x6205731263675ca1606c44a0c52d2ff7, 0xeebbb89f50e57c1ac4d8b41532119053,
        0x18b3c498870204758466be15a53989af, 0x49d3cbb77d3cbf7d029a2ce47b32beed,
        0x634bed48be463c55c699c5771abb174a, 0x43384bcb7779df5951db21f16ee348c2,
        0x917a4845f1001e908e03f1cec727c896, 0xa48acdd56f9943b2b2e2064f7f50a173,
        0x48c34ba17dc66c7b7ad61163697e0815, 0xb89a2b0691bb62e757a889e7dd694f3b,
        0xca6e8d8075dce1f7ed462563654e1106, 0xa6aebdeb68487f1a0d1ebfd34d0df525,
        0x4364badc5c1f34f41333546d97913fef, 0xfa13062e9f150a07680e411e90b94c9a,
        0x57fff58a887798de7b25a4eca5efdc50, 0xc20d7a9a798744cc6c17445ab975aa7a,
        0x55b02591aafaa9b857a8b342a1ed5c79, 0x442bf3b3b1cb178df42d7fad7cb5ae3a,
        0x7b040f369d83cf4cf3a2b0b0a6f597f4, 0x573054f1bd7f68c0676de2b173adb5e1,
        0x4edcc93954b601b7ebe697ee7850fc23, 0x58745e73782461731b25cb7245001e2,
        0xa9220ad3a420bfa13dcada355400893b, 0x179af07952cf53dbdd3b3d7d9a444f6d,
        0x9aff93e8480252a486c9daef1462da60, 0x9a3da595663b4231b3aca456850562d,
        0xb151ec5937b7f4674e66e4495e603b74, 0x6a2108150dae158e96dcef5b90465f50,
        0x63cf73cc3846961c1f086c2c2a781f02,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0x444e5d2d81ea59cad9a89580767fe3a76162b18f4c51fc6352062f27b6342ce,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x6deaece7158fc7c696d0b1e353abf38b5a39252afed6cf26bfd5c9ab8e5cb60,
        input.span(),
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_live2() {
    let input: Array<felt252> = array![
        0xb4e2010a, 0xc5bfb8edcfb37d2798cc6e46c11e69b, 0x3e67650310c4cd0da8f4fb615a9b8b3,
        0x3679aded9b9e8de0a457d0946cc1d021, 0x2, 0x5a3f837e117e798d3de710fad4a00f95,
        0x9edae80d08a3912e7968c43ff1ed95aa, 0xec2fb1586d525f98d66b713f66e1014d,
        0xc0c4f88eff551edc9e6211761ad64ede, 0x1bf0f148be8738683175834b4f01610a,
        0xbf6586ec6055a1eaf3c37b5e8cc0d910, 0xb97ba8ae7260c1e8b7f15c89c72a9ae,
        0x64b3a23c2a50688b208f65838089ad7, 0x66aed7e78f2c878e208be00ec9ed5a25,
        0x61e326b1b03b40eb30316fffeadbc45d, 0x852f9bc0057140f3fe78b896f1e99333,
        0x5eb1921dea1697dd403d52f6d2234821, 0x6d9efb029a7d8e8a631184b99d406c61,
        0x8a58268a8bd920b2f7c291beae1214d9, 0x84311d63a4e54de2340349c616b4bb61,
        0x29bb73a9341f36d1c0678c92d5469827, 0xf751d6602bee12f0e03262ba93255480,
        0xb750c5b9b9ba1e1146c0950cbeaee6ed, 0x22acd870784a289fa1888e9f20d542ee,
        0x9e1eacaf1741f504b8e0937b972a086f, 0x1a06eb46028bc4abd75b2562b36b4b09,
        0x1f60d138f8f4ba00cde61fa40499be0c, 0x2d5c88f56a68409da0b8d0b7b6feff8f,
        0x8f2ef6e6c0d8353d0886d520035a4380, 0x7dca5e0e6f39aed2f5f2ece68cf93ec1,
        0x377342c4200a716c6d3372a91176ccfe, 0xad88e38820ec2980337d17610c8faac,
        0x165f5518ca6f92f94f23f6bb02c1f89a, 0xbd8ca3cc98c1547d045a33a55932bc7a,
        0xc97a0a39b8ad27b5e320177036deec7f, 0x759f8237c62b6b823170d66d4ba995e9,
        0x124592519aa870d1c4f732a456148ae5, 0x55962eb0b27a17ad2837a658c8127696,
        0x81cfe2d47416d503513e0346fd9eed8b, 0xced3bd28de24d035fedbbf5449d6975c,
        0x12ae34ac51af4020d60c181fe54b933, 0x975f85e9aff1635dcc653a011d8a6b2,
        0xbc7431f3c4027ef369114e31a290fdc5, 0x90167fc69a48ef44a0295ce4e33082ce,
        0x1900d0d714ae9617f83d006f0d10b1a0, 0xdd869cc6e5bec197d4fc84dbb33cb00d,
        0x8d2ed25c4ae49555590305508024b77c, 0xbea095464ec25da860de37b4a397559d,
        0x26cba9772d6bf0472f48bcb495a4f2d0, 0x480f694057dc6a9924ca0aee72baad25,
        0x8c7417036872b1092af09690de5afebd, 0xf6c5d3560e9672e43e56a86da216f2ba,
        0x4cc575869c6bb2c368e1680c42165d42, 0xcd1c7902a35175b20e02c8cceffa98a6,
        0x64a246cfd1ec72aca9222b8024e39ae0, 0x9276d3a1e550cf07176c404d7afcc440,
        0x2714ad4b5d641774a43b33f95d264cbf, 0x311b780cf6a2360032e80cf0c0e2497c,
        0x854f55a93625ba49a7b42f0ae09871bc, 0x854cdc85ff1011b4eaafbf71bb9a2560,
        0x7460a2b023375f290ed92b3b9e001463, 0x78d23e4db1f8716acadfcc3aa06d1a15,
        0x6457b46e948558d6fa3168ba62176292, 0x3b68a4c95a1ddaadf144343c852124e5,
        0x656e226511564bea53eeee0e877da3e5, 0xfe5c8506c11328a08483a3be0cadbc86,
        0x28863d9f0aa3530a14bcf50564ef2c24, 0x4b6790bc13d27e0e4e5cdf579dd23cd7,
        0x8a9769cca0de2513b7b81e374ef884bb, 0xfd5f4020292e80af9a48130dc7c56277,
        0x63078db51fd2f879278ddcc9881745ed, 0x6053f52a9b78533b9804ac6374c3bd21,
        0xa44767a3b2923da386f0c3648af311a2, 0xaac3a52887b604b19e4d8888eb5a7a08,
        0x6d9407746d4217e7525267e7329a016f, 0xa9633253b10f33149bdf957907b2589f,
        0xaa51d014920cb1a1d9baf93c3bcfa9a8, 0x7595a4e79813b0b426aa938aadfc3e98,
        0x290a6ceb288a2546ab99c3482b9f5e81, 0xec6ea730e4ad57caee7183478ea24956,
        0x778fb357f059e8bd9877a1fba4775ab0, 0x9ff25e2b90557d82a75adf941f12ab01,
        0xa0379d83783466c73623c95d38a047f7, 0xfcd10975bf613a305abe64b3bdf17414,
        0x678d50a1a2b639f21a7d7de978435308, 0x9fb4fa291989a3ab1ae3036f525fe178,
        0x71cd92843c4c54198967ab8f2638d405, 0xcfe94963e5b3045e080bcf75ea171eac,
        0xa19785abb7806f6ee63d578742c8285f, 0x9469ac5a42a745c079a331175206cbf1,
        0x266e7631dda9b9904fdbb9ef976ec67d, 0x4ec54ed4504c366948ab782cacb444ee,
        0x73f8c6e0ce6d9a8fd55091385aecf8e4, 0xcfc51f89c12812f5ba54c672f03a678c,
        0xe18947ac46cc0cafde26aee341bb944f, 0x4c1c9a212e00f20692accc957e808b29,
        0x21f5427b904bb51013e87984804c1322, 0xd2db9143db36785d93a41b4331a8d776,
        0x5e505dcdcd28362008da269fd62a06c6, 0x14487498684970f71c1f4ce0c00170c3,
        0x3f347765ebc8db38d1852e09c7f21725, 0x6841628e87c37f79a919fce75d34c148,
        0x5fff6be4aff4b9b61214021b67b985eb, 0xe66a81bb1489a16a308ae9a4ba413de8,
        0x3d9c245975e54b32c2196489e6596784, 0xc9662451422185e99f363fb41ddd4acd,
        0x599e5b3e46f43962271d468fbe2bef4d, 0xece3a947dcd5df7c494b091ac4e4cb06,
        0xb97356cc066a26d64a363c582f790369, 0xbeb76d490bfcc99fc2336606fdc0ebf4,
        0x7ae532e01d2737333c84395be5a2f9fc, 0xfd09a620573a189456aa29f44a6b1116,
        0xfea039698e363f50cc5dfac0d5f4239c, 0xe1c9ca24388b83cb01737780efa42518,
        0xe568e8e0159ccf8e64c0395ce37f97a1, 0x3343cab07612d78960fb48f6c0a5316b,
        0xc99c4871cc1ebf2bfb69d92f5cc13c0b, 0x7e6a3a92a7079426ed8ef4f9e1e1c55d,
        0x39c0e480bd1e6e9f4e950e1295147373, 0xb75b262682ffb978fdfb3e97f0dc9dd6,
        0xa1d493522286e340c0b57f65f84319e0, 0x2834066cec057a7d13dd7f7e7a40ede0,
        0x83f5f869847d5acdccbfed631ac19c7c, 0xbb1fb8f5c311ed9294607f5c7a02e4d4,
        0x5fe39611110051d7bfccc9a7a0fc1fc2, 0xbf0f2e2427eee40335786f6eff43fcd,
        0x50de69273bd31733991818d3961839ea, 0x396a81b7dbf5def759d0950704669c02,
        0xfe8dc87d005bd27e85b839e43191ccad, 0xd4226c198a059576918e871935e0cdb5,
        0x567ad024e0f6c5ee486acaf84b10893a, 0x9ce91bc1ade432a218cfa1aea91dea4b,
        0x981892303f943f3c3f69eb21b11938ac, 0xd7006092255733cd33eb7ef109627113,
        0x4ab27512dda24a5a5d0e538b0b9e04ec, 0xef42b5733b64c8ecc71b2ecc785109d4,
        0x396d7cd46fb626d541c7a89b3845281b, 0x1fdfa54283ddfd948e7c37b9801f5b38,
        0x208aa0a2fb0309ed8726eae1532bef42, 0xbf45eaf8906f91e35baecd8e19cd7876,
        0x1fd42b916e4db1ac1f709ad5725cc39e, 0x8d39e6b1c26275676d6730131ae6e2fe,
        0xa568772f5a078e9e90ec07bd2e0bf350, 0xe0f4860cdc5682de81e68dc057b4a714,
        0x3e363f176b25e1b2d421ada56979141c, 0xfa13062e9f150a07680e411e90b94c9a,
        0x57fff58a887798de7b25a4eca5efdc50, 0xc20d7a9a798744cc6c17445ab975aa7a,
        0x55b02591aafaa9b857a8b342a1ed5c79, 0x442bf3b3b1cb178df42d7fad7cb5ae3a,
        0x7b040f369d83cf4cf3a2b0b0a6f597f4, 0x573054f1bd7f68c0676de2b173adb5e1,
        0x4edcc93954b601b7ebe697ee7850fc23, 0x58745e73782461731b25cb7245001e2,
        0xa9220ad3a420bfa13dcada355400893b, 0x179af07952cf53dbdd3b3d7d9a444f6d,
        0x9aff93e8480252a486c9daef1462da60, 0x9a3da595663b4231b3aca456850562d,
        0xb151ec5937b7f4674e66e4495e603b74, 0x6a2108150dae158e96dcef5b90465f50,
        0x63cf73cc3846961c1f086c2c2a781f02,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0x444e5d2d81ea59cad9a89580767fe3a76162b18f4c51fc6352062f27b6342ce,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x1c5f543b7d0b8f73e2bd4574f9a64af2c9a8b13dcc220910cd4f28f38eb48bf,
        input.span(),
        1,
    );
}
