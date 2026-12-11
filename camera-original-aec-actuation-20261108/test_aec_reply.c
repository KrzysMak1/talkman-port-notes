/* Isolated protocol guard test; no sensor/HAL requests are made. */
#include "../android/device/msft/talkman/camera/windows_aec/aec_live.c"
int main(int argc,char **argv){
 if(argc!=3)return 2;FILE *in=fopen(argv[1],"rb"),*out=fopen(argv[2],"rb");if(!in||!out)return 3;
 struct talkman_aec_request *q=malloc(sizeof(*q));struct talkman_aec_reply r;
 if(fread(q,sizeof(*q),1,in)!=1||fread(&r,sizeof(r),1,out)!=1||!reply_valid(q,&r))return 4;
 for(unsigned bad=0;bad<22;++bad){struct talkman_aec_reply b=r;uint32_t value=0;uint16_t ag=0;
  switch(bad){case 0:b.magic++;break;case 1:b.sequence++;break;case 2:b.frame++;break;case 3:b.status=1;break;case 4:b.profile=1-q->profile;break;case 5:b.generation++;break;case 6:b.epoch++;break;case 7:b.reserved=1;break;case 8:b.factory_base_iso++;break;
   case 9:memcpy(b.original_AE,&value,4);break;case 10:value=q->limits.max_exposure_us+1;memcpy(b.original_AE,&value,4);break;case 11:memcpy(b.original_AE+0x12,&ag,2);break;case 12:ag=q->limits.max_analog_q8+1;memcpy(b.original_AE+0x12,&ag,2);break;case 13:memcpy(b.original_AE+0x1c,&value,4);break;case 14:value=65536;memcpy(b.original_AE+0x1c,&value,4);break;case 15:memcpy(b.original_AE+0x44,&value,4);break;case 16:b.original_AE[0x10]=0;break;case 17:b.original_AE[0x3a]=2;break;case 18:b.original_AE[0x10]=2;break;case 19:value=q->limits.min_exposure_us-1;memcpy(b.original_AE,&value,4);break;case 20:value=65535;ag=q->limits.max_analog_q8;memcpy(b.original_AE+0x12,&ag,2);memcpy(b.original_AE+0x1c,&value,4);break;case 21:ag=255;memcpy(b.original_AE+0x12,&ag,2);break;
  }
  if(reply_valid(q,&b)){printf("FAIL_GUARD=%u\n",bad);return 5;}
 }
 printf("PASS_AEC_REPLY_GUARDS profile=%u invalid_rejected=22 hardware_access=false\n",q->profile);return 0;
}
