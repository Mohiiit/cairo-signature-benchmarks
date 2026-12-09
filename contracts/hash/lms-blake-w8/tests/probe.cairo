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
        0xb8e2010a, 0xaa30967ce1eae19a977f6c20070d0a33, 0x145def716dd56c0e5f5385546a2bcf11,
        0x8bd9e2094434be4ae0e0f6871e4bdc00, 0x0, 0x187585e7a0424a4f665f07d3945a9201,
        0x2aae78f7e38d9a790a499936239d36de, 0xb4b81ec8990515a0b41b07c07665b985,
        0x42c35ab27c9ccaf7edc1174b6fed4733, 0x80f70d5a9a980c99a1aab7c20e8a27ad,
        0x545c154a2df19d460847a4a9ac93a742, 0x801f5586454dea35e7a379893e16f6c9,
        0xfa23f60e9355b3a2a15e097bd885cfee, 0x9ee6b155325d5969809cc589607dc88a,
        0x694e5a603e4e1cfce44aa7951c111eef, 0xfef9e1c3a61e8d104fdab2baacc07ae4,
        0xd39c9918bf4fe24a25086d4d97780f99, 0x13005b5c0f13a9b50ef2f455b14ce99a,
        0xf830e610b10ef4bc8557748cc841ae1d, 0x2e624f3917e45fe8e52ff1a50aea0f24,
        0xb71104369a1d287ece99b09daec0ffd2, 0x8712eef3054eea5e02f62faaffe58768,
        0x9928cfde9f82db66b54587eaa886a89f, 0x13a1dff12abf9467661bc7c8e484899a,
        0x1c8307533434ea0240a9781f77a5707e, 0x508b418cd8179213fa7ec820b61c4e56,
        0x3c469d2e6f174d254ff3ad8ed07f7eb, 0xc6f9879cd47d70610ae3ccabc25b80a3,
        0x7e6350867038b80a8ceb02f0c594646, 0x55a954f568d841f5193df5d3ec744d2c,
        0xe575d95643fe90d0d7e6775f920cc95c, 0x45143595645817ef1269be2e4375788f,
        0xdd06e9485d97c6ba7c6891c77961e37c, 0x5721cf7b2611a03ae229a32d8304338d,
        0x84de595ad4aa8529ad2f6e2f280cdd2, 0xb8ede3ebb00c05900bdad17b6e1638d1,
        0xfbc5ad7e499850e850c31de33f7249e1, 0x19fd3319c2fa228b7bdbd446531f9fb1,
        0xdcdbb2debc009471dbfd21b5fb99b471, 0xc1c0ece88ae2b006f1c48795afac2fd2,
        0x9fff6f81338821437f91dc52acc651fa, 0xc429077be64d27eece5ab635cd75f7d9,
        0x2c0b9471dc706000470ee4a9f3d57d10, 0x28f801b55b376536527b5ef78157887a,
        0xb0977a80d8dfd2cdca1fb3863406a67, 0xde31e8268afb7c3c553bf121d05092da,
        0xac10f5b1f2ddadbc0f2d32bccbfaddd4, 0x84baf01f87ab54d418bc503cf26dd45,
        0x1051a0aa7278b9534bdc0597a25da833, 0xabd3aa8e6a046fe0f1f53d04bf6f9efd,
        0xb02a56fdb62afb12222a1fea97f2257e, 0xd065b57602b1fcf92d3b237b8b99d79e,
        0xd45127bc619f4650999c97e07e1fd808, 0xebee6b4a08485926eb845459547a14f7,
        0x3586088511e98ff8c6700188f3a8a7f9, 0x88758a24e4897398a1dccb0fe4f7d3b0,
        0xf7766cc60b67a5fe9fdb857d7086ec4c, 0xedb69f0df3bc033a81208613abb9322,
        0xdca95f7fa25786628af1f8b3f1cbcd95, 0xc48aa3addf6a042192944eb3c1dd3f9d,
        0xf535670914e93ace72f6b72171261c54, 0x1143cd9b7153a2480f82ce5a0b6aefcc,
        0x4a13574d59a43672c49cbed6d034eb9f, 0xac178c4ce24fade100dc1ca030eb99ef,
        0xe023fc024c016b51483398c1d99a5f73, 0x6ae3fbebcd6b9eb428bca463ddb9c160,
        0xd46f07740b515a01e7e8832d64a0fa7f, 0x7c26d28dedef38413cd8741f23aac9bb,
        0xaaf0dac7730bf99344afa0890ff637ab, 0xd1ebba5593a8cb050955f2ce4a9b6fd3,
        0xd4416d9ee3d04ecc168910a7715ba9ed, 0xe9fb68d87ff2f8be019fcb2c8f6a530,
        0xb5bad090cc5ee87f5233d20d8f3fc2eb, 0xf183d5cebb518ac6784a71bf6dfb3d70,
        0xd460d1aba07e430db7c738b132424a86, 0x4904404a51eaa2f7d0808cc5037bd068,
        0x39c5740c7fd17b818c2404fccfd68791, 0x49f6d46d7712da8631af29dde1d3d012,
        0xdfda444867e5e04be5f56c43c9d4a04e, 0xb35e707c6a45a0eccfb6758e8fdb9564,
        0x4538e2fd5694d55075238a69468ca991, 0x8731b0905e0981665f1351ce24594e6,
        0x22067b8a7c3bfb3ff1e955fae38047c0, 0xee8da6d8d0350d035943ffd7963b3f3d,
        0x42b6f31dc6d5c9ebff3b2a428957c20d, 0xb37490c7d569c59567ddeff925cdc632,
        0xb58989d9a21cd69ce50c99a7e7f2da60, 0x3c18b3e9e683d841828a30ecb3cfe3ce,
        0xf5806b084333139f3580c6574ab65779, 0x2ec78a400a90e3e526c72aa1dee5e6de,
        0x6a1f60b06baa3dbd66bb84ffdf940028, 0x3a201b0772eb16648a6cbea529f595ba,
        0xb437d2229dc1c04a446dfc7a8fcb2cd6, 0x6c812968e082402acea97067d1e317a,
        0x626358aa974705f903f891764fcb618e,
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
    edited.append_span(s.slice(0, 94));
    edited.append(*s.at(94) + 1);
    edited.append_span(s.slice(95, s.len() - 95));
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
    edited.append_span(s.slice(0, 71));
    edited.append(*s.at(71) + 1);
    edited.append_span(s.slice(72, s.len() - 72));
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
        0xb8e2010a, 0xaa30967ce1eae19a977f6c20070d0a33, 0x145def716dd56c0e5f5385546a2bcf11,
        0x8bd9e2094434be4ae0e0f6871e4bdc00, 0x1, 0xee64610983e8527b70844788f307ecb8,
        0x40bfa55495c24e889ae02210cff30fb5, 0x5cc6325dbc79b655a3ba4f340c7bd3a,
        0x91e9d59ee902c2e6aec97eda9f696446, 0xb5d48cd7a2cbf275027088d7fbee9f0d,
        0xfd85882861ce6b605130f3943fc007d4, 0xb6ba4b5c54762d9411a0d8a04ad6ef87,
        0x2926bb323282d85119bbc34bbdc5cd99, 0xe15c1065129e9a01bcdaa2bdbfb77f2b,
        0x93fbe483810bacfc82c2d4bada5df4b5, 0x58b99fa5b37491e80e656f2cefd08fbe,
        0xc2560bba992da81b7cc2cada982f254c, 0x5ab534cd3e40c576e61ce10212ccd02e,
        0x2210ddb81fbaa6065ecee90a858adb7f, 0xc004b57fcf802bf129dd4317c093f160,
        0x5b76a03947a415c71265e3d6b0fba042, 0xd2faa2b569b57a025c669dd1786ab3ea,
        0x191dff957bd32445caec4368b454cec4, 0xcc091a7690e9c6dd59a8fece02e3663f,
        0x6698822753a2b9128890347ba4773f62, 0xbb7ac69ece3ef937b003f01ba167e563,
        0xaf16992da63d1343d114aaefe6bcc9ea, 0x6159ec3aef90acfdf1db370196c799e9,
        0x13ef75285dad91720f6c3dd02e9ae9f7, 0xc85f37650be4475e93dd524717ec4a07,
        0x5da052824ac51875c90e578f66928e5e, 0xef0a2fa6e14055950454f92b4840918,
        0x1ab4e919d3c88c5f8e13550d6c6f21f2, 0x23568c074d158efb121ae51bfe7c68f0,
        0xb86f7767e06ad8fa6a94d96baaebd856, 0x174fc788753ee0acef592224f255b834,
        0xa36f8a46576cd47e5c1142eb1f108473, 0xf1e0f547482ba47e4f1cddf09db179d,
        0xd890b387e5fe9593a990e9f90647003e, 0x3d024b5df155f3bda71d51ac82ac5f57,
        0x5041b6de71a6d69e5ceb18f15f5abc6b, 0xbe5f1961625764dc51afda89ee216bc1,
        0x64576c07931775f34f4c14a6388c59be, 0x89b139a6b7a4ba08356248603c37b6c7,
        0xf4596330384787711ac825798a2da7ba, 0xa9a7351cb3ab19e31a5e5bf9caafedc4,
        0xcb106107f759f73cfb7902e15a53b35c, 0x5d742fc13746ba22c95c7e17b8d0cf07,
        0x942e89810e536a3b434f172964c72f8d, 0x1756c1c081c1cd7af152c63068f4bfb,
        0x8eab124767bb3c1d9b9dae72a415ac23, 0x518220840c4690909a0d87022e889d0,
        0xf38c6126d17eff6df539f66da74575ce, 0xbe54f74220dff793da1100d6216f2980,
        0x723d0d570eabecb62d72d1c6040040d3, 0x317a5b2fd00f195e1cc32c37ff5c60e8,
        0xb5b8600b55f1861b1d4b8461f2b33ef0, 0x78afbcbe013204a58a03a94116b391b,
        0x4182cf736d7913a66f24556edfbe61d6, 0x8373984ec3a24120b3eb7245fd222bf9,
        0xafc53c8e58fcbe1fc082012f677462d, 0x4ee51c1d1ae23ebefef7748c8ff5a6bf,
        0x7c8666d847d812ec5d86e251c3f1f8a9, 0xa53ae84b5b906518f827d62686a3d136,
        0x147b28c84695870f1867f6a2b0895acb, 0xae5cf449c6e86b5f1b3fd6035c9c9638,
        0x841953c82390c9847484e0c98cd2ae92, 0xad8bc71549aa7d9e59e96c02fe4fc04,
        0x2ff94b8a36fc759faf35648afbb8f75b, 0x3730f171c7ebeff0f8c4bb9f8ca4ab40,
        0x51ec29e7f2453726792542814dbb037e, 0x4456936a1c6b292bea2a4d035729e3b2,
        0x1c284c01b470ee473ab964d47df83130, 0xc009b3eba9ccbfcb289216e3e02445,
        0x40c28edfa872553ab861f41506a2d724, 0x2daca08f038d46d5aeffbbb45aa7a466,
        0xd8f4f244c68b0da28dbe8897a0ae80e9, 0x49f6d46d7712da8631af29dde1d3d012,
        0xdfda444867e5e04be5f56c43c9d4a04e, 0xb35e707c6a45a0eccfb6758e8fdb9564,
        0x4538e2fd5694d55075238a69468ca991, 0x8731b0905e0981665f1351ce24594e6,
        0x22067b8a7c3bfb3ff1e955fae38047c0, 0xee8da6d8d0350d035943ffd7963b3f3d,
        0x42b6f31dc6d5c9ebff3b2a428957c20d, 0xb37490c7d569c59567ddeff925cdc632,
        0xb58989d9a21cd69ce50c99a7e7f2da60, 0x3c18b3e9e683d841828a30ecb3cfe3ce,
        0xf5806b084333139f3580c6574ab65779, 0x2ec78a400a90e3e526c72aa1dee5e6de,
        0x6a1f60b06baa3dbd66bb84ffdf940028, 0x3a201b0772eb16648a6cbea529f595ba,
        0xb437d2229dc1c04a446dfc7a8fcb2cd6, 0x6c812968e082402acea97067d1e317a,
        0x626358aa974705f903f891764fcb618e,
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
        0xb8e2010a, 0xaa30967ce1eae19a977f6c20070d0a33, 0x145def716dd56c0e5f5385546a2bcf11,
        0x8bd9e2094434be4ae0e0f6871e4bdc00, 0x2, 0x435ff2b7397a42eb577203e8789060ee,
        0xe1a53263ac4af3debf179b3d7774cabb, 0x3fa1cace9e61157dffade9dbc51e6b53,
        0xb1d98d72f3d6771d05f8b7f18db4723f, 0xbf52914bd935bcaf931159dcf797fd5a,
        0x627b60cb11890221c0e5dfa100e71d34, 0x52134876d95700a04dfeef3f7c5c30c4,
        0x4026c962cf9396c3ea1c4e2e2f9f9b98, 0xb8924ea173261ba92c1192d6ad34cdee,
        0x89cce08122351b11c874afbadf3a8775, 0x635ab4719502a71d2c02a0a709b851a9,
        0x51a3173d5197b5594a0b0872001b1c81, 0x39b5a58fbd192fa2b9c9289244f1d82a,
        0x7977eaedefdfc8dcccb49381244a7bce, 0xe9b483fa1a5f3b4a6f0adbce2481d1d2,
        0x370f71f9f5388bd979afd0bbec4411d0, 0x47a48ea89752cc6d4f3ae933f7005b8,
        0x25aa11a73a1a8e0acbac18b5f7267ccf, 0x5513072b2da9658081d53c8c1322ae50,
        0x781e39d128ecf25eeecb7057ddfe8d19, 0xe36581430485d1f2b948ee559887c575,
        0x8268e5762d8cbba63d79fef8666b9fbe, 0x915e55a8c9e5b8665a84ad468986f9cf,
        0xf196a8ac446ba2060005be9ccc7412b5, 0xb9b65815ac788df8a7b8a2a37a7d0d64,
        0x63a421f258a2cc36d79502b37dcd8645, 0xdbaf4fc1808f5d4c87e885b069599a35,
        0xbd4531fedb23c1a29bdc25cf419f6ca6, 0x6a95c5deafc720a9c995d05d3a99bb07,
        0xc2a16a66eadbdf753c03d47243a35734, 0xb2be79ba835a8f00466077cd912ee3fe,
        0x34c8839c23f3ec1301988da77331adc0, 0x5f66d2b467b63fa594607222c38ac4af,
        0x9b375dd83641835101c3093fd5183a5e, 0xc25d5bae50ae4bde6e346d540453a426,
        0x493ecd2c6d49926f3863ed64e0f13490, 0x5bf1b8c94e1020827db959a8dab1e92e,
        0x563984e0f886ff5a23a49fbe5372a1df, 0x52981623c479c6d2c865b4aca83d82d2,
        0xcedc3934125e31db7baefc041191a854, 0xadb9979cfaae3002487fceb1710fac75,
        0x69a06e0591e762e2ecb4bf6049d34bcd, 0xae5564246eda3caf798a38ad6ad639cf,
        0xe86f2c9648b776bdf43230db458b5eb3, 0xc3505b677988ada3e5895354862d917d,
        0xc7b7e3b1d7d8449159dd3dc44c15962c, 0xa0420d5a818fd1b8ba1fe53603e3dba1,
        0x177680ba0c8a3b7854db7aa51ed78a9, 0x22bc6fbb07f5afbaaf3592dbf09a45c1,
        0x9e761379e24afa18f1ddcd651c5d1c4d, 0xa22715066af636ed105a0bd45c3cf504,
        0xc54f92b6f4a77a906e4d12bf1a9bf9ee, 0x714890500e7cf3d207636e6cb6b6e8df,
        0x61eef705fe1aa8cd5b4c5f1ea31c4817, 0x3f3f035b4580295cf6a024a8b1c364b0,
        0xb79c6b635268259cb42586ecebe8820c, 0x25a4dde0687c91a3820520da1cf8365c,
        0x4c71676bcae4784b45182cef07bed56d, 0x740399de8a7b9548baa6a16ca364d459,
        0x86e95a7bb977e1b58e4a5013c7b95cd4, 0xb38c3455adb60b3f5bbaf1e5be33584e,
        0x55238f0714cc6b4ad59d2b2fa4a65659, 0x43ca477e6cab38c4ccc35a4c8932810,
        0xb08c11d2ec2808daf3c150fffb04aad5, 0xb2fc06ed39de0394cfe389f68797cef7,
        0x22b1f13ff15426505c62382b49867c6a, 0xb3edead33fd1ffb96a6d072b1bfb5330,
        0xf4db8ecfd9ec2105de02de4a00aecc52, 0xd2b959c99e1d506e635cbfc20bdfefad,
        0xbace04e7f2c80dcfcfc6fcfa7e8d7a70, 0xa8746cc8cd58ca876832bf63c0f53f58,
        0x88d4295dd0e69f28e4d21ca5b834efdb, 0x319351fb32f441d35997eba119a23c08,
        0xfc7ba3ff75f39c107af99473da006460, 0xb35e707c6a45a0eccfb6758e8fdb9564,
        0x4538e2fd5694d55075238a69468ca991, 0x8731b0905e0981665f1351ce24594e6,
        0x22067b8a7c3bfb3ff1e955fae38047c0, 0xee8da6d8d0350d035943ffd7963b3f3d,
        0x42b6f31dc6d5c9ebff3b2a428957c20d, 0xb37490c7d569c59567ddeff925cdc632,
        0xb58989d9a21cd69ce50c99a7e7f2da60, 0x3c18b3e9e683d841828a30ecb3cfe3ce,
        0xf5806b084333139f3580c6574ab65779, 0x2ec78a400a90e3e526c72aa1dee5e6de,
        0x6a1f60b06baa3dbd66bb84ffdf940028, 0x3a201b0772eb16648a6cbea529f595ba,
        0xb437d2229dc1c04a446dfc7a8fcb2cd6, 0x6c812968e082402acea97067d1e317a,
        0x626358aa974705f903f891764fcb618e,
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
        0xb8e2010a, 0x4c045d4d5957443f65930e5ba635b974, 0x619f5f5dffcf848d3504555b7e29b8b0,
        0x73dea21c2196a92d2073a3f12c99f9b9, 0x0, 0x860b2192e534d3f4ae7b138bda3e0a0f,
        0x188e251701b43a6c729f6a1758357c65, 0x1ab1acc2e16be45faa62f94e4cab7395,
        0x5a82087be3172f745c3d8b727a700b12, 0x959dd9424594d1108bbec749b115ba90,
        0x104b574eff035c380dab9702a938dc5, 0xe46fea28266412c12d9d92f17131e8b,
        0x797cd095cb75dde89ab7ae2ab2daa19e, 0x7396f64bb305b5258ec6f3c67a21b3cf,
        0x852e2ca057b4745294294e7cda5c64d7, 0x26d4f76939970bdb0bb6ba5300de9966,
        0xcba551b8657ba59484dec138ece7dfd6, 0xa2b996d000474d4a20871f5a812c000b,
        0xed2ce86968246f57b4be878674ac743c, 0x92b8185ca5f9d77153e10f7ec816731a,
        0x15d83770918fc6db06210fbb62020939, 0xd7b3e60f0d18edaca42372eb3dec52ad,
        0x681d8724cfe39aa411885280783ab050, 0xdaf0c90abba01ed2f761c74f4bb83213,
        0xd52b028a2075c3509258eaf08b42a3c5, 0xc32a068fa0c123c255535662f060fd12,
        0xaa8203511705daf1ad84aa273f7f2513, 0x37ed41470ab8d85f3ed354090c51d444,
        0x3c235a7f40fde2b8dbe01bc4ccbae378, 0x45baca9f84ab5f4cf37b6c407b3030ac,
        0x3e24299eb7eae326081db563a167896d, 0x6b8f6e96de5538ba0f0855535c585929,
        0x4a004e159b5686d7ff12b854760c62d8, 0x104046fc489a8b9f3c63b328e62912fc,
        0x6959a6b5763314c3fa5a96e85e6e0a96, 0x74d170e910db6652d1f2426df19663c0,
        0xa617e9d9d9788201d948c1637216f575, 0xf6defa158d6bde5dbd394c620866acc2,
        0xdcb47d5fe32b59fd1ec72ba6ec1c84c, 0x51bbf7104ed0e2ea207e1b23e183fd84,
        0x5de6f065ff071b7702da5b0f8258c6d, 0x91ec7922e58735c4cf6e53dc3c635832,
        0x89433691b440637d932508bbf2f34ee5, 0xecdc4bd18caa73c7e14b3531493a420c,
        0xa430d33eb29b28536848947af22184f1, 0xe1c2cde4e5e168218db7c66a98d26447,
        0x7cdeeac8202f1ee8415c1350e5ee4ebb, 0xd497113e4c1dc1dc04e3e4da3403ef3,
        0x3fc1629928e0c0f55093f3b3321f2a0a, 0x89465791befa030c1735d2693c151d8a,
        0x845d065cc79d69ec7bd0f0a4445f38aa, 0x1cf2d9fe41f7ea7de3e6bf4b428c56d8,
        0x2ed3233aa8b9c8847c26ea168ea4ec10, 0x1659fccebd04d006f6951c4a9eac9ccd,
        0x3cba93c3e680f759d6e84243d58db7d9, 0xc4520656e3019848ee5255f84ceff8ac,
        0x185852e04dcbd69a883e6648d1f52847, 0x1879e4d8eb891bb703d7721aa257d446,
        0x8e0a9c4f6512d6db4d7a15e0e25b4ae3, 0xaa6fcdff0b01cf4027208f7114a3a697,
        0x80b2fc347279d8ea51e523999f6d9f63, 0x7cda8ec8b997b1f46999f0b6c95c84d8,
        0x10f2de2d857e790b7fef8a06236f855e, 0xac986968d24dc864264b3a014be49ae4,
        0x5ad17149758b704fb5bbe98bde4ae8c2, 0x4b6895dffe35657b252778da2a53d443,
        0x9d813e2228eccc50427f4e0110468d06, 0xff7a2f32a27a98d1251ea42528647f08,
        0x4a74fb7a82d70bc9a86206a51b690260, 0xd62d9c3825f07044116b04a4f5150b95,
        0x27d3c3793b83005fbe176250d626d76a, 0x5448ffeb653522ae799f8698b987bdb8,
        0x6422e849851b1b25c818434d72ed5325, 0xb43d8be749d22adcf5ab5b4204fd1851,
        0x33d53523fa22d5c3711ab4906fa06b97, 0x31229891ad90beadc740c9130a4da219,
        0x1193d5656da73e9362d63e7601a4d8bc, 0xe53c4417138cf10dbab6e5d9df901278,
        0x7c695b1fd1df0d1cf49cd244ccb9ce82, 0x2753a7c76712dfcbd2cae0575cbbe1d7,
        0x8c8bc01ba428b0ec4c1e36d15fca85d6, 0xd6e505d995f30f7c75fc4590bb9b75fa,
        0x419efe39cc29e8c355aad92ca31d2533, 0x272cd56ad370e24ffa6e310f140a2db3,
        0x94dcf8bbfecc8a34c7cd061cc02efba8, 0x3e5e43eea00d9247ab405ca99d19453d,
        0xc32e17b5e194303f776f1177a8bdd13d, 0xb34904e3b732c6d422d1a33d70c72833,
        0x9d882d17170229b2d1a125a6da7c5347, 0xba8cba46285d2ae7b818bd80cd07e5b0,
        0x1d96a7a7619d6014dd25cf3615ceb42, 0x31d734967541ecd3411f553736b93b8a,
        0x961f9c9e4764ae2b702a1c8a340f2278, 0xbe08b9c765ccb21808115d306598bb16,
        0x6a2a1cf54c2c5e1e7a4ee84b647a275b,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0xc0ebb3503f3400b90833ded5fd4dc63f4bf2119c891949779320d0bd4c3bf0,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x36c8c8989d435ebfb58e89c67e9653947b919019bfa7206e761fa452eb6d5df,
        input.span(),
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_live1() {
    let input: Array<felt252> = array![
        0xb8e2010a, 0x4c045d4d5957443f65930e5ba635b974, 0x619f5f5dffcf848d3504555b7e29b8b0,
        0x73dea21c2196a92d2073a3f12c99f9b9, 0x1, 0x2e7ec96f5a7dab05907b8a6323f4d811,
        0xf1c09e67a8675bc777b3c30cd586c6e5, 0x2f9e293f406565ba6739a0494c6c7825,
        0xabb37a26467f36fc62aa514a788fc172, 0x6e1b3013ec434ff44f7936a51ee42977,
        0x11bc1ffbb7c1d9cbe5f2a76caf86483e, 0x17991f7e9a5dbb8b64dc113873133b6f,
        0x5b86e99631dd914bb668669f63a855ae, 0xbb008a0e6141d396b9f13f180717d7e7,
        0x146301e1b434cb82dfdfb229a1f62fc3, 0x5165b1f7cc92b781ed7cf9c7e35f9727,
        0x34dc87cd3039078882ba8e4bebd30fde, 0x439e881011d004a55e32f6d6ead42f12,
        0x4f4ff2970d977a2f679f572c346ef34e, 0x8b6a361afc5477f71e482313e77a9918,
        0x7121e732c390666548a06bf8a72f2edd, 0x8422e18d4520f7ea1847a3941eeaf1e8,
        0x4d81973f4383edd94a5a4410671597ab, 0xfa2e8d4b9db607e43065cea3a899c6f7,
        0x550d1cba351141ff7dbc9de5b40e813d, 0x15491998a78159e42bc4999721e4df99,
        0xaf1ce09f4dab2bc51e33d369b2508c1a, 0x8bc93459b5db1cd873f8035676863dff,
        0x1a34c0058dfb2502632f58c353754804, 0x3a9d8542d68cede05aa9ed7a76aa8427,
        0x57974bebca090b8696401b4973e3e706, 0x5e6f616914fa3d14f4f494d3fce7e789,
        0x627c3391aa6a7d73776b6744db8cfc19, 0x919df4159bd1ca6e636bc8b3ebf92f5a,
        0x7a37e277a18b5d251c8531cc8d7bf3e5, 0xc274ceb9d37918c3e5755af28bd586dd,
        0x2a7e303be53167c06e307c85848afe4d, 0xff86294533b2d781d7938246eda96ea6,
        0x9bf960d70f7a6627727601141b8ecbf, 0xec1e712402e6beec9c4acd8d6174b554,
        0xfe359aadea8280bba929f0b1e47c4f7, 0xe8e464531f3aa3eaf37b3323dc1bed7e,
        0xb499d333a850ea6d4b000f6f2856445f, 0xc3ed0795810f5dc4f6ff5144d23384a,
        0x9dbc9098890e6f3c1e06993d46f535ad, 0x48dd1daa431d0669e0878216dc868bb,
        0x38a483ebf809018e786c59dc47d1a3da, 0x8b089a6e8408b41b0ae1175d9ae7d223,
        0xeece1ab565b190721ff00066bf839722, 0x85db441a8014c88573b224c837a36ec2,
        0x50fe1ed837626e5280fb69396aeccfec, 0x9e24d773c746d761618bb1d67388f731,
        0xfe5a0e68fcf8173e097c47c134f2b904, 0x541bf4123d584fbd0087e3c1f0952c51,
        0xf7674cd34adc4730664592b87aa2280, 0x2df4c8cae823ccbfdc26f7133ea29e45,
        0x7dae1470048040c6f043748ef5cdfa4e, 0x60071b2f1bd2342ba72cf51818ca8e2c,
        0xea0ae815348f613d5e58fe11739a02c8, 0x2fcf1d9b464a973550596ccc0dc36c32,
        0xb2e2e8903b1eb7ce9aa4ecba665b4820, 0xecce27dc029d7605f9b121db682c2387,
        0x58e1be7f911db9d35e62ff2b6b23430c, 0x866172e679d1504f6c7fd52b3cf23e21,
        0xb69884951659f2ac68263353bd925e2b, 0x5588460081aa8b27f123f758da06eaae,
        0xb7032d96a2c8d1496d41a334257f2282, 0x2384ed481e67e1f4e32ec267685f7ed1,
        0x5c62977b865a2ef71f6dddb0498e944f, 0xf3877bd182171e75ab8ca34ec60bd304,
        0x7d1796e602acefec67f6c0687ef02bb6, 0x6a7f5f42ed57f6ce3ba150ba71c4cf83,
        0xa4fff474042c3ab013c9a06d05ad31fa, 0x15283484bd01de4d048d12743887a1cc,
        0x23de061796cba7aef634e943ac58c9b5, 0xd7f1b0ba1cd3c6dc18ed6b18a198fc85,
        0x994f7629921dc22038b9516d8a740904, 0xe53c4417138cf10dbab6e5d9df901278,
        0x7c695b1fd1df0d1cf49cd244ccb9ce82, 0x2753a7c76712dfcbd2cae0575cbbe1d7,
        0x8c8bc01ba428b0ec4c1e36d15fca85d6, 0xd6e505d995f30f7c75fc4590bb9b75fa,
        0x419efe39cc29e8c355aad92ca31d2533, 0x272cd56ad370e24ffa6e310f140a2db3,
        0x94dcf8bbfecc8a34c7cd061cc02efba8, 0x3e5e43eea00d9247ab405ca99d19453d,
        0xc32e17b5e194303f776f1177a8bdd13d, 0xb34904e3b732c6d422d1a33d70c72833,
        0x9d882d17170229b2d1a125a6da7c5347, 0xba8cba46285d2ae7b818bd80cd07e5b0,
        0x1d96a7a7619d6014dd25cf3615ceb42, 0x31d734967541ecd3411f553736b93b8a,
        0x961f9c9e4764ae2b702a1c8a340f2278, 0xbe08b9c765ccb21808115d306598bb16,
        0x6a2a1cf54c2c5e1e7a4ee84b647a275b,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0xc0ebb3503f3400b90833ded5fd4dc63f4bf2119c891949779320d0bd4c3bf0,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x7b670c9ad5ae3c2d2d0672c321d7fc9a03157fb8ae0d6606388bf0bba43e5d5,
        input.span(),
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn blms_live2() {
    let input: Array<felt252> = array![
        0xb8e2010a, 0x4c045d4d5957443f65930e5ba635b974, 0x619f5f5dffcf848d3504555b7e29b8b0,
        0x73dea21c2196a92d2073a3f12c99f9b9, 0x2, 0xb46ff73cd98c7e205f0d067652b4d2f8,
        0xdb051b9f559b644f8a68af0307d083d5, 0x5f8561713f895946837e958f5870023f,
        0x422ae126419c79f7348b0fc7f96be765, 0x5e031dd5ae1fecb3cfff02984112bd28,
        0x74abc09d5246a79559a1b5dcb8788306, 0xcc50b7d19da68b7b71372c66ee46d041,
        0xea5516e8fa3f604cf17c020f90d1e1a6, 0x2cd41776d71205c06a50d6157a8ebe16,
        0x354e6aa8b3ea49ae1d57ea0f0695c683, 0x4b2b167245752a053dbd624c998f71f9,
        0xf9ca63123033ff6a2d700c8cfbfeaadf, 0x58813c6f862e4f1ecb500f6d13b8edee,
        0xe890ad3c35542b7f8d66efcf7da8fd95, 0x41966bfbbb58bbef1711f93a77e24eec,
        0xb1d0764af3ee7a70416b74632c5273c6, 0x8b4c1845113a3fa84692c84057256e1f,
        0x6deca3daa13b7d81d5ebffb7f0cc3380, 0xa14891cc33b6f54ffbbb2f30b37d7fca,
        0xc18191b0b92e2f5d0e730e905a03c211, 0xdfc39eae92a2ae267cfdfe504162c5ab,
        0xc3b55debb7493a3b7a5adf1c3bd3f41e, 0x23d8735b31cb23385c41c61d7f877b6a,
        0x217674ae3568a2f5db952450f1f0214d, 0xb11d8f4ad36a50f18ef0f4cf11c3ca9f,
        0xdabb62139c15d28b93b5babc6c9e7ec7, 0x3b7f613b7b7c52fee7ff6deb07db5c37,
        0x54bb6ea4456e2bf3830e57c182dba8ee, 0xca1491f519437a5f5b7621bc14c423d2,
        0xe3c10975adf5c2574cbc9084e1b7509, 0x5d0748bbcda86865a2295362a8aa2903,
        0xe11d94bb90ca94de967d23712f428616, 0x54abc184ebdffc372cfd40e8694a88f5,
        0xc5e74475078c4888920bcc3730a592d, 0x1ef9f810da98e2a7c9cfe71e4a013233,
        0xe8f611f8ac59b404b4535a35689d044d, 0xf6d28150ad0069152da2459d474fd7c5,
        0x3eb66f4ad6e5765ada66c89aba6c3899, 0xdc748d61e6d659f4edf44570f579300a,
        0xc4d32d58fbde600cb2b66a5abf428907, 0x4e6d4ae32f1a1a9020f65857916cc427,
        0xc00b4542c48afa49fe719263125ef4e5, 0x4458bbebe15861283c66b7efd0c91987,
        0x4eae721800e6ec729ed7d184b041c5f4, 0x125bf8a60f1ca2dcd192f00265008967,
        0xe885a5796e883f55a8de0194616845f0, 0xff0f6570c27fbcacb8b0a99f4b02b7bc,
        0x332a7d0698e52c7b7ca0c3f9f199b4fc, 0x7fef7f084067d96fa3404333e98e9fb3,
        0xe08f0109714d75d33a0146eb1383f369, 0x2a73f7039e817e8ebcd3c99f27fdf6aa,
        0x91926137fbd1f74be09a074417a1d799, 0x5a8d4718d751e673c923e730b7c0cb48,
        0x2c4ced304ee4644bbe369b15abc81ff, 0xa3222cfcb6bd973457ff3f34924292d7,
        0x153f94378a9de2cbdf1e675a3b791e9a, 0x4f645efeb404af8fa26bce61330b4dd5,
        0x4ad34811bff1840ecd07d6b08cbfdaa0, 0xfd781a4bb777fad8d76bd6ab55c9706f,
        0x184373c49deabdb6b97881ff4f763028, 0xc1b92d9ade57122b1e36b5f4d02c165d,
        0x6c7ccea035b871b9af292f81111970b2, 0x29b3b8c0bafc4482a620e044d8a7ad49,
        0x6af4b05a057ccca43c967d4699da5513, 0xea9e706fa2b0085e9c11d115ab151252,
        0x460d04be4ec8d95d92cde0530edfc257, 0x6d689cae865f4d51b6d6c8cd5c129553,
        0x94062f55c2a09fe8fe7bdc599750d895, 0xde954fdcad1043817bc362f0135f341b,
        0xe517a7eee99c81c77be6017ef4a9189d, 0x20f9975fd513a510cdb0a10f091786d3,
        0x3daf8a1df4f713b9f54d55b98882ba49, 0x53cf8e40517096fe515f0761ad4e6228,
        0xc5bfe6a5fc9e3924d137da8446417069, 0x2753a7c76712dfcbd2cae0575cbbe1d7,
        0x8c8bc01ba428b0ec4c1e36d15fca85d6, 0xd6e505d995f30f7c75fc4590bb9b75fa,
        0x419efe39cc29e8c355aad92ca31d2533, 0x272cd56ad370e24ffa6e310f140a2db3,
        0x94dcf8bbfecc8a34c7cd061cc02efba8, 0x3e5e43eea00d9247ab405ca99d19453d,
        0xc32e17b5e194303f776f1177a8bdd13d, 0xb34904e3b732c6d422d1a33d70c72833,
        0x9d882d17170229b2d1a125a6da7c5347, 0xba8cba46285d2ae7b818bd80cd07e5b0,
        0x1d96a7a7619d6014dd25cf3615ceb42, 0x31d734967541ecd3411f553736b93b8a,
        0x961f9c9e4764ae2b702a1c8a340f2278, 0xbe08b9c765ccb21808115d306598bb16,
        0x6a2a1cf54c2c5e1e7a4ee84b647a275b,
    ];
    let expected = poseidon_hash_span(input.span().slice(0, 4));
    assert(
        expected == 0xc0ebb3503f3400b90833ded5fd4dc63f4bf2119c891949779320d0bd4c3bf0,
        'constructor mismatch',
    );
    check(
        "LmsBlake",
        expected,
        0x124040a77c222c27c0e8df5b23c6a33f5a2657dcce317e86bdb3e0b787d989c,
        input.span(),
        1,
    );
}
