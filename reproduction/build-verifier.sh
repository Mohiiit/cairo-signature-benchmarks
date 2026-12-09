#!/usr/bin/env bash
# Link the verifier to exactly the dependencies of the release-mode prover.
set -euo pipefail
repo=$(cd "$1" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
deps="$repo/target/release/deps"
args=()
for name in cairo_air stwo sonic_rs; do
    candidates=("$deps"/lib"$name"-*.rlib)
    if [[ ${#candidates[@]} != 1 || ! -f "${candidates[0]}" ]]; then
        echo "Build the pinned prover in a clean target directory first (ambiguous or missing $name)." >&2
        exit 1
    fi
    args+=(--extern "$name=${candidates[0]}")
done
rustc +nightly-2026-01-15 --edition=2024 -C opt-level=2 -C target-cpu=native \
    -L "dependency=$deps" "${args[@]}" "$here/verify-proof.rs" -o "$repo/target/release/verify-bench-proof"
