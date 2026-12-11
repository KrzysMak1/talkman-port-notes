/* Actual patched vendor library + actual isolated original controller.
 * ISP frames and actuator feedback are software fixtures. No camera nodes.
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <stdlib.h>
#include <dlfcn.h>
#include "af_geometry.h"
#include "native_af_abi.h"
static int warming=1,callback_success=1;static uint32_t physical=901,moves;
static int callback(void *p,int32_t port){
 if(warming)return 1;
 const uint32_t *out=p;const struct talkman_native_af_move *m=(const void *)((const uint8_t *)p+0x3c);
 if(port!=0x1234||out[2]!=16||!m->use_dac||m->position[0]<621||m->position[0]>1481||m->intervals!=1||m->delay_us[0]>50000||m->current_index>999)return 0;
 ++moves;if(callback_success)physical=m->position[0];return callback_success;
}
static int read_parameter(const char *path,uint32_t p[128]){
 FILE *f=fopen(path,"rb");if(!f)return -1;memset(p,0,512);int bad=fread(p,1,128,f)!=128;fclose(f);return bad;
}
int main(int argc,char **argv){
 if(argc!=4)return 64;
 void *h=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!h){puts(dlerror());return 65;}
 void *(*init)(void *)=dlsym(h,"af_init");void (*destroy)(void *)=dlsym(h,"af_destroy");
 int (*set)(void *,void *,void *)=dlsym(h,"af_set_parameters");void (*process)(void *,void *,void *)=dlsym(h,"af_process");
 if(!init||!destroy||!set||!process)return 66;
 uint8_t *obj=init(NULL);if(!obj)return 67;
 void *profile=dlopen("/vendor/lib/libactuator_talkman_bu24210_camera.so",RTLD_NOW|RTLD_LOCAL);
 void *(*pdata)(void)=profile?dlsym(profile,"talkman_bu24210_camera_af_algo_open_lib"):NULL;
 void *chroma=dlopen("/vendor/lib/libchromatix_mot_imx230_default_video.so",RTLD_NOW|RTLD_LOCAL);
 void *common=dlopen("/vendor/lib/libchromatix_mot_imx230_common.so",RTLD_NOW|RTLD_LOCAL);
 void *(*main_data)(void)=chroma?dlsym(chroma,"load_chromatix"):NULL;
 void *(*common_data)(void)=common?dlsym(common,"load_chromatix"):NULL;
 if(!pdata||!main_data||!common_data)return 68;
 uint32_t p[128]={2,0,0,0,(uintptr_t)pdata(),1,640,480},out[0xc90/4]={0};set(p,out,obj);
 memset(p,0,sizeof(p));p[0]=1;p[2]=(uintptr_t)main_data();p[3]=(uintptr_t)common_data();p[6]=640;p[7]=480;set(p,out,obj);
 memset(p,0,sizeof(p));p[0]=3;set(p,out,obj);
 memset(p,0,sizeof(p));p[0]=23;p[2]=0x1234;p[3]=(uintptr_t)callback;set(p,out,obj);
 if(read_parameter(argv[2],p)||!set(p,out,obj)||read_parameter(argv[3],p)||!set(p,out,obj))return 69;
 memset(p,0,sizeof(p));p[0]=9;p[2]=2;set(p,out,obj);warming=0;
 *(uint32_t *)(obj+0x10d4)=673;
 memset(p,0,sizeof(p));p[0]=6;if(!set(p,out,obj))return 70;
 if(!(out[2]&256)){printf("no original configuration mode=%u generation=%u status=%u\n",*(uint32_t *)(obj+0x3d5c),*(uint32_t *)(obj+0x3c18),*(uint32_t *)(obj+0xc));return 71;}
 uint8_t config[0xf8];memcpy(config,(uint8_t *)out+0x83c,sizeof(config));
 uint32_t generation=*(uint32_t *)config;unsigned H=*(uint32_t *)(config+0xec),V=*(uint32_t *)(config+0xf0);
 const uint16_t *roi=(const void *)(config+8);uint32_t pixels=((roi[2]/H)&~1u)*((roi[3]/V)&~1u);
 printf("WINDOWS_CONFIG generation=%u ROI=%u/%u/%u/%u grid=%ux%u pixels=%u\n",generation,roi[0],roi[1],roi[2],roi[3],H,V,pixels);
 if(H!=14||V!=14||!pixels)return 72;
 /* Real Camera2 repeats these unchanged controls. They must not cancel an
  * in-progress Windows search (enum12 is BESTSHOT, not STOP in this ELF).
  */
 memset(p,0,sizeof(p));p[0]=12;set(p,out,obj);
 memset(p,0,sizeof(p));p[0]=9;p[2]=2;set(p,out,obj);
 memset(p,0,sizeof(p));p[0]=14;set(p,out,obj);
 if(*(uint32_t *)(obj+0xc)!=3)return 77;
 struct talkman_bf_frame bf={.config_id=1,.h=H,.v=V};uint32_t header[7]={4,0,0,0,0,(uintptr_t)&bf,0};
 unsigned before=moves;int focused=0;
 for(unsigned frame=1;frame<=180;++frame){
  header[1]=frame;*(uint32_t *)(obj+0x5984)=frame;
  bf.config_id=frame<5?0:generation;
  int64_t d=(int32_t)physical-1100,contrast=1000000-d*d*4;if(contrast<1000)contrast=1000;
  for(unsigned c=0;c<4;++c)for(unsigned i=0;i<H*V;++i){bf.count[c][i]=pixels/4;bf.sum[c][i]=128*pixels/4;bf.sharp[c][i]=(uint64_t)contrast;}
  if(frame==5)bf.count[2][0]--; /* reject unsupported per-plane counts */
  process(header,out,obj);
  if(frame<=5&&moves!=before)return 73;
  if(out[2]&256){memcpy(config,(uint8_t *)out+0x83c,sizeof(config));generation=*(uint32_t *)config;}
  if(*(uint32_t *)(obj+0xc)==1&&frame>5){focused=1;printf("WINDOWS_FOCUSED frame=%u physical=%u moves=%u\n",frame,physical,moves);break;}
  usleep(25000);
 }
 if(!focused||physical<621||physical>1481||!moves)return 74;
 /* Failed physical move must keep the last ACKed position and restore native
  * geometry; start from another known settled software position to force it.
  */
 uint32_t last_acked=physical;if(last_acked==901)return 75;
 callback_success=0;memset(p,0,sizeof(p));p[0]=6;set(p,out,obj);
 if(physical!=last_acked||*(uint32_t *)(obj+0xc)!=2)return 75;
 callback_success=1;memset(p,0,sizeof(p));p[0]=6;set(p,out,obj);
 usleep(6100000);memset(p,0,sizeof(p));p[0]=27;p[2]=200;set(p,out,obj);
 if(*(uint32_t *)(obj+0xc)!=2||!(out[2]&256))return 76;
 destroy(obj);dlclose(common);dlclose(chroma);dlclose(profile);dlclose(h);
 puts("PASS_REAL_AF_INTEGRATION original_controller=true original_window=14x14 generation_and_pixel_checks=true failed_actuator_ACK_restores_native=true missing_statistics_SOF_watchdog=true hardware_access=false");return 0;
}
