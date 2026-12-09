#!/bin/sh
set -eu
root=$(pwd)
cd ../plusc/ref
"${CC:-cc}" -shared -fPIC -O3 -std=c99 -DPARAMS=sphincs-shake-128f address.c randombytes.c merkle.c wots.c wotsx1.c utils.c utilsx1.c fors.c sign.c counters.c hash_shake.c thash_shake_simple.c "$root/custom.c" -o "$root/pluscp.so"
