#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "capss-sign.h"
int randombytes(unsigned char *p,unsigned long long n){arc4random_buf(p,n);return 0;}
FILE *tracefile;
void capture(const char *file,int line,const unsigned long long *inp,unsigned ilen,const unsigned long long *out,unsigned olen){
 if(!tracefile)return;
 fprintf(tracefile,"%s:%d %u %u",file,line,ilen,olen);
 for(int i=0;i<ilen;i++)fprintf(tracefile," %llu",inp[i]);
 for(int i=0;i<olen;i++)fprintf(tracefile," %llu",out[i]);
 fputc('\n',tracefile);
}
void save(const char *suffix, int mode,int n,const void *data,unsigned len){
 char name[64];snprintf(name,64,"samples/%d-%d.%s",mode,n,suffix); FILE*f=fopen(name,"wb"); if(!f)abort();if(fwrite(data,1,len,f)!=len)abort();fclose(f);
}
int main(int argc,char**argv) {
 unsigned long long plen,slen,max,n;
 if(argc!=3 || capss_sign_get_sizes(1,&plen,&slen,&max))return 2;
 unsigned char *pk=malloc(plen), *sk=malloc(slen), *sig=malloc(max), msg[32];
 FILE*f;
 if(!strcmp(argv[1],"keygen")){
   if(capss_sign_keypair(1,pk,sk))return 3;
   f=fopen(argv[2],"wbx");if(!f||fwrite(sk,1,slen,f)!=slen||fwrite(pk,1,plen,f)!=plen)return 4;
   fclose(f);fwrite(pk,1,plen,stdout);
 }else{
   f=fopen(argv[2],"rb");if(!f||fread(sk,1,slen,f)!=slen||fread(pk,1,plen,f)!=plen||fread(msg,1,32,stdin)!=32)return 5;
   fclose(f);
   if(capss_sign_signature(1,sig,&n,msg,32,sk)||capss_sign_verify(1,sig,n,msg,32,pk))return 6;
   msg[0]^=1;if(!capss_sign_verify(1,sig,n,msg,32,pk))return 7;
   msg[0]^=1;sig[36]^=1;if(!capss_sign_verify(1,sig,n,msg,32,pk))return 8;
   sig[36]^=1;fwrite(pk,1,plen,stdout);fwrite(sig,1,n,stdout);
 }
 return 0;
}
