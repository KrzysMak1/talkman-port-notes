/* Isolated original Windows math, recorded BG/BHIST only; no HAL input. */
#define main original_lsc_worker_main
#include "../android/device/msft/talkman/camera/windows_lsc/native_lsc_worker.c"
#undef main
#include "../android/device/msft/talkman/camera/windows_awb/original_awb_engine.h"
int main(int argc,char **argv){
 if(argc!=4)return 2;front_mode=atoi(argv[1]);
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 struct original_awb_engine e={0};if(original_awb_construct(&e)||original_awb_reset(&e))return 4;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 5;
 struct talkman_awb_request q;unsigned n=0;
 while(fread(&q,sizeof(q),1,in)==1){if(original_awb_reset(&e))return 9;struct talkman_awb_reply r={.magic=q.magic,.sequence=q.sequence,.frame=q.frame};r.status=original_awb_frame(&e,&q,&r);if(fwrite(&r,sizeof(r),1,out)!=1)return 6;++n;if(r.status){fprintf(stderr,"REJECTED mode=%u kelvin=%u status=%u\n",q.windows_mode,q.kelvin,r.status);return 7;}}
 if(ferror(in)||fclose(in)||fclose(out))return 8;
 printf("PASS_KELVIN_MATH sensor=%d cases=%u hardware_access=false\n",front_mode,n);return 0;
}
