/* Isolated original solver test. No camera/HAL sockets or hardware nodes. */
#define main original_lsc_worker_main
#include "../android/device/msft/talkman/camera/windows_lsc/native_lsc_worker.c"
#undef main
#include "../android/device/msft/talkman/camera/windows_awb/original_awb_engine.h"
int main(int argc,char **argv){
 if(argc!=4)return 2;front_mode=atoi(argv[1]);if(front_mode<0||front_mode>1)return 3;
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 4;
 struct original_awb_engine e={0};if(original_awb_construct(&e))return 5;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 6;
 struct talkman_awb_request q,first;struct talkman_awb_reply first_reply={0};unsigned n=0;struct timespec start,end;clock_gettime(CLOCK_MONOTONIC,&start);
 while(fread(&q,sizeof(q),1,in)==1){
  struct talkman_awb_reply r={.magic=q.magic,.sequence=q.sequence,.frame=q.frame};
  r.status=original_awb_frame(&e,&q,&r);if(!n){first=q;first_reply=r;}if(fwrite(&r,sizeof(r),1,out)!=1)return 7;++n;
 }
 clock_gettime(CLOCK_MONOTONIC,&end);if(ferror(in)||fclose(in)||fclose(out))return 8;
 unsigned baseline=allocations-frees;
 for(unsigned i=0;i<12;++i){
  struct talkman_awb_reply r={0};if(original_awb_reset(&e)||original_awb_frame(&e,&first,&r)||
   memcmp(r.original_output,first_reply.original_output,112)||r.grid_fnv!=first_reply.grid_fnv||allocations-frees!=baseline)return 9;
 }
 for(unsigned bad=0;bad<20;++bad){
  q=first;struct talkman_awb_reply rejected={0};
  switch(bad){
   case 0:q.magic=0;break;case 1:q.version=1;break;case 2:q.frame=0;break;
   case 3:q.exposure_us=0;break;case 4:q.analog_q8=front_mode?4097:2049;break;
   case 5:q.digital_q8=0;break;case 6:q.preview_control=2;break;
   case 7:q.gain_cap_q8=255;break;case 8:q.reserved=1;break;
   case 9:q.grid.h=63;break;case 10:q.grid.pixels++;break;
   case 11:q.grid.count[0][0]=q.grid.pixels;break;
   case 12:q.grid.sum[0][0]=q.grid.count[0][0]*255u+1;break;
   case 13:memset(q.histogram[0],0,sizeof(q.histogram[0]));break;
   case 14:q.grid.maximum[0]=256;break;
   case 15:q.windows_mode=7;break;case 16:q.kelvin=4500;break;
   case 17:q.windows_mode=6;q.kelvin=4500;break;case 18:q.windows_mode=6;q.kelvin=0;break;case 19:q.version=3;break;
  }
  if(!original_awb_frame(&e,&q,&rejected)||allocations-frees!=baseline)return 10;
 }
 printf("PASS_ORIGINAL_AWB sensor=%d cases=%u invalid_rejected=20 reset_replays=12 milliseconds=%.3f hardware_access=false\n",front_mode,n,(end.tv_sec-start.tv_sec)*1000.+(end.tv_nsec-start.tv_nsec)/1e6);return 0;
}
