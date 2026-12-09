# Reproduce the transfer and the proof

The fixture is a real one-transaction block from a disposable chain. A BLAKE2s-based SPHINCS+ 128s Argent owner authorized a transfer of **one base unit** of STRK. Block 51 took **3.070 s** in SNOS and **31.897268 s** in the STWO proof-generation span. Peak prover RSS was **27,772,288 KiB**. The archived binary ran on Linux x86-64. Hardware and memory bandwidth affect timing. [Per-block inputs, identities and measurements](fixture/block-51.json)

## 1. Verify or reprove the supplied block with public software

This route starts after SNOS has generated the Cairo PIE (Portable Instruction Execution). It works without access to a Madara node or a signing key. Run these commands from this directory using Bash, Python 3.10+, curl, rustup and a native compiler/linker. Use a clean build tree outside the distribution.

```sh
python3 replay.py check
PROVING_SRC="$(mktemp -d)"
curl --fail -LsS https://codeload.github.com/starkware-libs/proving/tar.gz/5a7c5ede4299c91a61df19a07cba4f7502c14230 -o "$PROVING_SRC/proving.tar.gz"
(cd "$PROVING_SRC" && echo '5041d942bb11ddbe33037d7413ee784514c09d1c544436b11511012c1e5da8d5  proving.tar.gz' | shasum -a 256 -c -)
tar -xzf "$PROVING_SRC/proving.tar.gz" --strip-components=1 -C "$PROVING_SRC"
rustup toolchain install nightly-2026-01-15 --profile minimal
(cd "$PROVING_SRC" && RUSTFLAGS="-C target-cpu=native" cargo +nightly-2026-01-15 build --locked --release -p stwo-run-and-prove -j6)
bash build-verifier.sh "$PROVING_SRC"
python3 replay.py verify --proving-src "$PROVING_SRC"
python3 replay.py prove --proving-src "$PROVING_SRC" --output "$PWD/reproved-51"
```

`check` uses the Python standard library to validate file digests, parameters and public output. `verify` deserializes the original proof, invokes the pinned Rust verifier, checks the exact bootloader and OS output, and checks rejection after changing a public root. `prove` creates a fresh proof from the saved PIE, verifies it and checks its output. That last command needs considerably more memory than verification. The benchmark allocated **6 CPU threads and 48 GiB** and proved blocks serially. Build outside timed runs. [STWO source at the tested revision](https://github.com/starkware-libs/proving/tree/5a7c5ede4299c91a61df19a07cba4f7502c14230)

The prover’s input is a single-page simple bootloader running one `CairoPiePath` task with Pedersen program hashing. The bootloader commits to the OS program hash and the complete OS output, including before/after roots and block hashes. Verification compares both to the fixture. The measured STWO column uses the `prove_cairo` span. The total PIE-to-verified-JSON process also includes bootloader execution, adaptation, verification and serialization. On this block those two values were 31.897268 s and 33.524393 s. The standard input fixture includes no network URLs, raw host logs or signing keys. [File fingerprints for all 12 accepted December 9 blocks](fixture/december-9-digests.json)

## 2. Generate a fresh block and SNOS PIE

**Access prerequisite.** Use the Madara image pinned in the benchmark workflow. The measured node used release identifier `manual-945c3f7`, image digest `sha256:c482cfa5a4fc5d15c21e33deea6a94178700fa162b2d9159a35d5aef65768729`, protocol **0.14.2**, VM execution, local devnet genesis, and JSON-RPC **v0_10_2**. A different implementation can be used for a separate comparison. Block admission, fee schedules, steps and timings would require fresh validation.

1. Start a disposable devnet with 3 CPU and 6 GiB of memory available to the node and replay process together. The comparison used a 4 s block interval, 100,000,000 validation Sierra gas, STRK as native fee token, L1 sync disabled, and the bouncer capacities below. The stored snapshots allow SNOS to query proofs at heights N and N−1. Replace the storage path and ports as needed. The chain ID `PQ_SLHB_1209` identifies a synthetic experiment.

```sh
env MADARA_ENABLE_NATIVE_EXECUTION=false \
    MADARA_FEEDER_GATEWAY_ENABLE=true MADARA_GATEWAY_PORT=19087 \
    madara --devnet --base-path ./devnet-db --no-l1-sync \
      --rpc-port 19086 --rpc-storage-proof-max-distance 2000 \
      --db-max-saved-trie-logs 2500 --db-max-kept-snapshots 2000 \
      --db-snapshot-interval 1 --l1-gas-price 1 --blob-gas-price 1 \
      --chain-config-override 'chain_id=PQ_SLHB_1209,block_time=4s,bouncer_config.block_max_capacity.receipt_l2_gas=10800000000,bouncer_config.block_max_capacity.sierra_gas=6000000000,bouncer_config.block_max_capacity.proving_gas=6000000000,bouncer_config.block_max_capacity.n_txs=500'
```

2. Declare the tested account and verifier classes. Deploy each account with the owner and verifier configuration described in its source package and fund it from a fresh devnet test wallet. For the BLAKE owner the constructor passed the owner type 5, Poseidon commitment to the public key, optional-library tag 1 and verifier class hash. This run funded the account with 20 STRK. Exclude declare, deploy and funding blocks from each timing. Use the standard STRK fee token address `0x4718f5a0fc34cc1af16a1cdee98ffb20c31f5cd61d6ab07201858f4287c938d`. The fixture executed OpenZeppelin ERC20Upgradeable class `0x40b9e69e14ddc34a98ec8133c80807c144b818bc6cbf5a119d8f62535258142`.
3. Submit one signed INVOKE v3 calling STRK’s `transfer(recipient, 1, 0)` with account validation enabled. Use the actual nonce and sign the real chain-specific transaction hash. The original BLAKE account used zero tip and L1 data availability for fees and nonce. Its resource bounds were (maximum amount, maximum price) = L1 gas (0, 1), L1 data gas (512, 1), L2 gas (120,000,000, 150,000). Wait for the block to seal and confirm one successful transaction. Repeat for three distinct signed transactions for each account. Skip prover timings for a rejected submission. A new deployment with new accounts or keys produces different hashes, branch counts and block roots.
4. Install the **standalone SNOS replay CLI** below. The benchmark copied a separately built `generate-pie 0.2.0` into the benchmark environment. The CLI's own sequencer pin is the relevant version for replay. It differs from the node’s execution pin `2e74ce6a306e3f23ff128aeaafe129198f597602`. Both historical sources used for replay were fetched anonymously by full commit ID. The original Linux executable identifies rustc **1.92.0**. Its SHA-256 is recorded in the fixture. Compiler, platform and linker can change a rebuilt binary’s digest. The execution checks bind the compiled OS program independently. The upstream Cairo 0 compiler version this revision expects is **0.14.1a0**. Use Linux with a C/C++ toolchain, pkg-config, OpenSSL and GMP development headers, and a separate Python 3.10 environment for this build. [SNOS revision](https://github.com/madara-alliance/snos/tree/b27502537addeaafbade6f5d12513118492980de) · [SNOS sequencer dependency](https://github.com/madara-alliance/sequencer/tree/0f9e85a4fb1169bc72b29d218768c0e79108e702) · [Compiler version check](https://github.com/madara-alliance/sequencer/blob/0f9e85a4fb1169bc72b29d218768c0e79108e702/crates/apollo_infra_utils/src/cairo0_compiler.rs)

```sh
SNOS_SRC="$(mktemp -d)"
git -C "$SNOS_SRC" init -q
git -C "$SNOS_SRC" fetch --depth=1 https://github.com/madara-alliance/snos.git b27502537addeaafbade6f5d12513118492980de
git -C "$SNOS_SRC" checkout -q --detach FETCH_HEAD
rustup toolchain install 1.92.0 --profile minimal
python3.10 -m venv "$SNOS_SRC/venv"
. "$SNOS_SRC/venv/bin/activate"
python -m pip install -r "$SNOS_SRC/requirements.txt"
cairo-compile --version
(cd "$SNOS_SRC" && cargo +1.92.0 build --locked --release -p generate-pie)
"$SNOS_SRC/target/release/generate-pie" --version
```

5. Collect artifacts for a fresh accepted block. Use a local archive-capable RPC that serves historical storage/class proofs and traces. The runner saves the transaction, trace, receipt, headers, account gas, signature length, steps and SNOS timing. It launches `generate-pie --layout all_cairo` on your block, checks transaction attribution, OS program digest, parent/current heights, roots and hashes, then runs the same six-thread STWO proof workflow. Use a new output directory each time. SNOS uses L2 full output, one Rayon thread, two Tokio workers, one block at a time and no KZG mode or external committed-data witness.

```sh
python3 fresh_block.py --rpc http://127.0.0.1:19086/rpc/v0_10_2 \
    --chain PQ_SLHB_1209 --block "$BLOCK" \
    --generate-pie "$SNOS_SRC/target/release/generate-pie" --proving-src "$PROVING_SRC" \
    --out "./block-$BLOCK"
```

6. For capacity comparisons, save the block-specific JSON from `/feeder_gateway/get_block_bouncer_weights?blockNumber=N` on the separately enabled feeder gateway. `proving_gas` there is Madara’s bouncer weight. The reconstructed SNOS whole-block weight uses PIE steps, holes and builtin counts. Each four-account December 9 row uses the mean of gas, steps, felts and weight across three signed inputs, and the median of elapsed times. The raw steps of just the validation entrypoint come from a separate Cairo VM trace of the identical signed input; SNOS transaction steps also include transfer and fees. Whole-block durations include fixed proving work. [Cairo PIE format](https://www.cairo-lang.org/docs/how_cairo_works/cairo_pie.html)

## Fixture contents and provenance

`block-51.pie.zip` contains five Cairo PIE entries (version, numeric program metadata, memory, execution resources and builtin additional data). Its transaction reads three executed classes: the experimental Argent owner, its StarkWare SPHINCS+ BLAKE2s owner library and the OpenZeppelin transfer token. The Cairo OS comes from the pinned SNOS sequencer dependency. The sample was produced on an isolated chain with disposable off-chain signing keys. It contains the public transaction signature, verifier inputs and public state transition witness. The node executable and node source are separate access-controlled prerequisites. The packaged proof and fixture are intended for this specific public experiment.

Inspect the source-package notices for account and verifier code. SNOS identifies its source as MIT, and the pinned sequencer and STWO repositories identify theirs as Apache-2.0. OpenZeppelin's fee-token version was 0.13.0 built with Scarb 2.6.3. The fixture carries compiled Argent account execution. The Argent source tree supplies GPLv3, and the token contract and StarkWare signature verifier source trees supply MIT notices. [Argent notice](licenses/Argent.txt) · [Token notice](licenses/OpenZeppelin-token.txt) · [StarkWare verifier notice](licenses/s2morrow.txt) · [SNOS notice](licenses/SNOS-MIT.txt) · [Apache-2.0](licenses/Apache-2.0.txt) · [OpenZeppelin Cairo contracts](https://github.com/OpenZeppelin/cairo-contracts/tree/v0.13.0)

## Verification

The block-51 PIE and proof match their recorded SHA-256 digests. STWO 2.4.0 verified the serialized proof against the bootloader and all 44 OS output words. The changed-root control failed verification. Proof timings refer to the six-thread Linux benchmark.
