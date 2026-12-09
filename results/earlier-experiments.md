# Earlier implementation experiments

These measurements predate the matched Argent campaigns. They answer narrower engineering questions and are excluded from the main tables. The standalone account layouts have different signature framing from the integrated Argent owners.

## Falcon hash and representation choices

Three signed transfers per row. Steps include scheduled syscall work. Proving weights in the earlier study were estimates, so this table omits them.

| Earlier account | Mean validation Sierra gas | Steps including syscall work | Signature felts |
|---|---:|---:|---:|
| ArgentAccount v0.5.0 · Stark ECDSA | 255,085 | 2,319 | 2 |
| Falcon-512 · Poseidon | 13,539,082.333333334 | 111,177.33333333333 | 60 |
| Falcon-512 BLAKE2s · bounded integers | 13,979,611.333333334 | 115,472 | 60 |
| Falcon-512 · BLAKE2s | 14,334,382.666666666 | 118,625 | 60 |
| Falcon-512 SHAKE · cached key length | 24,470,149.333333332 | 154,152.33333333334 | 60 |
| Falcon-512 · optimized SHAKE | 25,668,788 | 161,685.66666666666 | 60 |
| ML-DSA-44 · cached | 45,301,234.666666664 | 377,304.3333333333 | 79 |

Falcon-BLAKE2s and Falcon-Poseidon alter hash-to-point and require corresponding signer changes. A standard Falcon security claim does not automatically transfer to these variants.

## Additional candidates

- ML-DSA-65 used 267,010,875 Sierra gas, 2,299,302 steps and 107 signature felts on one frozen, valid signature in the optimized paired harness. This was an early prototype and the signed request exceeded the validation cap. It has no block proof timing.
- MAYO-2 had a complete fixed-key verifier and was also measured as an Argent owner in the main December 8 table. FAEST-128S and SQIsign p324_3 had partial Cairo implementations only. The transcript/grind kernel for FAEST measured 76,126,779 Sierra gas. The challenge/matrix kernel for SQIsign measured 473,011. Neither is a measurement of full signature authorization.
- Prototype off-chain leanSPHINCS Poseidon signing on the same three messages had a median of 15.277 s in the Python loop and 5.213 s with six native batch workers. Both produced the same 252 payload words on each fixture. These are signer timings, independent of account validation and block proving.

[Matched account measurements](../RESULTS.md)
