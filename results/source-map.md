# From a measured row to its Cairo source

Choose the campaign and scheme ID to replay all three signatures. The account column identifies the policy and wire format; the verifier column identifies the cryptographic implementation. The fixtures also record both exact class hashes.

| Campaign | Scheme ID | Candidate | Argent account source | Verifier source |
|---|---|---|---|---|
| dec08 | argent | Argent Stark ECDSA | [stark](../contracts/accounts-and-lattice/argent/stark/) | Account implementation |
| dec08 | leaf | Leaf WOTS+ Poseidon | [hash](../contracts/accounts-and-lattice/argent/hash/) | [leaf-wots-poseidon](../contracts/hash/leaf-wots-poseidon/) |
| dec08 | cxk | leanXMSS Keccak | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lean-xmss-compact](../contracts/hash/lean-xmss-compact/) |
| dec08 | cxb | leanXMSS BLAKE2s | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lean-xmss-compact](../contracts/hash/lean-xmss-compact/) |
| dec08 | xp | leanXMSS Poseidon | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lean-xmss-alternate](../contracts/hash/lean-xmss-alternate/) |
| dec08 | xs | leanXMSS SHAKE256 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lean-xmss-alternate](../contracts/hash/lean-xmss-alternate/) |
| dec08 | x3 | leanXMSS SHA3-256 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lean-xmss-alternate](../contracts/hash/lean-xmss-alternate/) |
| dec08 | spkcompact | leanSPHINCS Keccak | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [lean-sphincs-compact8](../contracts/hash/lean-sphincs-compact8/) |
| dec08 | spbcompact | leanSPHINCS BLAKE2s | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [lean-sphincs-compact8](../contracts/hash/lean-sphincs-compact8/) |
| dec08 | sp | leanSPHINCS Poseidon | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [lean-sphincs-alternate](../contracts/hash/lean-sphincs-alternate/) |
| dec08 | ss | leanSPHINCS SHAKE256 | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [lean-sphincs-alternate](../contracts/hash/lean-sphincs-alternate/) |
| dec08 | pluscb | SPHINCS+C BLAKE2s | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [sphincs-c-blake](../contracts/hash/sphincs-c-blake/) |
| dec08 | pluscp | SPHINCS+C Poseidon | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [sphincs-c-poseidon](../contracts/hash/sphincs-c-poseidon/) |
| dec08 | shake32 | LMS SHAKE M32 W2 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-shake](../contracts/hash/lms-shake/) |
| dec08 | sh32c | LMS SHAKE M32 W2 packed | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-shake-compact](../contracts/hash/lms-shake-compact/) |
| dec08 | shake24 | LMS SHAKE M24 W2 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-shake](../contracts/hash/lms-shake/) |
| dec08 | sh24c | LMS SHAKE M24 W2 packed | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-shake-compact](../contracts/hash/lms-shake-compact/) |
| dec08 | hss24 | HSS SHAKE M24 W2 H5 + H10 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [hss-shake](../contracts/hash/hss-shake/) |
| dec08 | blms2 | LMS BLAKE2s M32 W2 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-blake-w2](../contracts/hash/lms-blake-w2/) |
| dec08 | blms | LMS BLAKE2s M32 W4 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-blake-w4](../contracts/hash/lms-blake-w4/) |
| dec08 | blms8 | LMS BLAKE2s M32 W8 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lms-blake-w8](../contracts/hash/lms-blake-w8/) |
| dec08 | falcon-stored | Falcon-512 SHAKE stored public key | [falcon-stored](../contracts/accounts-and-lattice/argent/falcon-stored/) | [verifier](../contracts/accounts-and-lattice/falcon/falcon-stored/verifier/) |
| dec08 | falcon | Falcon-512 SHAKE inline key | [falcon-inline](../contracts/accounts-and-lattice/argent/falcon-inline/) | [verifier](../contracts/accounts-and-lattice/falcon/falcon/verifier/) |
| dec08 | ml44 | ML-DSA-44 cached | [ml44](../contracts/accounts-and-lattice/argent/ml44/) | [44-library](../contracts/accounts-and-lattice/ml-dsa/44-library/) |
| dec08 | alpha | SPHINCS-alpha SHAKE-128s | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [sphincs-c-published](../contracts/hash/sphincs-c-published/) |
| dec08 | caps | CAPSS F64 Anemoi default | [hash](../contracts/accounts-and-lattice/argent/hash/) | [capss-default](../contracts/hash/capss-default/) |
| dec08 | mayo2 | MAYO-2 single-key class | [hash](../contracts/accounts-and-lattice/argent/hash/) | [lab](../contracts/accounts-and-lattice/diversity/lab/) |
| dec08 | plusc | SPHINCS+C SHAKE-128f | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [sphincs-c-published](../contracts/hash/sphincs-c-published/) |
| dec08 | pluscs | SPHINCS+C SHAKE-128s | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [sphincs-c-published](../contracts/hash/sphincs-c-published/) |
| dec08 | lms | LMS SHA-256 M32 H10 W8 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [xmss-lms-sha256-h10](../contracts/hash/xmss-lms-sha256-h10/) |
| dec08 | slh128 | SLH-DSA-SHAKE-128s | [hash](../contracts/accounts-and-lattice/argent/hash/) | [slh-dsa-shake-128s](../contracts/hash/slh-dsa-shake-128s/) |
| dec08 | xmss | XMSS SHA2 H10 | [hash](../contracts/accounts-and-lattice/argent/hash/) | [xmss-lms-sha256-h10](../contracts/hash/xmss-lms-sha256-h10/) |
| dec09 | argent | Argent Stark ECDSA | [stark](../contracts/accounts-and-lattice/argent/stark/) | Account implementation |
| dec09 | falcon-stored | Falcon-512 SHAKE stored public key | [falcon-stored](../contracts/accounts-and-lattice/argent/falcon-stored/) | [verifier](../contracts/accounts-and-lattice/falcon/falcon-stored/verifier/) |
| dec09 | sp | leanSPHINCS Poseidon | [hash-fast](../contracts/accounts-and-lattice/argent/hash-fast/) | [lean-sphincs-alternate](../contracts/hash/lean-sphincs-alternate/) |
| dec09 | slhb | StarkWare SPHINCS+ BLAKE2s-128s | [hash](../contracts/accounts-and-lattice/argent/hash/) | [s2morrow-blake](../contracts/hash/s2morrow-blake/) |
| dec09 | slh128 | SLH-DSA-SHAKE-128s | [hash](../contracts/accounts-and-lattice/argent/hash/) | [slh-dsa-shake-128s](../contracts/hash/slh-dsa-shake-128s/) |
