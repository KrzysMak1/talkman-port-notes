#define TALKMAN_LSC_EMBEDDED
#include "../android/device/msft/talkman/camera/windows_lsc/full_wb_worker.c"
int main(int argc,char **argv){
 (void)calculate_original_color;
 if(argc!=4)return 2;front_mode=atoi(argv[1]);
 if(front_mode<0||front_mode>1||initialize_math("/vendor/etc/camera/windows-iq-mapped.bin",front_mode?"/vendor/etc/camera/windows-front.dcc":"/vendor/etc/camera/windows-rear.dcc",front_mode?"/data/vendor/camera/windows-owner-front-parsed-nvm.bin":"/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 4;struct lsc_request q,first={0};unsigned n=0;
 while(fread(&q,sizeof(q),1,in)==1){if(!n)first=q;struct lsc_reply r={.magic=q.magic,.sequence=q.sequence};r.status=calculate_full_lsc(&q,&r);if(fwrite(&r,sizeof(r),1,out)!=1)return 5;++n;}
 if(ferror(in)||fclose(in)||fclose(out))return 6;
 for(unsigned i=0;i<5;++i){q=first;if(i==0)q.red_q8=999;if(i==1)q.red_q8=20001;if(i==2)q.blue_q8=1;if(i==3)q.gain_q8=255;if(i==4)q.magic=0;struct lsc_reply r={0};if(!calculate_full_lsc(&q,&r))return 7;}
 printf("PASS_ORIGINAL_LSC_CCT sensor=%d cases=%u invalid_rejected=5 hardware_access=false\n",front_mode,n);return 0;
}
