/* Recorded value / SOFTWARE control fixtures. No hardware or HAL access. */
#include <assert.h>
#include <stdio.h>
#include "../android/device/msft/talkman/camera/windows_af/original_af_ae.h"
int main(void){
 struct af_native_aec a={0};
 assert(!af_native_aec_update(&a,1,.066666960716f,8193/256.f,1900000));
 struct talkman_gain_snapshot g={1,8193,2048,1024,6625,0,1000000};
 struct talkman_aec_timing t={1,0,25,6625,6024,600000000,4150,0,1999999};
 struct original_af_ae out;int used=0;
 assert(af_native_aec_pack(&a,2000000,&g,&out)==3&&out.analog_gain_q8==0);
 assert(af_native_aec_pack_physical(&a,999000,2000000,&g,&t,&out,&used)==7);
 assert(used&&out.exposure_us==66515&&out.analog_gain_q8==2048&&out.converged==1);
 for(unsigned bad=0;bad<19;++bad){
  struct af_native_aec sample=a;struct talkman_gain_snapshot gain=g;struct talkman_aec_timing timing=t;
  uint64_t start=999000;
  switch(bad){
   case 0:gain.version=0;break;case 1:gain.reserved=1;break;
   case 2:gain.monotonic_us=998999;break;case 3:gain.monotonic_us=2000001;break;
   case 4:gain.requested_q8--;break;case 5:gain.analog_q8=255;break;
   case 6:gain.analog_q8=2049;break;case 7:gain.digital_q8=255;break;
   case 8:gain.digital_q8=65536;break;case 9:timing.profile=1;break;
   case 10:timing.monotonic_us=1700000;break;case 11:timing.monotonic_us=2000001;break;
   case 12:timing.lines++;break;case 13:timing.vt_clock++;break;
   case 14:start=0;break;case 15:sample.time=1700000;break;
   case 16:sample.time=2000001;break;case 17:sample.total_gain_q8--;break;
   case 18:timing.lines=gain.lines=65516;break;
  }
  struct original_af_ae baseline;unsigned want=af_native_aec_pack(&sample,2000000,&gain,&baseline);used=123;
  assert(af_native_aec_pack_physical(&sample,start,2000000,&gain,&timing,&out,&used)==want);
  assert(!used&&!memcmp(&out,&baseline,sizeof(out)));
 }
 puts("PASS_PHYSICAL_AF actual_rear_timing=true fixed_register_program_revalidated_without_timestamp_fabrication=true guards=19 unchanged_native_fallback=true hardware_access=false");return 0;
}
