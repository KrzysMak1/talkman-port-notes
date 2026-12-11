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
