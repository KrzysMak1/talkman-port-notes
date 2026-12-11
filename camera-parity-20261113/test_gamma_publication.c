/* Explicit software fixtures in an isolated executable, never HAL data. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <sys/system_properties.h>
struct talkman_gamma_snapshot;
extern int talkman_gamma_latest_v1(unsigned,uint32_t,uint64_t,struct talkman_gamma_snapshot *) __attribute__((weak));
static int fixture_prop(const char *key,char *value){(void)key;value[0]='1';value[1]=0;return 1;}
#define __system_property_get fixture_prop
#include "../android/device/msft/talkman/camera/windows_awb/windows_awb_bridge.c"
#undef __system_property_get
#ifdef TALKMAN_GAMMA_SNAPSHOT_H
static uint32_t ae_generation=17;static int ae_decline;
static int current_ae(unsigned p,uint64_t start,uint32_t *generation){if(p||start!=123||ae_decline)return 1;*generation=ae_generation;return 0;}
#endif
int main(void){
 int(*volatile getter)(unsigned,uint32_t,uint64_t,struct talkman_gamma_snapshot *)=&talkman_gamma_latest_v1;
 if(!getter){puts("FAIL_GLOBAL_GAMMA no session/gain-bound publication");return 2;}
#ifdef TALKMAN_GAMMA_SNAPSHOT_H
 ae_gamma=current_ae;uint64_t now=now_us(),components=((uint64_t)256<<32)|256;struct talkman_gamma_snapshot out;
 struct awb_port good={.port=(void *)1,.active=1,.profile=0,.session=0x10000,.start=123,
  .gamma_time=now,.gamma_generation=17,.gamma={.magic=TALKMAN_GAMMA_MAGIC,.version=1,.sequence=3,.frame=44,.analog_q8=256,.digital_q8=256}};
 for(unsigned c=0;c<3;c++)for(unsigned i=0;i<256;i++)good.gamma.rgb_vfe[c*256+i]=i*16;
 ports[0]=good;
 if(getter(0,0x10000,components,&out)||out.version!=1||out.frame!=44||out.source_us!=now||memcmp(out.rgb_vfe,good.gamma.rgb_vfe,1536))return 3;
 /* AWB hold does not hold gamma; the streams have independent semantics. */
 ports[0].locked=1;if(getter(0,0x10000,components,&out))return 4;
 for(unsigned k=0;k<16;k++){
  memset(ports,0,sizeof(ports));ports[0]=good;ae_decline=0;ae_generation=17;
  unsigned p=0;uint32_t session=0x10000;uint64_t gains=components;
  if(k==0)p=2;if(k==1)session=0;if(k==2)session=0x20000;if(k==3)ports[0].active=0;
  if(k==4)ports[0].flash=1;if(k==5)ports[0].ae_manual=1;if(k==6)ports[0].gamma_time=now_us()-300000;
  if(k==7)ports[0].gamma_time=now_us()+1000000;if(k==8)ports[0].gamma.status=1;if(k==9)ports[0].gamma.frame=0;
  if(k==10)gains++;if(k==11)ports[0].gamma_generation=16;if(k==12)ae_decline=1;if(k==13)ae_generation=18;
  if(k==14)ports[1]=good;if(k==15)ports[0].gamma.magic=0;
  memset(&out,0xa5,sizeof(out));struct talkman_gamma_snapshot before=out;
  if(!getter(p,session,gains,&out)||memcmp(&out,&before,sizeof(out)))return 10+k;
 }
 puts("PASS_GLOBAL_GAMMA_PUBLICATION independent_AWB_lock +16 stale/session/gain/generation guards");return 0;
#else
 return 50;
#endif
}
