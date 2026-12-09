// Custom 128f research substitution. The 3-felt Hades function pointer comes
// from poseidon-py 0.2.0. This adapter targets little-endian 64-bit hosts.
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#if __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
#error This adapter requires a little-endian host
#endif
static void (*permutation)(uint64_t *)=NULL;
void install_permutation(void (*fn)(uint64_t *)){permutation=fn;}
static void add128(uint64_t *a, const uint64_t *x) {
    const uint64_t top=0x0800000000000011ULL;
    __uint128_t carry=0;
    for (unsigned i=0;i<4;i++){
        carry+=(__uint128_t)a[i]+(i<2?x[i]:0);
        a[i]=(uint64_t)carry;
        carry>>=64;
    }
    if (a[3]>top || (a[3]==top && (a[2] || a[1] || a[0]))){
        uint64_t borrow=1;
        for (unsigned i=0;i<3;i++){
            uint64_t old=a[i];a[i]-=borrow;borrow=old<borrow;
        }
        a[3]-=top+borrow;
    }
}
void shake256(uint8_t *out, size_t outlen, const uint8_t *buf, size_t n) {
    if (outlen>32 || !n || n>UINT32_MAX || !permutation) abort();
    uint64_t s[12]={0};
    s[8]=0x535f563100000000ULL+n;
    s[9]=0x43313238465f504fULL;
    s[10]=0x4d41444152415f50ULL;
    while(n){
        uint64_t pair[4]={0};
        size_t m=n>32?32:n;
        memcpy(pair,buf,m);
        add128(s,pair);add128(s+4,pair+2);
        permutation(s);
        buf+=m;n-=m;
    }
    uint8_t digest[32];memcpy(digest,s,16);memcpy(digest+16,s+4,16);
    memcpy(out,digest,outlen);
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
