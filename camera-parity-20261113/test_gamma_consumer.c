/* Software-only native ISP memory fixtures. No ISP queue/device operations. */
#if __has_include("../android/device/msft/talkman/camera/windows_gamma/windows_gamma_bridge.c")
#define _GNU_SOURCE
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>
#include <pthread.h>
#include <time.h>
#include <sys/system_properties.h>
#include "../android/device/msft/talkman/camera/windows_gamma/gamma_snapshot.h"
static int fixture_enabled=1,fixture_available=1,expected_override=1,queue_failure;
static uint64_t fixture_components=((uint64_t)256<<32)|256;
static uint8_t expected_packed[3072];static struct talkman_gamma_snapshot fixture_snapshot;
static int fixture_prop(const char *key,char *out){out[0]=!strcmp(key,"persist.camera.talkman.wingamma")&&fixture_enabled?'1':'0';out[1]=0;return 1;}
static uint64_t fixture_sensor(void){return fixture_components;}
static void *fixture_open(const char *name,int flags){if(strstr(name,"libmmcamera_mot_imx230_longexp.so"))return(void *)0x1234;return dlopen(name,flags);}
static void *fixture_symbol(void *h,const char *name){if(h==(void *)0x1234)return!strcmp(name,"talkman_sensor_components_q8")?(void *)fixture_sensor:NULL;return dlsym(h,name);}
static int fixture_close(void *h){return h==(void *)0x1234?0:dlclose(h);}
static int fixture_lookup(unsigned p,uint32_t session,uint64_t gains,struct talkman_gamma_snapshot *out){
 if(!fixture_available||p||session!=0x10000||gains!=(((uint64_t)256<<32)|256))return 1;*out=fixture_snapshot;return 0;
}
#define __system_property_get fixture_prop
#define dlopen fixture_open
#define dlsym fixture_symbol
#define dlclose fixture_close
#define talkman_gamma_lookup fixture_lookup
#include "../android/device/msft/talkman/camera/windows_gamma/windows_gamma_bridge.c"
#undef talkman_gamma_lookup
#undef __system_property_get
#undef dlopen
#undef dlsym
#undef dlclose
static int original_three(void *m,void *c,void *e){(void)m;(void)c;(void)e;return 73;}
static int original_failed(void *m,void *c,void *e){(void)m;(void)c;(void)e;return 0;}
static int original_queue(void *ctx,void *private){
 (void)ctx;uint8_t sentinel[3072];memset(sentinel,0x55,sizeof(sentinel));
 if(memcmp((uint8_t *)private+0x880,expected_override?expected_packed:sentinel,3072)){fprintf(stderr,"QUEUE_PAYLOAD_MISMATCH expected_override=%d\n",expected_override);abort();}
 if(queue_failure)return 0;memcpy((uint8_t *)private+0x1480,(uint8_t *)private+0x880,3072);return 1;
}
static uint64_t test_now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return(uint64_t)t.tv_sec*1000000+t.tv_nsec/1000;}
int main(int argc,char **argv){
 if(argc!=3)return 64;
 void *lib=dlopen("/vendor/lib/libmmcamera_isp_gamma44.so",RTLD_NOW|RTLD_LOCAL),*chromlib=dlopen("/vendor/lib/libchromatix_mot_imx230_snapshot.so",RTLD_NOW|RTLD_LOCAL);if(!lib||!chromlib){puts(dlerror());return 65;}
 int(*init)(void *,void *)=dlsym(lib,"gamma44_init");void(*destroy)(void *,void *)=dlsym(lib,"gamma44_destroy");void *(*load)(void)=dlsym(chromlib,"load_chromatix");if(!init||!destroy||!load)return 66;
 uint8_t *ctx=calloc(1,0x3140),event[32]={0};if(!ctx||pthread_mutex_init((void *)(ctx+0x10),NULL)||!init((void *)1,ctx))return 67;
 *(void **)(ctx+0x1c)=load();*(uint32_t *)(event+4)=0x10001;uint8_t *private=*(void **)(ctx+0x312c);
 fixture_snapshot=(struct talkman_gamma_snapshot){.version=1,.profile=0,.session=0x10000,.frame=44,.generation=17,.analog_q8=256,.digital_q8=256,.source_us=test_now()};
 FILE *in=fopen(argv[1],"rb"),*packed=fopen(argv[2],"rb");if(!in||!packed||fread(fixture_snapshot.rgb_vfe,1,1536,in)!=1536||fread(expected_packed,1,3072,packed)!=3072)return 68;fclose(in);fclose(packed);
 if(talkman_gamma_chromatix((void *)1,ctx,event,original_three)!=73)return 69;
 *(uint32_t *)(ctx+0x48)=0;if(talkman_gamma_trigger((void *)1,ctx,event,original_three)!=73||*(uint32_t *)(ctx+0x48)!=1)return 70;
 memset(private+0x880,0x55,3072);pthread_mutex_lock((void *)(ctx+0x10));int result=talkman_gamma_queue(ctx,private,original_queue);pthread_mutex_unlock((void *)(ctx+0x10));
 if(result!=1||memcmp(private+0x1480,expected_packed,3072))return 71;
 /* AEC supplied curve remains latched after its native three writes. It is
  * present during ordinary AUTO on BOTH real sensors, not proof of HDR.
  * Metadata must describe the successful queue, never a requested LUT. */
 uint8_t output[0x1c]={0},private_event[8]={0};uint8_t *meta=calloc(1,0x9000);if(!meta)return 112;
 *(void **)(event+20)=private_event;*(void **)(private_event+4)=output;*(void **)(output+0x18)=meta;
 fixture_available=0;*(uint32_t *)(ctx+0x50)=1;
 if(talkman_gamma_trigger((void *)1,ctx,event,original_three)!=73||*(uint32_t *)(meta+0x57dc)!=256){puts("FAIL_GAMMA_QUEUED_METADATA missing real queued tonemap");return 113;}
 for(unsigned c=0;c<3;c++)for(unsigned i=0;i<256;i++){
  unsigned native_channel=(c+1)%3;uint32_t packed_word;memcpy(&packed_word,expected_packed+native_channel*1024+i*4,4);
  float *pair=(void *)(meta+0x57e0+c*4096+i*8);
  if(pair[0]!=(float)i/255.f||pair[1]!=(float)(packed_word&4095u)/4095.f)return 114;
 }
 /* New unqueued data, failed updates, unknown context or disabled module
  * cannot be promoted to metadata. Preserve original nonempty results. */
 memset(meta,0,0x9000);private[0x880]^=1;
 talkman_gamma_trigger((void *)1,ctx,event,original_three);if(*(uint32_t *)(meta+0x57dc))return 115;private[0x880]^=1;
 *(uint32_t *)(ctx+0x50)=0;talkman_gamma_trigger((void *)1,ctx,event,original_three);if(*(uint32_t *)(meta+0x57dc))return 117;*(uint32_t *)(ctx+0x50)=1;
 talkman_gamma_trigger((void *)1,ctx,event,original_failed);if(*(uint32_t *)(meta+0x57dc))return 118;
 *(uint32_t *)(meta+0x57dc)=2;talkman_gamma_trigger((void *)1,ctx,event,original_three);if(*(uint32_t *)(meta+0x57dc)!=2)return 116;
 /* Distinct software-only native channel words expose R/G/B swaps that
  * original monochrome gamma fixtures alone cannot detect. */
 memset(meta,0,0x9000);
 for(unsigned c=0;c<3;c++)for(unsigned i=0;i<256;i++){uint32_t value=1000*c+i;memcpy(private+0x880+c*1024+i*4,&value,4);memcpy(private+0x1480+c*1024+i*4,&value,4);}
 talkman_gamma_trigger((void *)1,ctx,event,original_three);if(*(uint32_t *)(meta+0x57dc)!=256)return 119;
 for(unsigned c=0;c<3;c++)for(unsigned i=0;i<256;i++){float expected=(float)(1000*((c+1)%3)+i)/4095.f,actual;memcpy(&actual,meta+0x57e4+c*4096+i*8,4);if(actual!=expected)return 120;}
 memcpy(private+0x880,expected_packed,3072);memcpy(private+0x1480,expected_packed,3072);
 fixture_available=1;free(meta);*(void **)(event+20)=NULL;
 *(uint32_t *)(ctx+0x48)=0;if(talkman_gamma_trigger((void *)1,ctx,event,original_three)!=73||*(uint32_t *)(ctx+0x48))return 72;
 *(uint16_t *)(private+0x3ec8)=0x301;fixture_enabled=0;*(uint32_t *)(ctx+0x48)=0;if(talkman_gamma_trigger((void *)1,ctx,event,original_three)!=73||*(uint32_t *)(ctx+0x48)!=1||*(uint16_t *)(private+0x3ec8)!=1){puts("FAIL_GAMMA_DISABLE did not restore native AEC curve");return 73;}fixture_enabled=1;*(uint16_t *)(private+0x3ec8)=0;
 struct talkman_gamma_snapshot good=fixture_snapshot;
 for(unsigned k=0;k<16;k++){
  fixture_snapshot=good;fixture_snapshot.source_us=test_now();fixture_enabled=fixture_available=1;fixture_components=((uint64_t)256<<32)|256;
  *(uint32_t *)(ctx+0x3114)=1;*(uint32_t *)(private+0x3e80)=0;*(uint32_t *)(private+0x3e94)=5;*(uint32_t *)(private+0x3ea0)=*(uint32_t *)(private+0x3ea8)=0;*(uint16_t *)(private+0x3ec8)=0;
  if(k==0)fixture_enabled=0;if(k==1)fixture_available=0;if(k==2)fixture_components=0;if(k==3)*(uint32_t *)(ctx+0x3114)=0;
  if(k==4)*(uint32_t *)(private+0x3e80)=3;if(k==5)*(uint32_t *)(private+0x3e94)=6;if(k==6)*(uint32_t *)(private+0x3ea0)=3;if(k==7)*(uint32_t *)(private+0x3ea8)=1;
  if(k==8)*(uint16_t *)(private+0x3ec8)=2;if(k==9)fixture_snapshot.version=2;if(k==10)fixture_snapshot.profile=1;if(k==11)fixture_snapshot.session=0x20000;
  if(k==12)fixture_snapshot.analog_q8=512;if(k==13)fixture_snapshot.frame=0;if(k==14)fixture_snapshot.source_us=test_now()-300000;if(k==15)fixture_snapshot.rgb_vfe[127]=5000;
  memset(private+0x880,0x55,3072);expected_override=0;pthread_mutex_lock((void *)(ctx+0x10));result=talkman_gamma_queue(ctx,private,original_queue);pthread_mutex_unlock((void *)(ctx+0x10));if(result!=1)return 80+k;
 }
 fixture_snapshot=good;fixture_snapshot.source_us=test_now();fixture_enabled=fixture_available=1;expected_override=1;fixture_components=((uint64_t)256<<32)|256;*(uint32_t *)(ctx+0x3114)=1;*(uint16_t *)(private+0x3ec8)=0;
 memset(private+0x880,0x55,3072);queue_failure=1;if(talkman_gamma_queue(ctx,private,original_queue)!=0)return 110;
 for(unsigned i=0;i<3072;i++)if(private[0x880+i]!=0x55)return 111;
 talkman_gamma_destroy((void *)1,ctx,destroy);pthread_mutex_destroy((void *)(ctx+0x10));free(ctx);dlclose(chromlib);dlclose(lib);
 puts("PASS_GAMMA_CONSUMER original_native_packer+DMI+queued_metadata+distinct_RGB+16guards+queue_failure_restore hardware_access=false");return 0;
}
#else
#include <stdio.h>
int main(void){puts("FAIL_NATIVE_GAMMA no Windows gamma consumer in ISP44");return 2;}
#endif
