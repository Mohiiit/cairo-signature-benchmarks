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

fn hss0_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x216ca3adb7e7f51d6f0e87e3894b5a8f,
        0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5880, 0x1, 0x0, 0xe,
        0x70bd62ab03ff13fd6a9ce0f5d143eaf3cb95208ec4211192,
        0x3e3a8410a38b63066d7cc0a5605106415bbe76967f9ce9ce,
        0xea4fbc5b242ef4fd304a97afa53cec96675af49c5f998927,
        0x5cf0e0f5453a8aca7cdac0a7a1af8cb15c333a0198536c93,
        0x5f3d46c1a79255fdeefa094e519716b077496f674b57cb48,
        0x29b93769b83007f031c24d350ec750d46848ce1e448cc467,
        0x1bb5771bf0e4c1d992bb1ba14124ad27214f9f19d61c5a5b,
        0x8c96ff778a368cf8e46588f4fce44ccbefcdcf231bf8a8c,
        0x32786c4f9f49a3acfc910099f5e987a3f97112bc0fe6645e,
        0x6fa4ac9ea5d2ce5d02b07bcfb3a648cf6595546c5de42d35,
        0xa6457dfe830d1bbd21980baf57735fcb5271a8a838a6cbe2,
        0x7462cb3be29a5c873692041ffc7814c65acd6bdf71693bd7,
        0x5557d90bc90aea686fb4b1376c9a534b4b573308f40d1c6e,
        0xa02f3ad1e294cac379610185c0f47469e9ef5b0c38dbc0a1,
        0x80954773368e399157cda34f1f7fdcd6bec77fff53212149,
        0x4772578822758dccc2b9152454991652b547a834d2895f08,
        0xc481933ae7384b0477c9004c19c07cab3653582c7b9f6569,
        0x588dda2b5df4c5c4f44ad250feda07618ea1e12dcf9fe495,
        0x8584c6e92d464558d8433c51c530f1910e20271fdaf4f68,
        0xdb78903194748380d18330a1477b562db37b0a8bb34c440b,
        0x8fbce9a1011f2c7ea741139ac673ae63ebf6a412a5ccf4d5,
        0x51f758a1be31f9530a0626226947545a55b24c5fd10b5e64,
        0xd25667d4be47685840de6dc3e27ae7ae3ba74b7aa1c49871,
        0xa8bef597e8eb622555fe8f4d70d884e5b465477f37e6c3eb,
        0x346395d51537112e04a48bda0cf398ef0a6760e4b12dcec0,
        0xc0a1a1ef6e5708694e47b3bcdaa9538441ed277f98d2c190,
        0x9a10e9322212554bb4f5051131d8e78066e9f9a637ce2dfb,
        0x3ef9ec5b68309ca19028d4a7ad28223e5c27e57eb334a1d1,
        0x24232cdbf34fe32a6fc89ccc4582b0504a6d7309e9a0d1a7,
        0x4ed87ffc07b7eab3780f0036878b680a47997291668970e4,
        0x44bd53c8a98bced3a3a100554ec62335cfd284fa4b5ed2e1,
        0x3e05d2885a74b5a639bd3e3e019ce46887be0ac6899e1eda,
        0x66cd7363dff8523865edcce245edf284b69afbe2cc8f4ed7,
        0x798429070d5e9191045d1216c0b313d21241cdb5552c7807,
        0xd5ac200108b5a7465892bec7c99623ed981afdfa184932fb,
        0x27be9aa4708d1f53bca6609cc11fada03012755bba7dd181,
        0xdcdd1d51b70ced66b51ff4686a8e20a653f6089e57fb86f9,
        0xa03a340e982d75ed0ef7f0234617864f6018a16d4ef430b7,
        0x6e0ba5771bd7004765fcda441ce7da5c2fd76f7456d9c268,
        0xc6ce43c2dcd9f9585b5783dc4c1c3997e0d26e4d1d09cb5b,
        0xa302f638bb933a97464c6d3f335371d40423b78c96c4aa89,
        0xa7406022af38319c5f10acb7e7dddc6b53ddc7681bb13705,
        0x9188e84dc886119e8eeb8fb61af6df4406d4298ada6ac280,
        0x16904f07fda8b2978dca1818633aa8174a288de38b1c7022,
        0x3d53b0e511408113ef7728e4df09084bc6b1924875c6b058,
        0x3c0e750cdf3c898d4e35f84773c2a3ec084f7dc6b8f020b6,
        0x314b4871d88e0503d76c1ca40a7ff4c5baa4acbe53200142,
        0x9dd6bf24fca758f54f98f00416131fdb8b64f80d421bca04,
        0xcecb5c6d12ef43adb721c3f15b47363e1c60855c8ddfce36,
        0x4dfac85abbdb42a774d018695776be00daa3cadcb79c724e,
        0x57a3a14979d640f04da283ac72909ed917ff9e8c7343bee5,
        0xade3ddfbeaa08b506128dc6bd5322a0ca1b2ad602bc481f1,
        0x76f8f24987afc094b4b44c269c89d44ab731e58d4082279a,
        0x1e779e6018e08ccc3dd8e1fc1ef98c63c273fdeb662d04eb,
        0x3b43cc787c0b952f8f04232e8cdcaa5e6aef2e6971b35dda,
        0x5f481922cbe3bcdacd4768a621dc13850690678753908be0,
        0xbee768c4bb9bdd1349ef53ecbfcd1a67bc0aa33760123276,
        0x2023ca840c20199bab9b5896a7131401f759cf1e66ddda43,
        0xe382e4a3ca7916ddfed5492972adfc63dde63c163228074a,
        0x4e55f100390b34a0c97f19e3871680ae709772411aa1ffc4,
        0x895b5d661b22a832a3ecedbeba069566dc2d4d266d580b0c,
        0x752b2e756286340f5405a960df7910b6264982d3a7a599dd,
        0x57f30e2f40fe130452a81fc6161afd89e75ab2247efdf78f,
        0xbd19c763d46a17f7102596fbc594c062ca8d986628418430,
        0xcfeca12822c05748544a3c56dea46d9287e7ee08032203af,
        0xa535abf18dc03552f7433765c2e27c6f78f217080b76a092,
        0x8211e1dfaee7f44364cec8780f34d72815c51b4e4e577cf,
        0xb8350e737cd8ab9f64f1dd6786b87261038169ae25cccce0,
        0x57f2dc86af206b21a4414013690ab60b2e663960ae168c49,
        0xf171302cb96bbcd3995dde006e261535b7feb4af47a8636a,
        0x8a7524a152e044fda89e73d2d235dfae3d31288a59cdfa7a,
        0xc0097915aa247307ab15b561ab497ed7104e76336f12d22f,
        0xdd3a41d086fea49b51ae0ed0d823f5879911eb00723caf21,
        0x51a25c00e58a923b131fdf56b00f7af08e42b0fb3cd57ade,
        0x3cbba3837e1acacaeafe5a26d8bf3114b71bd436064c45c0,
        0xe0ef0add3fef1d285ea470a662640a948700b36ba64dd0e9,
        0x3e2c47ab3080fa99666f8fa154e966efb306f2ed15365fb6,
        0xcc2b979d90d3a441c8018174adf9d26d552624019b56dd65,
        0x584760fe790ca1d342e0644ef9b5c56348aa4d1e71016ccf,
        0xb9922e08cb30203749e3382c10ba1de6473c20dc53906ec6,
        0xdd52d44aee5ddee3c26e589589316b7b1b47390f305e219a,
        0x5a7a4b42d17e0d6ec61d41d5a6d4b08b745827287f764476,
        0xfca9d51e0ea33d6c14d6049d702c5d416af09160534a99c1,
        0x95ead6129721900455f3d025fc2e13d250ddaba45603d8ce,
        0x11dcb63868e736250f4f72bf5e07e6903a6ac7c73e94bf9a,
        0x315eb9bbdd27b228ac747c1242729e63d4aff1d50b1f3fb1,
        0xd3bbe940a53aa6cd10624308b20c55b5a932644ca9dcb1fb,
        0xc7bcf14c64b385402f0aac2c70f75190be48e6837a510fda,
        0xe7dea1dd521aee486b9a5745411eb746f6ef194e2d29b7a7,
        0xf9b7539619d66fea9d632377bdc43a0b457dd4fb0b3d2128,
        0xc88d8bd67fbeb01ba83e54943d14e38bdfda05e0133bfa6a,
        0xdc8a7305ac591b4d9aa8f419409223d878c90925c16cd3de,
        0x2fcbd88147e37c2a2cb7021f6b8f2465c8600f901339a670,
        0x8c5d46c80815d4e16e831dbc885c7dbcbaeb56bf3caa9b7c,
        0x5ada20a316021adb32f88070d39bb6dd7b516dcde63d4dc2,
        0x6b348a3d11bc0dd74e70d5ff730b9cda0459de9b16ae7fa7,
        0x15fceba41256d1839b2f5ced0971124670dd6272ffc51cdb,
        0xe478bc669b58ac744ddadb30c1f10db2c1382f7c4d6cf4f6,
        0x269447a8ca608742792f01579fc49dce630e72d7eb8fa927,
        0xb38b177474914d391f41aaa2ea419331ca1500eee6ed7a18,
        0x34e05720ec6eaa6a1808d3d86b1e9d55a6fd365d7b08d422,
        0xa562d95eb0e622e2046f396877bedae1006dac63446f0b85, 0x14,
        0xcc1cbc6eb7606f6c0f1e36441c92ec131b0812f9f0ace126,
        0xbfdf6a766b08dd11c992daffd863f39c6548344a2ceadf3a,
        0xc01a85bd227a3ed788c90e6f8e77324c0b8c6076a3c37779,
        0xee14183b150a4cd255530b6af55d5771fe2ee76be9e342d3,
        0x2558bc91c807c4b07669eb4b0286f58f655ffe78440ccc8b, 0x15, 0xe,
        0x8ab00ab6b2c5e7510329bafbfaf4323, 0x1eb6b7d71812982824bffd12a9190de739c09294aa274cc0, 0x0,
        0xe, 0x21ced96aac7d2810e75491c911503a068414ee534c4a68c4,
        0x349c05531163fb2d2ac71ef03ee7e35fbc723ab70da77ec5,
        0xff71ab9ba914a05c1ff4133862b69601b46f498927b2b2e5,
        0x262e34c740b5581e6b55178d348cc6866a1dcd9acba24eb4,
        0xe4769e07f542c7e0a953fd9955059dd6f1739b1f4c86b985,
        0x4bf8c3ebf5947677990f434771c9cf55a050d11ead1feceb,
        0x8db38c0a787014c693b848e5432379b0ce95b40c06a06fd,
        0x520b5d3492286d80c822d8576ef8a52185cf1607c38bec24,
        0x517ea747efe3d777cb6e1a645c9696b1890c92e85b9c66a1,
        0x22df815b35d96a8ecc225cce253f4c406fb3ccbbc2406e27,
        0x7728a0d4d7d3a21256e8fa91c0cbb6a0e33ff2fe3967920f,
        0x607b0c10dba8209304b10553b5531c84672b1bc8b7494aad,
        0x4346a9ba84bcfa75a7a2bc1ce0cb375e491e8d13fef28906,
        0x512f82d4a5b4946272b8a8a9d38f161ce99fc334d43ab4cd,
        0xd82998fe19184b8d8c153b894ef41ac4ddd40d8c1ff4ffe,
        0x52756843c854ee2e3f2f7977f15df9a7e79f8f3382047772,
        0xd28f4371f60d21db9e3754bdc95bc6ce21128e3e22cc08d5,
        0x207d866e7aacfb92de06c638530d30518ad66386802ffd92,
        0xbd8605f6951d2779271e916278a18382341e9a74c8c1ae9b,
        0xce026b23d5585626585ddc345b46207e8a429d6b7c93f977,
        0x7aebf9a581d1803c77e06e383106842e3313571c95a2e2fd,
        0xa000347470255a3badb11f5883da876095ecbff224310769,
        0x22e98ffbcc7cfbb7f8f7add3a5def6b21e9fce350d1c3b40,
        0x79a14931af234f5d68bd65a00b8afe4d60decda86cc535a3,
        0xb99c7a15635ef6e6fda8fcbff39bd5d65eee30842811e734,
        0x8c6c8ddb879f955248c2840a1c7f1d79e29227d8f15c9bf4,
        0x66a9521cfd7e8f9e7394671af178eb73d1fdac6af99c0532,
        0x44f8ae7275f17bd24fc4fb3599bebb7ec34a23d0eea76510,
        0xb0cfc68a2b5e6728039437771a8e4717eee3f77db21eda73,
        0xacff8d93486692ef111c165999988104720490908d21128b,
        0xa5915179c3d1f67c5a94d0d35e32c8475cbfecbaf1c1c38e,
        0xd2ea23431c092e99b6921735d270ea0daa09a72f6023b8e3,
        0x2c3da91d95107fb6b00cd17d9c976ed7a0a3753b4be2713d,
        0x7a3149d5f48915b733b81b9563e5d0e41af89692e49476b,
        0x53bbe5ea250ebd0a50f006733c387608210973c0ca40a0d2,
        0x9465000ee9f39875b8fe476c521d9933063e3ab563c06c8a,
        0xb061c180c7a5463e054519cff8e99004c6d52d2f1f99bcb0,
        0xdb749d8b0e9e5628c1dcdf6d4c664c18aa57d653eb28cdcc,
        0x14c6949a29e693c7e46da57b7675fd92e4b5bc0231adcb9a,
        0xd6dd733197e9753df3a29413769c9b14f4e295ff0fe88681,
        0x6fdebfd527a125e02a48d0de24583f59934338a8194761f0,
        0xe46439183d66b3acfd73b79b215c2c209a5c1c5565e390ea,
        0x5560b37ce1ef6161cd2a2642656c81b10653992937b9d706,
        0x1458ead3765a076f2b033ab9030c8bcf15304999a61c429c,
        0xc819f4b51b52c6320fe0469ca6a9791244f5a32535f48099,
        0x5bdda90707abef6814cdadbc9e3d011e3e0c51467a489d89,
        0x4af752059e64b9dc0bb291c09dfd7680e8a67262d5b0a5d3,
        0xddb3f0d9ba4588203d6130163229635eb5d5e5db6d0f0653,
        0x79c659330bfb893cf0eac378d8a9a28c4627555bb8b8797e,
        0xc7726c78811d9270ce79c758e141c62e3b22ae7878aa84e,
        0x2c44c2c84287cf2a7b607ba8fe28800bb3d1d03c435a4953,
        0xc8196210abc24c58d8f9fcf860c939b80c679b5364baafc2,
        0x9cb5cfb47651a766fdfd4b0c7da30a46a47bdb378d016f58,
        0xfb3cf75ec6779bbea872a6243e314602db3141b77324e72f,
        0xfe9caebd948f9b819dac09cc0bf2efe28c1b60dea45f82b3,
        0x26d30b56e9c1a501c00f70d6887072286a38930c12d3cc36,
        0xff427364f4a0c4d8e5144438290cf7b2df2bf527cae9256c,
        0x8df11a8b135b6923d945d17cd07b7a4ef79919a53d8f34af,
        0x707803da2e4de832327c83b8523f4d7f8a121e97e4e55e17,
        0x665605cd261cccb57226d93ba445b5620b4f72b0ba5c6f1d,
        0xd4b8ccae9fdc55e3626d39db2930d10a9b9dbccd79294924,
        0xb0148838d1215913ee0c225d8da947f6db30db42a1d10d69,
        0xc9a2415c784ab05a131616484b32e6266faab2d7ac1d5802,
        0x1548c7fce9538c513046bd64b2a5e00ce93956b04b2158af,
        0x63b01bc31ce0cb0b06303f197a93e5612a05839cbd3bacbb,
        0x77f3ae3dec418d3a2dd3776ba0aca589a9227a0068bea75a,
        0xd752fbdd45c2c274f8856e6d045c3294c71a2629b0f90312,
        0x7e6cb1e3ca6ffab563969d95a7297482c43f9f8c29d7a0cb,
        0x1cc6f3a1f005b20ab1b1757afee96221b5f47839d7a7eac,
        0xc6b518293533788825267470813224917d864bc9a1805e86,
        0x73dde69744d25c439579a8535fb046ca8178375f4d441cc8,
        0x2b0b03d042e827ec5882eff1a8f1ab96f5005a15a207a077,
        0xf681220a9a2bd25ae7014e1a6dc1ead7d1ae7d9828fac7a4,
        0xc7c130f2922737d54d02b853d04de862f836ddf3b8fef354,
        0xeb912ac0f40ff36cd439044085d33f94d897676571c5a20c,
        0x1ae14b260793845d328774ffff698d380fb52ce4758b5ad5,
        0xf0db471a86766440603f0848f1bd02d3bfcf6dc9cdb169a7,
        0xbd47e57fe6f873b5f89fe2741abf24fe620de396045389e5,
        0x4f3dbf841c8020bf3b2c272fd259866daa7a9fbe7e95d8dd,
        0x183a859444f280487574f80d62bc9a685199a9339d033636,
        0x6b1a628b58fb44ae55af1f310221335188902dc1b94f559c,
        0x44a0801100278a890b93fc4e7d4602e5917b0b8ac69f9e8c,
        0x9c92fc1d51ff32ffb189edd825cff06fc9d16f0164953cf2,
        0xb665836f0d1e09e1700aaf8850f3af9241525655818fee36,
        0xf0b52fe7f1753db001e77a5a587965d2e5cdabcc644e973f,
        0x539d0fa473ad28a6356d6333bbcb834eda8a6cf82fa24a43,
        0x834e31d6efcc1d504ceb81c85e3194d4d831952c7e741814,
        0xacb3e4035af68a4e7511dd2d71f680b9da5795ec7e6090c2,
        0xe091c85aa3bee9e42e3485e08a07407fb065597c9e19e7a0,
        0xc0c066c388ca3632a02cce81113145ee0c42a8fca19a36e3,
        0x682f08ff73030f82727628e37dc0eb2825b9e15d3ef84255,
        0xdb8388306a62e5b692dfdf75b926ebdcdbbc3683da8e25ea,
        0xd06c61fa4357ab7b86689658af4251151ac9bd79e3379c0f,
        0xc2070681efa3af79beb2681aeb6abea0712c4a1490f067b4,
        0xafb0ade150577e9b9a337a5d5f5d484b951068957f57019a,
        0xa75260b513f4ccd64cf59ba05b7b4263e6ce6c8453f310aa,
        0x7eeee0b17e5ac7170e1cab0f57b16d9963eb2c2755dc6ce3,
        0x5692a49a900f06a0bcd47ad9b31b7e53812b1c11773347e3,
        0x5ed153b19f67f431d50280f1dccfb9cadb853cc579769b0e,
        0x8970d3d5cbbad260b6d3488bff1f4113bf7ab8c63a5403f4,
        0xb533db10446ac827bf561b40ab4f0c2ec258a6166d7050d2,
        0x4b4f73ef6a17e03978da8bfc810da70f246137ed4ff67c2, 0x15,
        0xd27d122ba8ad4f31372cb54594a8e9db36d1615f8e53c65e,
        0xb435f3f2300fb4a02d166909ab2dc56b5d0ae599ee6b78ea,
        0x5e076df1024a13fcd46063ebd5282d41a4381501b9bf9d08,
        0x9ac49c3903e2109c2c1e563862179dfaed97f86d1831f270,
        0xfbc187e6ce8654d0a1e6cca67ddba0ba5654b7d4243a9ec3,
        0xecc6566e37ebc419be0cc3dab4bb90fdd1ae3ccb66a2339b,
        0xa5187d1c6d0204f44da3fa4d7abe2a5723ef4a1f2c84029d,
        0xccd61764f54d24faa8aefa5f9723694cb1beb81167214647,
        0x4b8f066e02a55ccf79c0ca8ddcbe971fbada5209215071f0,
        0x75a2a8d1cf8c2f372f43f1f988362f95e1c289549f68ad4b,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_valid() {
    let mut a = hss0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        1,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_hash() {
    let mut a = hss0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 1,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_key() {
    let mut a = hss0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 1,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_short() {
    let mut a = hss0_base();
    let s = a.span().slice(0, 234);
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_overlong() {
    let mut a = hss0_base();
    a.append(0);
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_0() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 0));
    b.append(0x3);
    b.append_span(old.slice(1, old.len() - 1));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_1() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 1));
    b.append(0x15);
    b.append_span(old.slice(2, old.len() - 2));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_2() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 2));
    b.append(0xf);
    b.append_span(old.slice(3, old.len() - 3));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_3() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 3));
    b.append(0x216ca3adb7e7f51d6f0e87e3894b5a8e);
    b.append_span(old.slice(4, old.len() - 4));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_4() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 4));
    b.append(0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5881);
    b.append_span(old.slice(5, old.len() - 5));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_5() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 5));
    b.append(0x0);
    b.append_span(old.slice(6, old.len() - 6));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_6() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 6));
    b.append(0x1);
    b.append_span(old.slice(7, old.len() - 7));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_7() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 7));
    b.append(0xf);
    b.append_span(old.slice(8, old.len() - 8));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_8() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 8));
    b.append(0x70bd62ab03ff13fd6a9ce0f5d143eaf3cb95208ec4211193);
    b.append_span(old.slice(9, old.len() - 9));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_9() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 9));
    b.append(0x3e3a8410a38b63066d7cc0a5605106415bbe76967f9ce9cf);
    b.append_span(old.slice(10, old.len() - 10));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_105() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 105));
    b.append(0xe478bc669b58ac744ddadb30c1f10db2c1382f7c4d6cf4f7);
    b.append_span(old.slice(106, old.len() - 106));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_110() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 110));
    b.append(0x15);
    b.append_span(old.slice(111, old.len() - 111));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_111() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 111));
    b.append(0xcc1cbc6eb7606f6c0f1e36441c92ec131b0812f9f0ace127);
    b.append_span(old.slice(112, old.len() - 112));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_116() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 116));
    b.append(0x14);
    b.append_span(old.slice(117, old.len() - 117));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_117() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 117));
    b.append(0xf);
    b.append_span(old.slice(118, old.len() - 118));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_118() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 118));
    b.append(0x8ab00ab6b2c5e7510329bafbfaf4322);
    b.append_span(old.slice(119, old.len() - 119));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_119() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 119));
    b.append(0x1eb6b7d71812982824bffd12a9190de739c09294aa274cc1);
    b.append_span(old.slice(120, old.len() - 120));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_120() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 120));
    b.append(0x1);
    b.append_span(old.slice(121, old.len() - 121));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_121() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 121));
    b.append(0xf);
    b.append_span(old.slice(122, old.len() - 122));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_122() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 122));
    b.append(0x21ced96aac7d2810e75491c911503a068414ee534c4a68c5);
    b.append_span(old.slice(123, old.len() - 123));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_123() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 123));
    b.append(0x349c05531163fb2d2ac71ef03ee7e35fbc723ab70da77ec4);
    b.append_span(old.slice(124, old.len() - 124));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_219() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 219));
    b.append(0x5692a49a900f06a0bcd47ad9b31b7e53812b1c11773347e2);
    b.append_span(old.slice(220, old.len() - 220));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_224() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 224));
    b.append(0x14);
    b.append_span(old.slice(225, old.len() - 225));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wrong_234() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 234));
    b.append(0x75a2a8d1cf8c2f372f43f1f988362f95e1c289549f68ad4a);
    b.append_span(old.slice(235, old.len() - 235));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_root_overflow() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 6));
    b.append(0x20);
    b.append_span(old.slice(7, old.len() - 7));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_child_overflow() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 120));
    b.append(0x400);
    b.append_span(old.slice(121, old.len() - 121));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wide() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 122));
    b.append(0x1000000000000000000000000000000000000000000000000);
    b.append_span(old.slice(123, old.len() - 123));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss0_wide_id() {
    let mut a = hss0_base();
    let old = a.span();
    let mut b = array![];
    b.append_span(old.slice(0, 118));
    b.append(0x100000000000000000000000000000000);
    b.append_span(old.slice(119, old.len() - 119));
    let s = b.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x4ffef0333a39b0c29f8f9239f2da6c13e0d144f79472ee7e397e957506bb38 + 0,
        s,
        0,
    );
}
fn hss1_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x216ca3adb7e7f51d6f0e87e3894b5a8f,
        0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5880, 0x1, 0x0, 0xe,
        0x70bd62ab03ff13fd6a9ce0f5d143eaf3cb95208ec4211192,
        0x3e3a8410a38b63066d7cc0a5605106415bbe76967f9ce9ce,
        0xea4fbc5b242ef4fd304a97afa53cec96675af49c5f998927,
        0x5cf0e0f5453a8aca7cdac0a7a1af8cb15c333a0198536c93,
        0x5f3d46c1a79255fdeefa094e519716b077496f674b57cb48,
        0x29b93769b83007f031c24d350ec750d46848ce1e448cc467,
        0x1bb5771bf0e4c1d992bb1ba14124ad27214f9f19d61c5a5b,
        0x8c96ff778a368cf8e46588f4fce44ccbefcdcf231bf8a8c,
        0x32786c4f9f49a3acfc910099f5e987a3f97112bc0fe6645e,
        0x6fa4ac9ea5d2ce5d02b07bcfb3a648cf6595546c5de42d35,
        0xa6457dfe830d1bbd21980baf57735fcb5271a8a838a6cbe2,
        0x7462cb3be29a5c873692041ffc7814c65acd6bdf71693bd7,
        0x5557d90bc90aea686fb4b1376c9a534b4b573308f40d1c6e,
        0xa02f3ad1e294cac379610185c0f47469e9ef5b0c38dbc0a1,
        0x80954773368e399157cda34f1f7fdcd6bec77fff53212149,
        0x4772578822758dccc2b9152454991652b547a834d2895f08,
        0xc481933ae7384b0477c9004c19c07cab3653582c7b9f6569,
        0x588dda2b5df4c5c4f44ad250feda07618ea1e12dcf9fe495,
        0x8584c6e92d464558d8433c51c530f1910e20271fdaf4f68,
        0xdb78903194748380d18330a1477b562db37b0a8bb34c440b,
        0x8fbce9a1011f2c7ea741139ac673ae63ebf6a412a5ccf4d5,
        0x51f758a1be31f9530a0626226947545a55b24c5fd10b5e64,
        0xd25667d4be47685840de6dc3e27ae7ae3ba74b7aa1c49871,
        0xa8bef597e8eb622555fe8f4d70d884e5b465477f37e6c3eb,
        0x346395d51537112e04a48bda0cf398ef0a6760e4b12dcec0,
        0xc0a1a1ef6e5708694e47b3bcdaa9538441ed277f98d2c190,
        0x9a10e9322212554bb4f5051131d8e78066e9f9a637ce2dfb,
        0x3ef9ec5b68309ca19028d4a7ad28223e5c27e57eb334a1d1,
        0x24232cdbf34fe32a6fc89ccc4582b0504a6d7309e9a0d1a7,
        0x4ed87ffc07b7eab3780f0036878b680a47997291668970e4,
        0x44bd53c8a98bced3a3a100554ec62335cfd284fa4b5ed2e1,
        0x3e05d2885a74b5a639bd3e3e019ce46887be0ac6899e1eda,
        0x66cd7363dff8523865edcce245edf284b69afbe2cc8f4ed7,
        0x798429070d5e9191045d1216c0b313d21241cdb5552c7807,
        0xd5ac200108b5a7465892bec7c99623ed981afdfa184932fb,
        0x27be9aa4708d1f53bca6609cc11fada03012755bba7dd181,
        0xdcdd1d51b70ced66b51ff4686a8e20a653f6089e57fb86f9,
        0xa03a340e982d75ed0ef7f0234617864f6018a16d4ef430b7,
        0x6e0ba5771bd7004765fcda441ce7da5c2fd76f7456d9c268,
        0xc6ce43c2dcd9f9585b5783dc4c1c3997e0d26e4d1d09cb5b,
        0xa302f638bb933a97464c6d3f335371d40423b78c96c4aa89,
        0xa7406022af38319c5f10acb7e7dddc6b53ddc7681bb13705,
        0x9188e84dc886119e8eeb8fb61af6df4406d4298ada6ac280,
        0x16904f07fda8b2978dca1818633aa8174a288de38b1c7022,
        0x3d53b0e511408113ef7728e4df09084bc6b1924875c6b058,
        0x3c0e750cdf3c898d4e35f84773c2a3ec084f7dc6b8f020b6,
        0x314b4871d88e0503d76c1ca40a7ff4c5baa4acbe53200142,
        0x9dd6bf24fca758f54f98f00416131fdb8b64f80d421bca04,
        0xcecb5c6d12ef43adb721c3f15b47363e1c60855c8ddfce36,
        0x4dfac85abbdb42a774d018695776be00daa3cadcb79c724e,
        0x57a3a14979d640f04da283ac72909ed917ff9e8c7343bee5,
        0xade3ddfbeaa08b506128dc6bd5322a0ca1b2ad602bc481f1,
        0x76f8f24987afc094b4b44c269c89d44ab731e58d4082279a,
        0x1e779e6018e08ccc3dd8e1fc1ef98c63c273fdeb662d04eb,
        0x3b43cc787c0b952f8f04232e8cdcaa5e6aef2e6971b35dda,
        0x5f481922cbe3bcdacd4768a621dc13850690678753908be0,
        0xbee768c4bb9bdd1349ef53ecbfcd1a67bc0aa33760123276,
        0x2023ca840c20199bab9b5896a7131401f759cf1e66ddda43,
        0xe382e4a3ca7916ddfed5492972adfc63dde63c163228074a,
        0x4e55f100390b34a0c97f19e3871680ae709772411aa1ffc4,
        0x895b5d661b22a832a3ecedbeba069566dc2d4d266d580b0c,
        0x752b2e756286340f5405a960df7910b6264982d3a7a599dd,
        0x57f30e2f40fe130452a81fc6161afd89e75ab2247efdf78f,
        0xbd19c763d46a17f7102596fbc594c062ca8d986628418430,
        0xcfeca12822c05748544a3c56dea46d9287e7ee08032203af,
        0xa535abf18dc03552f7433765c2e27c6f78f217080b76a092,
        0x8211e1dfaee7f44364cec8780f34d72815c51b4e4e577cf,
        0xb8350e737cd8ab9f64f1dd6786b87261038169ae25cccce0,
        0x57f2dc86af206b21a4414013690ab60b2e663960ae168c49,
        0xf171302cb96bbcd3995dde006e261535b7feb4af47a8636a,
        0x8a7524a152e044fda89e73d2d235dfae3d31288a59cdfa7a,
        0xc0097915aa247307ab15b561ab497ed7104e76336f12d22f,
        0xdd3a41d086fea49b51ae0ed0d823f5879911eb00723caf21,
        0x51a25c00e58a923b131fdf56b00f7af08e42b0fb3cd57ade,
        0x3cbba3837e1acacaeafe5a26d8bf3114b71bd436064c45c0,
        0xe0ef0add3fef1d285ea470a662640a948700b36ba64dd0e9,
        0x3e2c47ab3080fa99666f8fa154e966efb306f2ed15365fb6,
        0xcc2b979d90d3a441c8018174adf9d26d552624019b56dd65,
        0x584760fe790ca1d342e0644ef9b5c56348aa4d1e71016ccf,
        0xb9922e08cb30203749e3382c10ba1de6473c20dc53906ec6,
        0xdd52d44aee5ddee3c26e589589316b7b1b47390f305e219a,
        0x5a7a4b42d17e0d6ec61d41d5a6d4b08b745827287f764476,
        0xfca9d51e0ea33d6c14d6049d702c5d416af09160534a99c1,
        0x95ead6129721900455f3d025fc2e13d250ddaba45603d8ce,
        0x11dcb63868e736250f4f72bf5e07e6903a6ac7c73e94bf9a,
        0x315eb9bbdd27b228ac747c1242729e63d4aff1d50b1f3fb1,
        0xd3bbe940a53aa6cd10624308b20c55b5a932644ca9dcb1fb,
        0xc7bcf14c64b385402f0aac2c70f75190be48e6837a510fda,
        0xe7dea1dd521aee486b9a5745411eb746f6ef194e2d29b7a7,
        0xf9b7539619d66fea9d632377bdc43a0b457dd4fb0b3d2128,
        0xc88d8bd67fbeb01ba83e54943d14e38bdfda05e0133bfa6a,
        0xdc8a7305ac591b4d9aa8f419409223d878c90925c16cd3de,
        0x2fcbd88147e37c2a2cb7021f6b8f2465c8600f901339a670,
        0x8c5d46c80815d4e16e831dbc885c7dbcbaeb56bf3caa9b7c,
        0x5ada20a316021adb32f88070d39bb6dd7b516dcde63d4dc2,
        0x6b348a3d11bc0dd74e70d5ff730b9cda0459de9b16ae7fa7,
        0x15fceba41256d1839b2f5ced0971124670dd6272ffc51cdb,
        0xe478bc669b58ac744ddadb30c1f10db2c1382f7c4d6cf4f6,
        0x269447a8ca608742792f01579fc49dce630e72d7eb8fa927,
        0xb38b177474914d391f41aaa2ea419331ca1500eee6ed7a18,
        0x34e05720ec6eaa6a1808d3d86b1e9d55a6fd365d7b08d422,
        0xa562d95eb0e622e2046f396877bedae1006dac63446f0b85, 0x14,
        0xcc1cbc6eb7606f6c0f1e36441c92ec131b0812f9f0ace126,
        0xbfdf6a766b08dd11c992daffd863f39c6548344a2ceadf3a,
        0xc01a85bd227a3ed788c90e6f8e77324c0b8c6076a3c37779,
        0xee14183b150a4cd255530b6af55d5771fe2ee76be9e342d3,
        0x2558bc91c807c4b07669eb4b0286f58f655ffe78440ccc8b, 0x15, 0xe,
        0x8ab00ab6b2c5e7510329bafbfaf4323, 0x1eb6b7d71812982824bffd12a9190de739c09294aa274cc0, 0x1,
        0xe, 0x20818d789e7a68c6ac46f8bef7a8dc905ff2c2f3440e04c,
        0xdb58d5577ba711f4e1826bdc048b726a81b7b6313a86f29f,
        0xc79d53a262c3eb27b478b5676d8c92b10d56dc24a58c8c8a,
        0x4445f00db2c999029690d1ae9fb9a9dc48482aec611174f3,
        0x4944f7cbd2e6e930b8c6fc02d1c6a599b7e41c8ebdc80e05,
        0x6c634209ad7aa05bccd9029f23a4bcaef2afd6dd38319fa5,
        0x3f5cc1452fbf78acc40209820cf3d1dcf480ef6b5ff9d4b2,
        0x4288aa73b164b65db8c5a22eb8e4c450c0828235e7701a62,
        0x8c9800a055822af5a4e5f6e0079423d878297375b10b0cfc,
        0x74dd54300ca888760d31d15b66cf31a2d147414417aaa2b6,
        0x69bba8564459d13e774d627189d7627719256403e420e30a,
        0x1853778bc19b4af73a41ecd157530ee64e93f8ae1878d108,
        0x83b7ff68bc7eb61192caaef637187645e44ce7b421392e51,
        0xde77b70d7e745ab60254c68b3353decf33d7f46d4c93a2b9,
        0x41e497cc50c4560463c5d73b7a59e78010ae252fd583eb17,
        0xa7b6c2bf68ae539835766002e934a31fa068b1078317f892,
        0xee20e1ce47c556e398136d0c40a8e05f874d6f42125e62a2,
        0x311462f68e5a5e7cb23872a8beae8a03e24e20861051e7df,
        0xe67e2f590855409083abc9aabc67cf4eb6e7b905ec85420a,
        0x7dfbc121b25bb286b3b67e97c7fb9085bc5a2fffb2b3d862,
        0xfb7c0e982e6c6116973b879cdba68831ebd4a6883779b22e,
        0xb6e998e3c2eb80283a46d327ef5b3f46d6e7e3591ebc496c,
        0xfd323e6c2d7af75a7d257a88120032c01821206c8c25bc24,
        0x795c30f2ae5253ebd71723f5c1af971ea9a3b56955b03953,
        0x9d6c25a7d8fc696a4e4ef69cf284ee5893212b0743b7285c,
        0xb085a9b4f2f5a0627b86ed9f69bdbb9fb95d48d7b016970,
        0x8e35aa90339211a33a941ee2b8b3a0d728ad7d5ee4ab87c7,
        0x682d4bf6afe8f2807d2edfbebf232276fea04772416801b5,
        0xc837f568c16fca709968c2e349181c27193a6dee02a46682,
        0x31c7058669b97b157438a65e6c45b761262a5c1d8eabc38b,
        0x9c9f35989ee0f272d1d17b65c060fbedd719c18a9208d855,
        0x8c3affdc3275b12f60037179ce83e7980243a45b9df71fe9,
        0x557191892e7577fc762bdb4b8c0a6b45d3def1065f953ca5,
        0x70bc27f3c2af45d5b8502d172497afc0746ba7f18571b023,
        0x6b7d8f6ffad237a9be2f9d75acf6041e8c1d7fb076b56a67,
        0x482db215d8166b49f2c4bb1c7154968ab34f9e76b694ff9c,
        0xa74ecd7634248c7dabbe2937ca6a0378a682f58e6f52953c,
        0xb567abdcce743bda8edcaa77fc97bd5c06fdfea5d9e9e662,
        0x4d9e56020b38556a3be9476edec3298fd0d512338be9f0a0,
        0x52e02a28e3ee8134cf2f0c3cf79a3690941b1199016d999a,
        0x5bf092b3cc318dfa6b2be1ee2c10ae70a121ebf879b8707d,
        0xf4073960080aac7ca61017332e44e58198bdb701a207c733,
        0xa2ea1622c54837f8a623ad973330d06a5d0bc04c370921d6,
        0x96d026ec989120d0703b3b3078ee00358d3f23f53df1c2d2,
        0xb583768801195cde7104d10a08cfe62271b3e0356dc7901d,
        0x30273a683650bfb535ce9768fb6bb94b1f105e92b3f2ea4e,
        0xd36bf5a0e588849fc6127ca58cc070e6fa9b3f54dfbe8fbd,
        0x7ff7e24d686ed7dd64e3d277f349dffa09be834e0f81ed42,
        0x23cb4b37712c0cf1af24534cdd66f7393c927b00a00c6399,
        0xc9b6159a4ded59775ebfdcfab393c82f838fa5e0cea8f408,
        0x17fc7cf9e696135e9d3f2f0b1013de5dd9c769e7b142b87e,
        0x7926adeee06729ebbd58b5cd15bd0986133a996fe65bc7d9,
        0xdf139199ea93fea5a4f9d4535409818979296926e7eb5a00,
        0x435677cb25b6939237377cfff7f4705fe3f9d6d7e30e25c8,
        0x3a86d14b7999c3af437385950bedfd8eef5b9f9d2c877715,
        0xdcfbe7a79d0ef14f7eff1cc7859180dd05043f45887f2f3e,
        0x3d56fff91643a14cbfd3cd03984e104d5013f0dfeaae4fbb,
        0x80472d45274fcc0cf5dced1f36e0eaf1a8e2836c8618f7b6,
        0xfbc026c74d863bebe570ec0e7d0d05e84bedfe6017545b21,
        0xb23d9bd4f77bc8bb41f30797d9e5772ec75774dcfbcc7a2c,
        0xb4ccb0f7849aeadc0589a4710c5811af2fb47cbcfee676cb,
        0xd368b2a4b7268a0c4d0a812dbd779503acc74abeb7732184,
        0xf9893c8f312b5f83163c8c2423ae0ec9a98d65d691601120,
        0xdca6a580cd872efe0e295d58ec02fddd802c79de73d962dd,
        0x43028136c4e040ea5c676c601e5ac48453baac215597bf2a,
        0x29856ba97192c9b7687101237c183fe350636966f674965f,
        0xe87f342521b6f4af5168b64db4b9e20525f77862f176c5c,
        0x759abdf7e3e49a8b1336ea7c71b448eac60e55dfb41aef10,
        0xdbbd23eb4057f8c805a1f17747ce5c59dd5ff7d253b41f9,
        0xd0c86ec7ccb273937f82f29f81e4191e43df01fce9be6eea,
        0xb3a805b8bdaabbd8a9076f16153fa9333172369d97799927,
        0xe4a9ccef0299e89aca92ea55e230c55c5920d3fc39a1da25,
        0xb11044acb936ad16b652fab1faee35c88300421200f3b118,
        0xfc262b8b4a6335d482464ac24b5d363725d740332fafdf5e,
        0xdd5fb0251c098ac61d1a4f173777a2a192139a2d70d51697,
        0x6ca04617fe1d1b899e75667779e212b8b4f784ede30abdd0,
        0x1bfec0e716a1f5140994ba6e118572367f705188d7065a12,
        0xe26c2f89b02e2c5f860fa61e4ca6ee0dc152556673494999,
        0x5070df444edc945de0798840114be56027973c20559ed93e,
        0x979799b30ae1297ec0b4adb541ec282dc8accb59ad093722,
        0xf5ebb7055a19de6287507146b2f4e79195ab57206e7805c1,
        0xf2d6fcbbfedb8d910da5e52b27c6119499ddef49a5984c29,
        0x72a34f5c8f0384250a6ac7febe2e01906be79655fb5852e8,
        0x46abfa032a6ebf3e681e4fecb344c228b43a633f7ced000a,
        0xad1f6645928feaa40e2aa822db8be090d6e68b9b38397eb9,
        0x7786ab7408f227bbd10511a3d69fae702bffce8a9c5d7e00,
        0x8c401ea0b2135e66a432337393f6cbd14b5b652737c0cbf7,
        0x5570e5a2a6b92b23e1f22bc3e453fb3618836ea25475a3fb,
        0xef1bd63c8807b7e36ab3d2d9e6cb8643fafed492fb2b650b,
        0xdd966a5c0b421f00d7b75118e49bf6611e156c447ddcc952,
        0xeecfd60233d5852c1eacf7e46e013235159b38d0d549c324,
        0x5a9afcb4522280c4604430c56bfccdd78e059728238c5e44,
        0x984c882ee2c6cd5e8a90467e25662737943b9f4e736cd5cc,
        0x67f187890f20c9e42700047b93cb407c61559c5cb804d586,
        0x1c2b492f0fa13704b2d3e8a139ede0155e738f85ae529499,
        0xde02298986baa4b57c62eb4429e367a22644b3280dbed596,
        0x88ffd1d1e0d8de89c4487015735ceffa1e2b8c928e75aaea,
        0x605c3709448de620a8792bd81e8cb2fdc58c4ad3630d2293,
        0xa0d14abc2131a54282cdde41fb27fc70f954ff2fc6b0c912,
        0x2d4d755f886d07577e72427307a7b6fe77c292b61f4bd7b4,
        0xfa88cb134cec149067fb0bbf5b5884f26e7472ee878c77b1,
        0xa813538bc8f0ccbeb39452441b1f2d5bcc486d5ec86e76df, 0x15,
        0x4350f31a146f76c4d9025c47297506f9939c59de94517088,
        0xb435f3f2300fb4a02d166909ab2dc56b5d0ae599ee6b78ea,
        0x5e076df1024a13fcd46063ebd5282d41a4381501b9bf9d08,
        0x9ac49c3903e2109c2c1e563862179dfaed97f86d1831f270,
        0xfbc187e6ce8654d0a1e6cca67ddba0ba5654b7d4243a9ec3,
        0xecc6566e37ebc419be0cc3dab4bb90fdd1ae3ccb66a2339b,
        0xa5187d1c6d0204f44da3fa4d7abe2a5723ef4a1f2c84029d,
        0xccd61764f54d24faa8aefa5f9723694cb1beb81167214647,
        0x4b8f066e02a55ccf79c0ca8ddcbe971fbada5209215071f0,
        0x75a2a8d1cf8c2f372f43f1f988362f95e1c289549f68ad4b,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss1_valid() {
    let mut a = hss1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x206b355fdf0da536f91bc1f83513fd6920c06d3fd6dd60ffc063d2d9f7d115e + 0,
        s,
        1,
    );
}
fn hss2_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x216ca3adb7e7f51d6f0e87e3894b5a8f,
        0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5880, 0x1, 0x0, 0xe,
        0x70bd62ab03ff13fd6a9ce0f5d143eaf3cb95208ec4211192,
        0x3e3a8410a38b63066d7cc0a5605106415bbe76967f9ce9ce,
        0xea4fbc5b242ef4fd304a97afa53cec96675af49c5f998927,
        0x5cf0e0f5453a8aca7cdac0a7a1af8cb15c333a0198536c93,
        0x5f3d46c1a79255fdeefa094e519716b077496f674b57cb48,
        0x29b93769b83007f031c24d350ec750d46848ce1e448cc467,
        0x1bb5771bf0e4c1d992bb1ba14124ad27214f9f19d61c5a5b,
        0x8c96ff778a368cf8e46588f4fce44ccbefcdcf231bf8a8c,
        0x32786c4f9f49a3acfc910099f5e987a3f97112bc0fe6645e,
        0x6fa4ac9ea5d2ce5d02b07bcfb3a648cf6595546c5de42d35,
        0xa6457dfe830d1bbd21980baf57735fcb5271a8a838a6cbe2,
        0x7462cb3be29a5c873692041ffc7814c65acd6bdf71693bd7,
        0x5557d90bc90aea686fb4b1376c9a534b4b573308f40d1c6e,
        0xa02f3ad1e294cac379610185c0f47469e9ef5b0c38dbc0a1,
        0x80954773368e399157cda34f1f7fdcd6bec77fff53212149,
        0x4772578822758dccc2b9152454991652b547a834d2895f08,
        0xc481933ae7384b0477c9004c19c07cab3653582c7b9f6569,
        0x588dda2b5df4c5c4f44ad250feda07618ea1e12dcf9fe495,
        0x8584c6e92d464558d8433c51c530f1910e20271fdaf4f68,
        0xdb78903194748380d18330a1477b562db37b0a8bb34c440b,
        0x8fbce9a1011f2c7ea741139ac673ae63ebf6a412a5ccf4d5,
        0x51f758a1be31f9530a0626226947545a55b24c5fd10b5e64,
        0xd25667d4be47685840de6dc3e27ae7ae3ba74b7aa1c49871,
        0xa8bef597e8eb622555fe8f4d70d884e5b465477f37e6c3eb,
        0x346395d51537112e04a48bda0cf398ef0a6760e4b12dcec0,
        0xc0a1a1ef6e5708694e47b3bcdaa9538441ed277f98d2c190,
        0x9a10e9322212554bb4f5051131d8e78066e9f9a637ce2dfb,
        0x3ef9ec5b68309ca19028d4a7ad28223e5c27e57eb334a1d1,
        0x24232cdbf34fe32a6fc89ccc4582b0504a6d7309e9a0d1a7,
        0x4ed87ffc07b7eab3780f0036878b680a47997291668970e4,
        0x44bd53c8a98bced3a3a100554ec62335cfd284fa4b5ed2e1,
        0x3e05d2885a74b5a639bd3e3e019ce46887be0ac6899e1eda,
        0x66cd7363dff8523865edcce245edf284b69afbe2cc8f4ed7,
        0x798429070d5e9191045d1216c0b313d21241cdb5552c7807,
        0xd5ac200108b5a7465892bec7c99623ed981afdfa184932fb,
        0x27be9aa4708d1f53bca6609cc11fada03012755bba7dd181,
        0xdcdd1d51b70ced66b51ff4686a8e20a653f6089e57fb86f9,
        0xa03a340e982d75ed0ef7f0234617864f6018a16d4ef430b7,
        0x6e0ba5771bd7004765fcda441ce7da5c2fd76f7456d9c268,
        0xc6ce43c2dcd9f9585b5783dc4c1c3997e0d26e4d1d09cb5b,
        0xa302f638bb933a97464c6d3f335371d40423b78c96c4aa89,
        0xa7406022af38319c5f10acb7e7dddc6b53ddc7681bb13705,
        0x9188e84dc886119e8eeb8fb61af6df4406d4298ada6ac280,
        0x16904f07fda8b2978dca1818633aa8174a288de38b1c7022,
        0x3d53b0e511408113ef7728e4df09084bc6b1924875c6b058,
        0x3c0e750cdf3c898d4e35f84773c2a3ec084f7dc6b8f020b6,
        0x314b4871d88e0503d76c1ca40a7ff4c5baa4acbe53200142,
        0x9dd6bf24fca758f54f98f00416131fdb8b64f80d421bca04,
        0xcecb5c6d12ef43adb721c3f15b47363e1c60855c8ddfce36,
        0x4dfac85abbdb42a774d018695776be00daa3cadcb79c724e,
        0x57a3a14979d640f04da283ac72909ed917ff9e8c7343bee5,
        0xade3ddfbeaa08b506128dc6bd5322a0ca1b2ad602bc481f1,
        0x76f8f24987afc094b4b44c269c89d44ab731e58d4082279a,
        0x1e779e6018e08ccc3dd8e1fc1ef98c63c273fdeb662d04eb,
        0x3b43cc787c0b952f8f04232e8cdcaa5e6aef2e6971b35dda,
        0x5f481922cbe3bcdacd4768a621dc13850690678753908be0,
        0xbee768c4bb9bdd1349ef53ecbfcd1a67bc0aa33760123276,
        0x2023ca840c20199bab9b5896a7131401f759cf1e66ddda43,
        0xe382e4a3ca7916ddfed5492972adfc63dde63c163228074a,
        0x4e55f100390b34a0c97f19e3871680ae709772411aa1ffc4,
        0x895b5d661b22a832a3ecedbeba069566dc2d4d266d580b0c,
        0x752b2e756286340f5405a960df7910b6264982d3a7a599dd,
        0x57f30e2f40fe130452a81fc6161afd89e75ab2247efdf78f,
        0xbd19c763d46a17f7102596fbc594c062ca8d986628418430,
        0xcfeca12822c05748544a3c56dea46d9287e7ee08032203af,
        0xa535abf18dc03552f7433765c2e27c6f78f217080b76a092,
        0x8211e1dfaee7f44364cec8780f34d72815c51b4e4e577cf,
        0xb8350e737cd8ab9f64f1dd6786b87261038169ae25cccce0,
        0x57f2dc86af206b21a4414013690ab60b2e663960ae168c49,
        0xf171302cb96bbcd3995dde006e261535b7feb4af47a8636a,
        0x8a7524a152e044fda89e73d2d235dfae3d31288a59cdfa7a,
        0xc0097915aa247307ab15b561ab497ed7104e76336f12d22f,
        0xdd3a41d086fea49b51ae0ed0d823f5879911eb00723caf21,
        0x51a25c00e58a923b131fdf56b00f7af08e42b0fb3cd57ade,
        0x3cbba3837e1acacaeafe5a26d8bf3114b71bd436064c45c0,
        0xe0ef0add3fef1d285ea470a662640a948700b36ba64dd0e9,
        0x3e2c47ab3080fa99666f8fa154e966efb306f2ed15365fb6,
        0xcc2b979d90d3a441c8018174adf9d26d552624019b56dd65,
        0x584760fe790ca1d342e0644ef9b5c56348aa4d1e71016ccf,
        0xb9922e08cb30203749e3382c10ba1de6473c20dc53906ec6,
        0xdd52d44aee5ddee3c26e589589316b7b1b47390f305e219a,
        0x5a7a4b42d17e0d6ec61d41d5a6d4b08b745827287f764476,
        0xfca9d51e0ea33d6c14d6049d702c5d416af09160534a99c1,
        0x95ead6129721900455f3d025fc2e13d250ddaba45603d8ce,
        0x11dcb63868e736250f4f72bf5e07e6903a6ac7c73e94bf9a,
        0x315eb9bbdd27b228ac747c1242729e63d4aff1d50b1f3fb1,
        0xd3bbe940a53aa6cd10624308b20c55b5a932644ca9dcb1fb,
        0xc7bcf14c64b385402f0aac2c70f75190be48e6837a510fda,
        0xe7dea1dd521aee486b9a5745411eb746f6ef194e2d29b7a7,
        0xf9b7539619d66fea9d632377bdc43a0b457dd4fb0b3d2128,
        0xc88d8bd67fbeb01ba83e54943d14e38bdfda05e0133bfa6a,
        0xdc8a7305ac591b4d9aa8f419409223d878c90925c16cd3de,
        0x2fcbd88147e37c2a2cb7021f6b8f2465c8600f901339a670,
        0x8c5d46c80815d4e16e831dbc885c7dbcbaeb56bf3caa9b7c,
        0x5ada20a316021adb32f88070d39bb6dd7b516dcde63d4dc2,
        0x6b348a3d11bc0dd74e70d5ff730b9cda0459de9b16ae7fa7,
        0x15fceba41256d1839b2f5ced0971124670dd6272ffc51cdb,
        0xe478bc669b58ac744ddadb30c1f10db2c1382f7c4d6cf4f6,
        0x269447a8ca608742792f01579fc49dce630e72d7eb8fa927,
        0xb38b177474914d391f41aaa2ea419331ca1500eee6ed7a18,
        0x34e05720ec6eaa6a1808d3d86b1e9d55a6fd365d7b08d422,
        0xa562d95eb0e622e2046f396877bedae1006dac63446f0b85, 0x14,
        0xcc1cbc6eb7606f6c0f1e36441c92ec131b0812f9f0ace126,
        0xbfdf6a766b08dd11c992daffd863f39c6548344a2ceadf3a,
        0xc01a85bd227a3ed788c90e6f8e77324c0b8c6076a3c37779,
        0xee14183b150a4cd255530b6af55d5771fe2ee76be9e342d3,
        0x2558bc91c807c4b07669eb4b0286f58f655ffe78440ccc8b, 0x15, 0xe,
        0x8ab00ab6b2c5e7510329bafbfaf4323, 0x1eb6b7d71812982824bffd12a9190de739c09294aa274cc0, 0x2,
        0xe, 0xa0e1f421dca2b99bbbbe771fd3b0d5902b94d7919e39a25,
        0x2ebb2b8a3c5da63e70cffabf3bfd6a586b8b7a60ec3f01ae,
        0x4ae8fd75c99dc2f216244be8e6b05eb555f20717914f7e3a,
        0xdeeddfe6bc305c038e8af00c62f544c9aaa5e13b2d55105f,
        0x626b33d0aaa0bd75389f7e90efeb45865beb679f3701cc4e,
        0x3e626193496db5a1a2c79287929f8a920c085920e0c6660,
        0x75d15f4f8ed100ab997e63b8037b9e14bec0ef06054bd7f6,
        0xa666673c7b1a6f205bc3b04e43cf4795eeb2b4b4e32baf69,
        0x6f6fcd41823fdadf1b59f4202f0332753c13ff85e3918303,
        0xa0cffbcfee93f87be6d8b00b55fb5bd5059e554cc7c41e90,
        0x85e7976612f1dd1bb6bca05261acd1d623da50709771835d,
        0x881dca88c5849dbbd51398006d363eec3478723365dddd6d,
        0x2bd1c48845e7c40dbc3f039df6026ec7c1edb1377e92b3ef,
        0x5fad2bb3a075907da2df4905325159889bc354ffbfcfe8ca,
        0x49e1e68cf51656097bf3352f94a0091dac1f192820fafd7b,
        0xbf05ecceb984f199336adbbd4a9ebaded93137b550c38d79,
        0xc1ff00e14ae87e6913823461cc8c95f561112d4f6f6a3b8b,
        0x485de3872c42db0b5a0f0b2eee2cdef4b544d00be9cbaa06,
        0xa81774bf1319e3c72e378774df1e31f076f1649f3e9db5e2,
        0x88fd413b651f88a47cc649a9d77bb4a1bb506c50fec92000,
        0xe93319c8881752dfe81882909007f1c78bd3cf7ba482371,
        0x6018d65ed830cdfb5f59b0bede7a8eee2f88592d84fdd9d9,
        0x4f1efd4e11e13780c52734556d0d79e77810e0aaa12fc577,
        0x67720a1f4cb78c8f892c301ba5d6a51f4b2845a1a7593fc9,
        0xe429f8b54355e58606b1c0a87c063ce1a7080586ad692de2,
        0x1a5ba4f586198437ddcd9be288bb3de5f706af1cb99f4837,
        0x5f5ffd299466ee62c1ff086933ee463ad69cf6f5a9a62d33,
        0x11d1b9305c9eed125a533993e29e08557e9cf040c943cacb,
        0x725c6c577644cc2c6714a699ae02ccb7230ef6cb82f3833,
        0x380e6f07f73bfbcb4146d18e1ff8c7b396d3563caaed13b8,
        0xafde8238380994e47e403b90f2db368671009e1a8a5b0516,
        0xa4bbc7e4f5578f0dc284321700335b5d2025fc336a4bdad5,
        0x813c0979bad6b8dbd7016da96983fb2dc753bb7b05788e4b,
        0x3db6f7cd8cea1ce0bc639966d04cd84815d347d2d8d172d8,
        0xa0d74c34e5bcb529a9cea7ae53ec1378079604a8aa8d029b,
        0xf083a828ab8ebd7f1ef2629ddbc7900ef8d5c65d9056c037,
        0xbd83a113024e7409235d5bd2da082db0c8077587dd737f2a,
        0xc7c6b262b64f010703cd7fca3a3fcc3a4bf49b53cfbc9236,
        0xb53b2d59b0d0f966d20cfb5f1f9c1bbdc22dc0a44093e6ed,
        0x67531a8d32592734bc73943b2b401db957690bcb408c723f,
        0x5ec18161993cd1e8b291d61c19c6563bea6805d5ce464c0c,
        0x7023f98ff5020bb39037ed3437708582a4eb66c965312f7e,
        0xde4c18b09dfef2899fc212d1460bce4507ba1f9c4a48038d,
        0x87ed0bf08ae8dbc24ce5ec4afdd3e44a88b5b22d14edf37f,
        0x8735d92920b39819b267d7a40650320ef2d926cb5e4c5990,
        0x269368c172551b7cb2e13bbb91db98dbd348ac46f0e9164e,
        0x4473ab49eb1417d092767d4b7b4ddfd708a796a04fbc0be3,
        0x9e7f33850f67fffc963e9c0750e3705a1498f3f8fb516420,
        0xb1577da0ab3154208e5e823b42c38e9a03ff0b6401181895,
        0x63f8853314a9b057b3880f98cf8ecf26f1961bbeb4705656,
        0xac7ded55186778fcea78acc484f0340a57677434c5c9d048,
        0xc488267a9634c35ec595ba550184acb1e73d76bf8dd7b6b1,
        0xc1145fb77f98eab2127dbfd8a281fbcddee2ca39de29fc70,
        0x833ddab7783bfd0c247fe8ef9a8bc018f7464968768017f2,
        0xd00c656736f6c205dcfeccd7fea9e7b89a32a6589fa94065,
        0xaa64c3eae59b6ae12f24fc4f560a8287b4bcb17bae7a5bfa,
        0x1f4599d49d717682fb80b038fb44a422809c4d5ecf4b179,
        0x508ce16c8796cff72117da7bbe75fed8c50ea7a0217d5620,
        0x497a3df871cc5c12084755dc5f4f2b869ff8a33d44fe21ce,
        0x3a692f9eb2121f7cd1f5207fa27a7585ee6f640dbbfd6219,
        0xec79364f341a1fb3778681b70e0ef866646a76d1cb6f9c,
        0x172b6c9a7a2bbf99ee5edfa58367db6730a2e0383abaf23a,
        0x3264cacfc9fec13eb1d85fff253523b8807ddb42e4515439,
        0x80a7fd42d99ff6bc874179daaeb1107f3a54ba8ea1dbf2fe,
        0x914cc8ab1104f8065c0f39f9a154ba66b772830a3afa6d91,
        0xda22261445c9056614566e4713e65a58dd5858e96c17a331,
        0xd476087b525b3b4b3207f388bd2943f66afe4d0d55d86385,
        0x8ec5a8d701b6c8eafd429d0fad5d02f73181796ac6d5d20b,
        0xbc27fcd45fbe6ae68955fa6810fd43ba409d34bf11a262c5,
        0xcb071a3ed6f1f57594e4eeb3fc4f69b825e77642de3cc3d3,
        0x83f459d3dc4c2c6958f80cc088b294fe10922d1a23aa64e2,
        0xe7425bc4ed59c203e9411e48c0400d49c948a76837298e21,
        0x4cdbc17d653314de5bc8994d6f7dedd05cb69352b28c7344,
        0x6cb19e37246365c4d6912eae1636bacc7784f084d684a250,
        0x8eee73ffedbbfa77dda59debced875ffe547560f79e4cc3,
        0xf6676280274d5fd79b354d45e71735987e8fd5261f7a6a83,
        0x6392928acb53b1af62a46ba308474d1d5f0dbf3ee1188445,
        0xdf5f7a0a72bb441a2924d4447be9154f34388f37648f706b,
        0x52952366946c7c5a0a4774bca86c77376155b8c498398eb3,
        0x265c355db288884b6aebde5a7994020be77c1eaa890f48d3,
        0x83516d5ba6053b5f4237c2d1889bbe50f463051e6c31e6c4,
        0x32bbdcc9aa4a117af40811bd26d752786755fc937edefd1b,
        0x50a651651726a1cdfad703306d3c4e0842025f4f6d0dfcfe,
        0xcfc55e5b5ac15e4775270eda6059f67c00846a36b2f56f7,
        0xc8b310d5db52b0beea4eaee5e1ba573ef555aee53b10dcf2,
        0x4a8546fc7e8c6679d958fc4c661b2d0d0b0fde66c9cbaa37,
        0xe1a185e1b0da37b4b5619d07cc3dd9e3ce1d6884233eeb99,
        0x8678f6a2953341ef50ff7e6d438aacf6f730291214e0491d,
        0xde91eb9edd7c45f3e83919793a83acaf00bcd11603a999bb,
        0x41076411ce594230b9cc96f7ed407fc2fb39422af0e7bfc3,
        0xd7bb38369337aa9ee63a24ac7501f91a90449e8a586c75f,
        0x8c8249b4f2a5cdf4c3b4f6b4b4717cf8c237e11014bc2c5e,
        0x4509b3b579cb58af3f9d295d2b55de3e591443b86be32ae0,
        0x341f7d9072d463cc3ae5d052c80c1e216bd2f8fc8cd9c7e8,
        0x8e189b27c85d8ff4e1608160d2a41d17db5a724b4b0856d9,
        0xc15864a582f231385abc1351ea288f85e0c2796226f11936,
        0x73f04f7860b92be690f34768d32d4de3f59c6562424d9a,
        0xa21be983830b934282a617a208e69529dbba2a5a0c926c6,
        0xe0d08f74d89297c6d94ce2aff32c2e9bec3eec89c8fda626,
        0x4d703e393b0f7d5d892669790a23f85b4b3d86323a4d5ac2,
        0xf5f1d36f72310364c50e33bb2c99b1f317a307f05eba9f3c,
        0xb614d5b45a4981c48945fe8cab32fd1f65e9e9e06eab654e, 0x15,
        0x6cfef90718f2e27aee8b366bf8dc4f9e57e18543e63d77d0,
        0xec5d568de90490d36ec43d70443d74ac33ca8c2b7701533e,
        0x5e076df1024a13fcd46063ebd5282d41a4381501b9bf9d08,
        0x9ac49c3903e2109c2c1e563862179dfaed97f86d1831f270,
        0xfbc187e6ce8654d0a1e6cca67ddba0ba5654b7d4243a9ec3,
        0xecc6566e37ebc419be0cc3dab4bb90fdd1ae3ccb66a2339b,
        0xa5187d1c6d0204f44da3fa4d7abe2a5723ef4a1f2c84029d,
        0xccd61764f54d24faa8aefa5f9723694cb1beb81167214647,
        0x4b8f066e02a55ccf79c0ca8ddcbe971fbada5209215071f0,
        0x75a2a8d1cf8c2f372f43f1f988362f95e1c289549f68ad4b,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hss2_valid() {
    let mut a = hss2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check(
        "HssShake24",
        k + 0,
        0x345524db7c0cfa9fdcb841841326239a9f39405d1075debdce8e3c6be5f4bf5 + 0,
        s,
        1,
    );
}
fn hsslive0_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x1ae2edf2816c045bc407c7d940cf901f,
        0x2343caf18e4cebdb0ee7fbde5ab263d8415196086655fe8e, 0x1, 0x0, 0xe,
        0xb4a14c834ac3c55755979ec005debc701b3e554f3958c3d4,
        0x70341b771be863ebf7dd5edec42abab80f365df0f67ff88a,
        0x8c0b0bde43c5fac4f370c62f875aa8a74c0d3eb9d8161b0f,
        0xec752f3be7bb1792a3f0e33e6a8f5efef9f30938ec52d1aa,
        0xa5651f225649ff59007dcce3467690f176dac2d943a9ac9,
        0x8749054e46763b93f9260a06c1fd21fc75b26fcc0728bba5,
        0x54c8139c412f1f02f5b2ac3f8cf96cc147ff1af61c95804d,
        0x9137319691b59f62e4a991cd9c2ca642fcd486a84ce8d91f,
        0x171ef68e172f27bed6c69f145bbb03ebd3752e1446e799b0,
        0x8d22dff7bf1d214de0f2e756e4ec0435531029c6033bd5bf,
        0x8ab3202ddc0eec6ec6d2dd65d8cb9a0ad9d38c124d0a9d13,
        0x912a4de3b5d6d71c07c888db185c5af81a7af322d8849590,
        0xb04a304e0efabaeef986fc2581fa183f9b7aba6f8b32d35e,
        0x3e883af478301dde04103f67808b63fc6b25620a8ce69fd0,
        0x660323c117be73229f4b26f2b86a03340341ca056f6f30a0,
        0xf255bb325bfb165cfef1d42c7028ef5100d598c1eb0be20b,
        0xf35c16da03a7bedb437f62379d985cad787f73a4fc61b79d,
        0xb14d2431e0925e1e901c6931ca0c4b163bfacbf15493462a,
        0xe45c416aa7540db4334cf84182972e7153aeaa61814a2a7a,
        0x800d153bed10f222d1c39dec0b06f59a5a2d0ef9de52ac,
        0xa49b696b8b9c01a354ee83f0cdde01ac1b54c20e437cd62b,
        0x3a666d1603265c2c804acd7e44469c5a751143fef742009,
        0x8db184636298de00788a36b1606b3bf52c65bc751356b9fd,
        0x4ce9ba7d72be00fdea1fc163c419aa43cbc57e958fd02c31,
        0xc51bde8abbc89e903867bdc915fe4440cabe6a7f8213e30c,
        0x6f3af6040e69e6aac819a09031c2cf9512903e083f7ef47a,
        0x12e1d8c123fd1cf18bd22814441848e875988cfd47e84d2e,
        0xbee0036e592667d89d8c65faac4ad9edd7633e67973d1ea1,
        0xae2aca5a114f67a24f5ad33e53714336c1dd2aab6d7ab98,
        0xa04075257379393e67d35f6410bdbb57d480bcbe23d50e7f,
        0x37701813877d43aec07cf9cf474bf9db846ca4cc45023dd9,
        0x6fe59f1de00ca52bbc0a3e9948d142b4ad5dbf61ddf7f51,
        0xf57d372aea84a8a41d6bfac7990d43b525ec28fabe22b94f,
        0x32d2ee21f15ec95c5d376a58fdba76b4eb205c71b5898be6,
        0xd191ae4208d33502a4b527a7beeb2fed8b234a67a170f28c,
        0xfb01638cc6daf33a072854a4ae58ad0b7583a7c0af046d43,
        0xc5d3254045cca1a8baf072f4321a7bcffd50b878f89d318f,
        0x9d5174a9f0cd2bc359438d92ff5220b7e43cf99bd368380a,
        0x77e315d5cbe5b6165f42760e09fdd5406755829b9719793c,
        0xdd4109b2830b645d5d56fefe4e621492a7702961b078f0c2,
        0x449b213399dcdffc52e42921047a0cd8ea1fd95174be6f8d,
        0x47a4d36a081460f4db76f63bf910d756a8657e1391f5e266,
        0x93f9fb0d5444fadfbde2f27c9c15783ed76f895cfe068b8a,
        0x110e200537e9f24a3a11dd4ea664a636b644a378b50f6d1c,
        0x9245318416cdc9a83154716076cc1fb177c22b1d38faa84e,
        0xd5b2fcfa5cb2ccefd23de63a5b2b22d461b6588e8e522dd9,
        0xfc264d7aa98374ebebe7230fc1b1e455cc5a3db9feec96a0,
        0xbabd8896c409e5aa8c3ef066d30751a8994557a67ab1d012,
        0xd81f92284701505364aac86e4b1217a06eb76e366e81a12b,
        0x4156393d15ef304baa08e40532007ec7227f54152ecb12f3,
        0x15f5049ee9561d1f9ce1c54d1733c74418f800d46dbbc243,
        0x29009bd096d64ae7166ab018e4e00f2d92dd7397ef7fd78b,
        0xd7a514c6a5436e91d85a454aea412c711272022aaa0bf2f1,
        0xc3d1caa814e4ef477b3940b536ae2ef129e6eeb8af68f898,
        0xde6cafb57d1693b638a6406bf535c935b245d71704a508ed,
        0xa9a2672ff36ead036a9717af96577b9d3aec90727843147a,
        0xdbd33b73f659a97069d4677ecec671a76dba1ee454081bc5,
        0x78167d2884a83b39535c43d9e94a61a7fb58cc5eea6b4149,
        0x234ba58288cfeee4d372a4f64a6b209a6dfb71a4ce233ee7,
        0xa0465902c75371e3ccf106d87bf9bd4117b8adb81149dc85,
        0x885bb8cce921ac9acb7134cfb045156f1e0fa7613243ebae,
        0x71eb1f693b355383184128af640c2f524687809519ab768c,
        0xad2e94b01a586ec604879ee2bd41381dc360004c5daf934f,
        0x1e1b05e73f24a180e38881933c3fc04cf53cbd4b6982a2c1,
        0xf21add3376fb399b375716a1cf46a56791eac6d492d53877,
        0xc953abd16a42665e8af1f4562db3292cb7019e72d10bf269,
        0x813cfa66f6880e164fdec014195181bab603be812b60d459,
        0x4be87cb3925732cc671d2a2d7f6b4377fd0518624d5a3b1,
        0xe75b5fc601d0d5aeae5d539d47f78f619027840435b800c2,
        0x43d1dd45edb2941f7219774442d21ffb38e205482d66ca4a,
        0x3098ca1983d73a16f326af4880b0cfec8f49145a4b90e62,
        0xddbda8e6518957466ae4fa429fdfc29f515e31b78d67be5b,
        0x74bf442976b4caa4ceae6e9e22d58fcdd7a1d735a914bb94,
        0x15cee1588598e22b141991dfda62439a5fc2d21883184534,
        0x75b79156bbcba0b21e725156dc6b891caf54eb70ce03f08e,
        0x3c7ea9fef5ee0c3d0677dbaaecde79da0cd953eb04ecf07d,
        0xd49520a0d5a9a5cf88b354485e704e15df91e2feed83844b,
        0xa1134a34df1fa6fbd58b466788a15a78b1ed25fcc5d24225,
        0xcbafb2de2cc4ad243114a4e349e25042ecca5f34fdbbffad,
        0x1451645a89a5f9e9e55920449fa5d773eb44dce2aa20c144,
        0x440a89a5a89d7789e7c3ba9750ffa0d48a4fbbc0625ad7d2,
        0x7bd20fdccc19275bde866125b584658ea6c1f69ebd6db131,
        0x8e81d90fb659b00beec874afa72453f3880327311321707f,
        0x972bb49989ad526e3dc513a801259d9b70b1ef3809bb58a,
        0xe58d83f5314b558614211060d88ceeddc6b944b11bb0d312,
        0x8670f404d31f8a82e8b228e68e2da439d81ae9b592ba1d42,
        0x7d81ccdace056c85d929481171093c7cfcc9b39258a150a0,
        0xfe95a138783bd498514892622773a94fb8053848aeb711bf,
        0x228821d50b25e962317ea47426451677881e62cc78a960dc,
        0x84fefb007808dd2da54545e72eda28572bfe9479be5498fb,
        0x236e96927064adc452350d6b75d48a950249101a51b8731d,
        0xf75b7452c299151b269ec79441a355d34684a5f77b222426,
        0x70c187b0cf78eee6be9ce3b98ff59c59896c31cbb29d8795,
        0xae5996fee5cb02f8f0daf3aee9cc0a39a3fd5f8ae29f377d,
        0xd0e30a21cf349afb4afae802f98a761119eb4354adf03f6f,
        0xe9b6f1063b94ed9bbddb3362c04d2a003c775f6380465f1f,
        0xe01364ab4b3b51ae28f3d85821a9b1fc935dca268bdb6bb9,
        0x5c72a6332873b3172cd6b86a800632aa7128a7ca105dfdac,
        0xb3b7c4dc36d40ebc131f3e2df8fa97284638307f9ecd260a,
        0xabf69a5f16df6cf155b9d6c6f91f21cf521f81fc91775a46,
        0x48a01630461be08d7cf0dab49658c6dcbd488afa76b635ed,
        0xb0f7f7fa606bb5688e870a42705afaff79a5a1a2856e8d7e, 0x14,
        0xe90b692acac748b37f6e5bbc7edee74de4cd7b804aae8168,
        0xbd2b9a29684baf4463e105c0590d9c40817449a4b7c6c268,
        0x15937341b6d6a362f5a026a7429f3bf5a94ca22343124330,
        0x62324f26ec1d80a93202d43cceaf6ab7dc34f346c27a46e,
        0x6127406db80516d57761272e70621ec8be6078316dbf5ce9, 0x15, 0xe,
        0x8ee0eef95a3041caacc232a3c9faff0, 0xdd3a8c1ca3f02e679955cfeb58364895e193e938f956b1f8, 0x0,
        0xe, 0x544c7bff5ca8f2fb79098f0b6f49c20036bea1abd214b54,
        0x7bcbdce4dd7f67334f3d0d7b163b8dc3c32ee6a715dcb12b,
        0x5968c56807819d860adb752daed770d91a35c743be8fbbdd,
        0x937cae8eb83971eded3b7f79a35525d81ed8d9feecde1756,
        0xf4154c7c298b6d7623b9943d11c55c4131587eb046b8328b,
        0xcf848f1093f2ddde4156dfa48525fe8b096a51d37416f9d9,
        0xfdeaf6c6d8ae86a394826ffb40f181f8d432056e5699ecfb,
        0xb52ed89c1658fea18d7927585dff7c479d8048b05ebb6d1d,
        0x5455432add15f830407ba5c89fab5c5d13a8cfe26c52dbb0,
        0xc0a57b9eddc6dff430eae7fc1d7185787215006558220653,
        0xbfc06250d9bc39c9929c4d2ad0b2b74d4d9621c1890b96af,
        0xd21da5967b1c0b879c957728ff38ec220634aec022838956,
        0x4200736dca11ed823cdc0e99bf0ffe6df65de6af3b447786,
        0x5d1cc6389adb09858592f93f86c335681f0ef802b9424308,
        0x88e4a768c041117acbe3155645bfe6b39419cfd7ae9dcbd9,
        0x55735cb37e15ef0bb40ed35c39b3d74fe72d75c3deec3615,
        0x33bae4193e131bdc690124cb12ce514a6df770651bf9244,
        0xe186422d8031c4e116fd54d336889c1b94835267e500286e,
        0x62d055a9cac6347508e890c487d128316466321a8ae45309,
        0xddc08bac7b5d61b1049a906e202369736dd42717563160e0,
        0xc620fbdb5c14483a0ebe20a7638d56f1e25a8e40ae67319,
        0x6269f6747ba497b6b6e64e3f75843081a9413a256586107d,
        0xaa25c7c7e9598b1a7d98615258fc9d964901b8c47a22a104,
        0xbca067b7bd60f0c1a4f54790c241e2853bba51025c96c81c,
        0x7a0d87f043550ee716897178375e2d2270070f60a491b7e8,
        0x4eb9b2c3fd7c473922774cce26b30aae12e70da8dcf98154,
        0x4cc738ec915fdd94233cd84f92f7f4d44ecaefa2f84797b2,
        0xb4536fd1925a838edb376d4f3f2c8d573a657dff4a494c34,
        0xf5a965415780bd0d60451a097c1415f8fcb2489e8c45cc9e,
        0xc1a914e95c4118181245fa589d6962bb2cdd68e230291965,
        0x3e1c3685408c1558bccf777c270d09e6cda2f08e4a47de28,
        0x8234c0f2006843a8d0379b01844da827e7ab2952e5ac9954,
        0xa7a6292d4d6dccaa4e5c31ac6936df358543a47fd272132d,
        0x590fbddf5c50d8678e3c6ffb505fcf97b5c1dd152db7a573,
        0x4c12e968743bd491119ed677efc52092a4e7f974549ea5f9,
        0x455932ae029b65fb741560a0d02db1698071c0a1aa2ee8e7,
        0xa7edf1d578e461582111a8328ccc4769de52c60637b5b07f,
        0x9ae12c7203ff18a74ca5e26b2ca6d29a347a0b9e1760f190,
        0x2d6783cb0abb5f69e4415c011de8561824d5094ece3ef71a,
        0xe1b7cf42ea15c385490e7161a45b0322d7ca66575babffd3,
        0x9434c19dade7801f36b04b2b25b7624ce7caf3b24b09d390,
        0x20aaa228d3d8f65d2772191aea535e0626e32ecb697142e5,
        0xf2a31632c5654d765ff89a65958fa63721098ffd6655b207,
        0x1b7a7aee4f1ed893c8d67b3e4d8b98213ee518be18419db5,
        0x474c58b3d4dc2a538ec53119d13da216b8f9587f68abee21,
        0x4576c38ce89e5b525621eb881cf23d8dae983daa04cc527e,
        0x934ca1fb77544fb7592115c0d3887c2f87ed6701668838d8,
        0xef1e2d19b82a93badfdf04c21acbac0721a24ea357d37582,
        0xbf60b3073f83250e73ffc502c53732cba3d1ef5e87428c62,
        0x46c71c3be48d81d4c41d2a7e0f9c63ec40c12c36d6bb81cb,
        0x82304b73c809259934c5bf11f0976fd20acc058f5f3617e3,
        0xf952a3e443a8f12869f9aad00548d49818ad4f84d40dfad5,
        0xeb1010acf0af63a295eadd9e29a8aefb0a6f610cfe31e70c,
        0xa07de6062b7c18a35653b1446d537483860b8e5ef0e76668,
        0xd039f78bd831d8422f42c6e3dde627463a997dbfa7af1161,
        0xcd2f53d3ea95fb66d3d6e314b172300fc4ac9f6eaa398d97,
        0xb614658b42f98957ca9ed55c0a484c32b5596a416305a2e1,
        0xa26cc9b961bb98c22be86523d4412a58cb2a4c6109ca9ef0,
        0xda823803ddc49cb802cd9c15329663564834a57baad228f2,
        0xe56667468ba6554e8ed815ac7b303503b0fd1c7ccc2e92a5,
        0x59b9df9b513aafb3ab1b60fcfb7d5f4e5d2132258d76710,
        0xdbc8b2c1666bed520b7842a0415129dcbd30e00409ee498c,
        0x9f1136483604fa88da32ae8ea81a9bf35b50a2f30f2a47d,
        0x77a8b1d2939e0986dfa935962f2939c71e97b62dd1cdda1c,
        0x324786da1301d6ff85c7d5c5befeb6ed1c2d33c28d2588ec,
        0xb2d6079b16e3a2c956b9cd203f42783374c4b25c37f59f15,
        0x6cbde989966bd5bccab7a420b713b6b61851bffa2aab1dbb,
        0x100aae6aaac7e32fb9717c78457ca96e9843db3ff998c174,
        0x69476a6eb07c654b41ba56c46e9ec028358d264907e7c48b,
        0x545f0f69524b78b52a358c949316fbfecde6431863c15add,
        0x7bc38ff29ef9624d75a6a4b817831315c729e84f6f8db4a8,
        0xf5c5be247ce551ad4caf8b71475df4c944117c41cc772fe6,
        0x93a2f76d6d752e706032bc56dddd1fa94c4cf3329aad7f3a,
        0xc08a061147d7a92b6de439f2eb167375c26104b0df72c7cd,
        0xa73b111d33eee26666e406fed643667c8069b3efbf1f0241,
        0xa1195d214f25a58d67aee4e5dcf9bd8d2175073020d1a830,
        0x9362a746a3efdb838daa248e003cc9278db92ae839f0a616,
        0x84411bb551bf3738a91de2344f85897f74b37e1393fd4177,
        0x8ed1a2c1771d8e79b10711c6c24f7d8671ba11f162c9c68e,
        0x6162e8faa47012247b45ad863719c10538380dca30b6184e,
        0xb68e01c7005e08092b048ee6bc26cf64b186cffbc0e02f70,
        0xb75dbe5df83c46b06fd909e12b64c2f2f83a51eeedfffdd,
        0x7f7a72ea20fc0f5f2028bf87d9e88698de0c31534ed3b8a9,
        0x4c1a089926c789f99f9f3434e8e7dfb9c867b7ac6fb78288,
        0xd786b27511f171443f9a718bf74c7f2586ac368f50fba252,
        0x5153a37ee5a131fa3d90caab5321dba15babaa785015f54c,
        0x488a1b2ff54588ed2b6646fd4b3789cc1ae7e88415f0db8c,
        0x1b58f7bfa416f36a21a6724ac8adf6b6890a7f7c64424d83,
        0x495fe9f0fb6aa55dfab2d23b87b47fd98f7e08ec02673acb,
        0x39098fd4280822fb70440ab5108e040ffb5d646757dc397,
        0xab14cf750d5048858cbcdc54373e50643a9b9a289ee496a,
        0x737bc68c57f313af611329708b5cd9b0544ff8a1f4c6ad95,
        0x3b44171a5f9f5e04e68f44e2b2169b3d8ec5674d5d53d97b,
        0xfc81bba12f21e2fc39b32bb106755098d7e6955a6f57fcf9,
        0x145bf3afbcb579a0d92cfa0382a10aa8ff6713203eb7c2ad,
        0x3418fe3e7ae9de3c212992b0e518c3619d20081e5e0a6a0c,
        0x73dcffb185e88d616e60bcceb2e32ebfb95fa50f1763da69,
        0xc8898b8d3d84696c0ef396720fd61c493b8c74e5f12d56ff,
        0x40f4d91b71aecbd9552f7ad15e2f98180f274f4f821cc824,
        0x992e4f38b90813772c55859a4300abbff1b0bdc6bf90429d,
        0x1eb7dfbf48e1a7211a772ec043d06fff0ecf8f89c255e166,
        0xc05c9995850a896854f5c2a9e238fdaaad63bb2d6b263d0c, 0x15,
        0xc5c467fc34a64728dd20460f5bd3219ad0f97a1f982cf826,
        0x78e5f9bf84cdd25d53e001cdd28f7b398167c34f654ec3da,
        0x6ebace47a63fb8f0d3597dcf0e37de797516521493c83a67,
        0x63897196cfb849ef87c1c0c39f6d8b0485be2f7a267de490,
        0xf15c076a8754364142f71dfd6387577cc46026b742d0703a,
        0x2b24a0a841075885ab23c190ada7b236b339c460571882ea,
        0x1c793c1655b8c339289be60d5a4634bb9bc6dc65886d9992,
        0xdfa39d911e1929885a8ae2c2cd761351f2d7a75f5da7e4ea,
        0x90c649f9a55ac7b58c9891415d608adf5811b9f8855239,
        0x24fb846f4de97c0f1afeb11cdb4c3210aaa72000be949a97,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hsslive0_valid() {
    let mut a = hsslive0_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x134ba5957e113d99c912243f9f0cea9b9d674ba4c456608d16ebbf10a766688, 'owner mismatch',
    );
    check(
        "HssShake24",
        k + 0,
        0x30d3743d68e2a5c11cd677a29c867b02df2a90e10987937d0dc1649f42de6b9 + 0,
        s,
        1,
    );
}
fn hsslive1_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x1ae2edf2816c045bc407c7d940cf901f,
        0x2343caf18e4cebdb0ee7fbde5ab263d8415196086655fe8e, 0x1, 0x0, 0xe,
        0xb4a14c834ac3c55755979ec005debc701b3e554f3958c3d4,
        0x70341b771be863ebf7dd5edec42abab80f365df0f67ff88a,
        0x8c0b0bde43c5fac4f370c62f875aa8a74c0d3eb9d8161b0f,
        0xec752f3be7bb1792a3f0e33e6a8f5efef9f30938ec52d1aa,
        0xa5651f225649ff59007dcce3467690f176dac2d943a9ac9,
        0x8749054e46763b93f9260a06c1fd21fc75b26fcc0728bba5,
        0x54c8139c412f1f02f5b2ac3f8cf96cc147ff1af61c95804d,
        0x9137319691b59f62e4a991cd9c2ca642fcd486a84ce8d91f,
        0x171ef68e172f27bed6c69f145bbb03ebd3752e1446e799b0,
        0x8d22dff7bf1d214de0f2e756e4ec0435531029c6033bd5bf,
        0x8ab3202ddc0eec6ec6d2dd65d8cb9a0ad9d38c124d0a9d13,
        0x912a4de3b5d6d71c07c888db185c5af81a7af322d8849590,
        0xb04a304e0efabaeef986fc2581fa183f9b7aba6f8b32d35e,
        0x3e883af478301dde04103f67808b63fc6b25620a8ce69fd0,
        0x660323c117be73229f4b26f2b86a03340341ca056f6f30a0,
        0xf255bb325bfb165cfef1d42c7028ef5100d598c1eb0be20b,
        0xf35c16da03a7bedb437f62379d985cad787f73a4fc61b79d,
        0xb14d2431e0925e1e901c6931ca0c4b163bfacbf15493462a,
        0xe45c416aa7540db4334cf84182972e7153aeaa61814a2a7a,
        0x800d153bed10f222d1c39dec0b06f59a5a2d0ef9de52ac,
        0xa49b696b8b9c01a354ee83f0cdde01ac1b54c20e437cd62b,
        0x3a666d1603265c2c804acd7e44469c5a751143fef742009,
        0x8db184636298de00788a36b1606b3bf52c65bc751356b9fd,
        0x4ce9ba7d72be00fdea1fc163c419aa43cbc57e958fd02c31,
        0xc51bde8abbc89e903867bdc915fe4440cabe6a7f8213e30c,
        0x6f3af6040e69e6aac819a09031c2cf9512903e083f7ef47a,
        0x12e1d8c123fd1cf18bd22814441848e875988cfd47e84d2e,
        0xbee0036e592667d89d8c65faac4ad9edd7633e67973d1ea1,
        0xae2aca5a114f67a24f5ad33e53714336c1dd2aab6d7ab98,
        0xa04075257379393e67d35f6410bdbb57d480bcbe23d50e7f,
        0x37701813877d43aec07cf9cf474bf9db846ca4cc45023dd9,
        0x6fe59f1de00ca52bbc0a3e9948d142b4ad5dbf61ddf7f51,
        0xf57d372aea84a8a41d6bfac7990d43b525ec28fabe22b94f,
        0x32d2ee21f15ec95c5d376a58fdba76b4eb205c71b5898be6,
        0xd191ae4208d33502a4b527a7beeb2fed8b234a67a170f28c,
        0xfb01638cc6daf33a072854a4ae58ad0b7583a7c0af046d43,
        0xc5d3254045cca1a8baf072f4321a7bcffd50b878f89d318f,
        0x9d5174a9f0cd2bc359438d92ff5220b7e43cf99bd368380a,
        0x77e315d5cbe5b6165f42760e09fdd5406755829b9719793c,
        0xdd4109b2830b645d5d56fefe4e621492a7702961b078f0c2,
        0x449b213399dcdffc52e42921047a0cd8ea1fd95174be6f8d,
        0x47a4d36a081460f4db76f63bf910d756a8657e1391f5e266,
        0x93f9fb0d5444fadfbde2f27c9c15783ed76f895cfe068b8a,
        0x110e200537e9f24a3a11dd4ea664a636b644a378b50f6d1c,
        0x9245318416cdc9a83154716076cc1fb177c22b1d38faa84e,
        0xd5b2fcfa5cb2ccefd23de63a5b2b22d461b6588e8e522dd9,
        0xfc264d7aa98374ebebe7230fc1b1e455cc5a3db9feec96a0,
        0xbabd8896c409e5aa8c3ef066d30751a8994557a67ab1d012,
        0xd81f92284701505364aac86e4b1217a06eb76e366e81a12b,
        0x4156393d15ef304baa08e40532007ec7227f54152ecb12f3,
        0x15f5049ee9561d1f9ce1c54d1733c74418f800d46dbbc243,
        0x29009bd096d64ae7166ab018e4e00f2d92dd7397ef7fd78b,
        0xd7a514c6a5436e91d85a454aea412c711272022aaa0bf2f1,
        0xc3d1caa814e4ef477b3940b536ae2ef129e6eeb8af68f898,
        0xde6cafb57d1693b638a6406bf535c935b245d71704a508ed,
        0xa9a2672ff36ead036a9717af96577b9d3aec90727843147a,
        0xdbd33b73f659a97069d4677ecec671a76dba1ee454081bc5,
        0x78167d2884a83b39535c43d9e94a61a7fb58cc5eea6b4149,
        0x234ba58288cfeee4d372a4f64a6b209a6dfb71a4ce233ee7,
        0xa0465902c75371e3ccf106d87bf9bd4117b8adb81149dc85,
        0x885bb8cce921ac9acb7134cfb045156f1e0fa7613243ebae,
        0x71eb1f693b355383184128af640c2f524687809519ab768c,
        0xad2e94b01a586ec604879ee2bd41381dc360004c5daf934f,
        0x1e1b05e73f24a180e38881933c3fc04cf53cbd4b6982a2c1,
        0xf21add3376fb399b375716a1cf46a56791eac6d492d53877,
        0xc953abd16a42665e8af1f4562db3292cb7019e72d10bf269,
        0x813cfa66f6880e164fdec014195181bab603be812b60d459,
        0x4be87cb3925732cc671d2a2d7f6b4377fd0518624d5a3b1,
        0xe75b5fc601d0d5aeae5d539d47f78f619027840435b800c2,
        0x43d1dd45edb2941f7219774442d21ffb38e205482d66ca4a,
        0x3098ca1983d73a16f326af4880b0cfec8f49145a4b90e62,
        0xddbda8e6518957466ae4fa429fdfc29f515e31b78d67be5b,
        0x74bf442976b4caa4ceae6e9e22d58fcdd7a1d735a914bb94,
        0x15cee1588598e22b141991dfda62439a5fc2d21883184534,
        0x75b79156bbcba0b21e725156dc6b891caf54eb70ce03f08e,
        0x3c7ea9fef5ee0c3d0677dbaaecde79da0cd953eb04ecf07d,
        0xd49520a0d5a9a5cf88b354485e704e15df91e2feed83844b,
        0xa1134a34df1fa6fbd58b466788a15a78b1ed25fcc5d24225,
        0xcbafb2de2cc4ad243114a4e349e25042ecca5f34fdbbffad,
        0x1451645a89a5f9e9e55920449fa5d773eb44dce2aa20c144,
        0x440a89a5a89d7789e7c3ba9750ffa0d48a4fbbc0625ad7d2,
        0x7bd20fdccc19275bde866125b584658ea6c1f69ebd6db131,
        0x8e81d90fb659b00beec874afa72453f3880327311321707f,
        0x972bb49989ad526e3dc513a801259d9b70b1ef3809bb58a,
        0xe58d83f5314b558614211060d88ceeddc6b944b11bb0d312,
        0x8670f404d31f8a82e8b228e68e2da439d81ae9b592ba1d42,
        0x7d81ccdace056c85d929481171093c7cfcc9b39258a150a0,
        0xfe95a138783bd498514892622773a94fb8053848aeb711bf,
        0x228821d50b25e962317ea47426451677881e62cc78a960dc,
        0x84fefb007808dd2da54545e72eda28572bfe9479be5498fb,
        0x236e96927064adc452350d6b75d48a950249101a51b8731d,
        0xf75b7452c299151b269ec79441a355d34684a5f77b222426,
        0x70c187b0cf78eee6be9ce3b98ff59c59896c31cbb29d8795,
        0xae5996fee5cb02f8f0daf3aee9cc0a39a3fd5f8ae29f377d,
        0xd0e30a21cf349afb4afae802f98a761119eb4354adf03f6f,
        0xe9b6f1063b94ed9bbddb3362c04d2a003c775f6380465f1f,
        0xe01364ab4b3b51ae28f3d85821a9b1fc935dca268bdb6bb9,
        0x5c72a6332873b3172cd6b86a800632aa7128a7ca105dfdac,
        0xb3b7c4dc36d40ebc131f3e2df8fa97284638307f9ecd260a,
        0xabf69a5f16df6cf155b9d6c6f91f21cf521f81fc91775a46,
        0x48a01630461be08d7cf0dab49658c6dcbd488afa76b635ed,
        0xb0f7f7fa606bb5688e870a42705afaff79a5a1a2856e8d7e, 0x14,
        0xe90b692acac748b37f6e5bbc7edee74de4cd7b804aae8168,
        0xbd2b9a29684baf4463e105c0590d9c40817449a4b7c6c268,
        0x15937341b6d6a362f5a026a7429f3bf5a94ca22343124330,
        0x62324f26ec1d80a93202d43cceaf6ab7dc34f346c27a46e,
        0x6127406db80516d57761272e70621ec8be6078316dbf5ce9, 0x15, 0xe,
        0x8ee0eef95a3041caacc232a3c9faff0, 0xdd3a8c1ca3f02e679955cfeb58364895e193e938f956b1f8, 0x1,
        0xe, 0xfcd5f9dc934651a4ede0c359a7cd5a038586a4b846116233,
        0xe0e68f5967ddd37052575b4634d55b652d927a4b347910b7,
        0x890ed8418dbc42365b051902083d3bdc971c06f3bff643e0,
        0x48fa0739dc668857990af26b650fbfd1be3cbc1c91c5a64c,
        0x4de51c049402ac695d7ebfc9f6f41fdc6050d570c96b46d4,
        0x1352201ca6db192d9a5d0427a338f6595bb5e321a91c0cfb,
        0xd94f3e67df229c481ca5f33484c498eb2cb2b10865192245,
        0x9068e26d01dcfafd05a76bfddfe8e91d1387b1a524e7b75f,
        0xa9f0b105994ca258b5dcb37dfb6204f58c65b20916c8047c,
        0x8795dd61428a8d6bd4200dfcd657b34497d1c4cb23943713,
        0xf4a8561cfa51984ae1cf8f3ac50d195e8866cdc19dd95ce,
        0x5e3c3b2f6148efc156dd07f870653fdf8036073a40bc1e82,
        0xdfae13c67546d2b8aeed6e779d4bb46263cba08f96ebbbd1,
        0x8d41a5d4e68b2310f45ed4bd5c20e86716ede8bf52ffd4b6,
        0x24f2f2faaf745b53b892073c69218f7978d44ce10af4e495,
        0xed0e85ed55eb1035c04636cb483a1c75815a8ac23d7a4423,
        0x7313bed9509ab2aea0195cca63b64cf7be7d6a717d4752bd,
        0x9c95c69eb2dab7421777dd5f6b6fe10d4848b01c0b4f2694,
        0xa1acfedd9858cf84ee2a94cef55224b177b555027794e29d,
        0x7493bc9542492c587b800ec95655228948355a18cf0a338c,
        0x728e9c4884a3e0582870fe3221cfaaac30eeff31e2c3ddfe,
        0x4832474cb349cd2d2a7573837a43b89596ba671a64c34dd0,
        0xa7ee11955f4d1f94de43279db145d3d6c3c38ca0f7a034dc,
        0xbb6b43214e5ace70158e32d2abb60a213459d3334942c267,
        0x8696a4178193bc8eaa2b45dd8ab062e6bc7cbedcda05c7b3,
        0x4c62c117328c7751f866b7dad21aebdcc78c83cce7002f48,
        0x71f558622befa07284f7966757950a43a750654daaa680f0,
        0x931d35b49eaa663aea3afb66c5e7299e3a5b8ed73631fa58,
        0xa67eff2cfa21eeed57e41c6d8a34c879a5d85e95e9e711cd,
        0x610b1d3bcf8af12aabf2b5ae016e8609c6f0e5999e91511b,
        0x4f0a60d0efb7cca981cb9fba19cd876890226d0b58fd2f3d,
        0x13ef6a274065eb417f45ece104a6bd77ff873b49bcc23bcd,
        0x8c22961c960fa96f910164e67d3c119a21d04122579114e4,
        0x5a0b0034d18b3b8998416810fc034ae49c66dbc652f022ea,
        0x278f4a766c0864027691e7cb74f7e70a0696fcf428e9a9d8,
        0xc13e3aea321f68130172aaa49e367fe15b255320b9dc57d9,
        0xd077e7aa2dc2f9b3c5c0a13e7e64ba0544952325ab7b55ed,
        0xd2e5b5f9c790da78a0411d1f0e3329699661efcd530406a5,
        0x45cfcdbb51fa388f84619da1767ab20e95e9c749b1465b56,
        0x89d20c8adc991d70549032163bd425951860276d6fc2e3f7,
        0xbfe8fd18c652f6f5725706f98a7f9f42cd3226dd2d6e1986,
        0xf7a44b5affb702e3e51acc67e227a893cc1637d610c60090,
        0xe408c304c2bfc9d0744547fe8c0796c94494154f17ea9ee2,
        0xd9ccd8059a91849c01442c9a0d3b8868d0527976eaaffd,
        0x8f2e0710dd074e6e66b509ce08321a808102383dd1376616,
        0x88cdf5d55ab7bb7969c524efcc486ca14816b885da4ca0de,
        0x31e2d208f44992a3c4747662d550a505418c26b474ee630,
        0x1ff431dbe832e23b022be9959d062cc18ee32a491ce1190f,
        0xffc8d987f2d7e08a4df1b530da14e6c582f8bb944aa38088,
        0x114c5ba05ce25c0be63ff223c848433b450c1603458689d0,
        0x24dd8835e16190feb247230c80bc08d4b4517abab918c465,
        0xdd8fca692bd43607e348081828b4e61dda583f13160eb892,
        0x34177f565c064632f6ec25c3ecbc97ed285a35b7c02aee2b,
        0x8e8fe1c8df0b52ba4b66bd67be096298586eeb0746d643de,
        0xa9846ee84e8ec878461a5025408df26ceba8ebb31d701098,
        0x54d20a0bbff40c6edd0e408eb7f147109b1569d844157ac1,
        0x2e18b80d8fb91df65a30120281d072d2ac820fdd79844a7a,
        0xedbacf9137c3cf3ec24c6b8d7d47a280fe11ab48314f2408,
        0x39a22657e07c5aa07e7933294799ce553ce1ef76a389d748,
        0x927d58bf42385cc5dbce6a4cdadb71883312f42919cba82a,
        0xbd936a862855e115a56456f3cf055b676d0b1c81964e144d,
        0x5f8b3a1fb698d986782c341c48f0678b097f8e372edbad41,
        0xa45118d06e253056690f229bb7c9948c6c2d22324a34f7f6,
        0x9b14db29c35c07479201ff3c91ae9ffb39cc6fd3c459df3d,
        0x110fc53ca5e3ae0afe9bfc7b5e369eeed2e03020120ebd9e,
        0x7cd8a63827e7c12712c2a85cc5d83c162ce45e7ed8c0e7ea,
        0x15bb35714fd92e4385c4ec2b520d8d77ac6a980ee35f3cc7,
        0x350b5d030f1fb9bf3e26882feaf6b7178a507dfa87ac90c9,
        0x389c5ab3d6409b4f93c3c13152e82dfd304739c67654a0b3,
        0x668aacf8a9a0690377936a2e1ebb22adda2da36cb5fa7877,
        0x53ac8f6eaebe967d1afe21503f35aa2e1b23535a0d642782,
        0x976f72228ce2d6c5d54b6b43e6c964d4dbcc3f96344e657d,
        0x27c38933e7e88948445b3930adc21ef630c6d6a31c84bca7,
        0x7064a9ce982e5e12d466d42ecc1063998f368d93768eff03,
        0xe806c9203a61fcf551a66bfb53769f362d6e5ae1ec17415,
        0xd70e90fbaacc020b309a7f14a97adfc9e0ee4512625e392f,
        0x33ca91c7baa77f78b0e335cb543ca874067d6365b80aabb4,
        0x2e699516666428ad2d8ed8840d5d53466693201d53cde44e,
        0x139b5700a543deac6e5cb582b3b5eac30485b8910fdb2d1c,
        0xa7ad1d0c220ecf326f4ca4876ad67ffcd5c50d4413bec5f1,
        0x3a98d9425073063b88e4b8338fccea094c034769bd7e3471,
        0xa9bf900fbf993284f0bb47b6eb55cff900563db2be22de00,
        0x4243a5cc9fe3e958f2c669222768b833136df4d94b736966,
        0xb0e3c828dc1a6765d899c5d42279f73612b4bb4a3ce3590e,
        0xca7c544bc22d4b82065209866998e12c908ae7e99131998d,
        0xe3b19fe4c1e734a2e489cc1c534a45b7a364f248cd65c9b7,
        0x2c0942f1e99c53a7f8b127c5e87627d568ef7555881f6cde,
        0x948763d71214fec19573a71269d7a8047d8269612052a356,
        0x74b1e37bc3afc7704ff04d3499f00775bc6e9ba7dc3fc309,
        0xe1096e5e9cb8a28134629f61aa0ca3d55a0c5b766bccb9f4,
        0xc6f9b8bf340078e178bab5274d662bd81e92e9bf4af95b0e,
        0xfb3323e4c672753b2bb97bdef8ed86c9e0b871973ec6e477,
        0xa8d68befdc20c7f721e6bf49ddfd5a3b8886dfde344052b5,
        0x3753621c41b5044d12798f0073ee7108f81de88956736f7,
        0x985418d248236c04440505f739e9bc0ca1885458d3275390,
        0x584fbfd65fd0aa7c42d38232c40e13e04e2a70ee52332c62,
        0x787cb4f9c13e9621700cf5b9bca3c3143a56bd06c14f8844,
        0xef64af3334a367d65a7b5da08fe7950bcaa9f037a516cd84,
        0x8492beab35aaf7d4def9f40ef1a8ebc99ac864409a44c786,
        0x602f321fe019e436e2724d4963b0a3a3b820e94985f2346d,
        0x9ba6d0653cc58e637f6cfdefa6a208ab159bc1ff47c81c6f,
        0x58305df3fa4cf904ec505697b9af50dcce57a46c2b85a623, 0x15,
        0xa1ce1a663c9ba67be465ce3ded0bf2b0b43d4d50a5b0ea0b,
        0x78e5f9bf84cdd25d53e001cdd28f7b398167c34f654ec3da,
        0x6ebace47a63fb8f0d3597dcf0e37de797516521493c83a67,
        0x63897196cfb849ef87c1c0c39f6d8b0485be2f7a267de490,
        0xf15c076a8754364142f71dfd6387577cc46026b742d0703a,
        0x2b24a0a841075885ab23c190ada7b236b339c460571882ea,
        0x1c793c1655b8c339289be60d5a4634bb9bc6dc65886d9992,
        0xdfa39d911e1929885a8ae2c2cd761351f2d7a75f5da7e4ea,
        0x90c649f9a55ac7b58c9891415d608adf5811b9f8855239,
        0x24fb846f4de97c0f1afeb11cdb4c3210aaa72000be949a97,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hsslive1_valid() {
    let mut a = hsslive1_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x134ba5957e113d99c912243f9f0cea9b9d674ba4c456608d16ebbf10a766688, 'owner mismatch',
    );
    check(
        "HssShake24",
        k + 0,
        0x4e4233def6593a54c99a873330f542181820fd384018607e8b7fbbf728d7ca9 + 0,
        s,
        1,
    );
}
fn hsslive2_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x1ae2edf2816c045bc407c7d940cf901f,
        0x2343caf18e4cebdb0ee7fbde5ab263d8415196086655fe8e, 0x1, 0x0, 0xe,
        0xb4a14c834ac3c55755979ec005debc701b3e554f3958c3d4,
        0x70341b771be863ebf7dd5edec42abab80f365df0f67ff88a,
        0x8c0b0bde43c5fac4f370c62f875aa8a74c0d3eb9d8161b0f,
        0xec752f3be7bb1792a3f0e33e6a8f5efef9f30938ec52d1aa,
        0xa5651f225649ff59007dcce3467690f176dac2d943a9ac9,
        0x8749054e46763b93f9260a06c1fd21fc75b26fcc0728bba5,
        0x54c8139c412f1f02f5b2ac3f8cf96cc147ff1af61c95804d,
        0x9137319691b59f62e4a991cd9c2ca642fcd486a84ce8d91f,
        0x171ef68e172f27bed6c69f145bbb03ebd3752e1446e799b0,
        0x8d22dff7bf1d214de0f2e756e4ec0435531029c6033bd5bf,
        0x8ab3202ddc0eec6ec6d2dd65d8cb9a0ad9d38c124d0a9d13,
        0x912a4de3b5d6d71c07c888db185c5af81a7af322d8849590,
        0xb04a304e0efabaeef986fc2581fa183f9b7aba6f8b32d35e,
        0x3e883af478301dde04103f67808b63fc6b25620a8ce69fd0,
        0x660323c117be73229f4b26f2b86a03340341ca056f6f30a0,
        0xf255bb325bfb165cfef1d42c7028ef5100d598c1eb0be20b,
        0xf35c16da03a7bedb437f62379d985cad787f73a4fc61b79d,
        0xb14d2431e0925e1e901c6931ca0c4b163bfacbf15493462a,
        0xe45c416aa7540db4334cf84182972e7153aeaa61814a2a7a,
        0x800d153bed10f222d1c39dec0b06f59a5a2d0ef9de52ac,
        0xa49b696b8b9c01a354ee83f0cdde01ac1b54c20e437cd62b,
        0x3a666d1603265c2c804acd7e44469c5a751143fef742009,
        0x8db184636298de00788a36b1606b3bf52c65bc751356b9fd,
        0x4ce9ba7d72be00fdea1fc163c419aa43cbc57e958fd02c31,
        0xc51bde8abbc89e903867bdc915fe4440cabe6a7f8213e30c,
        0x6f3af6040e69e6aac819a09031c2cf9512903e083f7ef47a,
        0x12e1d8c123fd1cf18bd22814441848e875988cfd47e84d2e,
        0xbee0036e592667d89d8c65faac4ad9edd7633e67973d1ea1,
        0xae2aca5a114f67a24f5ad33e53714336c1dd2aab6d7ab98,
        0xa04075257379393e67d35f6410bdbb57d480bcbe23d50e7f,
        0x37701813877d43aec07cf9cf474bf9db846ca4cc45023dd9,
        0x6fe59f1de00ca52bbc0a3e9948d142b4ad5dbf61ddf7f51,
        0xf57d372aea84a8a41d6bfac7990d43b525ec28fabe22b94f,
        0x32d2ee21f15ec95c5d376a58fdba76b4eb205c71b5898be6,
        0xd191ae4208d33502a4b527a7beeb2fed8b234a67a170f28c,
        0xfb01638cc6daf33a072854a4ae58ad0b7583a7c0af046d43,
        0xc5d3254045cca1a8baf072f4321a7bcffd50b878f89d318f,
        0x9d5174a9f0cd2bc359438d92ff5220b7e43cf99bd368380a,
        0x77e315d5cbe5b6165f42760e09fdd5406755829b9719793c,
        0xdd4109b2830b645d5d56fefe4e621492a7702961b078f0c2,
        0x449b213399dcdffc52e42921047a0cd8ea1fd95174be6f8d,
        0x47a4d36a081460f4db76f63bf910d756a8657e1391f5e266,
        0x93f9fb0d5444fadfbde2f27c9c15783ed76f895cfe068b8a,
        0x110e200537e9f24a3a11dd4ea664a636b644a378b50f6d1c,
        0x9245318416cdc9a83154716076cc1fb177c22b1d38faa84e,
        0xd5b2fcfa5cb2ccefd23de63a5b2b22d461b6588e8e522dd9,
        0xfc264d7aa98374ebebe7230fc1b1e455cc5a3db9feec96a0,
        0xbabd8896c409e5aa8c3ef066d30751a8994557a67ab1d012,
        0xd81f92284701505364aac86e4b1217a06eb76e366e81a12b,
        0x4156393d15ef304baa08e40532007ec7227f54152ecb12f3,
        0x15f5049ee9561d1f9ce1c54d1733c74418f800d46dbbc243,
        0x29009bd096d64ae7166ab018e4e00f2d92dd7397ef7fd78b,
        0xd7a514c6a5436e91d85a454aea412c711272022aaa0bf2f1,
        0xc3d1caa814e4ef477b3940b536ae2ef129e6eeb8af68f898,
        0xde6cafb57d1693b638a6406bf535c935b245d71704a508ed,
        0xa9a2672ff36ead036a9717af96577b9d3aec90727843147a,
        0xdbd33b73f659a97069d4677ecec671a76dba1ee454081bc5,
        0x78167d2884a83b39535c43d9e94a61a7fb58cc5eea6b4149,
        0x234ba58288cfeee4d372a4f64a6b209a6dfb71a4ce233ee7,
        0xa0465902c75371e3ccf106d87bf9bd4117b8adb81149dc85,
        0x885bb8cce921ac9acb7134cfb045156f1e0fa7613243ebae,
        0x71eb1f693b355383184128af640c2f524687809519ab768c,
        0xad2e94b01a586ec604879ee2bd41381dc360004c5daf934f,
        0x1e1b05e73f24a180e38881933c3fc04cf53cbd4b6982a2c1,
        0xf21add3376fb399b375716a1cf46a56791eac6d492d53877,
        0xc953abd16a42665e8af1f4562db3292cb7019e72d10bf269,
        0x813cfa66f6880e164fdec014195181bab603be812b60d459,
        0x4be87cb3925732cc671d2a2d7f6b4377fd0518624d5a3b1,
        0xe75b5fc601d0d5aeae5d539d47f78f619027840435b800c2,
        0x43d1dd45edb2941f7219774442d21ffb38e205482d66ca4a,
        0x3098ca1983d73a16f326af4880b0cfec8f49145a4b90e62,
        0xddbda8e6518957466ae4fa429fdfc29f515e31b78d67be5b,
        0x74bf442976b4caa4ceae6e9e22d58fcdd7a1d735a914bb94,
        0x15cee1588598e22b141991dfda62439a5fc2d21883184534,
        0x75b79156bbcba0b21e725156dc6b891caf54eb70ce03f08e,
        0x3c7ea9fef5ee0c3d0677dbaaecde79da0cd953eb04ecf07d,
        0xd49520a0d5a9a5cf88b354485e704e15df91e2feed83844b,
        0xa1134a34df1fa6fbd58b466788a15a78b1ed25fcc5d24225,
        0xcbafb2de2cc4ad243114a4e349e25042ecca5f34fdbbffad,
        0x1451645a89a5f9e9e55920449fa5d773eb44dce2aa20c144,
        0x440a89a5a89d7789e7c3ba9750ffa0d48a4fbbc0625ad7d2,
        0x7bd20fdccc19275bde866125b584658ea6c1f69ebd6db131,
        0x8e81d90fb659b00beec874afa72453f3880327311321707f,
        0x972bb49989ad526e3dc513a801259d9b70b1ef3809bb58a,
        0xe58d83f5314b558614211060d88ceeddc6b944b11bb0d312,
        0x8670f404d31f8a82e8b228e68e2da439d81ae9b592ba1d42,
        0x7d81ccdace056c85d929481171093c7cfcc9b39258a150a0,
        0xfe95a138783bd498514892622773a94fb8053848aeb711bf,
        0x228821d50b25e962317ea47426451677881e62cc78a960dc,
        0x84fefb007808dd2da54545e72eda28572bfe9479be5498fb,
        0x236e96927064adc452350d6b75d48a950249101a51b8731d,
        0xf75b7452c299151b269ec79441a355d34684a5f77b222426,
        0x70c187b0cf78eee6be9ce3b98ff59c59896c31cbb29d8795,
        0xae5996fee5cb02f8f0daf3aee9cc0a39a3fd5f8ae29f377d,
        0xd0e30a21cf349afb4afae802f98a761119eb4354adf03f6f,
        0xe9b6f1063b94ed9bbddb3362c04d2a003c775f6380465f1f,
        0xe01364ab4b3b51ae28f3d85821a9b1fc935dca268bdb6bb9,
        0x5c72a6332873b3172cd6b86a800632aa7128a7ca105dfdac,
        0xb3b7c4dc36d40ebc131f3e2df8fa97284638307f9ecd260a,
        0xabf69a5f16df6cf155b9d6c6f91f21cf521f81fc91775a46,
        0x48a01630461be08d7cf0dab49658c6dcbd488afa76b635ed,
        0xb0f7f7fa606bb5688e870a42705afaff79a5a1a2856e8d7e, 0x14,
        0xe90b692acac748b37f6e5bbc7edee74de4cd7b804aae8168,
        0xbd2b9a29684baf4463e105c0590d9c40817449a4b7c6c268,
        0x15937341b6d6a362f5a026a7429f3bf5a94ca22343124330,
        0x62324f26ec1d80a93202d43cceaf6ab7dc34f346c27a46e,
        0x6127406db80516d57761272e70621ec8be6078316dbf5ce9, 0x15, 0xe,
        0x8ee0eef95a3041caacc232a3c9faff0, 0xdd3a8c1ca3f02e679955cfeb58364895e193e938f956b1f8, 0x2,
        0xe, 0x79800cb241b335dc8748b23fb96327b2861078ab333c4c61,
        0xd87d60668c83982bee5d4902fc2617ac104845b2c5357bc3,
        0x9a8c30ce827fbd536a423f8f4001c29ef19fe9183d2b1b4a,
        0xe520303e31d94573cc81c1e29b728dd503f36c8bc9ec2a7e,
        0xa570c32eccc852eaed3124ef95941b0e71023e2ed98a6326,
        0x7f02595b77a0e2cc17287aeaca7712a2df2d105bb8cb99a6,
        0xbe3e06e5384bcd828c554c5bc64f54f94046bc465ebabcdc,
        0xbca11eb688394d8867d63beef65963cfbbe550aca11dd650,
        0x5dd01f9e7254452d4c6a68f1da5e3294a3ee828d2532761b,
        0x6dae5f196f55a44f530cd147805af226d7c623cbef715dd3,
        0xce03453c2e38cf91e065478da4254167bc1957ff013f2127,
        0xee7846dbf86656bd8645e1585f8d85becb1195e621fb9df4,
        0xf12899edec5bf761dd7b5acd299fca28ca8898904f0c6595,
        0x6b009d06fa4407975dcbcecf524016babddfbfb3cf148a6,
        0xd3e4e7413303e1634a42d8c385127496ef840cef95466197,
        0x718f1b17c969d85ff2b648ce1bfd8fb450b1b38ef8f5f860,
        0x38d3e4ee6c7da96e18bdcfd148013a63cc96536525cb643d,
        0xa6732f7448a74877bfd5498b38c795d9dbc7813259039a17,
        0x4d6ac62d8e2f72721742a1f4bb935014337d329d5f2aecb9,
        0xc7f684c7950b47bc219afe8e14b36d729fac6ecc5412c041,
        0x6b720da5e7ab96424f28b1730acf84ac082de7187e2360c2,
        0xc3b1ac2755098954a6d52be2fc168994c3cdd16ee178916e,
        0x239c7ceeebb7fb52a07ad1050bb718b232602c3ac6c3cb6d,
        0xa8c310c4028ca6e8e0d79ef2e65e67d72a7e5df027fc4d6,
        0x560531deea307d9d1091da78d533037e98ea54799ff05309,
        0x43259d140739b80ba7102ca654f948b4313b690e203f0aa,
        0x7751a24b86cf28353d423bc3980451da70ec947a3613c722,
        0x4bd69029050ce7353fee54c60534ab7dd06ea4d5d14955ab,
        0x382517e3233793d64bc5fb70942690de8bdb1e0ee7a7760d,
        0x480f18e4f183863d79751707d068676cbbd7e377359974ed,
        0xe1438a1fad6dbc88c20701d2fdba1599f5387ddad7e0a2d3,
        0x4cda73513e67fe5e956f476c73817385e8dc1495d4669b25,
        0x897855ff35ea7bc50abfdde6f92438f4a090638621349513,
        0x1f451642f7deb1bb9d5b427e1ad6c7253521c9db71d9288d,
        0x265f378dac6c5b18110e032a8979360b913df3e51aa4ab58,
        0x3f72f7f4f3ae9aa18a6e80d0ca788dd3c135bc596205584b,
        0x9c7921f25f193baeae0bb371427410782ff97102a674c10c,
        0xf32e87ffd5ef50f0162b47a3d642c955b4cc9650abfc98a4,
        0x3ed0a420d3eacea3ded4a51aa0de1c28627f63ecfa4cdb3b,
        0xbe057a65ad2d7f38868a197c14abddc3531fade5cc7e0a50,
        0x8040cd461567eb311434668c07aeefd48049392bf6bb89e2,
        0x39a769ccf1ba8a6ed1ffb79fe45f768a31f483c4aef7e9a2,
        0xbf559cd87ad1bca70fdccebfcd714a1d9f0097b42ae3c649,
        0xaeb1c8810972365d7dd4eb16c38a1f629ff973951646dd9c,
        0xb9e761ff0c3ca8372df8f6d1c168abfa907e072f7bf92036,
        0xec1d1ea981f06df236ca9c4b0c833d0c8501047ff820e881,
        0xc45423c9d3e1e40e47d13c9ec659219587292f9e91c7bc12,
        0x3dc6e406fb8c06a117ae871f03a4361a8a8b9813d58cf64d,
        0x73d8b8766e0d446421db827b0b65047fc9ba0aa621ca87e,
        0x35221b1f6299a048ed5a283ac1751c0eebe3ea6f9884c3a9,
        0x33ac2e387f41c958a165ee2c6e826184ebe67eaa9135ab4a,
        0x4100a71f4bfe9878c47b2a34b0382cb5cbc38de5d646a2e1,
        0xba192935385e3ee744208013b849caa73bab0fc87e8e5945,
        0x5ed36ce5515ff52a2fc51ba5de657c4f80d0f1d0d3b57770,
        0x2675b1c419d384fcc46785a2cc30e2220dcf8b86f0a8d47e,
        0x9e9411092836f1cc00d611a91c33187cc718f13b8f4ef2e3,
        0x81065916d1c8453b7ffa16aa21f3372598be56f26fa1d203,
        0x13ee2efd98298069f757463da372cc168c04621330db5831,
        0x543befddfe164032e0ada33f7aec01eee47300d28f86044f,
        0x86ea44fb3961468a87102f111790d5c886a29d376c169420,
        0xb9a126309c0b5a3753e40f67e0a20cfc52a04c78bf39efd0,
        0xd177c7bd746242eda71b0bab2fa84ea29370d00e3451558b,
        0x7e3ee4f58161e8a559d675c9f8ca2b6c81842fa5744110c9,
        0xbf0c2f327361f34e6bcba39ce48a7b5da8ec19663ec91f9f,
        0x90f27da585f8b6b3a218166a0655267e241e3ed7fb1d46a2,
        0x10e75283a6d0dd14a72321edae2370c217202ea8e80bfb00,
        0x99d003317e65bfee30ba3e66c7560175ce0cb6c6d2db8030,
        0x63144f38798310db57ff9ba928ddc6d87c11fb894a06fa71,
        0xf717499e7f2d925615b60191ef042c804913153f20cdc45e,
        0xdc2a5c6cd8d07f3d81f2e3b7863d2e627e469900f1b2c8f2,
        0xe66d628ab6f78f7acb1aed52362822dfd09751bb818403f2,
        0xd30f59f32529c1aec1794743bc4e62ff31c680204112eef6,
        0xf497177edd80654e9e3c41a51e350102f404bd9f0e578790,
        0xb8d3c0fc85bfe6af13ea296418547b6af21d57e2f340c219,
        0x4841c6bea9bd6a2410b45eadbeaef33a6a64e420b93536ac,
        0xec4f9275199eea8d3836be862c314e0688dfbc6e4337acb3,
        0x2a24fb8aaabf4ec09ad4efead4434f11628887270d07ae8b,
        0x6109b69b12640ebba51f9432925bb08efab990f59ca32473,
        0x5084fb10cf861cd03941bb8d490b22a3773b96fb8390944b,
        0x40eb73fe4d990b17dedc7489cabca2ce37b71a9a66de56bd,
        0xc60586b369960eeb3366dc9ad285a3a799795bbc44026294,
        0xb4b0c0c3cf2f960da7c8ba78468814835453bb97c273f279,
        0x86e9f11a61c923c6c57a948d2c1e4c22ee57bc49b621b897,
        0x8f61315c2936a0f66caf36f3237f900ab764b9946ceb10bd,
        0x59ff6cdaa4ac860bd654a1d9feee58bb9fc5f59ed9522b31,
        0x866570e43186a8d69a1badf7f436f145a7f4b013d6a078f7,
        0x8e907f8f4a7d90fb701ac53ec42e706e19685af7c036077a,
        0x75f8e14f4fb932492ec1841371dcfeb095dfaaa8efa80251,
        0x6c63e1f70bbf984ce52d53eeee5a89566c8010a465451e36,
        0x831ed4c349c39f25929bb6ee4a23b8a0a959bed03ed134c2,
        0x5e373e5902b5b3c547707dfc53457843fa40fdb5c22f7d87,
        0xa236fd91aff75a04b3bb76cd64fc3e1567b01ed9269be74b,
        0xe066aed8f9212387c61b39ec942e50db0d03129c8518b415,
        0x838a127bcae2aa7afd3a2735e9f8a93008eaea541681d3b2,
        0xfc28028f3f71997783a71047e25eb440c9119e1598f4af,
        0xce9f4c86ec9d6350b98bf1905919f8613c5b29e749905c03,
        0xf1716f7b96231192e40616efd0aafa5d990d15e11ce7a272,
        0x4b93957bb89f1eb5d58932fd0267a4bbadbd4177ea4f5788,
        0x461b3b02f32012dd72623059f23ebea7e41a097bc05203a0,
        0x825b95824fc56a63ded1af728329f7caf50a8451bb62af20,
        0x9f5e551e617ce91c2a1884d005510dd1ba456e87c054a508,
        0x27dde0e94ef9241e40168373dc890ce50962eaccb9e888b9, 0x15,
        0x697fa0383cb1aeb86602adac4dcde79b3d63a1f2970ce012,
        0xc2f1f7b57804137c0a34472b297c2ea120412d7eb8f571fb,
        0x6ebace47a63fb8f0d3597dcf0e37de797516521493c83a67,
        0x63897196cfb849ef87c1c0c39f6d8b0485be2f7a267de490,
        0xf15c076a8754364142f71dfd6387577cc46026b742d0703a,
        0x2b24a0a841075885ab23c190ada7b236b339c460571882ea,
        0x1c793c1655b8c339289be60d5a4634bb9bc6dc65886d9992,
        0xdfa39d911e1929885a8ae2c2cd761351f2d7a75f5da7e4ea,
        0x90c649f9a55ac7b58c9891415d608adf5811b9f8855239,
        0x24fb846f4de97c0f1afeb11cdb4c3210aaa72000be949a97,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hsslive2_valid() {
    let mut a = hsslive2_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    assert(
        k == 0x134ba5957e113d99c912243f9f0cea9b9d674ba4c456608d16ebbf10a766688, 'owner mismatch',
    );
    check(
        "HssShake24",
        k + 0,
        0x7201107157c4bac82977a63520a4a637119ccf40cbc3c4220906ad0b88a328a + 0,
        s,
        1,
    );
}
fn hssroll4_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x216ca3adb7e7f51d6f0e87e3894b5a8f,
        0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5880, 0x1, 0x0, 0xe,
        0x70bd62ab03ff13fd6a9ce0f5d143eaf3cb95208ec4211192,
        0x3e3a8410a38b63066d7cc0a5605106415bbe76967f9ce9ce,
        0xea4fbc5b242ef4fd304a97afa53cec96675af49c5f998927,
        0x5cf0e0f5453a8aca7cdac0a7a1af8cb15c333a0198536c93,
        0x5f3d46c1a79255fdeefa094e519716b077496f674b57cb48,
        0x29b93769b83007f031c24d350ec750d46848ce1e448cc467,
        0x1bb5771bf0e4c1d992bb1ba14124ad27214f9f19d61c5a5b,
        0x8c96ff778a368cf8e46588f4fce44ccbefcdcf231bf8a8c,
        0x32786c4f9f49a3acfc910099f5e987a3f97112bc0fe6645e,
        0x6fa4ac9ea5d2ce5d02b07bcfb3a648cf6595546c5de42d35,
        0xa6457dfe830d1bbd21980baf57735fcb5271a8a838a6cbe2,
        0x7462cb3be29a5c873692041ffc7814c65acd6bdf71693bd7,
        0x5557d90bc90aea686fb4b1376c9a534b4b573308f40d1c6e,
        0xa02f3ad1e294cac379610185c0f47469e9ef5b0c38dbc0a1,
        0x80954773368e399157cda34f1f7fdcd6bec77fff53212149,
        0x4772578822758dccc2b9152454991652b547a834d2895f08,
        0xc481933ae7384b0477c9004c19c07cab3653582c7b9f6569,
        0x588dda2b5df4c5c4f44ad250feda07618ea1e12dcf9fe495,
        0x8584c6e92d464558d8433c51c530f1910e20271fdaf4f68,
        0xdb78903194748380d18330a1477b562db37b0a8bb34c440b,
        0x8fbce9a1011f2c7ea741139ac673ae63ebf6a412a5ccf4d5,
        0x51f758a1be31f9530a0626226947545a55b24c5fd10b5e64,
        0xd25667d4be47685840de6dc3e27ae7ae3ba74b7aa1c49871,
        0xa8bef597e8eb622555fe8f4d70d884e5b465477f37e6c3eb,
        0x346395d51537112e04a48bda0cf398ef0a6760e4b12dcec0,
        0xc0a1a1ef6e5708694e47b3bcdaa9538441ed277f98d2c190,
        0x9a10e9322212554bb4f5051131d8e78066e9f9a637ce2dfb,
        0x3ef9ec5b68309ca19028d4a7ad28223e5c27e57eb334a1d1,
        0x24232cdbf34fe32a6fc89ccc4582b0504a6d7309e9a0d1a7,
        0x4ed87ffc07b7eab3780f0036878b680a47997291668970e4,
        0x44bd53c8a98bced3a3a100554ec62335cfd284fa4b5ed2e1,
        0x3e05d2885a74b5a639bd3e3e019ce46887be0ac6899e1eda,
        0x66cd7363dff8523865edcce245edf284b69afbe2cc8f4ed7,
        0x798429070d5e9191045d1216c0b313d21241cdb5552c7807,
        0xd5ac200108b5a7465892bec7c99623ed981afdfa184932fb,
        0x27be9aa4708d1f53bca6609cc11fada03012755bba7dd181,
        0xdcdd1d51b70ced66b51ff4686a8e20a653f6089e57fb86f9,
        0xa03a340e982d75ed0ef7f0234617864f6018a16d4ef430b7,
        0x6e0ba5771bd7004765fcda441ce7da5c2fd76f7456d9c268,
        0xc6ce43c2dcd9f9585b5783dc4c1c3997e0d26e4d1d09cb5b,
        0xa302f638bb933a97464c6d3f335371d40423b78c96c4aa89,
        0xa7406022af38319c5f10acb7e7dddc6b53ddc7681bb13705,
        0x9188e84dc886119e8eeb8fb61af6df4406d4298ada6ac280,
        0x16904f07fda8b2978dca1818633aa8174a288de38b1c7022,
        0x3d53b0e511408113ef7728e4df09084bc6b1924875c6b058,
        0x3c0e750cdf3c898d4e35f84773c2a3ec084f7dc6b8f020b6,
        0x314b4871d88e0503d76c1ca40a7ff4c5baa4acbe53200142,
        0x9dd6bf24fca758f54f98f00416131fdb8b64f80d421bca04,
        0xcecb5c6d12ef43adb721c3f15b47363e1c60855c8ddfce36,
        0x4dfac85abbdb42a774d018695776be00daa3cadcb79c724e,
        0x57a3a14979d640f04da283ac72909ed917ff9e8c7343bee5,
        0xade3ddfbeaa08b506128dc6bd5322a0ca1b2ad602bc481f1,
        0x76f8f24987afc094b4b44c269c89d44ab731e58d4082279a,
        0x1e779e6018e08ccc3dd8e1fc1ef98c63c273fdeb662d04eb,
        0x3b43cc787c0b952f8f04232e8cdcaa5e6aef2e6971b35dda,
        0x5f481922cbe3bcdacd4768a621dc13850690678753908be0,
        0xbee768c4bb9bdd1349ef53ecbfcd1a67bc0aa33760123276,
        0x2023ca840c20199bab9b5896a7131401f759cf1e66ddda43,
        0xe382e4a3ca7916ddfed5492972adfc63dde63c163228074a,
        0x4e55f100390b34a0c97f19e3871680ae709772411aa1ffc4,
        0x895b5d661b22a832a3ecedbeba069566dc2d4d266d580b0c,
        0x752b2e756286340f5405a960df7910b6264982d3a7a599dd,
        0x57f30e2f40fe130452a81fc6161afd89e75ab2247efdf78f,
        0xbd19c763d46a17f7102596fbc594c062ca8d986628418430,
        0xcfeca12822c05748544a3c56dea46d9287e7ee08032203af,
        0xa535abf18dc03552f7433765c2e27c6f78f217080b76a092,
        0x8211e1dfaee7f44364cec8780f34d72815c51b4e4e577cf,
        0xb8350e737cd8ab9f64f1dd6786b87261038169ae25cccce0,
        0x57f2dc86af206b21a4414013690ab60b2e663960ae168c49,
        0xf171302cb96bbcd3995dde006e261535b7feb4af47a8636a,
        0x8a7524a152e044fda89e73d2d235dfae3d31288a59cdfa7a,
        0xc0097915aa247307ab15b561ab497ed7104e76336f12d22f,
        0xdd3a41d086fea49b51ae0ed0d823f5879911eb00723caf21,
        0x51a25c00e58a923b131fdf56b00f7af08e42b0fb3cd57ade,
        0x3cbba3837e1acacaeafe5a26d8bf3114b71bd436064c45c0,
        0xe0ef0add3fef1d285ea470a662640a948700b36ba64dd0e9,
        0x3e2c47ab3080fa99666f8fa154e966efb306f2ed15365fb6,
        0xcc2b979d90d3a441c8018174adf9d26d552624019b56dd65,
        0x584760fe790ca1d342e0644ef9b5c56348aa4d1e71016ccf,
        0xb9922e08cb30203749e3382c10ba1de6473c20dc53906ec6,
        0xdd52d44aee5ddee3c26e589589316b7b1b47390f305e219a,
        0x5a7a4b42d17e0d6ec61d41d5a6d4b08b745827287f764476,
        0xfca9d51e0ea33d6c14d6049d702c5d416af09160534a99c1,
        0x95ead6129721900455f3d025fc2e13d250ddaba45603d8ce,
        0x11dcb63868e736250f4f72bf5e07e6903a6ac7c73e94bf9a,
        0x315eb9bbdd27b228ac747c1242729e63d4aff1d50b1f3fb1,
        0xd3bbe940a53aa6cd10624308b20c55b5a932644ca9dcb1fb,
        0xc7bcf14c64b385402f0aac2c70f75190be48e6837a510fda,
        0xe7dea1dd521aee486b9a5745411eb746f6ef194e2d29b7a7,
        0xf9b7539619d66fea9d632377bdc43a0b457dd4fb0b3d2128,
        0xc88d8bd67fbeb01ba83e54943d14e38bdfda05e0133bfa6a,
        0xdc8a7305ac591b4d9aa8f419409223d878c90925c16cd3de,
        0x2fcbd88147e37c2a2cb7021f6b8f2465c8600f901339a670,
        0x8c5d46c80815d4e16e831dbc885c7dbcbaeb56bf3caa9b7c,
        0x5ada20a316021adb32f88070d39bb6dd7b516dcde63d4dc2,
        0x6b348a3d11bc0dd74e70d5ff730b9cda0459de9b16ae7fa7,
        0x15fceba41256d1839b2f5ced0971124670dd6272ffc51cdb,
        0xe478bc669b58ac744ddadb30c1f10db2c1382f7c4d6cf4f6,
        0x269447a8ca608742792f01579fc49dce630e72d7eb8fa927,
        0xb38b177474914d391f41aaa2ea419331ca1500eee6ed7a18,
        0x34e05720ec6eaa6a1808d3d86b1e9d55a6fd365d7b08d422,
        0xa562d95eb0e622e2046f396877bedae1006dac63446f0b85, 0x14,
        0xcc1cbc6eb7606f6c0f1e36441c92ec131b0812f9f0ace126,
        0xbfdf6a766b08dd11c992daffd863f39c6548344a2ceadf3a,
        0xc01a85bd227a3ed788c90e6f8e77324c0b8c6076a3c37779,
        0xee14183b150a4cd255530b6af55d5771fe2ee76be9e342d3,
        0x2558bc91c807c4b07669eb4b0286f58f655ffe78440ccc8b, 0x15, 0xe,
        0x8ab00ab6b2c5e7510329bafbfaf4323, 0x1eb6b7d71812982824bffd12a9190de739c09294aa274cc0,
        0x3ff, 0xe, 0xca9867da80b779ed801935fec82f9b5d01767c9d3e55a39d,
        0xd681c63ba9f6cdf805fae8f913debf2085a8c0e501799b19,
        0x85c6efa3a15752aba571e3c60f7fa84a507a081d5a749210,
        0xa6aa7a61fc63aa46daa15ae4c8cbbc58155fb9cf33c61a93,
        0xd82525e053943a6901dc76b514b7011cd2baffe2a55262aa,
        0xbd2ace57b29568bf29182fd2c179fd337f535fac5400e8f3,
        0x38b7b276f6b74752fe7519677ec33912f18919e63351669f,
        0x3181d9f9574bdd56b1fd05a42fcc2b030d306fd99270fa5c,
        0x933b00d8e5116fc902789d946433a3d02e567d697ceab2bd,
        0x3299ed8ab2545c0d3302cec6042bd5c3a4b949ecc3c6fe60,
        0x493958d4758bbd15a7d7f92412f9b9aa5f46258855d7933a,
        0x235c0f2658b8f5fb91850a92510773d74988cd2824eb7ab4,
        0xd92e1ee42370936887be594cabe8a5c9697112c9b105afc0,
        0x795106c664b0eb50b149229bc71edfe9518fbdfe7b925dea,
        0xb56505a73cea1826def39d04cc7cb3063c65f0e20437d509,
        0x5de13cb20da01599b9a92d08dc5f115600626d9ecb1c328d,
        0xd3ec835eed0d17827b5d7830ed170b7d578210448c8ac853,
        0x6eb73a26996d77b214e22d97b8b05ec19ef96612325b2e5a,
        0x6993f58fef9075ddbd706fbeec5dffc834081bd6a829f8e1,
        0xf91aec31cc67cc9c15744191743b34ad0adb37752c6dfb44,
        0x9d95bd68662227a5cb71d1f1331a6bfbf5fa15e516a73441,
        0x729c86a126546df067930b8f9f2b81636bcbe67baf1448a3,
        0x1bb41b245b9aabda9976b4e92c9ef7766a771a50c70e6dc5,
        0x4b716a0f47951a862637c7115058ec809958f32ab78a3a4a,
        0x5928f70ef107a744c457106118c4c229ce0aeea857a6736f,
        0x5e066dbf0ae76e0749b6a94d845056650021149b07e738df,
        0x14bd2bc54daf9f93d53bf8ea79b26b486f23f679f4f58310,
        0xd87f3fa16c373272d1d0cf71d646fe993636085b01031d0f,
        0x8841598c8a6d7b531dfcf16e5ce360b2c655d8ed17656732,
        0x4451927b89db382f6adc9f7bbf44963a3ced6efb59396505,
        0xfb55ef203739b7bbea715d41d1027e2c690be080b5b8d9b9,
        0x737cc389eba0e9924ec378bc55cecb6d52d672c8dfa267bf,
        0x46190f90d35c0c739e76dec28072c9bd9657da1f7e581195,
        0x278b68882c721f525a8390b28941480b2879334cf3329ba7,
        0x93a336845897f02e4dcac5b9245cfc15556bbc202a0152dc,
        0x1d7ee11abfb202629ad949666c125ce0a2106e289dcbb62a,
        0x65d66592fc3257bfddb9bfea541dbc087841f6811463ccbc,
        0xb8dca40081f80d6db56834da6830fa32f8d6e9b4a7f9e1ee,
        0x76a168036e7540a85b1368785171544893affb027e0c948d,
        0xddb489d262c407eee4d2e58fd7934b9aa2b582690110a9c6,
        0x9908940bc878cec55d2915006d3b83c3b90344e09f8909d7,
        0xb289bea035ec7488b163b754552ecc081210932062e86cee,
        0xaa399b115546e2af2b5885b1d33a49956008aafd89f76e72,
        0x389541e9f33a12a2a9cb12c64742fbcb67440e4efe4bc5a6,
        0xa9602f7bf17834601b3f0c9d46049a0b25a504d07113af3d,
        0xdf1c6bd086e1740db2b8aeca570bf0871c101b3937719e72,
        0x15bf7dd911a3cbddc0da334bbe2d3d00574b4f90a3ca5af1,
        0x52bc60a61254aa450a2ce34b590e2ae8fcb5b7b434a05e8d,
        0xfe459eb68fcf7c61d109b04e933fd74c801dd9753bd0a08a,
        0xf3242558b782a91fe45295d75d88f061deccb262edf78888,
        0x1fcb232ad7a2289e6303e66042b1044b84f87d1529cfab2,
        0x7ab9d523e194fb1d83448ca59b106308d8c0bd3870b94c2a,
        0xdb0288c25514dc3d75b016e601c20b7fc74c3dc1f4e43b9b,
        0xbc98ec36b210f90b65bcfb8169dbde51ff4a43129d2d9975,
        0x953b3bfdc1b65694472d81ab9ad9f96bc559267953e636b4,
        0x3b9a6a86524e982565fca0f1c4454249ced32f608545ae5d,
        0x17c04930bd757d960ed87f1aa3291dd6dc94e7359276f274,
        0x5cd0c4a80f93e88954dd95aed15cd11401a175ab9f6f7704,
        0xa9b1e3c529e41db27b4573fc665ec63a56c8df023f8e18c1,
        0x68d4dfa383dedf6e83ac130530b1977a5ee6f5cf497a3bee,
        0x7d36ed5ec40863e1b02a0694bf1aeba0e201ac12c383b5ba,
        0x1d7b8055e69a16fc022d7c2c29d182487a09ea7196ac45b4,
        0xf5aef7fbb044ace6ffa3b82410fa25d4d1c94bcba9e7b994,
        0xbb9b24b9e7ca9793cd5f1bc2aaf8780b97bbe8a20377afd5,
        0xd7cdc95abca84c3040cda07e51d53de5c639bb5977a7959e,
        0xd22ebb5904bea97b2b4204e9c20c32400bd873e91eef307a,
        0x18fe00a33d9da679b094cf0727ab601a9edf4b9b7cfe5b0a,
        0xb3c9b87935b9f4adc1b59345a49a60d29a554deb484b1582,
        0x974adc93482c502ac2160a8c8b99b0f5a291990afe2241cc,
        0xcc8df3de9c779be9b23b9a245868e7e1eda8076b0327a35,
        0x6cd89e22e8f23896f63fd08f108be22be656c4cd53f5267a,
        0xccef4a971663d03529b854f19998f009916ae642baab5503,
        0xf938dd5f8ab8d9a6f4730e2e59d436d20e9a25628d465377,
        0x89073511925f2ef37dbe406a868c53b7dd86c3e27c65739d,
        0xa3b8698a47e5cbf2aed60eee21af3de7a08b2666bf7f0910,
        0x4934fcdfba8e715cb1183be072bb462ae3fa4a52f3a3cc62,
        0xb56e3c6f45aba72f123844733e80524806b967e219e6de16,
        0x8457c1e39ecd93efd3f3a52ef15e42c4fac0f67c99e1d9aa,
        0xd5a47a8ee2e54f39dbe656974e72c252ecb32b5ba9e0ca2c,
        0xecfcaad09ec7df468146594de085135b279de534583ff143,
        0xcad9242448fc4f34d7809786c98a587ab3109dfadbb9d5e,
        0x810ec33185350a1ac868e9c23e709554dc29081855a66dc7,
        0x30bbbe35833c7d2a9b78a70db5ba78340347bed45d776eb,
        0xda23930413fe644aeb95a5dfa91ccea15b078ad49236f065,
        0xc9c34a085551dd224f204e0700f269d10f870b8d155efa05,
        0xe8961b08e333af5ec35972192a83ec6251877c09d9bf0041,
        0xbbb977c83f859ded8b349532da3693ddfa4c9d01f6cf584a,
        0x3d6ced2a619033105efcce20549f27316e6261a1100341c6,
        0x7e647848fe4f0b3ed11b8429af4404b79a8a63b4b5871d8b,
        0x6cfb52c1cdb721b62fb46b55364a6ca4d43473513c0b29e9,
        0xa021bb5b455411a4ae5d38ef08b0ae3fa3156607dad7a671,
        0x66d2207b36954490e1c5280ab3a06c8ccd9fd56d1b5d177d,
        0x14cb72cf2f9f2fac7044c6545f4fd1880865f34de4a18fb0,
        0x6c2e3168b7933527475c9b1d0aca7ab30bcf6cabd7dfafba,
        0xab042c51bf58275742c34e02475d5f304753033da2dccc1b,
        0x222f6bce71c4489b9c5377609526b89d91d03f31e481f324,
        0x3092c14eaa14b3c0c15a5d63dd64cbcdba47d7dbc1fe01e0,
        0x1b1f92e9a362bcc6a2c7ed50d2c386c055a21d554f435a70,
        0x74db6831ad33aaa538ea6c0f3a479f8320f63bece6557f35,
        0xaae27ddb81af7047b1981dd71b1b82d14b36d2a59adea807,
        0x9b121612ab678676302de01779389d0aaadbeb095cc8667a,
        0xf04040fbb074bd4e0e63c05111d85a024d04e563e706c30e, 0x15,
        0xcb71eac46b28004f7b800bcf07a61ee0a9eca69862370fdf,
        0xfbe558955967a501dd7eaa60249d9139fd3b5a44701f28ae,
        0x9a3c2586721c1526b6c1b4cbf59c7f7be108a59a7bbe841c,
        0xade286dc15f9809cc8e8e6e70b6e46d9fc84e645e3f549a6,
        0xaca558c19e3497ceb10fc17cce0e6af2f491ad715be6e056,
        0xdd7e69d9143c0aa3906a0d46ba74415fefae360aa3233835,
        0x59de5c607029f1ef7bbdfaf6d1b7bbe25169ba50752d7b8d,
        0x6af3ecadecfc254adfe2c52b312e254f8e1b3529cfa6d9c3,
        0xf8f0945a98eaa3c146d5f79a9345019a79e40aa6bf8d935e,
        0x77e2380f80f81e823a76a26980ca30ce4634093c31efe8db,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hssroll4_valid() {
    let mut a = hssroll4_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check("HssShake24", k + 0, 0x4 + 0, s, 1);
}
fn hssroll5_base() -> Array<felt252> {
    array![
        0x2, 0x14, 0xe, 0x216ca3adb7e7f51d6f0e87e3894b5a8f,
        0xbda11b9e9cdcba4617639b2e821b15f7b7dc27c0a0da5880, 0x1, 0x1, 0xe,
        0x3df4a59d9e7dfb6afdd71d1db7983634caa44639f0233f6,
        0xc6245143c1f784548df8d4d3c559d9f7b4a5ff61f37b7ed0,
        0x767d59088fceda315072218d3361479aabbe0c0adb26bdab,
        0xeb27303ce5b0b56df1bc1c281cc6773c53a148ae3ef25a2b,
        0xc8363817391a7ddb3b6ea48cddac7ce10a5647b2c7072a,
        0x5a9d0deabe941f3571e9d7754e7756391fb26071dcd99757,
        0x276283af05b1c1cf06103f38edbb3424968e9055537c29fb,
        0x5a94dcbc13d3d70528295d4777d0bd1814c56b0960edfe24,
        0x2ca3ca55d8629a190e427b2cca32069faa91cbe7546b2556,
        0xc55658d726d953dfd0d60442bb6471d5c53d520778001989,
        0x163a8a24601ac461888b07436161ba018390db30f6d7cc4c,
        0x21157dcf768f1e23c4858ea5638f37a4e5b50525d52247e1,
        0x57be082adff85f376aa1001082db1335c31a36bb23d3413d,
        0x18df913b851c26d4ce55c1bfcfb6cfa81d6236ef860452da,
        0x64b3ab8b1d70a3e5b2f78d9ada3accde0eba24f029c6ab43,
        0xcbab50dd6a484cf81282ad50e2ccc759004433b0e9b41ad4,
        0xf4dc079d50bb6e188842ba2efa4bccadcfe51db1325b3bab,
        0xd0e5ce96dd2aae757e37f530995bdb302e741c8949455e70,
        0xa38513dad99042d6415922540a9ab1b94da2ef57902466fb,
        0x7827c626cecefb7679b2e8ff6927a6b7e7846e4966b0998d,
        0x41f4c046030828c14c3223435fa251285135189a0ab48f94,
        0xec797d987c7d3e37077b7d2e14f442b4c43d42e8d27dedae,
        0xcfbf229771424339ebb5b1c0cac7762ce54cd4ebf6cdcc6e,
        0x468f85a4d0b98e8522dadd0d604e4672d711f25c1810ef5c,
        0x43186fc4509a9ecec1c25975cdc5a618bae29571d4188509,
        0xb2834c3d7c338a6917482c036a2176bf05c643f4a025c740,
        0xe555195bdfc9eb5e3de9f4cc5d4d4a2453a5485fc6a21d90,
        0xf1a1535b30fd53137759b068dc3e4178b2f0106425cde095,
        0x5fec6941b4d297d120251b4ee3092b714212f0995d4b9f61,
        0x2ec7a9d68d56f3fb098782c2e5f6597650d78aef6086a8c1,
        0x149e7a097a4d77469a7b3fee49243448054f6731623e3915,
        0x97ab9efbc4dd17f8b53369f38d769c07ea435d8f178b2f7d,
        0xc9a59362909411c1b628098385b31e3581458eaf6ba518eb,
        0x6f1c89ecfc44b637df428ccb30f61f7cfd7369b9dc181d13,
        0xf6570ca76c0e347f01bf52254b8285c59f63da54245a63f3,
        0x594609bccae833d123fd353ddede19ac2b894b29b9cf5fef,
        0xb2c88688c623db5797096d2edd5e2e29fc7e9b03abfb6b0e,
        0x8b3de1a2961dc49e151acad30096151c87c19cc99c0e4d03,
        0xa33d7428f18d994224ee5a65c82bccda1ee6644dd02bc1df,
        0x4a14f938fd0b64d087d6978f0ed8754a4763d69439a596a8,
        0x997941b7bcb60b27783454bfe3f601a82d89a75d731fc68c,
        0x4c3039a9a5cd7b68366cdf3fe672d3c80ad9f8ffc9840251,
        0xfec92f321c3def54ed716b7fd2c3bfb98feba96d028f5d19,
        0x5a39693ba8a12e84f60c39404675c69b81c10d0b92c128e1,
        0x32af989e5144f4fa611bcc569177d3f8418bc71da7ddd919,
        0xf983c494ce24450ac5bb51d6584fe8e4693748a7896dd7c2,
        0xacb074bdd202116e268e01f3a60b4c3a1d36217feb1b6d0c,
        0xe730e3951069d41c49715dcf3cc352fe920e7615d03d1aa2,
        0x75a3104412a19fca9a639e4f773672c8d88119dd6f7ce40b,
        0xe17ba3c36d784618f56449d6d60e55778754c7c4401001f1,
        0x94d3df5b8bdc837eda1d7812927f7ae2c4cc095e83ffe9e6,
        0x4627993e6dd26d5e814b06036adb22d7a277137a8a97d10c,
        0xebace310fe8f6de756d6e1e277ba396b67ac1bb258bb35d3,
        0xcafd89a05dba3f9d574f197a5ebbc43869756ce518c2daaa,
        0xeed4be407fa642337d6dd7d01385ad7fdcaa6e09c0df6d66,
        0x49574c39d830e97dc342b0ed7d3380d1a9360c4bbba7601f,
        0x9711465d9642fb2b6ee9b020eb1451be5168fc3ed97c752e,
        0x992917a9b5900d2ae9f4d0ca0ca7f8a89eabc12619ffbce2,
        0xd880758a045133224ad78d3a1f9b6384fad385747193086,
        0x5d097d480ec783ff0868cb1fe9496a8136ffeab22a2680c2,
        0xece200c6f76693678bad9dad3de02b63ffe1d9b53f108342,
        0x133dfbe1af4fbe29ace8264973088579a4ffe2a65b0dcf65,
        0xaede0dd169ad86839713ff62a2c834ff1a7964204afd6dc5,
        0x3903080f601a8ff3fa159c70037c31ca80c2d119c48b7508,
        0x7f52accd325ebb039437710c9e65209b8388e5bb88a55059,
        0xf616e5b394376480b0e65a080b572b4863c6c89d8586579b,
        0x427deaf97042caeac7e4d8d12dcf1bc36d52ec07a6ffe69b,
        0xbea47b952b9bb8dae9395a838b9fb051cbaa207cd382ace9,
        0x466539b2547efef091bfe7c4dbd3b31519ab117cb24c73a4,
        0x4c7472b6646c2c784fc0a13c64472b5a2430cfd6d9e39092,
        0x355a0a05be8111cdb5520bba20e639f3e2b1d44f11c20014,
        0xfac07fd7cb28f8594d98980319256d1a535e3b76727b5ac,
        0x3b69ea21c09d11846561668c0b1b51de453c647a7c594a1a,
        0x34a3722995adb9e1cdb6eca8e850126ac42fba6cd6012818,
        0xe017579fcbc4891fa3a966d3d08dcc42c54df07333c4001f,
        0x67f37bf86ddb1adc3d59fc92d74d53291671069c2f24e179,
        0xf47be054450624353394740f900252a72965b42ba9be5a7b,
        0xe659d4494d7f7c3c060a73305bb35e07110d6ce5e6d375b4,
        0xa05138208263a5cf4e060b04aaafcdfae7683b69d3e4df5d,
        0xef639126a626fb5df92273d4194ca90bbef1c9b6c6c5622a,
        0x6d0fd9eabee8a39099a0e48f88d7908ac82dcbbc7aa7fbf8,
        0xe58a146000044d2add2f3c8f0fcbe305df3c98b14431bc9c,
        0x4d464850ff603924b8a470d896dd24a1a5546f8afcd1cded,
        0xfed8c0a154e5a52537e04655a9a05b0d0a5ad254b8abbe19,
        0xae5f86bacd532360d943a4b2313814fc4f246e3c4d558cbb,
        0x6c6ec5947638b75686e7e7e1054b122e628bdb86b12c80e8,
        0x9398dcce5ea6880e4cfd3ba02f3333ed836a58323003fa04,
        0x55b9564857e36e44f1cb01ef31cadec9a11519a3921d5398,
        0xdf11c3fde692bb2f30246db05d5f6c9a7080c14d942b0b3a,
        0x96ee0d2e5b86a9d5929d9bb5647f25529aec78b35da2b125,
        0xc6547812f87c79fb66494fa3f95757637b1ae1c920adfcb4,
        0x2bb9d06bd956420fcc82ad54dd11612c4336489994ce937c,
        0xf24f83827a154c059f897cd088fb09fa880d1873fd8b054c,
        0xe9d2ed9730129c6d507a6db3c00696835806249e1f60cb3f,
        0xb27218e3e65bb23d9fd61a07bc9cee8bd117f3620f980ed1,
        0x3f680d092ab6f8fe32ec4f684523eb92c3ded54d8de109bc,
        0xc5ddcc6e0cdcdcbba8229fb2896afcb173360ffd9abc1d0f,
        0xb51f004f23ff82020b8f269baf53e768ab83ab99bbfecbd3,
        0x916cc89a5b6b4a645da2af55e36807dfcbfab5f1f6716641,
        0x83e5a70ff5b4189a32364371786928b5d81bddde821883,
        0x211edef9c7a93575a96e4c30d2e949c9c21f0d942f4e03d,
        0xf44d45739f43f999789e3ffc799ce422e367b6e192d9986d, 0x14,
        0x2aa6c673f33650257734fce279f8867aff5d3eabccef2f94,
        0xbfdf6a766b08dd11c992daffd863f39c6548344a2ceadf3a,
        0xc01a85bd227a3ed788c90e6f8e77324c0b8c6076a3c37779,
        0xee14183b150a4cd255530b6af55d5771fe2ee76be9e342d3,
        0x2558bc91c807c4b07669eb4b0286f58f655ffe78440ccc8b, 0x15, 0xe,
        0x6efe11631208c7c8b8e27014050af12a, 0x83012d22c33b95d278d61c87e4f21baaf5b08c0b8f6c0e2d, 0x0,
        0xe, 0xe29e5ba1ddcb57fcecaeeb0cdaee8b07042c266746d9e2cb,
        0xe1028a91c3aea286d2d8c01b8bb1969d44c3dd32bcdeb13d,
        0x16b0abc62de10640c1d1e3cacdd9c1f5c92ab289c8de2dce,
        0x1786ca44b4583db63c2f2f2bdf1f464859d82663e26477d8,
        0x512ba78b247e3bc58de07fd7597712fb970cf774e3347c7a,
        0x8ca01591f246eb53ec4e6d1b9348646ca5d5e78cd9b49ded,
        0xb7a7dba43545264405404282a5fa01cf0eea2b62d55e1872,
        0xf4fea77974c862853f68350f101a46cb2219c9afd585586b,
        0x7901b8827cdd1240d927a7ffbcf78d12a62294eae5d31c97,
        0xf382262b124c39166cd1e51f5e87966f82f8df1e0b765898,
        0xa932112e77273c884a3a90fc6af3db0f157bcb83f29e3125,
        0x758b6388e09e9174313254b077b8250bc1330516d3672ff,
        0xa5bec290753dc2039b4313a952760b1e6e8d8993071ee55,
        0x273b4e91898f25a7c40f9e5402701e695431b49c82c0cbe5,
        0xea68114b044b179f27622701e31804a098ebce67937f26b5,
        0xf1f11e481b2099d78595045ed5dddf010807f772d2c4f952,
        0x9278c040665affd15c70e92a818fee623613681824cd9b2b,
        0x67bdd1cc9a4176285a701328c14b23d8ef0a5faf6de085ed,
        0xe3c5877ea45fe80a9da442a2b31bc53fb2da52c5f36dd04c,
        0x451f2e66b327628689405253206dd395266b1facc40f78c,
        0x16c622007edd05ef414277778d292ccef489b4f69b19a905,
        0xdb4a078b8dbf42dbce00a22fa8ad864ee23d3f3ab54ca10c,
        0x2b74f3a962d5eecb518012e73ae74a5877d4a2a23f7c110e,
        0xe72c318681f127d057ed8425bfff961db0e13ed7f65cf641,
        0xec5c68996ac33e6a1ba083b4207e2c342d6dc585bb6ec10d,
        0xbb6cc2134c4af89ce3292c5ef35f770a4217cbd36c4f4bf4,
        0xf9410d1daedc5403267648cd97c81896921bbe0453cfe8dd,
        0xba14331967d269e4b3a485cd8a86a09e98c932eaefb5770,
        0xdc8169801eb6d48905228d6ecdec94cb8c61c1d0d34b05e5,
        0x15e14e639901521c71043528385fa5308fcbc3ae72e6cf91,
        0x9cc40fe1a511348fd9648066e4f7eb235c7881a72f551f3b,
        0x22b9d778f39dccff2abd2d6eece504d46003c07d1bca71a9,
        0xdd5e45d8f8ebab74ec212e59135285cd95357ae2956d1538,
        0xd2268e141a08c4ded876c8d5dbd5b38dd0221896ec1dbe90,
        0x4e89cccb77193af639acde7f0fc79de9456899fd300b00d1,
        0xf60fc235855f99097c98d9a7115664fb60af31646fc0452a,
        0x2a85a0d1cdd28162bcce94816f7a110cbf985235a93cf90f,
        0xf02bbae828db3c019af4d60d6115045f2319b0b3a3522de2,
        0x57a0a882d43c552086ae80d0fccc0465127880a0ea816f61,
        0x85a42ae2a9f229178e38f78c09c08771056fbbc196f7080a,
        0x3982a319bb16bcf228bee813172385335e613c9617341b78,
        0x87a3223bd99e8aa21515b4ab12805c0ed0ce5fbfbcd8eedb,
        0x46c8bf3b4860530d3a0e0ac58a2cc943a4a3ff3e0ed6328b,
        0xf6f705639815a43c87879f5f2198f671c62c5c5e8f00c4f2,
        0x54a138ca79c0310ae4720da0daa7064813546072ea1bc85c,
        0xbfa33a5b5cf18f24bedf0dac6875fbfefecdf9841c798ae4,
        0x23ad1395f2d40d2cb752a84fcfe33e2dbd51492f6dbe432a,
        0x741bcf90ee1bd761cd3ccf3980aba29bd1ef0d014cd23dda,
        0xec1830ce21d70d1bea8bafcbf84190a2fab0fef3bd637481,
        0xc01c48a191f21b17e64a8fb9089398d5155676fcfbddd103,
        0xbec5385c4d7154ffc761565d18add9204d4d67aaf150ebc2,
        0xedeeaa65292670e4adedabcd82d3daba92840d49ce40bbe2,
        0x4688a1b756944aa1bb634a97d8d7ebea8e8e9e728f78e777,
        0x5a96e69b9e258760405f014f52af2d2ee7aceea816bdf1b0,
        0xbd1feb93e4f0500556c055b8e2d8a39bb5c2beb0b7f58cf2,
        0x7ce6160520b9bd8f79a116edbfe46cea05aa082e189fa4e3,
        0xdfcf20a247e70f2667fd97302f7cfa57456bbd9e669e05d9,
        0xc96d616c3d342de9797c15b01008c5778df9481247d6bd70,
        0x2a9a25abe3d9a5f4b56a1f787a745d94e60e7fa5d87dbb25,
        0x7e7d0bb18a12e9ab4e0490c98b90e69ba75d8994eff0b622,
        0xdca98470a30a472209f49a856b045ce6a189acec2d22c9e1,
        0xb02a1fd2464bcdf094463d1240574014b899693662f53837,
        0xdd4ea78768fec0d1bb0f74499e20f34e35d535007112507a,
        0x5fd1c42dd9a2ce7b7a04ede1197fec1db3b8d67168464e4b,
        0xf6f35efc7f8d6228cda14ee379dd90666193b0307e6edd3a,
        0xc633ca045b8c639f28e6591c01b8f5e58f35f2575f417c9f,
        0xdd314d09db27ace5c2ccf895e46aa855fd0da27fb9111088,
        0xac1c41b4544768b58e00285a16abc80e0e4c399f6229fb37,
        0xe9dd69f68d82af66815b17d9b9ccf62d301245be68ef2954,
        0xc41e46ceb1641efd2975930593a91dac44d28cad2213debb,
        0xd3fbdb5cedeba0c193c8c3ce42eacba7c474596171538fc7,
        0xc3f1f8abbe32f6433612476c1e5b9a3262deb04ec015e4,
        0x6ceabb7879a59c4f97df6b2fad1e0c7601fe4a7d9a0372ca,
        0x39d61c23af0619ca4296f802d3635666ea8008ae39d1a9e5,
        0x1378916ea68b3f567ed55d874d9e33ca03be18f69a6a82a0,
        0x9361697d671abf4d4d684e05923e7d295f1502acb4051606,
        0x418f16174315c75d797fee915b278d38cf88ab079befb24e,
        0xfb7304ce864b9cac5652e92e9e89d0e906e3327e1378c4de,
        0x45fb1bc6a82f859cab4efb3d31bd726b19d8d84184bfc9b7,
        0xfc1e77c29e1aa8166e2f14107ec47aa108835bd704c8bdb8,
        0x70e6294a4cc06b0c6db66eb4fc8c649e26ab62ea2b79856e,
        0x1a255fc67f54ec736ddcaa2da5414882bcefc3d16f0c2ec9,
        0x675b050869b4cf8936e21dadfc7b086a732aabd2e5f59242,
        0x9715e32fe4b7a4d980ea6e585ec4e2def3cad4f3b625926b,
        0xfb0c8fff1a8270070df6e4d0de922baca1460ecc14258d97,
        0x4fffbafc097af32d21c25e70a6f1ddecfd60d5ad2574e9b1,
        0x670c76b3a28c30c2e0fb067c8de55d6b3b71d2c153e587f0,
        0x5cba68b56ce4a0d7991d0c276077be97d856b90ef90cddd8,
        0x153234398c6fc0078e24042f891ec6165e073fd4421f5a8c,
        0xcb942a223ed202e11f705c177d0a4e75a0f81a55a1fa9d6b,
        0x3b28b769c929bca7f5bccb882a30eea6d879c9413388d566,
        0xbf991294fdacbcc7ec623aa5c8942a2f70b89b9c4f9fe2cd,
        0x47c220c5344c4066f9401f7b6d8999d113710cb21b1e7c9f,
        0x1195eda71553ca8c481c9cde8a46304170c260022bab457e,
        0x81ada3a6ef7a99a857b71185ec066a2a8ab08c6667c70c2b,
        0xeb1405c120c47340b2ffcbedf3072437458b4d2c306f90df,
        0xe49c46a4b8879978a95243de3ffbab3a12db219d260a9f2,
        0xafe9a8312bdc4a56d67e0e65009621cfe1fc60362c83a74f,
        0x3766b1916dc253cb460d893f6f6c99ca4a448118067ef6a9,
        0xf12c2bc41282cc05991c0d05ea14a8c8be0277a44a84c004,
        0x1d6d06abdfcdf159bf277d33ee4bd10342d58f1f39315ef4,
        0xef5fc512dfa4339f4081216221308e62b0ec17a6396b524b, 0x15,
        0x117e490995473f9e37c1e0e654963e280c65f8e91ba81b2e,
        0xaf64c405ee0ce588ce0bc11bf4280dfdfe42264a4084a2ef,
        0x8a18fb0d1542c0241c5b914b4595034ba8b2e9e556830a70,
        0xe25db2a94aca0d72338eb34feebfa3d951144ee895df18b,
        0x7a90b6eb965a2b54254cd5119ba8c1869163982787e99136,
        0x9405b010eeb4add322a6574b505e14957bf15872d0dd3a78,
        0xf4d5188f61ae35069c55d6e79be6ebeb9004a12c9b296ee6,
        0xab1ee507730a0d03c6e8951005e713e1811c78ec2fb4bcd8,
        0x9364e6cdd21ef67ac596f7e47876bf6b9913bb7f131216d3,
        0x42602fac77921febfead45e50e33e1f13b32a0ec29585964,
    ]
}
#[test]
#[available_gas(l2_gas: 100000000000)]
fn hssroll5_valid() {
    let mut a = hssroll5_base();
    let s = a.span();
    let k = poseidon_hash_span(s.slice(0, 5));
    check("HssShake24", k + 0, 0x5 + 0, s, 1);
}
