#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <dlfcn.h>
#include "clark_sensor_abi.h"
int main(int argc,char **argv) {
 if(argc!=2)return 2;
 void *candidate=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);
 if(!candidate){fprintf(stderr,"%s\n",dlerror());return 3;}
 struct ducati_sensor_lib *(*open)(void)=dlsym(candidate,"sensor_open_lib");
 uint32_t (*get)(void)=dlsym(candidate,"talkman_sensor_gain_q8");
 uint64_t (*components)(void)=dlsym(candidate,"talkman_sensor_components_q8");
 if(!open||!get||!components)return 4;
 struct ducati_sensor_lib *lib=open();if(!lib)return 5;
 void *original=dlopen("/vendor/lib/libmmcamera_mot_imx230_clark.so",RTLD_NOW|RTLD_LOCAL);
 void *original_open=dlsym(original,"sensor_open_lib");Dl_info info;
 if(!original_open||!dladdr(original_open,&info))return 6;
 int (*calculate)(float,uint32_t,struct ducati_exposure *)=(void *)((uintptr_t)info.dli_fbase+0x10e9);
 float gains[]={1.f,2.f,4.f,8.f,16.f,32.f};
 for(unsigned i=0;i<6;++i) {
  struct ducati_exposure a={0},b={0};uint32_t lines=1000;
  if(calculate(gains[i],lines,&a)||lib->exposure.calculate(gains[i],lines,&b)||memcmp(&a,&b,sizeof(a)))return 7;
  struct ducati_reg entries[700];struct ducati_setting setting={.regs=entries};
  if(lib->exposure.fill(b.register_gain,b.sensor_digital_gain,lines,4150,0,0,&setting))return 8;
  uint32_t expected=(unsigned)(b.sensor_real_gain*b.sensor_real_digital_gain*256.f+.5f);
  printf("GAIN requested=%.1f analogReg=%u digitalReg=%u exactSensorQ8=%u published=%u\n",gains[i],b.register_gain,b.sensor_digital_gain,expected,get());
  if(get()!=expected||get()<256)return 9;
  uint64_t pair=components();
  if((uint32_t)(pair>>32)!=(uint32_t)(b.sensor_real_gain*256.f+.5f)||
     (uint32_t)pair!=(uint32_t)(b.sensor_real_digital_gain*256.f+.5f))return 10;
 }
 puts("PASS_REAL_SENSOR_GAIN six real original calculations and matching exposure-register programs; calculator outputs byte-identical");return 0;
}
