// Research link adapter for the minimal subset of the reference FIPS202 API used
// by the simple 128f profile. This deliberately uses BLAKE2s-256, not SHAKE.
// Input domains inherited from SPHINCS+C. Only 32-byte message digests supported.
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#include <openssl/evp.h>

void shake256(uint8_t *out, size_t outlen, const uint8_t *buf, size_t n) {
    unsigned char digest[32];
    unsigned int written = 0;
    if (outlen > sizeof digest ||
        EVP_Digest(buf, n, digest, &written, EVP_blake2s256(), NULL) != 1 ||
        written != 32) abort();
    memcpy(out, digest, outlen);
}
void shake256_inc_init(uint64_t *s) {s[0]=0;}
void shake256_inc_absorb(uint64_t *s, const uint8_t *buf, size_t n) {
    if (s[0]>200 || n>200-s[0]) abort();
    memcpy((unsigned char *)(s+1)+s[0],buf,n);
    s[0]+=n;
}
void shake256_inc_finalize(uint64_t *s) {(void)s;}
void shake256_inc_squeeze(uint8_t *out, size_t n, uint64_t *s) {
    shake256(out,n,(const uint8_t *)(s+1),s[0]);
}
