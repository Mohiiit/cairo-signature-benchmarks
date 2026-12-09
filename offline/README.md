# Replaying an account validation without a node

This harness runs the exact retained Sierra and CASM for each Argent account and its verifier. It reconstructs the account state relevant to validation and reuses the actual signed transaction context. It covers the 111 included inputs across both campaigns, including complete, uncapped validation for the rejected rows. Each input has an expected Sierra debit and raw Cairo step count.

## Prerequisites

Install Python 3.10 or later, Scarb 2.18.0, Starknet Foundry 0.59.0 (snforge) and Universal Sierra Compiler. Ensure their executables are on PATH. On first use Scarb may download the two checksummed Foundry test dependencies in template/Scarb.lock. Subsequent runs can use SCARB_OFFLINE=true with a populated cache. No signing key, RPC or Madara binary is required. [Scarb releases](https://github.com/software-mansion/scarb/releases/tag/v2.18.0) · [Foundry releases](https://github.com/foundry-rs/starknet-foundry/releases/tag/v0.59.0) · [Universal Sierra Compiler](https://github.com/software-mansion/universal-sierra-compiler)

Run from the archive root.

```sh
python3 offline/replay.py dec09 --list
python3 offline/replay.py dec09 slhb --sample 1
python3 offline/replay.py dec09 argent
python3 offline/replay.py dec08 --list
python3 offline/replay.py dec08 ml44 --sample 1 --mode sierra-gas
```

The first BLAKE input should produce **60,315,409 Sierra gas and 456,187 raw account validation steps**. Each command fails on a mismatched class identity or measured counter. The CAPSS control is unusually expensive, with roughly 62 million validation VM steps per input. Start with the baseline or BLAKE sample.

## How the replay works

The fixture lists the sender, nonce, transaction hash, constructor, calldata, signature and any required pre-validation storage. The runner checks the linked class hashes, deploys the account locally at its original address, supplies the signed INVOKE v3 context and requires the real account entrypoint to return VALID. For Leaf it restores the pre-transfer leaf counter. The test-only compiler shims substitute the retained class definitions and CASM for named temporary slots and check that the compiled input matches the requested Sierra. Temporary work and trace data are removed after completion.

The Sierra test samples the available gas before and after the call. Its outer call overhead is 81,560 gas at this pinned profile; removing it gives the inner account debit, cross-checked against the live trace for admitted transactions. The Cairo-step run extracts raw n_steps for the account validation frame. These two modes answer different questions. Replaying a rejected case supplies enough gas to measure a complete validation. It does not create a block, receipt or proof. Signed INVOKE fields are included for admitted transactions. For historical rejections, the export holds the signed validation hash and exact validation inputs.

Each directory under classes/ contains only experimental contract Sierra/CASM artifacts, a deployed class hash and its compiled class hash. They are immutable inputs to the reproduction. The independently buildable Cairo code and provenance are under contracts/. This harness measures validation rather than submitting or replaying an entire Starknet block.

## Independent identity check

From offline/verify-identities run `npm ci --ignore-scripts` and `node check.mjs` with Node.js 22 or later. This recomputes all Sierra and compiled class hashes and the 111 INVOKE v3 transaction hashes. For rejected attempts it reconstructs the common original envelope from the campaign template and the recorded resource-bound changes. The Cairo replay supplies the signature-validity check.
