/* SOFTWARE tests of recorded timing tuples and fail-closed mode/session rules.
 * No HAL, process memory, device nodes, sensor programming or camera access. */
#include <assert.h>
#include <stdio.h>
#include <limits.h>
#include "../android/device/msft/talkman/camera/windows_aec/physical_timing.h"
int main(void){
 struct talkman_aec_timing t={1,0,25,6625,6024,600000000,4150,0,1000000};uint32_t us=0;
 assert(!talkman_timing_exposure(&t,0,999000,1000100,6625,&us)&&us==66515);
 t=(struct talkman_aec_timing){1,1,25,3026,2750,124800000,1513,0,1000000};
 assert(!talkman_timing_exposure(&t,1,999000,1000100,3026,&us)&&us==66679);
 const unsigned modes[][4]={{0,6024,600000000,4150},{0,6024,600000000,3320},{0,6024,600000000,842},{0,6024,360000000,4200},{0,6024,561000000,3104},{1,2750,99840000,2084},{1,2750,99840000,1211},{1,2750,168000000,2037},{1,2750,124800000,1513}};
 for(unsigned i=0;i<sizeof(modes)/sizeof(*modes);++i){
  t=(struct talkman_aec_timing){1,modes[i][0],25,100,modes[i][1],modes[i][2],modes[i][3],0,1000000};
  assert(!talkman_timing_exposure(&t,t.profile,999000,1000100,100,&us));
  unsigned want=(100ull*t.line_length*1000000+t.vt_clock/2)/t.vt_clock;assert(us==want);
  assert(!talkman_timing_mode_valid(1-t.profile,t.line_length,t.vt_clock,t.frame_length));
 }
 for(unsigned bad=0;bad<16;++bad){
  t=(struct talkman_aec_timing){1,0,25,6625,6024,600000000,4150,0,1000000};
  unsigned profile=0,lines=6625;uint64_t start=999000,now=1000100;
  switch(bad){case 0:t.version=0;break;case 1:t.reserved=1;break;case 2:t.profile=1;break;case 3:t.frame=0;break;case 4:lines=0;break;case 5:lines++;break;case 6:t.monotonic_us=0;break;case 7:start=1000001;break;case 8:now=999999;break;case 9:now=1250001;break;case 10:t.line_length++;break;case 11:t.vt_clock++;break;case 12:t.frame_length++;break;case 13:profile=2;break;case 14:lines=t.lines=UINT_MAX;break;case 15:lines=t.lines=4000000;break;}
  us=0xaabbccdd;assert(talkman_timing_exposure(&t,profile,start,now,lines,&us));assert(us==0xaabbccdd);
 }
 puts("PASS_PHYSICAL_TIMING recorded_rear_front=2 actual_modes=9 guards=16 overflow_rejected=true output_preserved_on_failure=true hardware_access=false");return 0;
}
