/* Isolated real old/new sensor library calculation, no hardware access. */
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "../android/device/msft/talkman/camera/sensors/ducati/ducati_clark_abi.h"
#include "../android/device/msft/talkman/camera/sensors/imx230_long_exposure/gain_snapshot.h"
int main(int argc,char **argv){
 if(argc!=3)return 2;void *old=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL),*new=dlopen(argv[2],RTLD_NOW|RTLD_LOCAL);
 if(!old||!new){fprintf(stderr,"%s\n",dlerror());return 3;}
 struct ducati_sensor_lib *(*open_old)(void)=dlsym(old,"sensor_open_lib"),*(*open_new)(void)=dlsym(new,"sensor_open_lib");
 int(*snapshot)(struct talkman_gain_snapshot *)=dlsym(new,"talkman_ducati_gain_snapshot_v1");if(!open_old||!open_new||!snapshot)return 4;
 struct ducati_sensor_lib *a=open_old(),*b=open_new();struct talkman_gain_snapshot snap;
 if(!snapshot(&snap)||snapshot(NULL)==0)return 5;
 const float gains[]={1,1.01f,1.5f,2,3,4,7.9f,8,15,16,32};const uint32_t lines[]={1,200,32768,65526,65535};unsigned n=0;
 for(unsigned g=0;g<sizeof(gains)/sizeof(gains[0]);++g)for(unsigned l=0;l<5;++l){
  struct ducati_exposure x={0},y={0};if(a->exposure.calculate(gains[g],lines[l],&x)||b->exposure.calculate(gains[g],lines[l],&y)||memcmp(&x,&y,sizeof(x)))return 6;
  struct ducati_reg ar[16]={{0}},br[16]={{0}};struct ducati_setting as={.regs=ar},bs={.regs=br};
  if(a->exposure.fill(x.register_gain,x.sensor_digital_gain,x.line_count,1000,0,0,&as)||b->exposure.fill(y.register_gain,y.sensor_digital_gain,y.line_count,1000,0,0,&bs))return 7;
  if(as.size!=8||bs.size!=8||memcmp(ar,br,8*sizeof(*ar))||as.addr_type!=bs.addr_type||as.data_type!=bs.data_type||snapshot(&snap))return 8;
  if(snap.version!=1||snap.analog_q8!=65536u/(256u-y.register_gain)||snap.digital_q8!=256||snap.lines!=y.line_count||!snap.monotonic_us)return 9;++n;
 }
 printf("PASS_FRONT_SNAPSHOT cases=%u unchanged_calculator_and_all_8_registers=true hardware_access=false\n",n);return 0;
}
