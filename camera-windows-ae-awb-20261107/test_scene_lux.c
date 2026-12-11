/* Explicit recorded histogram/exposure SOFTWARE fixtures only. No hardware. */
#define main original_lsc_worker_main
#include "../android/device/msft/talkman/camera/windows_lsc/native_lsc_worker.c"
#undef main
#include "../android/device/msft/talkman/camera/windows_af/original_histogram_engine.h"
#include "../android/device/msft/talkman/camera/windows_af/original_scene_lux.h"
struct input {struct original_histogram_request histogram;uint32_t exposure;};
struct output {uint32_t status;struct original_scene_lux_result lux;uint32_t cdf[3][256];};
_Static_assert(sizeof(struct output)==3108,"lux fixture output ABI");
int main(int argc,char **argv){
 if(argc!=4)return 2;front_mode=atoi(argv[1]);if(front_mode<0||front_mode>1)return 3;
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 4;
 struct original_histogram_engine e={0};if(original_histogram_construct(&e))return 5;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 6;
 struct input q;unsigned n=0;
 while(fread(&q,sizeof(q),1,in)==1){
  struct original_histogram_result histogram={0};struct output r={0};
  r.status=original_histogram_frame(&e,&q.histogram,&histogram);
  if(!r.status){memcpy(r.cdf,histogram.cdf,sizeof(r.cdf));r.status=original_scene_lux(r.cdf,q.exposure,&r.lux);}
  if(fwrite(&r,sizeof(r),1,out)!=1)return 7;++n;
 }
 if(ferror(in)||fclose(in)||fclose(out))return 8;
 printf("PASS_ORIGINAL_SCENE_LUX sensor=%d cases=%u hardware_access=false\n",front_mode,n);return 0;
}
