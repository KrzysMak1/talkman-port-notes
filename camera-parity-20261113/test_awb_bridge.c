/* Explicit SOFTWARE fixtures in an isolated executable; never HAL inputs. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <sys/system_properties.h>
#include <android/log.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
static int fixture_get(const char *key,char *value){(void)key;value[0]='1';value[1]=0;return 1;}
#define __system_property_get fixture_get
#include "../android/device/msft/talkman/camera/windows_awb/windows_awb_bridge.c"
#undef __system_property_get
static unsigned calls;
static int forward(void *port,void *event){(void)port;(void)event;if(pthread_mutex_trylock(&guard))abort();pthread_mutex_unlock(&guard);++calls;return 73;}
static void put(void *p,unsigned offset,uint32_t v){memcpy((uint8_t *)p+offset,&v,4);}
int main(void){
 uint8_t port[128]={0},event[32]={0},data[256]={0};uint64_t now=now_us();
 native_event=forward;struct awb_port *s=ports;*s=(struct awb_port){.port=port,.profile=0,.active=1,.session=0x10000,.start=now,.result_time=now};
 put(s->result.original_output,24,6500);put(s->result.original_output,44,512);put(s->result.original_output,48,256);put(s->result.original_output,52,384);
 put(event,0,2);put(event,4,0x10001);put(event,8,0);put(event,12,12);put(event,20,(uintptr_t)data);
 float sentinel[3]={1.1f,1,1.3f};memcpy(data+8,sentinel,12);if(observe(port,event)!=73)return 2;float gains[3];memcpy(gains,data+8,12);
 if(gains[0]!=2||gains[1]!=1||gains[2]!=1.5f||word(data,20)!=6500)return 3;
 /* Public AWB lock freezes the last actually forwarded original gains,
  * even after the ordinary freshness window and a newer calculation.
  */
 put(event,0,1);put(event,8,1);put(event,12,5);put(data,0,0);put(data,8,1);put(data,12,1);put(data,16,4);put(data,20,1);
 if(observe(port,event)!=73||!s->locked||!s->hold_valid)return 8;
 s->result_time=now_us()-400000;put(s->result.original_output,44,768);
 put(event,0,2);put(event,8,0);put(event,12,12);put(data,24,0);memcpy(data+8,sentinel,12);
 if(observe(port,event)!=73)return 9;memcpy(gains,data+8,12);if(gains[0]!=2||gains[2]!=1.5f)return 10;

 /* Software fixtures for the pinned native AWB batch-bus ABI. Only a
  * genuinely forwarded hold from the current stream may publish LOCKED.
  * Preserve every unrelated metadata byte. */
 uint8_t bus[20]={0},payload[32],expected[32];
 memset(payload,0xa5,sizeof(payload));put(payload,0,2);memcpy(expected,payload,sizeof(payload));put(expected,0,3);
 put(event,0,2);put(event,8,0);put(event,12,54);put(event,20,(uintptr_t)bus);
 put(bus,0,1);put(bus,4,58);put(bus,8,28);put(bus,12,(uintptr_t)payload);
 if(observe(port,event)!=73||memcmp(payload,expected,sizeof(payload)))return 20;
 memset(payload,0xa5,sizeof(payload));put(payload,24,0);memcpy(expected,payload,sizeof(payload));put(expected,24,1);put(bus,4,57);
 if(observe(port,event)!=73||memcmp(payload,expected,sizeof(payload)))return 21;
 /* Native fallback, stale evidence, bad bus size/session and lack of a
  * forwarded hold must preserve the complete caller-owned payload. */
 for(unsigned k=0;k<10;++k){
  s->active=1;s->profile=0;s->flash=0;s->wb_mode=0;s->locked=1;s->hold_valid=1;s->applied_time=now_us();s->lock_applied_time=s->applied_time;
  put(event,4,0x10001);put(bus,0,1);put(bus,4,57);put(bus,8,28);
  if(k==0)s->active=0;if(k==1)s->profile=-1;if(k==2)s->flash=1;if(k==3)s->wb_mode=9;
  if(k==4)s->hold_valid=0;if(k==5)s->applied_time=now_us()-300000;
  if(k==6)put(event,4,0x20001);if(k==7)put(bus,0,2);if(k==8)put(bus,8,24);if(k==9)s->lock_applied_time=0;
  memset(payload,0xa5,sizeof(payload));memcpy(expected,payload,sizeof(payload));
  if(observe(port,event)!=73||memcmp(payload,expected,sizeof(payload)))return 22+k;
 }
 s->active=1;s->profile=0;s->flash=0;s->wb_mode=0;s->hold_valid=1;s->locked=1;s->applied_time=now_us();
 put(event,4,0x10001);put(event,20,(uintptr_t)data);
 put(event,0,1);put(event,8,1);put(event,12,5);put(data,0,0);put(data,8,1);put(data,12,0);put(data,16,4);put(data,20,0);
 if(observe(port,event)!=73||s->locked||s->hold_valid)return 11;
 /* Camera1 live controls use header0, while cached/Camera2 controls use1.
  * Manual mode must gate even an in-flight native AUTO update. */
 put(data,16,2);put(data,20,5);if(observe(port,event)!=73||s->wb_mode!=5||s->result_time)return 12;
 put(event,0,2);put(event,8,0);put(event,12,12);put(data,24,0);memcpy(data+8,sentinel,12);
 if(observe(port,event)!=73||memcmp(data+8,sentinel,12))return 13;
 put(event,0,1);put(event,8,1);put(event,12,5);put(data,0,0);put(data,8,1);put(data,12,0);put(data,16,2);put(data,20,0);
 if(observe(port,event)!=73||s->wb_mode)return 14;
 put(event,0,2);put(event,8,0);put(event,12,12);
 /* Manual WB, flash, stale result, another session, inactive stream. */
 for(unsigned i=0;i<5;++i){
  s->active=1;s->flash=0;s->result_time=now_us();put(event,4,0x10001);put(data,24,0);
  s->wb_mode=0;if(i==0)s->wb_mode=9;if(i==1)s->flash=1;if(i==2)s->result_time-=300000;if(i==3)put(event,4,0x20001);if(i==4)s->active=0;
  memcpy(data+8,sentinel,12);if(observe(port,event)!=73||memcmp(data+8,sentinel,12))return 4;
 }
 /* Each mapped preset applies only to its matching native update. The
  * actual calibration values are verified separately against original PE. */
 for(unsigned n=0;n<11;++n){
  s->active=1;s->flash=0;s->locked=0;s->result_time=now_us();s->wb_mode=n;
  put(event,4,0x10001);put(data,24,0x12345678);memcpy(data+8,sentinel,12);
  if(observe(port,event)!=73)return 15;memcpy(gains,data+8,12);
  int mapped=(n==0||n==2||n==3||n==5||n==6);
  if(mapped?(gains[0]!=3||gains[2]!=1.5f):memcmp(data+8,sentinel,12))return 16;
 }
 s->wb_mode=0;
 s->active=1;s->flash=0;s->result_time=now_us();put(event,4,0x10001);put(event,0,1);put(event,8,1);put(event,12,2);
 if(observe(port,event)!=73||s->active||s->result_time||s->aec_time)return 5;
 /* Epoch change clears all old calculations and validates actual sensor. */
 put(event,0,2);put(event,12,0);put(data,0,1);put(data,4,1296);put(data,8,972);
 if(observe(port,event)!=73||s->profile!=1||s->result_time||s->active)return 6;
 put(data,0,0);put(data,4,1920);put(data,8,1080);if(observe(port,event)!=73||s->profile!=-1)return 7;
 /* Actual typed manual-WB control routing, with no hardware/socket input. */
 s->profile=1;s->active=1;s->session=0x10000;s->wb_mode=9;
 put(event,0,1);put(event,4,0x10001);put(event,8,1);put(event,12,5);put(event,20,(uintptr_t)data);
 put(data,0,0);put(data,8,1);put(data,12,0);put(data,16,25);put(data,20,0);put(data,24,4500);
 if(observe(port,event)!=73||s->kelvin!=4500||selected_windows_mode(s)!=6)return 40;
 put(data,20,1);if(observe(port,event)!=73||s->kelvin||selected_windows_mode(s)!=-1)return 41;
 put(data,20,0);put(data,24,10001);if(observe(port,event)!=73||s->kelvin)return 42;
 /* Full original manual result is visible only after matching native
  * manual RGB/CCT publication; computed-only or mismatched data is rejected. */
 s->kelvin=4500;s->wb_mode=9;s->result_time=now_us();s->result.frame=17;put(s->result.original_output,24,4500);
 put(s->result.original_output,44,423);put(s->result.original_output,48,256);put(s->result.original_output,52,431);
 s->applied_time=0;s->history_count=0;
 put(event,0,2);put(event,8,0);put(event,12,54);put(event,20,(uintptr_t)bus);put(bus,0,1);put(bus,4,58);put(bus,8,28);put(bus,12,(uintptr_t)payload);
 put(payload,4,0);put(payload,8,4500);float actual[3]={423.f/256.f,1,431.f/256.f};memcpy(payload+12,actual,12);
 if(observe(port,event)!=73||!s->applied_time||s->history_count!=1||s->applied.frame!=17)return 44;
 s->applied_time=0;s->history_count=0;actual[0]+=0.1f;memcpy(payload+12,actual,12);
 if(observe(port,event)!=73||s->applied_time||s->history_count)return 45;
 float outputs[3]={9,8,7};if(kelvin_callback((void *)1234,outputs,outputs+1,outputs+2,4500)||outputs[0]!=9||outputs[1]!=8||outputs[2]!=7)return 43;
 printf("PASS_AWB_BRIDGE software_only=true forwarding_outside_mutex=true guarded_cases=44 calls=%u\n",calls);return 0;
}
