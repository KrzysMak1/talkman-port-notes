/* Offline replay of measured Bayer histograms in an isolated ARM process.
 * Never opens camera nodes, issues hardware commands or changes exposure.
 */
#define main calibration_worker_main
#include "../camera-lsc-20261105/native_lsc_worker.c"
#undef main
#include "original_histogram_engine.h"
int main(int argc,char **argv) {
 if(argc!=4)return 64;front_mode=atoi(argv[1]);if(front_mode<0||front_mode>1)return 65;
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 66;
 struct original_histogram_engine e={0};if(original_histogram_construct(&e))return 67;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 68;
 struct original_histogram_request q;unsigned n=0;
 while(fread(&q,1,sizeof(q),in)==sizeof(q)){
  struct original_histogram_result r={0};r.status=original_histogram_frame(&e,&q,&r);
  if(fwrite(&r,sizeof(r),1,out)!=1)return 69;
  printf("ORIGINAL_GLOBAL_HISTOGRAM sensor=%d sample=%u status=%u p9707=%g p05=%g mean=%g motor_output=false exposure_output=false\n",front_mode,n++,r.status,r.analysis.statistics[1],r.analysis.statistics[5],r.analysis.statistics[6]);
 }
 if(ferror(in)||!feof(in)||fclose(in)||fclose(out))return 70;
 return n?0:71;
}
