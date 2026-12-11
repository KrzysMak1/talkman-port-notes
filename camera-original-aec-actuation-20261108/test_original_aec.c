/* Isolated original controller replay; no HAL or hardware access. */
#define main old_main
#include "../android/device/msft/talkman/camera/windows_lsc/native_lsc_worker.c"
#undef main
#include "../android/device/msft/talkman/camera/windows_awb/original_awb_engine.h"
#include "../android/device/msft/talkman/camera/windows_aec/original_aec_engine.h"
int main(int argc,char **argv){
 if(argc!=4)return 2;front_mode=atoi(argv[1]);
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 4;
 struct original_aec_engine e={0};struct talkman_aec_request *q=malloc(sizeof(*q)),*first=malloc(sizeof(*first));struct talkman_aec_reply initial={0};unsigned count=0;
 while(fread(q,sizeof(*q),1,in)==1){struct talkman_aec_reply r={.magic=q->magic,.sequence=q->sequence,.frame=q->statistics.frame,.profile=q->profile,.generation=q->generation,.epoch=q->epoch};r.status=original_aec_frame(&e,q,&r);if(!count){*first=*q;initial=r;}if(fwrite(&r,sizeof(r),1,out)!=1)return 5;++count;if(r.status){fprintf(stderr,"AE_STATUS=%u\n",r.status);return 6;}}
 fclose(in);fclose(out);original_aec_release(&e);unsigned baseline=allocations-frees;
 for(unsigned i=0;i<50;++i){struct talkman_aec_reply r={0};if(original_aec_frame(&e,first,&r)||memcmp(r.original_AE,initial.original_AE,116)||memcmp(r.original_WB,initial.original_WB,112)||r.grid_fnv!=initial.grid_fnv)return 7;original_aec_release(&e);if(allocations-frees!=baseline){fprintf(stderr,"LEAK %u before=%u after=%u\n",i,baseline,allocations-frees);return 8;}}
 struct talkman_aec_reply valid={0};if(original_aec_frame(&e,first,&valid))return 9;
 baseline=allocations-frees;
 for(unsigned bad=0;bad<22;++bad){*q=*first;struct talkman_aec_reply r={0};
  switch(bad){case 0:q->magic=0;break;case 1:q->version=2;break;case 2:q->profile=2;break;case 3:q->limits.profile=1-q->profile;break;case 4:q->epoch=0;break;case 5:q->start_us=0;break;case 6:q->queued_us=0;break;case 7:q->locked=2;break;case 8:q->reserved[0]=1;break;case 9:q->reserved[1]=1;break;case 10:q->tail_reserved=1;break;case 11:q->ev_sixths=13;break;case 12:q->ev_sixths=-13;break;case 13:q->statistics.magic=0;break;case 14:q->statistics.sequence++;break;case 15:q->statistics.frame=0;break;case 16:q->statistics.analog_q8=0;break;case 17:q->statistics.digital_q8=0;break;case 18:q->statistics.grid.h=63;break;case 19:q->limits.version=0;break;case 20:q->limits.vt_clock++;break;case 21:q->statistics.reserved=1;break;}
  if(!original_aec_frame(&e,q,&r)||allocations-frees!=baseline){fprintf(stderr,"BAD_GUARD %u\n",bad);return 10;}
 }
 original_aec_release(&e);
 printf("PASS_ORIGINAL_AEC profile=%d frames=%u reset_replays=50 invalid_rejected=22 pool_balance=%u hardware_access=false\n",front_mode,count,baseline);return 0;
}
