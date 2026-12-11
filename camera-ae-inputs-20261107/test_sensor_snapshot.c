/* Isolated original sensor calculator/register-buffer comparison. No MCT,
 * driver nodes, I2C, live HAL socket, or hardware operations. */
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include "../android/device/msft/talkman/camera/sensors/imx230_long_exposure/clark_sensor_abi.h"
#include "../android/device/msft/talkman/camera/sensors/imx230_long_exposure/gain_snapshot.h"
#define CHECK(x) do{if(!(x)){fprintf(stderr,"FAIL line=%d case=%u\n",__LINE__,n);return 1;}}while(0)
int main(int argc,char **argv){
 unsigned n=0;if(argc!=2)return 2;
 void *original=dlopen("/vendor/lib/libmmcamera_mot_imx230_clark.so",RTLD_NOW|RTLD_LOCAL);CHECK(original);
 struct ducati_sensor_lib *(*open)(void)=dlsym(original,"sensor_open_lib");CHECK(open);
 struct ducati_sensor_lib *lib=open();CHECK(lib);
 int (*calc)(float,uint32_t,struct ducati_exposure *)=lib->exposure.calculate;
 int (*fill)(uint32_t,uint32_t,uint32_t,uint32_t,int32_t,uint32_t,struct ducati_setting *)=lib->exposure.fill;
 void *wrapper=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);CHECK(wrapper);
 open=dlsym(wrapper,"sensor_open_lib");CHECK(open);CHECK(open()==lib);
 int (*snapshot)(struct talkman_gain_snapshot *)=dlsym(wrapper,"talkman_sensor_gain_snapshot_v1");CHECK(snapshot);
 uint64_t (*components)(void)=dlsym(wrapper,"talkman_sensor_components_q8");CHECK(components);
 uint32_t (*total)(void)=dlsym(wrapper,"talkman_sensor_gain_q8");CHECK(total);
 unsigned quantized=0;
 for(n=0;n<256;++n){
  float requested=1.f+(float)n*.49f;uint32_t lines=100+n*37;
  struct ducati_exposure a={0},b={0};
  CHECK(calc(requested,lines,&a)==0&&lib->exposure.calculate(requested,lines,&b)==0);
  CHECK(!memcmp(&a,&b,sizeof(a)));
  struct ducati_reg ra[700]={0},rb[700]={0};
  struct ducati_setting sa={.regs=ra},sb={.regs=rb};
  CHECK(fill(a.register_gain,a.sensor_digital_gain,lines,lines+100,0,0,&sa)==0);
  CHECK(lib->exposure.fill(b.register_gain,b.sensor_digital_gain,lines,lines+100,0,0,&sb)==0);
  CHECK(sa.size==14&&sb.size==17&&!memcmp(ra,rb+2,14*sizeof(*ra)));
  CHECK(rb[0].address==0x0104&&rb[0].value==1&&rb[1].address==0x3028&&rb[1].value==0&&rb[16].address==0x0104&&rb[16].value==0);
  struct talkman_gain_snapshot s={0};CHECK(snapshot(&s)==0);
  CHECK(s.version==1&&s.requested_q8==(uint32_t)(requested*256.f+.5f)&&s.lines==lines&&s.monotonic_us);
  CHECK(s.analog_q8==(uint32_t)(a.sensor_real_gain*256.f+.5f)&&s.digital_q8==(uint32_t)(a.sensor_real_digital_gain*256.f+.5f));
  CHECK(components()==(((uint64_t)s.analog_q8<<32)|s.digital_q8));
  CHECK(total()==(uint32_t)(a.sensor_real_gain*a.sensor_real_digital_gain*256.f+.5f));
  quantized+=((s.analog_q8*s.digital_q8+128)/256!=s.requested_q8);
 }
 struct ducati_reg regs[700]={0};struct ducati_setting setting={.regs=regs};
 CHECK(!lib->exposure.fill(0x7fff,0x7fff,3319,4000,0,0,&setting));
 struct talkman_gain_snapshot s={0};CHECK(snapshot(&s)!=0&&s.version==0);
 CHECK(quantized>100);
 printf("PASS_SENSOR_GAIN_SNAPSHOT cases=%u quantized_requests=%u original_register_bytes_identical=%u stale_unknown_pair_rejected=true hardware_access=false\n",n,quantized,n*14*8);return 0;
}
