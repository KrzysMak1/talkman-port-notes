/* Isolated SOFTWARE MCT-control and clock fixtures; no production injection. */
#define main existing_AWB_guards
#include "../camera-wb-presets-20261107/test_awb_bridge.c"
#undef main
#include <assert.h>
int main(void){
 assert(!existing_AWB_guards());
 struct awb_port s={.ae_generation=7,.pending=1,.result_time=5};uint32_t p[8]={0};p[4]=53;
 ae_control(&s,p);assert(s.ae_manual==1&&s.ae_generation==8&&!s.pending&&!s.result_time);
 ae_control(&s,p);assert(s.ae_generation==8);
 p[3]=3;p[6]=1;ae_control(&s,p);assert(!s.ae_manual&&s.ae_generation==9);
 for(unsigned bad=0;bad<6;++bad){
  uint32_t q[8]={0};q[4]=53;
  switch(bad){case 0:q[0]=1;break;case 1:q[2]=1;break;case 2:q[4]=94;break;case 3:q[4]=2;break;case 4:q[6]=2;break;case 5:q[6]=0xffffffffu;break;}
  struct awb_port old=s;ae_control(&s,q);assert(!memcmp(&s,&old,sizeof(s)));
 }
 struct talkman_aec_timing t={1,0,32,6625,6024,600000000,4150,0,2000000};uint32_t us=0;
 assert(talkman_timing_exposure(&t,0,1990000,2000001,995,&us));
 assert(!talkman_program_exposure(&t,0,1990000,2000001,995,&us)&&us==9990);
 t.lines=0;assert(!talkman_program_exposure(&t,0,1990000,2000001,1991,&us)&&us==19990);
 t.profile=1;assert(talkman_program_exposure(&t,0,1990000,2000001,995,&us));
 t=(struct talkman_aec_timing){1,1,32,0,2750,124800000,1513,0,2000000};
 assert(!talkman_program_exposure(&t,1,1990000,2000001,454,&us)&&us==10004);
 assert(talkman_program_exposure(&t,1,1990000,2250001,454,&us));
 t=(struct talkman_aec_timing){3,1,0,0,2750,124800000,1513,0,2000000};
 assert(!talkman_program_exposure(&t,1,1990000,12000000,454,&us)&&us==10004);
 assert(talkman_timing_exposure(&t,1,1990000,2000001,454,&us));
 assert(!talkman_program_exposure(&t,1,2000001,12000000,454,&us)&&us==10004);
 /* Recorded real failure: owned config precedes AWB start by361us. This is
  * valid native configuration, never a refreshed/fabricated AEC frame. */
 t=(struct talkman_aec_timing){3,0,0,0,6024,600000000,4150,0,7494978140ull};
 assert(!talkman_program_exposure(&t,0,7494978501ull,7495238774ull,996,&us)&&us==10000);
 t.frame=1;assert(talkman_program_exposure(&t,1,1990000,2000001,454,&us));
 clear_stream(&s);assert(!s.ae_manual&&s.ae_generation==10);
 puts("PASS_MANUAL_AWB native_guards=26 recorded_MCT_AEC53_enable_1_0_1=true HAL94_version_rejected=true control_guards=6 AE_generation_cancels_old_requests=true mode_only_clock_uses_real_program_lines=true recorded_config_precedes_AWB_361us=true cross_sensor_and_stale_program_rejected=true hardware_access=false");return 0;
}
