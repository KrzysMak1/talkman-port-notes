/* Isolated original/candidate calculator+register-list comparison. Never opens
 * a device node or sends registers to a sensor. Every process loads one wrapper. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "../android/device/msft/talkman/camera/sensors/imx230_long_exposure/clark_sensor_abi.h"
#include "../android/device/msft/talkman/camera/sensors/imx230_long_exposure/gain_snapshot.h"
static unsigned fnv(const void *p,unsigned n){const unsigned char *b=p;unsigned h=2166136261u;while(n--)h=(h^*b++)*16777619u;return h;}
int main(int argc,char **argv){
 if(argc!=2&&argc!=3)return 2;int front=argc==3;void *h=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!h){puts(dlerror());return 3;}
 struct ducati_sensor_lib *(*open)(void)=dlsym(h,"sensor_open_lib");assert(open);struct ducati_sensor_lib *lib=open();assert(lib&&lib->aec.max_linecount==(front?65526u:398407u));
 int(*get)(struct talkman_gain_snapshot *)=dlsym(h,front?"talkman_ducati_gain_snapshot_v1":"talkman_sensor_gain_snapshot_v1");assert(get);
 int(*get2)(struct talkman_exposure_program *)=dlsym(h,front?"talkman_ducati_exposure_program_v2":"talkman_sensor_exposure_program_v2");
 const unsigned lines[]={1,995,1991,65515,65516,79682,99602,199204,398407};const float gains[]={1,2,8,16};
 for(unsigned g=0;g<4;++g)for(unsigned i=0;i<9;++i){
  struct ducati_exposure e={0};assert(!lib->exposure.calculate(gains[g],lines[i],&e));
  struct ducati_reg regs[700];memset(regs,0xa5,sizeof(regs));struct ducati_setting s={.regs=regs};unsigned fll=lines[i]+20;if(fll<4150)fll=4150;
  assert(!lib->exposure.fill(e.register_gain,e.sensor_digital_gain,e.line_count,fll,0,0,&s));assert(s.regs==regs&&s.size==(front?8:17));
  struct talkman_gain_snapshot v1;assert(!get(&v1)&&v1.version==1&&v1.lines==e.line_count);
  printf("CASE gain=%u lines=%u exposureFnv=%08x regsFnv=%08x ag=%u dg=%u requested=%u\n",g,lines[i],fnv(&e,sizeof(e)),fnv(regs,s.size*sizeof(*regs)),v1.analog_q8,v1.digital_q8,v1.requested_q8);
  if(get2){struct talkman_exposure_program p;assert(!get2(&p)&&p.version==2&&!memcmp(&p.gain,&v1,sizeof(v1)));
   unsigned off=front?1:2;assert(front?p.integration_shift==0:(regs[1].address==0x3028&&p.integration_shift==regs[1].value));
   assert(regs[off].address==0x0340&&regs[off+1].address==0x0341&&p.frame_length==regs[off].value*256u+regs[off+1].value);
   assert(regs[off+2].address==0x0202&&regs[off+3].address==0x0203&&p.coarse_lines==regs[off+2].value*256u+regs[off+3].value);
  }
 }
 printf("PASS_EXPOSURE_SNAPSHOT calculator_and_register_cases=36 extended_snapshot=%d hardware_access=false\n",!!get2);return 0;
}
