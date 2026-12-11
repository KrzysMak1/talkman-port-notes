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
static int make_table(uintptr_t converted,uintptr_t ccm,const char *path) {
    uint32_t cfg[16]={0};((uint16_t *)cfg)[6]=1;((uint16_t *)cfg)[7]=1;
    uintptr_t awb=FN(f6,0x497048)(converted+0x9c,converted+0x2f4,converted+0x30c,
                               converted+0x4f8,converted+0x500,(uintptr_t)cfg);
    if(!awb)return 9;
    const uint32_t *lut=(const uint32_t *)(awb+0x2e0);
    uintptr_t curves=awb+0x3a4;
    if(*(uint8_t *)curves!=28)return 10;
    FILE *out=fopen(path,"wb");if(!out)return 11;
    /* Header v1, inclusive integer R/G and B/G response grid, Q8 responses.
     * Values are the stock PRE-WB compensation matrix (Get()+44), never the
     * post compensation Get()+4 matrix. Native ISP already applies AWB gains.
     * Real front owner NVM is supplied; frame AEC remains at its stock default. */
    uint32_t header[16]={0x314d434c,1,32,512,481,9,14,0,DCC_FNV,WIN_IMAGE_FNV,OWNER_NVM_FNV};
    if(fwrite(header,sizeof(header),1,out)!=1)return 12;
    uint32_t ae[8]={0},mode[8]={0};uint32_t checksum=2166136261u;
    for(int red=32;red<=512;++red){
        for(int blue=32;blue<=512;++blue){
            int16_t point[2]={(int16_t)red,(int16_t)blue},temperature=-1;
            uint32_t info[5]={0xffff,0,0,0,0};
            FN(f3,0x4a785c)((uintptr_t)point,(uintptr_t)info,curves);
            int i=(int8_t)info[0],j=(int8_t)(info[0]>>8);
            if(i<0||i>=28||j<0||j>=28)return 13;
            if(FN(f10,0x4a8048)(lut[0],28,256,point[0],256,point[1],~0u,~0u,
                                (uintptr_t)&temperature,0))return 14;
            uint8_t wb[128];memcpy(wb,(void *)(awb+0x1c),sizeof(wb));
            uint32_t vals[5]={(uint32_t)temperature,point[0],point[1],point[0],point[1]};
            memcpy(wb+4,vals,sizeof(vals));memcpy(wb+0x48,info,sizeof(info));
            FN(f5,0x48fef8)(ccm,(uintptr_t)ae,0,(uintptr_t)wb,(uintptr_t)mode);
            uintptr_t result=FN(f1,0x490204)(ccm);
            const int32_t *matrix=(const int32_t *)(result+44);
            for(unsigned row=0;row<3;++row){
                int64_t sum=0;
                for(unsigned col=0;col<3;++col){int v=matrix[row*3+col];if(v<-131072||v>131072)return 15;sum+=v;}
                if(sum<16000||sum>16800)return 16;
            }
            const uint8_t *bytes=(const uint8_t *)matrix;
            for(unsigned n=0;n<36;++n)checksum=(checksum^bytes[n])*16777619u;
            if(fwrite(matrix,36,1,out)!=1)return 17;
        }
        if((red&31)==0)printf("TABLE_RED_DONE %d\n",red);
    }
    header[7]=checksum;if(fseek(out,0,SEEK_SET)||fwrite(header,sizeof(header),1,out)!=1||fclose(out))return 18;
    printf("PASS ORIGINAL_WINDOWS_BASE_COLOR_TABLE checksum=%08x entries=%u\n",checksum,481u*481u);
    return 0;
}
int main(int argc,char **argv) {
    setvbuf(stdout,NULL,_IONBF,0);
    if(argc!=4 && argc!=5){fprintf(stderr,"usage: test-runtime mapped-PE.bin original-DCC.dcc [output-color-table.bin]\n");return 2;}
    if(!load_image(argv[1])){fprintf(stderr,"Original image mapping/hash check failed\n");return 3;}
    uint8_t *dcc=read_file(argv[2],DCC_SIZE);
    if(!dcc || fnv(dcc,DCC_SIZE)!=DCC_FNV)return 4;
    uintptr_t wrapper=FN(f0,0x456c88)();if(!wrapper)return 5;
    uintptr_t parser=*(uint32_t *)(wrapper+4);
    uint32_t status=FN(f4,0x49b348)(parser,(uintptr_t)dcc,DCC_SIZE,0);
    printf("FULL_DCC_STATUS %u\n",status);if(status)return 6;
    uintptr_t iq=get_block(parser,6),af=get_block(parser,0x21);
    uint8_t *owner_nvm=read_file(argv[3],1780);
    if(!owner_nvm || fnv(owner_nvm,1780)!=OWNER_NVM_FNV)return 20;
    uintptr_t converted=FN(f5,0x482848)(iq,af,(uintptr_t)owner_nvm,0,0);if(!converted)return 7;
    uintptr_t ccm=FN(f3,0x48f844)(converted+4,0,0);if(!ccm)return 8;
    if(argc==5)return make_table(converted,ccm,argv[4]);
    uint32_t ae[8]={1,256,256},mode[8]={0};
    const uint8_t points[]={0,3,6,10,14,18,22,27};
    const float weights[3][4]={{1,0,0,0},{0,0,1,0},{.5f,0,.5f,0}};
    for(unsigned k=0;k<sizeof(points);++k)for(unsigned w=0;w<3;++w){
        uint8_t wb[128]={0};uint32_t unity=256;
        memcpy(wb+4,&unity,4);memcpy(wb+8,&unity,4);memcpy(wb+12,&unity,4);
        wb[0x48]=points[k];wb[0x49]=points[k];memcpy(wb+0x4c,weights[w],16);
        FN(f5,0x48fef8)(ccm,(uintptr_t)ae,0,(uintptr_t)wb,(uintptr_t)mode);
        uintptr_t result=FN(f1,0x490204)(ccm);
        const int32_t *coeff=(const int32_t *)(result+4);
        printf("CCM %u %u",points[k],w);
        for(unsigned j=0;j<9;++j)printf(" %d",coeff[j]);
        puts("");
    }
    printf("PASS ORIGINAL_WINDOWS_MATH_NATIVE_ARM allocations=%u frees=%u\n",allocations,frees);
    return 0;
}
