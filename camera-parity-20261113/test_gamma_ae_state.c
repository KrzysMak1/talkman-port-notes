/* Explicit software state fixtures, isolated process; never HAL input. */
#define _GNU_SOURCE
#include <sys/system_properties.h>
#include <stdio.h>
#include <stdint.h>
extern int talkman_windows_aec_gamma_state_v1(unsigned,uint64_t,uint32_t *) __attribute__((weak));
static int selected_mode=2;
static int fixture_prop(const char *key,char *out){(void)key;out[0]='0'+selected_mode;out[1]=0;return 1;}
#define __system_property_get fixture_prop
#include "../android/device/msft/talkman/camera/windows_aec/aec_live.c"
#undef __system_property_get
int talkman_aec_mode_v1(unsigned p,uint64_t s,uint64_t n,struct talkman_aec_timing *o){(void)p;(void)s;(void)n;(void)o;abort();}
int main(void){
 int(*volatile check)(unsigned,uint64_t,uint32_t *)=&talkman_windows_aec_gamma_state_v1;
 if(!check){puts("FAIL_GAMMA_AE_CONTEXT missing real AE generation guard");return 2;}
 struct ae_state valid={.owner=(void *)1,.start=123,.active=1,.generation=17,.limits={.version=1,.profile=0}};
 uint32_t gen=0;state[0]=valid;
 if(talkman_windows_aec_gamma_state_v1(0,123,&gen)||gen!=17)return 3;
 for(unsigned k=0;k<12;k++){
  state[0]=valid;selected_mode=2;unsigned profile=0;uint64_t start=123;gen=0x12345678;
  if(k==0)profile=2;if(k==1)start=0;if(k==2)start=124;if(k==3)state[0].owner=NULL;
  if(k==4)state[0].active=0;if(k==5)state[0].manual=1;if(k==6)state[0].ev=1;
  if(k==7)state[0].limits.version=0;if(k==8)state[0].limits.profile=1;if(k==9)selected_mode=0;if(k==10)selected_mode=1;
  struct ae_state before=state[0];
  if(!talkman_windows_aec_gamma_state_v1(profile,start,k==11?NULL:&gen)||gen!=0x12345678||memcmp(&before,state,sizeof(before)))return 10+k;
 }
 puts("PASS_GAMMA_AE_STATE valid_context+12rejects read_only/no fabricated EV");return 0;
}
