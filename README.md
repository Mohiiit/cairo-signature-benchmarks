# Cairo signature benchmarks

Reproducible measurements of signature validation in ArgentAccount 0.5.0 on Starknet. Each account authorizes the same transfer of one base unit of STRK. The suite measures account validation gas, Cairo VM steps and signature length. The reference campaigns also measured SNOS execution and full-block STWO proof generation.

## Results

| Campaign | Coverage | Report |
|---|---|---|
| December 8, 2026 | 32 configurations, 96 signed inputs | [Benchmark matrix](results/dec08.md) |
| December 9, 2026 | Unchanged Argent, Falcon-512 SHAKE, leanSPHINCS Poseidon, SPHINCS+ BLAKE2s and SLH-DSA-SHAKE-128s | [Matched comparison](results/dec09.md) |
| GitHub Actions | Fresh transactions on the pinned Madara image | [Published runs](results/runs/) |

[Methodology and interpretation](RESULTS.md) · [Per-input data](results/samples.csv) · [Index of Cairo implementations](results/source-map.md)

## Run the live benchmark

Select **Actions → Signature benchmarks → Run workflow** on `main`, or use the GitHub CLI with write access to the repository.

```sh
gh workflow run benchmark.yml --repo Mohiiit/cairo-signature-benchmarks --ref main
```

The workflow starts an isolated Madara devnet from `ghcr.io/madara-alliance/madara:manual-945c3f7@sha256:c482cfa5a4fc5d15c21e33deea6a94178700fa162b2d9159a35d5aef65768729`. It generates fresh keys, submits three signed inputs per configuration, and checks each admitted account's gas against its live validation trace. The standard SHAKE control is measured by replaying the rejected signed inputs with a higher allowance. The report includes raw VM steps, signature felts, receipt gas and transaction hashes. Each successful run publishes an individually named Markdown file under `results/runs/`.

CI measures validation on a GitHub-hosted Linux runner. The [proving guide](reproduction/README.md) covers SNOS and STWO with the pinned public sources. Historical proof timings remain attached to their original campaigns.

## Reproduce a recorded input

With Python 3.10+, Scarb 2.18.0, Starknet Foundry 0.59.0 and Universal Sierra Compiler 2.9.0:

```sh
python3 results/summarize.py --campaign dec09
python3 offline/replay.py dec09 slhb --sample 1
python3 reproduction/replay.py check
```

The BLAKE2s sample should reproduce **60,315,409 Sierra gas and 456,187 raw validation steps**. The [offline guide](offline/README.md) covers all 111 signed inputs and their class identities. The [hash signatures](contracts/hash/README.md) and [account and lattice implementations](contracts/accounts-and-lattice/README.md) include build instructions and provenance.

## License

Original benchmark code and documentation are available under the [GNU General Public License v3](LICENSE). Third-party components retain their respective licenses and notices. Experimental account integrations and custom signature constructions are unaudited.
