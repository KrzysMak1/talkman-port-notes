/* Math-only test, including a deliberately incomplete target-only baseline. */
#define main saved_lsc_worker_main
#include "native_lsc_worker.c"
#undef main
#include "../windows_awb/original_awb_engine.h"
#ifndef BASELINE_TARGET
#include "../windows_gamma/original_gamma_engine.h"
#endif
int main(int argc,char **argv) {
 if(argc!=3)return 64;front_mode=!strcmp(argv[1],"front");
 if(!front_mode&&strcmp(argv[1],"rear"))return 64;
 if(!load_image("/vendor/etc/camera/windows-iq-mapped.bin"))return 65;
 struct original_awb_engine wb={0};if(original_awb_construct(&wb))return 66;
 (void)original_awb_frame;(void)original_awb_reset;
 unsigned gains[][2]={{256,256},{256,256},{256,256},{2048,256},{2048,256},{2048,256},{2048,256},{2048,256},{2048,1024},{2048,1024},{2048,1024},{2048,1024},{2048,1024},{512,256},{512,256},{512,256},{512,256},{512,256}};
 float evs[]={0,1,-1};FILE *out=fopen(argv[2],"wb");if(!out)return 67;
 unsigned char raw[256];uint16_t vfe[768];
#ifdef BASELINE_TARGET
 uintptr_t core=FN(f0,0x4b6930)();
#else
 struct original_gamma_engine gamma={0};
#endif
 for(unsigned flag=0;flag<2;flag++)for(unsigned k=0;k<2;k++)for(unsigned v=0;v<3;v++){
#ifndef BASELINE_TARGET
  if(original_gamma_construct(&gamma,wb.tuning+0x500))return 68;
#endif
  for(unsigned f=0;f<18;f++){
#ifdef BASELINE_TARGET
   (void)evs;uintptr_t t=wb.tuning+0x500;unsigned offset=gains[f][1]>256?0x4c:0x1c;
   unsigned n=*(uint8_t *)(t+offset);uintptr_t steps=*(uintptr_t *)(t+offset+4),values=*(uintptr_t *)(t+(offset==0x4c?0x68:0x64));
   unsigned g=FN(f4,0x4b699c)(n,steps,values,offset==0x4c?gains[f][1]:gains[f][0]);if(g<20)g=20;
   FN(f6,0x4b6ac4)(core,(uintptr_t)raw,256,8,g,255);
   for(unsigned c=0;c<3;c++)for(unsigned i=0;i<256;i++)vfe[c*256+i]=(raw[i]*257u)>>4;
#else
   struct original_gamma_input q={gains[f][0],gains[f][1],flag,k?255:0,evs[v]};
   if(original_gamma_frame(&gamma,&q,raw,vfe))return 69;
#endif
   if(fwrite(raw,1,sizeof(raw),out)!=sizeof(raw)||fwrite(vfe,1,sizeof(vfe),out)!=sizeof(vfe))return 70;
  }
#ifndef BASELINE_TARGET
  original_gamma_destroy(&gamma);
#endif
 }
 if(fclose(out))return 71;puts("TEMPORAL_GAMMA_NATIVE 216frames no live ISP changes");return 0;
}
