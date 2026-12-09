// Test-only SLH-DSA-SHAKE-128-24 tree builder. Never export secret tree seeds.
#include <openssl/evp.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <arpa/inet.h>
#include <assert.h>
enum { WORKERS=6, BATCH=128 };
typedef unsigned char byte;
typedef byte node[16];
static node seed, secret;
static node *nodes;
static unsigned keypair, tree_number, height, total, level;
static int fors;
static atomic_uint cursor;
static EVP_MD *shake;

static void hash(EVP_MD_CTX *ctx, byte *dst, unsigned type, unsigned key, unsigned a, unsigned b, const byte *data, size_t n) {
    uint32_t address[8]={0,0,0,0,htonl(type),htonl(key),htonl(a),htonl(b)};
    assert(EVP_DigestInit_ex2(ctx,shake,NULL));
    assert(EVP_DigestUpdate(ctx,seed,16));
    assert(EVP_DigestUpdate(ctx,address,32));
    assert(EVP_DigestUpdate(ctx,data,n));
    assert(EVP_DigestFinalXOF(ctx,dst,16));
}
static void wots(EVP_MD_CTX *ctx,byte *out,unsigned id) {
    node v[68];
    for(unsigned i=0;i<68;i++) {
        hash(ctx,v[i],5,id,i,0,secret,16);
        for(unsigned j=0;j<3;j++)hash(ctx,v[i],0,id,i,j,v[i],16);
    }
    hash(ctx,out,1,id,0,0,v[0],sizeof(v));
}
static void *worker(void *unused) {
    EVP_MD_CTX *ctx=EVP_MD_CTX_new();
    unsigned width=total>>level;
    for (;;) {
        unsigned start=atomic_fetch_add(&cursor,BATCH);
        if(start>=width)break;
        for(unsigned i=start;i<start+BATCH && i<width;i++){
            unsigned index=i+tree_number*width;
            byte *out=nodes[width+i];
            if(level)hash(ctx,out,fors?3:2,keypair,level,index,nodes[2*(width+i)],32);
            else if(fors){
                hash(ctx,out,6,keypair,0,index,secret,16);
                hash(ctx,out,3,keypair,0,index,out,16);
            } else wots(ctx,out,i);
        }
    }
    EVP_MD_CTX_free(ctx);
    return NULL;
}
int main(int argc,char **argv){
    assert(argc==2 || argc==5);
    assert(fread(secret,1,16,stdin)==16 && fread(seed,1,16,stdin)==16);
    shake=EVP_MD_fetch(NULL,"SHAKE-256",NULL);
    assert(shake);
    fors=argc==5;
    height=fors?24:22;
    if(fors){keypair=atoi(argv[2]);tree_number=atoi(argv[3]);}
    total=1u<<height;
    nodes=calloc(total*2,16);
    assert(nodes);
    for(level=0;level<=height;level++) {
        atomic_store(&cursor,0);
        pthread_t tids[WORKERS];
        for(unsigned j=0;j<WORKERS;j++)assert(!pthread_create(&tids[j],NULL,worker,NULL));
        for(unsigned j=0;j<WORKERS;j++)assert(!pthread_join(tids[j],NULL));
    }
    FILE *out=fopen(argv[1],"wb");
    assert(out);
    if(fors) {
        unsigned pos=total+(unsigned)atoi(argv[4]);
        for(unsigned i=0;i<height;i++,pos>>=1)assert(fwrite(nodes[pos^1],16,1,out)==1);
        assert(fwrite(nodes[1],16,1,out)==1);
    } else assert(fwrite(nodes,16,total*2,out)==2*total);
    fclose(out);
    EVP_MD_free(shake);
    free(nodes);
}
