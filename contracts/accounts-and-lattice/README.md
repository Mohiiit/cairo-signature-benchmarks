# Cairo accounts and lattice verifiers

These are source snapshots of the benchmark contracts, with compiler manifests and the public dependencies needed to build them. The six Argent directories contain the complete account source for that variant. Account modifications were made for these December 2026 experiments. They have not undergone an independent security audit. The original Argent contracts retain their upstream GPL license. Each OpenZeppelin-based source tree includes its original license.

## Source map

| Directory | What it verifies and how it was used |
|---|---|
| `argent/stark` | Unchanged Argent v0.5.0 Stark ECDSA owner. The build omits a test-only dependency. |
| `argent/hash`, `argent/hash-fast` | The ordinary hash-owner account binds a public-key commitment and verifier class. The optimized version validates the repeated key, signed transaction hash and payload length and forwards the signature span into a library call. The common selector `verify_falcon` is a historical harness name. The deployed library decides which signature is checked. |
| `argent/falcon-inline`, `argent/falcon-stored` | Two Argent owners for Falcon-512 SHAKE. Inline sends 29 packed public-key felts with the signature. Stored installs the 29 public-key felts during setup and reads them during validation. Each has a matching verifier under `falcon/falcon/verifier` or `falcon/falcon-stored/verifier`. Both bind the correct owner and transaction hash. |
| `argent/ml44`, `ml-dsa/44-library` | The cached ML-DSA-44 Argent integration and its exact library. Installation precomputes public-key material, so steady-state validation excludes that one-time cost. |
| `falcon/original`, `falcon/record`, `falcon/record-opt`, `falcon/blake-opt` | Standalone OpenZeppelin accounts and comparison implementations. Original contains BLAKE2s, Poseidon and SHAKE account entry points. Record is the SHAKE challenge patch also used by the Argent libraries. Record-opt adds the locally tested cached-length optimization. Blake-opt adds the separately tested BLAKE patch to the original. Falcon with BLAKE2s or Poseidon changes the signature construction. |
| `falcon/1024`, `ml-dsa/44-standalone`, `ml-dsa/65`, `ml-dsa/87` | Earlier standalone accounts and parameter comparisons. The ML-DSA-65 variant includes our direct cache-decoding optimization. These directories have different account classes and benchmark scope from the Argent comparison. |
| `diversity/lab` | Full MAYO-2 verifier specialized to the fixed public benchmark key. Three signed live inputs failed account admission. Rechecking those inputs in Cairo with an increased allowance completed verification. The compiled class contains the expansion of this fixed public key. A different key requires rebuilding the specialization. Public-input tests are included. |
| `diversity/kernels` | Partial FAEST and SQIsign research kernels, with public transcript tests. The native verifier supplied intermediate values. These kernels do not implement a complete account authorization algorithm. |

Most upstream workspaces carry source for several unrelated package members because Scarb resolves their workspace manifests. The measured build targets are enumerated in `classes.json`.

## Build

Install Scarb 2.10.1 and 2.18.0, Node.js with npm, and Python 3.10 or later. Keep the Scarb binaries from their respective full release distributions so each can find its matching corelib. The Scarb registry and npm are used for the public dependencies. Run from this directory.

```sh
export SCARB210=/path/to/scarb-2.10.1/bin/scarb
export SCARB218=/path/to/scarb-2.18.0/bin/scarb
(cd tools && npm ci --ignore-scripts --no-audit --no-fund)
python3 build.py argent-stark argent-hash argent-hash-fast argent-falcon-stored falcon-stored-library argent-ml44 ml44-library
```

`python3 build.py` without case names builds all enumerated sources. Set `BUILD_JOBS` if sufficient CPU and memory are available to compile several workspaces concurrently. The script calculates both class hashes using the same Starknet.js version as the experiment. Where archived identities or byte checksums exist, it compares the rebuilt output against them and exits on mismatch. It writes all the observed identities to `rebuilt-identities.json`. The modified BLAKE and Poseidon Falcon profiles are experiments. The unmodified Stark account is the common baseline.

For the MAYO and partial transcript vectors, use Scarb 2.18.0 and Starknet Foundry 0.59.0 and run `snforge test --tracked-resource sierra-gas --max-n-steps 150000000` from `diversity/lab` or `diversity/kernels`. Repeat with `--tracked-resource cairo-steps` to inspect steps. These standalone measurements cover another scope from a complete transaction.

## Fresh signed transactions

The archived proof replays in this release are the route to reproducing the historical numbers exactly. The following drivers recreate new signed transactions, which intentionally produce new hashes. Use an isolated empty Madara chain and a funded disposable Stark account. Scarb 2.18.0 builds verifiers, and 2.10.1 builds the Argent accounts. The RPC must support INVOKE v3, declared Sierra classes, traces, block receipts and compiled CASM readback. Configure:

| Environment variable | Value |
|---|---|
| `BENCH_RPC_URL` | Full JSON-RPC endpoint including its versioned route |
| `BENCH_CHAIN_ID_HEX` | Felt chain ID returned by `starknet_chainId` on the chosen devnet |
| `BENCH_FUNDER_ADDRESS`, `BENCH_FUNDER_PRIVATE_KEY` | Credentials for the disposable, prefunded test account, supplied locally |
| `BENCH_STRK_ADDRESS`, `BENCH_UDC_ADDRESS` | STRK and the compatible Universal Deployer Contract deployed in that genesis |
| `BENCH_RECIPIENT` | Optional. The default recipient is the funder, as in the original benchmark. |

Point `SUITE` to this directory. Each command below prepares one **new** output directory. Invoke the driver from that directory. It keeps the addresses and completed transaction hashes there. Keep all local key material private. Use a separately funded account or serialize the runs to avoid funder nonce collisions. Preserve one accepted benchmark transfer per block with no concurrent traffic. The transferred ERC20 amount is one base unit; signature, account declaration, deployment, key installation and funding are kept separate.

```sh
SUITE="$PWD"
python3 "$SUITE/tools/prepare-run.py" stark "$PWD/run-stark"
(cd run-stark && node "$SUITE/tools/transfer-stark.mjs")
```

For stored-key Falcon first build `argent-falcon-stored` and `falcon-stored-library`. Falcon signing uses a disposable local key generated for the run, Python 3.12 and the public reference signer.

```sh
python3 "$SUITE/tools/prepare-run.py" falcon-stored "$PWD/run-falcon"
(cd run-falcon && git clone https://github.com/tprest/falcon.py.git falcon && git -C falcon checkout --detach 5145a818c9512b4a443507d3375e75dae3076af6 && bash fresh-signer.sh && node "$SUITE/tools/transfer-falcon-stored.mjs")
```

The inline-key variant uses mode `falcon`, driver `transfer-falcon.mjs`, classes `argent-falcon-inline` and `falcon-library`. For cached ML-DSA, provide OpenSSL with ML-DSA-44 key generation and signing (the experiment used OpenSSL 3.6.3). Use mode `ml44` followed by `node "$SUITE/tools/transfer-ml44.mjs"` from the fresh work directory.

For the ordinary hash account provide a verifier stem (without the JSON suffix), the packaged Python signer, its scheme selector and the exact payload width. The example covers StarkWare SPHINCS+ 128s BLAKE2s which uses 256 payload felts, including the two public-key felts, before the Argent envelope.

```sh
BLAKE_CONTRACT_STEM="$SUITE/../hash/s2morrow-blake/target/dev/s2m_blake_S2mBlake"
BLAKE_SIGNER_PATH="$SUITE/../hash/s2morrow-blake/signer"
python3 "$SUITE/tools/prepare-run.py" hash "$PWD/run-blake" \
  --library-stem "$BLAKE_CONTRACT_STEM" --signer "$BLAKE_SIGNER_PATH/sign.py" \
  --scheme slhb --payload-felts 256
(cd run-blake && node "$SUITE/tools/transfer-hash.mjs")
```

The stateless leanSPHINCS Poseidon comparison uses the following once its Cairo and Python prerequisites from the hash packages are installed. Select that Python interpreter with `--python` if the required dependencies are in a virtual environment.

```sh
POSE="$SUITE/../hash/lean-sphincs-alternate"
python3 "$SUITE/tools/prepare-run.py" hash-fast "$PWD/run-poseidon" \
  --library-stem "$POSE/target/dev/lean_sphincs_LeanSphincsPoseidon" --signer "$POSE/sign.py" \
  --scheme lean-poseidon --payload-felts 252
(cd run-poseidon && node "$SUITE/tools/transfer-hash-fast.mjs")
```
 The generic driver implements the fresh-run signer convention `python sign.py SCHEME keygen KEY_DIRECTORY` and `python sign.py SCHEME sign KEY_DIRECTORY HASH`. Adapt legacy signer CLIs to this interface before using the driver. The ordinary envelope adds four felts, and the optimized envelope adds seven. The hash, Falcon and ML-DSA drivers persist public transaction data and traces. The baseline also records the block, transaction hash and validation metrics in `work.json`. Read full transactions via `starknet_getTransactionByHash` as needed.

These driver files are adapted from the original measurement harness, with operator-supplied node configuration. Historic gas and timings came from the recorded original run. Source build identities and offline account replays can be checked independently of node access.

## Verification of reference artifacts

The clean source build covered 21 class targets. All six Argent class hashes and compiled class hashes matched the frozen identities. Both Falcon verifier libraries, the ML-DSA-44 library and the MAYO-2 class matched their recorded identities. The earlier standalone Falcon optimization and ML-DSA account artifacts with frozen file checksums were checked during the build. See `verified-class-identities.json` for all newly calculated identities and `classes.json` for the original comparison values available per target. The new builds are independent of the account replays and original on-chain results.

The included Cairo test suites passed **15 MAYO** and **22 FAEST/SQIsign transcript-kernel** execution tests under Foundry 0.59.0. The independent MAYO Python computation matched the three included public signatures and rejected one changed signature for each. Run `python3 mayo_oracle.py` from `diversity` with its Python dependencies installed. This Oracle uses the public expanded matrix carried by the specialized benchmark class.

The node drivers were syntax-checked. Local clean-run preparation was exercised for the unchanged account and the BLAKE2s signer and account. The parameterized drivers were not submitted to a new devnet while packaging.

## Upstream sources

- Argent v0.5.0 at `6243bcf39fac0df25cff183056a9bc8f1e15ef28`. Each copied release has the upstream license and complete contract source. Our changes add an owner adapter and verifier selection/wiring. [Argent source](https://github.com/argentlabs/argent-contracts-starknet/tree/6243bcf39fac0df25cff183056a9bc8f1e15ef28)
- OpenZeppelin Cairo PQ verifiers at `bece5c07eeea5784e570c01108ec000d2d04ae40`, MIT. The pinned SHAKE challenge patch digest is `8a9978c7cd01a236628a6bc55870f2c15556bb1b3dccdaf07ba24570ba011889`. Falcon-1024 uses the separate challenge baseline `bf7fd8785a189164d638e7f7c11d261c9e864d56` and patch `3590d6335aa6e63c5481b28077b57a3af8b0ce9a2021513b89f12fba34b451a2`. [OpenZeppelin source](https://github.com/OpenZeppelin/cairo-pq-verifiers/tree/bece5c07eeea5784e570c01108ec000d2d04ae40) · [Falcon-1024 baseline](https://postquantum.provably.fast/falcon1024/baseline.bundle)
- The ML-DSA-44 and 87 challenge bundles are rooted at `78c83599f57ecb28847ba3ebc4528598318129b8` and `23d05d6a2412000db2e70a804f5b6cc5a063449a` respectively. The public bundle SHA-256 digests are `632d986efc3883c484882444880e47d6e04fc37cf2f762718b75d55f422c60d4` and `1a205a359b1b4afde862dce02a5eb2ca13f0dc01aef5437ee10b613e6991194a`. The corresponding challenge patches have SHA-256 digests `90079e7d75e82ceae2c124497e0baceac20adaa4d7151aa1e3a859b6a78cd3af` and `61b5983fdeb4445247a642f27373dfc95457c6383158625a2233e83d55f5c3da`. [ML-DSA-44 baseline](https://postquantum.provably.fast/mldsa/baseline.bundle) · [ML-DSA-87 baseline](https://postquantum.provably.fast/mldsa87/baseline.bundle)
- MAYO-2 uses the `eb67d6afa1fa58c1f1cd56de39782531831a60d4` reference parameters. FAEST and SQIsign kernels follow the respective native test transcripts. [MAYO-C](https://github.com/PQCMayo/MAYO-C/tree/eb67d6afa1fa58c1f1cd56de39782531831a60d4) · [FAEST reference](https://github.com/faest-sign/faest-ref/tree/cd6593aea15b0c0cee8ce7562f1b770dca37570b) · [SQIsign reference](https://github.com/SQISign/the-sqisign/tree/6d017708db403bf83977fa70770fc4f7f9e9ff21)

