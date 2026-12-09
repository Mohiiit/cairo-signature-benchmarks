#!/bin/sh
set -eu
root=$(pwd)
cc=${CC:-cc}
for variant in plusc pluscs alpha; do
 if [ "$variant" = plusc ]; then
   dir=../plusc/ref; params=sphincs-shake-128f; extra=counters.c
 elif [ "$variant" = pluscs ]; then
   dir=../plusc/ref; params=sphincs-shake-128s; extra=counters.c
 else
   dir=../alpha; params=sphincs-a-shake-128s; extra=uintx.c
 fi
 (cd "$dir" && "$cc" -shared -fPIC -O3 -std=c99 -DPARAMS="$params" address.c randombytes.c merkle.c wots.c wotsx1.c utils.c utilsx1.c fors.c sign.c "$extra" fips202.c hash_shake.c thash_shake_simple.c -o "$root/$variant.so")
done
