/* Actual vendor AF utility consuming the proven callback ABI, with a recording
 * callback replacing hardware. Also checks its unsafe DAC-failure acknowledgement.
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>
#include "native_af_abi.h"
static uint32_t target;static unsigned seen;static int callback_result=1,warming,relative,relative_direction;
static int recording(void *p,int32_t port){
 const uint32_t *out=p;const struct talkman_native_af_move *m=(const void *)((const uint8_t *)p+0x3c);
 if(warming)return 1;
 if(relative){
  if(port!=0x1234||out[2]!=16||m->use_dac||m->direction!=(uint32_t)relative_direction||m->steps!=10||m->current_index!=673)return 0;
  ++seen;return callback_result;
 }
 if(port!=0x1234||out[2]!=16||!m->use_dac||m->position[0]!=target||m->delay_us[0]!=20000||m->intervals!=1)return 0;
 ++seen;return callback_result;
}
int main(int argc,char **argv){
 /* The camera daemon already exports the real Android sensor library globally. */
 void *sensors=dlopen("/system/lib/libsensor.so",RTLD_NOW|RTLD_GLOBAL);
 if(!sensors){printf("sensor dependency=%s\n",dlerror());return 6;}
 void *h=dlopen(argc>1?argv[1]:"/vendor/lib/libmmcamera2_q3a_core.so",RTLD_NOW|RTLD_LOCAL);
 if(!h){printf("dlopen=%s\n",dlerror());return 2;}
 void *(*init)(void *)=dlsym(h,"af_init");void (*destroy)(void *)=dlsym(h,"af_destroy");
 void (*update)(void *,uint32_t,void *)=dlsym(h,"af_util_update_output_data");
 if(!init||!destroy||!update)return 3;
 const void *move_done=(void *)((uintptr_t)dlsym(h,"af_util_move_lens_done")&~(uintptr_t)1);
 if(!move_done)return 10;
 int fixed=!memcmp(move_done,"\x73\xb5\x0d\x46",4);
 if(argc>2&&!strcmp(argv[2],"bridge"))fixed=1; /* Prefix relocated into checked trampoline; behavioral cases below still required. */
 if(!fixed&&memcmp(move_done,"\x70\xb5\x82\xb0",4))return 11;
 uint8_t *object=init(NULL);if(!object)return 4;
 void *profile=dlopen("/vendor/lib/libactuator_talkman_bu24210_camera.so",RTLD_NOW|RTLD_LOCAL);
 void *(*profile_data)(void)=profile?dlsym(profile,"talkman_bu24210_camera_af_algo_open_lib"):NULL;
 if(!profile_data)return 7;
 void *chroma=dlopen("/vendor/lib/libchromatix_mot_imx230_default_video.so",RTLD_NOW|RTLD_LOCAL);
 void *common=dlopen("/vendor/lib/libchromatix_mot_imx230_common.so",RTLD_NOW|RTLD_LOCAL);
 void *(*main_data)(void)=chroma?dlsym(chroma,"load_chromatix"):NULL;
 void *(*common_data)(void)=common?dlsym(common,"load_chromatix"):NULL;
 int (*set)(void *,void *,void *)=dlsym(h,"af_set_parameters");
 if(!main_data||!common_data||!set)return 8;
 uint32_t param[128]={2,0,0,0,(uintptr_t)profile_data(),1,640,480},output[0xc90/4]={0};
 warming=1;
 set(param,output,object);
 memset(param,0,sizeof(param));param[0]=1;param[2]=(uintptr_t)main_data();param[3]=(uintptr_t)common_data();param[6]=640;param[7]=480;set(param,output,object);
 memset(param,0,sizeof(param));param[0]=3;set(param,output,object);
 memset(param,0,sizeof(param));param[0]=23;param[2]=0x1234;param[3]=(uintptr_t)recording;set(param,output,object);
 warming=0;
 uint32_t positions[]={621,901,1114,1190,1300,1481};
 for(unsigned i=0;i<7;++i){
  target=positions[i%6];callback_result=i<6;
  struct talkman_native_af_move m={.move=1,.use_dac=1,.position={target},.delay_us={20000},.intervals=1};
  memcpy(object+0x34f0,&m,sizeof(m));update(object,16,&m);
  uint32_t expected=(i==6&&fixed)?1481:target;
  if(seen!=i+1||*(uint32_t *)(object+0x10d4)!=expected)return 5;
 }
 relative=1;
 for(unsigned i=0;i<4;++i){
  relative_direction=i&1;callback_result=i<2;*(uint32_t *)(object+0x10d4)=673;
  struct talkman_native_af_move m={.move=1,.direction=relative_direction,.steps=10,.current_index=673};
  memcpy(object+0x34f0,&m,sizeof(m));update(object,16,&m);
  uint32_t expected=callback_result?(relative_direction?683:663):673;
  if(seen!=i+8||*(uint32_t *)(object+0x10d4)!=expected)return 9;
 }
 destroy(object);dlclose(common);dlclose(chroma);dlclose(profile);dlclose(h);dlclose(sensors);
 printf("PASS_ACTUAL_NATIVE_AF_CONSUMER raw_DAC_cases=6 relative_success_and_failure=4 failed_DAC_keeps_previous_position=%s hardware_access=false\n",fixed?"true":"false");
 return 0;
}
