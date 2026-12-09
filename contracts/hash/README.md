# Hash-based Cairo verification experiments

Start with `class-map.json`. It maps the run date and short scheme ID to its Cairo project and compiled contract name, deployed class hashes, and SHA-256 digests of the exact Sierra and CASM JSON files. All 30 hash-based scheme/run combinations from the December 8 final matrix and December 9 follow-up, including rejected invokes and the repeated controls, match both archived artifacts byte-for-byte after clean recompilation. That is 28 distinct measured verifier classes. The additional 13 distinct verifier classes from earlier Dec 8 experiments are mapped in `earlier-class-map.json` and were also reproduced byte-for-byte. Standalone components are identified separately below.

## Build and verify

Use Scarb **2.18.0** and Starknet Foundry **0.59.0** with a supported Universal Sierra Compiler. Run from a writable copy. The initial build resolves public Scarb registry dependencies. The projects have independent manifests and locks. Building each one from its directory retains the original package and module names.

```sh
python3 rebuild.py s2morrow-blake lean-sphincs-alternate slh-dsa-shake-128s
(cd s2morrow-blake && snforge test --max-n-steps 150000000)
```

The second command checks an independently generated valid signature and eight invalid cases. It passed from a clean copy of this handoff. The `valid` test includes harness costs. Use the package-level transaction replay for the published **account** gas and raw validation steps. `python3 rebuild.py` processes all 29 source configurations and checks every measured artifact digest. The CAPSS PIOP component is a test-only library and uses `snforge test`. Its three component vectors passed. For other projects that contain a `tests/` directory, run Foundry there. Some expensive full-signature rejections need the high test-step limit recorded in the respective manifest or a larger explicit limit.

## Locate the code

| Source directories | Purpose |
|---|---|
| `s2morrow-blake` | Dec 9 StarkWare SPHINCS+ 128s BLAKE2s profile. The caller checks the return value, binds the owner’s key commitment, decodes the transaction hash, and streams the signature into the verifier. The original aggregate-decoding caller is retained in `original/wrapper.cairo`. `vendor/` includes the upstream hash, address, FORS, WOTS and hypertree code and its license. |
| `slh-dsa-shake-128s`, `slh/` | Standard stateless SHAKE-128s account library and patched public verifier dependency. Three live submissions exceeded admission in each run. The complete signature validated under a higher local replay limit. |
| `lean-sphincs-compact8`, `lean-sphincs-alternate` | Dec 8 Keccak/BLAKE2s and Poseidon/SHAKE256 stateless verifiers respectively. The Dec 9 Poseidon control uses the latter. Original, final, wide3/5/7 and compact2 directories retain earlier optimization stages. |
| `lean-xmss-compact`, `lean-xmss-alternate` | Dec 8 stateful Keccak/BLAKE2s and Poseidon/SHAKE256/SHA3-256. The original encoding is also included. |
| `leaf-wots-poseidon`, `xmss-lms-sha256-h10` | Stateful Leaf WOTS+ with owner index enforcement, RFC 8391 XMSS SHA2 H10 and RFC 8554 LMS SHA-256 H10. The last two exceeded admission. |
| `lms-shake*`, `hss-shake`, `lms-blake-w*` | RFC 9858 M32/M24 W2 with two encodings, two-level HSS, and experimental BLAKE2s M32 W2/W4/W8. |
| `sphincs-c-published`, `sphincs-c-blake`, `sphincs-c-poseidon` | Published +C SHAKE-128f/128s and α SHAKE-128s, and two custom +C 128f hash replacements. None of these five is standard SLH-DSA. |
| `limited-shake` | Earlier implementation of the limited-use SHAKE-128-24 draft profile from the initial NIST SP 800-230 draft. |
| `capss-default`, `capss-anemoi`, `capss-pcs`, `capss-piop` | Full SmallWood F64 Anemoi default-profile CAPSS proof-of-knowledge signature verification and constituent research kernels. Only the default complete signature has a full-account gas result. |

Several verifiers use the historical entry-point name `verify_falcon`. The selected library class controls the algorithm. A new signing key must be paired with the matching account owner commitment and signature-envelope adapter. The signer operates off-chain. No benchmark source has been independently audited or authorized for production.

## Public fixtures and optional signing

For an exact repeat, use the supplied signed inputs. Changing a nonce, chain ID, sender or fee bounds changes the signed transaction hash. Each compliant fresh transfer needs a new signature over that hash. Most projects have an off-chain `sign.py` supporting `<scheme> keygen <disposable-key-path>` and `<scheme> sign <disposable-key-path> <tx-hash>`. These produce JSON arrays of felt words. Specific argument names are visible in each signer. Fresh key material must be generated locally. Stateful signers advance their leaf state across attempts, including rejected transactions.

* **StarkWare BLAKE2s** ships with an independent Python signer and public known-answer input in `s2morrow-blake/signer`. The signer uses the Python standard library. It generates complete FORS and hypertree paths. Its secret-key derivation is an experiment-specific choice.
* **Standard SHAKE-128s** uses a build of OpenSSL with SLH-DSA support. The benchmark used OpenSSL 3.6.3. **Lean** signers use py-lean-pq 0.22.0 for upstream controls, with PyCryptodome and poseidon-py 0.2.0 as applicable. **Leaf** uses the pinned TypeScript source under `leaf-wots-poseidon/leaf/signer`. Run `npm ci --ignore-scripts` and `npm run build` there with Node >=22.12. **Limited SHAKE** requires compiling the included tree helper with OpenSSL development headers, e.g. `cc -O3 -pthread tree.c -lcrypto -o tree`.
* **SPHINCS+C and α** use external native reference signers. Run `sh signer-sources.sh` from this directory in a disposable copy on a little-endian host with Git, a C compiler, curl and unzip. For the Poseidon substitution the Python signer also needs poseidon-py 0.2.0.
* **CAPSS** includes the public C driver and final link recipe in `capss-default/signer-reference`. Compile the reference repository with its F64 Anemoi default profile, place the driver and link script at its root, execute the link command there and copy `sign-public` to `capss-default/signer-reference/`. The existing public Cairo vectors require no C build. A fresh-key CAPSS native toolchain build is outside the verified handoff checks.

## Provenance

* StarkWare BLAKE2s SPHINCS+ uses `blake_hash,sparse_addr` at s2morrow commit `831bb518b06df614462e8883e1e2c5d627ec437e`. The BLAKE instantiation and sparse four-byte-aligned addresses differ from FIPS 205. [Upstream source](https://github.com/starkware-bitcoin/s2morrow/tree/831bb518b06df614462e8883e1e2c5d627ec437e/packages/sphincs-plus)
* Standard SLH-DSA uses a vendored subset of the public challenge workspace at commit `7ab3ce3d3a68894fbcc95a1496671651ecdf93ca` plus the retained public optimization patch. The online bundle SHA-256 is `1870b68b098dc63539d2ada9cc933aa3fd22c90511185bad0caa569a1c9fa17e`. The patch SHA-256 is `ab750f956032178188745b2431e3903ace76d22fa9177659e6ee5f973a8897be`. Both public downloads were rechecked while preparing this package. The smaller local workspace contains only the two dependencies required by the adapter. [Challenge bundle](https://postquantum.provably.fast/slhdsa/baseline.bundle) · [Optimization patch](https://postquantum.provably.fast/api/participation/slhdsa/jobs/sj_45dbb29413c6412eb8f8f341ff977c36/patch)
* LeanXMSS and leanSPHINCS use the Keccak-format implementations for interoperability and separate custom hash substitutions for research. Poseidon, SHAKE, SHA3 and BLAKE substitutions must be evaluated individually. [leanVM reference](https://github.com/leanEthereum/leanVM/tree/ca09ce81eb76dde37b5dbd1ddff0e8d75db8d8bf/crates/lean_xmss) · [py-lean-pq 0.22.0](https://pypi.org/project/py-lean-pq/0.22.0/)
* Leaf preserves the original WOTS+ Poseidon verifier. The benchmark adapter accounts for ownership, message binding and state. [Leaf source](https://github.com/Everleafapp/leaf-account-starknet/tree/06de4617d3e9c7ec418c7888013e10ba2bda3427)
* Standard stateful parameter references are [RFC 8391](https://www.rfc-editor.org/rfc/rfc8391), [RFC 8554](https://www.rfc-editor.org/rfc/rfc8554) and [RFC 9858](https://www.rfc-editor.org/rfc/rfc9858). The limited-use experiment followed the [initial draft](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-230.ipd.pdf).
* Additional research references include the [SPHINCS+C source](https://github.com/eyalr0/sphincsplusc/tree/f36a76b208f872aa498ae1e542047276bd7139ec), [SPHINCS-α submission](https://csrc.nist.gov/projects/pqc-dig-sig/round-1-additional-signatures) and [SmallWood F64 Anemoi reference](https://github.com/CryptoExperts/smallwood/tree/6d0a80157fc91396ca18191757897fa548c86d8f). Third-party license texts available with the vendored code are included beside the corresponding modules.
