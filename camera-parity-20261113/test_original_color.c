#define main original_lsc_worker_main
#include "../android/device/msft/talkman/camera/windows_lsc/native_lsc_worker.c"
#undef main
#include "../android/device/msft/talkman/camera/windows_lsc/original_color_math.h"
int main(int argc,char **argv){
 if(argc!=4)return 2;front_mode=atoi(argv[1]);
 if(front_mode<0||front_mode>1||initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 4;
 struct color_original_request q,first={0};unsigned n=0;
 while(fread(&q,sizeof(q),1,in)==1){if(!n)first=q;struct color_reply r={.magic=q.magic,.sequence=q.sequence};r.status=calculate_original_color(&q,&r);uint32_t wb[23];if(original_color_wb(q.original_awb,wb)||fwrite(&r,sizeof(r),1,out)!=1||fwrite(wb,sizeof(wb),1,out)!=1)return 5;++n;}
 if(ferror(in)||fclose(in)||fclose(out))return 6;
 for(unsigned i=0;i<9;++i){q=first;struct color_reply r={0};uint32_t bad=0;switch(i){case 0:q.magic=0;break;case 1:q.analog_q8=255;break;case 2:q.digital_q8=0;break;case 3:memcpy(q.original_awb+24,&bad,4);break;case 4:memcpy(q.original_awb,&bad,4);break;case 5:q.original_awb[92]=254;break;case 6:bad=0x7fc00000u;memcpy(q.original_awb+96,&bad,4);break;case 7:bad=0xbf000000u;memcpy(q.original_awb+96,&bad,4);break;case 8:bad=0x3e800000u;memcpy(q.original_awb+96,&bad,4);break;}if(!calculate_original_color(&q,&r))return 7;}
 printf("PASS_ORIGINAL_COLOR_EXECUTION sensor=%d cases=%u invalid_rejected=9 hardware_access=false production=false\n",front_mode,n);return 0;
}
