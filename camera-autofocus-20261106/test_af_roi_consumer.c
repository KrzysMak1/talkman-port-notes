/* Actual vendor consumer and original worker; simulated lens/BF only.
 * Expected windows independently execute the original PE via Unicorn.
 */
#define main original_center_consumer_main
#include "test_af_live_consumer.c"
#undef main
int main(int argc,char **argv){
 if(argc!=5)return 2;
 void *h=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!h){puts(dlerror());return 3;}
 void *(*init)(void *)=dlsym(h,"af_init");void (*destroy)(void *)=dlsym(h,"af_destroy");
 int (*set)(void *,void *,void *)=dlsym(h,"af_set_parameters");void (*process)(void *,void *,void *)=dlsym(h,"af_process");
 void *profile=dlopen("/vendor/lib/libactuator_talkman_bu24210_camera.so",RTLD_NOW|RTLD_LOCAL);
 void *(*pdata)(void)=profile?dlsym(profile,"talkman_bu24210_camera_af_algo_open_lib"):NULL;
 void *chroma=dlopen("/vendor/lib/libchromatix_mot_imx230_default_video.so",RTLD_NOW|RTLD_LOCAL);
 void *common=dlopen("/vendor/lib/libchromatix_mot_imx230_common.so",RTLD_NOW|RTLD_LOCAL);
 void *(*main_data)(void)=chroma?dlsym(chroma,"load_chromatix"):NULL;
 void *(*common_data)(void)=common?dlsym(common,"load_chromatix"):NULL;
 if(!init||!destroy||!set||!process||!pdata||!main_data||!common_data)return 4;
 FILE *expected=fopen(argv[4],"rb");if(!expected)return 5;
 for(unsigned scene=0;scene<6;++scene){
  uint32_t e[10];if(fread(e,sizeof(e),1,expected)!=1)return 6;
  warming=1;callback_success=1;physical=901;moves=0;
  uint8_t *obj=init(NULL);if(!obj)return 7;
  uint32_t p[128]={2,0,0,0,(uintptr_t)pdata(),1,640,480},out[0xc90/4]={0};set(p,out,obj);
  memset(p,0,sizeof(p));p[0]=1;p[2]=(uintptr_t)main_data();p[3]=(uintptr_t)common_data();p[6]=640;p[7]=480;set(p,out,obj);
  memset(p,0,sizeof(p));p[0]=3;set(p,out,obj);
  memset(p,0,sizeof(p));p[0]=23;p[2]=0x1234;p[3]=(uintptr_t)callback;set(p,out,obj);
  if(read_parameter(argv[2],p)||!set(p,out,obj)||read_parameter(argv[3],p)||!set(p,out,obj))return 8;
  memset(p,0,sizeof(p));p[0]=9;p[2]=2;set(p,out,obj);
  memset(p,0,sizeof(p));p[0]=13;p[2]=1;p[3]=scene?2:0;p[5]=scene?1:0;
  for(unsigned i=0;i<4;++i)((uint16_t *)((uint8_t *)p+24))[i]=(uint16_t)e[i];
  set(p,out,obj);warming=0;*(uint32_t *)(obj+0x10d4)=673;
  memset(p,0,sizeof(p));p[0]=6;if(!set(p,out,obj)||!(out[2]&256))return 9;
  uint8_t config[0xf8];memcpy(config,(uint8_t *)out+0x83c,sizeof(config));
  struct talkman_bf_frame bf={0};uint32_t header[7]={4,0,0,0,0,(uintptr_t)&bf,0};
  int found=0,focused=0;
  for(unsigned frame=1;frame<140;++frame){
   header[1]=frame;*(uint32_t *)(obj+0x5984)=frame;
   bf.config_id=*(uint32_t *)config;bf.h=*(uint32_t *)(config+0xec);bf.v=*(uint32_t *)(config+0xf0);
   const uint16_t *r=(const void *)(config+8);
   uint32_t pixels=((r[2]/bf.h)&~1u)*((r[3]/bf.v)&~1u);
   int64_t d=(int32_t)physical-1100,contrast=1000000-d*d*4;if(contrast<1000)contrast=1000;
   for(unsigned c=0;c<4;++c)for(unsigned i=0;i<bf.h*bf.v;++i){bf.count[c][i]=pixels/4;bf.sum[c][i]=128*pixels/4;bf.sharp[c][i]=contrast;}
   process(header,out,obj);
   if(out[2]&256)memcpy(config,(uint8_t *)out+0x83c,sizeof(config));
   r=(const void *)(config+8);
   if(r[0]==e[4]&&r[1]==e[5]&&r[2]==e[6]&&r[3]==e[7]&&*(uint32_t *)(config+0xec)==e[8]&&*(uint32_t *)(config+0xf0)==e[9])found=1;
   if(*(uint32_t *)(obj+0xc)==1){focused=1;break;}
   usleep(25000);
  }
  if(!found||!focused){const uint16_t *r=(const void *)(config+8);printf("FAIL_ROI scene=%u found=%d focused=%d actual=%u/%u/%u/%u expected=%u/%u/%u/%u\n",scene,found,focused,r[0],r[1],r[2],r[3],e[4],e[5],e[6],e[7]);return 10;}
  printf("PASS_ORIGINAL_ROI scene=%u camif=%u/%u/%u/%u window=%u/%u/%u/%u grid=%ux%u physical=%u software_moves=%u hardware=false\n",scene,e[0],e[1],e[2],e[3],e[4],e[5],e[6],e[7],e[8],e[9],physical,moves);
  destroy(obj);
 }
 fclose(expected);puts("PASS_ORIGINAL_ROI_CONSUMER original_PE_expected_windows=true hardware_access=false");return 0;
}
