/* Original Windows IQ math rehosting experiment. No driver/device entry points.
 * Unsupported imports abort; run only in the isolated validation executable.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>
#include <sys/mman.h>
#include <unistd.h>
#include "win_image.h"

static uint32_t allocations, frees;
static void unsupported(const char *name) {
    fprintf(stderr,"UNSUPPORTED ORIGINAL IMPORT: %s\n",name);abort();
}
static void *pool_alloc(uint32_t type, uint32_t n, uint32_t tag) {
    (void)type;(void)tag;
    if (!n || n>32*1024*1024) abort();
    uint32_t *p=calloc(1,n+16);if(!p)abort();
    p[0]=0x4c495149;p[1]=n;allocations++;return p+4;
}
static void pool_free(void *p) {
    if(!p)return;
    uint32_t *base=(uint32_t *)p-4;
    if(base[0]!=0x4c495149)abort();
    base[0]=0;frees++;free(base);
}
static void pool_free_tag(void *p,uint32_t tag) {(void)tag;pool_free(p);}
static int bounded_copy(void *dst,size_t cap,const void *src,size_t n) {
    if(n>cap)abort();memcpy(dst,src,n);return 0;
}
static int copy_string(char *dst,size_t cap,const char *src) {
    size_t n=strlen(src);if(n>=cap)abort();memcpy(dst,src,n+1);return 0;
}
static int copy_string_n(char *dst,size_t cap,const char *src,size_t count) {
    size_t n=strnlen(src,count);if(n>=cap)abort();memcpy(dst,src,n);dst[n]=0;return 0;
}
static int format_string(char *dst,size_t cap,const char *fmt,void *args) {
    va_list ap;
    _Static_assert(sizeof(ap)==sizeof(args),"ARM32 varargs pointer ABI required");
    memcpy(&ap,&args,sizeof(ap));int n=vsnprintf(dst,cap,fmt,ap);
    if(n<0 || (size_t)n>=cap)abort();return n;
}
#include "win_imports.h"
static uint32_t fnv(const void *p,size_t n) {
    uint32_t h=2166136261u;const uint8_t *b=p;
    for(size_t i=0;i<n;++i)h=(h^b[i])*16777619u;
    return h;
}
static void *read_file(const char *path,size_t expected) {
    FILE *f=fopen(path,"rb");if(!f)return NULL;
    void *p=malloc(expected);if(!p){fclose(f);return NULL;}
    size_t n=fread(p,1,expected,f);int trailing=fgetc(f);fclose(f);
    if(n!=expected || trailing!=EOF){free(p);return NULL;}return p;
}
static void *load_image(const char *path) {
    void *raw=read_file(path,WIN_IMAGE_SIZE);
    if(!raw || fnv(raw,WIN_IMAGE_SIZE)!=WIN_IMAGE_FNV){free(raw);return NULL;}
    /* No MAP_FIXED: never replace an existing mapping. Old kernels may ignore
     * NOREPLACE, so also verify the returned address before using it. */
    void *p=mmap((void *)WIN_BASE,WIN_IMAGE_SIZE,PROT_READ|PROT_WRITE,
                 MAP_PRIVATE|MAP_ANONYMOUS|0x100000,-1,0);
    if(p==MAP_FAILED){free(raw);return NULL;}
    if((uintptr_t)p!=WIN_BASE){munmap(p,WIN_IMAGE_SIZE);free(raw);return NULL;}
    memcpy(p,raw,WIN_IMAGE_SIZE);free(raw);
    for(size_t i=0;i<sizeof(imports)/sizeof(imports[0]);++i)
        *(uintptr_t *)(WIN_BASE+imports[i].rva)=(uintptr_t)imports[i].target;
    /* Original memcpy dispatcher: choose its portable integer implementation.
     * The auto detector reads Windows' KUSER_SHARED_DATA CPU feature page,
     * which does not exist on Linux. No image-algorithm instructions change. */
    *(uint8_t *)0x600008=2;
    if(mprotect(p,WIN_IMAGE_SIZE,PROT_READ))abort();
    for(size_t i=0;i<sizeof(sections)/sizeof(sections[0]);++i){
        const struct section *s=&sections[i];
        int prot=PROT_READ;
        if(s->flags&0x80000000u)prot|=PROT_WRITE;
        if(s->flags&0x20000000u)prot|=PROT_EXEC;
        if((prot&PROT_WRITE)&&(prot&PROT_EXEC))abort();
        if(mprotect((uint8_t *)p+s->rva,(s->size+4095)&~4095u,prot))abort();
    }
    __builtin___clear_cache(p,(char *)p+WIN_IMAGE_SIZE);
    return p;
}
typedef uintptr_t (*f0)(void);
typedef uintptr_t (*f1)(uintptr_t);
typedef uintptr_t (*f3)(uintptr_t,uintptr_t,uintptr_t);
typedef uintptr_t (*f4)(uintptr_t,uintptr_t,uintptr_t,uintptr_t);
typedef uintptr_t (*f5)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
typedef uintptr_t (*f6)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
typedef uintptr_t (*f10)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
#define FN(t,a) ((t)((uintptr_t)(a)|1u))
static uintptr_t get_block(uintptr_t parser,uint32_t id) {
    uintptr_t out=0,dict=*(uint32_t *)(parser+0x10);
    if(FN(f3,0x446b4c)(dict,id,(uintptr_t)&out))return 0;return out;
}
/* Isolated real ARM execution of stock per-frame LSC, no camera/device opens. */
typedef uintptr_t (*lsc_f8)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
typedef int (__attribute__((pcs("aapcs-vfp"))) *lsc_frame_fn)(
    uintptr_t,float,uint32_t,uint32_t,int32_t,int32_t,uintptr_t,
    uint32_t,uint32_t,uint32_t,uint32_t);
struct sample {uint32_t cct,gain;float lux;};
static const struct sample samples[]={
 {2500,256,-1},{2856,256,-1},{4000,256,-1},{4085,256,-1},
 {5003,256,-1},{6504,256,-1},{7504,256,-1},{4085,2048,-1},
 {4085,8192,-1},{4085,256,5},{4085,256,100}
};
int main(int argc,char **argv) {
 setvbuf(stdout,NULL,_IONBF,0);
 if(argc!=5)return 2;
 if(!load_image(argv[1]))return 3;
 void *dcc=read_file(argv[2],DCC_SIZE);
 void *nvm=read_file(argv[3],1932);
 if(!dcc||fnv(dcc,DCC_SIZE)!=DCC_FNV||!nvm||fnv(nvm,1932)!=OWNER_NVM_FNV)return 4;
 uintptr_t wrapper=FN(f0,0x456c88)();if(!wrapper)return 5;
 uintptr_t parser=*(uint32_t *)(wrapper+4);
 if(FN(f4,0x49b348)(parser,(uintptr_t)dcc,DCC_SIZE,0))return 6;
 uintptr_t iq=get_block(parser,6);
 uintptr_t tuning=FN(f4,0x49cc30)(iq,(uintptr_t)nvm,0,0);if(!tuning)return 7;
 uint16_t w=*(uint16_t *)(tuning+0x70),h=*(uint16_t *)(tuning+0x72);
 if(w!=5344||h!=3744)return 8;
 uintptr_t core=FN(lsc_f8,0x4d4d94)(tuning+4,0,0,17,13,w,h,tuning+0x54);
 if(!core)return 9;
 uint8_t no_ls_analysis[256]={0};
 FILE *out=fopen(argv[4],"wb");if(!out)return 10;
 uint32_t header[8]={0x3143534c,1,11,17,13,4,OWNER_NVM_FNV,WIN_IMAGE_FNV};
 if(fwrite(header,sizeof(header),1,out)!=1)return 11;
 const unsigned offsets[]={0x2c,0x30,0x38,0x34}; /* R,Gr,Gb,B, original debug exporter */
 for(unsigned k=0;k<sizeof(samples)/sizeof(samples[0]);++k) {
  const struct sample *s=&samples[k];
  int status=FN(lsc_frame_fn,0x4d5420)(core,s->lux,s->cct,s->gain,0,0,
                        (uintptr_t)no_ls_analysis,0,0,0,0);
  const uint8_t *r=(const uint8_t *)(core+0x5c);
  if(status||!r[0x14]||*(uint32_t *)(r+0xc)!=17||*(uint32_t *)(r+0x10)!=13)return 12;
  float scale=*(float *)(r+0x18);
  if(fwrite(s,sizeof(*s),1,out)!=1||fwrite(&scale,4,1,out)!=1)return 13;
  for(unsigned c=0;c<4;++c) {
   const float *p=*(const float **)(r+offsets[c]);
   for(unsigned i=0;i<221;++i)if(!(p[i]>=.99f&&p[i]<8.0f))return 14;
   if(fwrite(p,221*4,1,out)!=1)return 15;
  }
  printf("PASS_STOCK_LSC_FRAME cct=%u gainQ8=%u lux=%f scale=%f\n",s->cct,s->gain,s->lux,scale);
 }
 if(fclose(out))return 16;
 printf("PASS_NATIVE_ORIGINAL_LSC allocations=%u frees=%u\n",allocations,frees);
 return 0;
}
