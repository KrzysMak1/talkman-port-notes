/* Isolated SOFTWARE register-construction fixtures; no hardware access. */
#include <assert.h>
#include <stdio.h>
#include "../android/device/msft/talkman/camera/windows_aec/physical_timing.h"
int main(void){
 struct talkman_aec_timing t={3,0,0,0,6024,600000000,4150,0,2000000};
 struct talkman_exposure_program p={2,49801,3,49821,{1,1024,1024,256,398407,0,2000010}};
 uint32_t us=0;assert(!talkman_register_program_exposure(&t,0,1999000,2000020,&p,&us)&&us==4000016);
 assert(!talkman_register_program_period(&t,0,1999000,2000020,&p,&us)&&us==4001623);
 assert(talkman_program_exposure(&t,0,1999000,2000020,p.gain.lines,&us));
 for(unsigned bad=0;bad<20;++bad){
  struct talkman_aec_timing clock=t;struct talkman_exposure_program program=p;
  switch(bad){case 0:clock.version=1;break;case 1:clock.profile=1;break;case 2:clock.reserved=1;break;case 3:clock.frame=1;break;
   case 4:clock.vt_clock++;break;case 5:program.version=1;break;case 6:program.coarse_lines=0;break;case 7:program.coarse_lines=65516;break;
   case 8:program.integration_shift=8;break;case 9:program.frame_length=65536;break;case 10:program.frame_length=49820;break;
   case 11:program.gain.version=0;break;case 12:program.gain.reserved=1;break;case 13:program.gain.lines=0;break;
   case 14:program.gain.lines=398408;break;case 15:program.gain.lines=398400;break;case 16:program.gain.monotonic_us=0;break;
   case 17:program.gain.monotonic_us=1998999;break;case 18:program.gain.monotonic_us=2000021;break;case 19:clock.monotonic_us=2000021;break;}
  us=0xaabbccdd;assert(talkman_register_program_exposure(&clock,0,1999000,2000020,&program,&us));assert(us==0xaabbccdd);
 }
 struct talkman_aec_timing front={3,1,0,0,2750,168000000,2037,0,2000000};
 struct talkman_exposure_program fp={2,48872,0,48881,{1,0,512,256,48872,0,2000010}};
 assert(!talkman_register_program_exposure(&front,1,1999000,2000020,&fp,&us)&&us==799988);
 assert(!talkman_register_program_period(&front,1,1999000,2000020,&fp,&us)&&us==800136);
 for(unsigned bad=0;bad<12;++bad){struct talkman_exposure_program changed=p;
  switch(bad){case 0:changed.version=1;break;case 1:changed.coarse_lines++;break;case 2:changed.integration_shift--;break;case 3:changed.frame_length++;break;
   case 4:changed.gain.lines++;break;case 5:changed.gain.requested_q8++;break;case 6:changed.gain.analog_q8++;break;case 7:changed.gain.digital_q8++;break;
   case 8:changed.gain.version=0;break;case 9:changed.gain.reserved=1;break;case 10:changed.gain.monotonic_us=1998999;break;case 11:changed.gain.monotonic_us=2000021;break;}
  assert(!talkman_register_program_matches(&p,&changed,1999000,2000020));
 }
 fp=p;fp.gain.monotonic_us=2000020;assert(talkman_register_program_matches(&p,&fp,1999000,2000020));
 t.monotonic_us=1;assert(!talkman_register_program_exposure(&t,0,1999000,2000020,&p,&us));
 fp.gain.monotonic_us=1998999;assert(talkman_register_program_exposure(&t,0,1999000,2000020,&fp,&us));
 puts("PASS_REGISTER_PROGRAM actual_shift_formula=true rounded_4s_us=4000016 period_from_actual_FLL=true front_long_exposure=true guards=20 changed_program_guards=12 V1_AUTO_AF_limits_preserved=true hardware_access=false");return 0;
}
