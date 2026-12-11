#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <dlfcn.h>
#include "lsc_client.h"
typedef int (*awb_fn)(void *,void *);
typedef void (*pack_fn)(const float *,void *);
typedef void (*scale_fn)(const float *,float *,int,int,int,int,int,int,int);
int main(int argc,char **argv) {
 if(argc!=4)return 2;
 int enabled=atoi(argv[2]),special=atoi(argv[3]);
 int front=special>=6&&special<=9;
 void *lib=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);
 if(!lib){fprintf(stderr,"%s\n",dlerror());return 3;}
 awb_fn awb=dlsym(lib,"mesh_rolloff44_stats_awb_update");if(!awb)return 4;
 Dl_info info;if(!dladdr((void *)awb,&info))return 5;
 int candidate=strstr(argv[1],"candidate")!=NULL;
 uintptr_t delta=candidate?0x1000:0;
 pack_fn pack=(pack_fn)((uintptr_t)info.dli_fbase+0x3e04+delta+1);
 scale_fn scale=(scale_fn)((uintptr_t)info.dli_fbase+0x5c78+delta+1);
 uint8_t *ctx=calloc(1,0x4000),*state=calloc(1,0xf000);
 if(!ctx||!state)return 6;
 *(void **)(ctx+0x312c)=state;
 pthread_mutex_init((pthread_mutex_t *)(ctx+0x10),NULL);
 uint32_t *geometry=(uint32_t *)(state+0x2b9c);
 const uint32_t dims[]={5344,3744,5344,3744,0,0,1};memcpy(geometry,dims,sizeof(dims));
 if(special==2){geometry[2]=4664;geometry[3]=2624;}
 if(special==3){geometry[3]=3008;geometry[5]=368;}
 if(front){geometry[0]=2592;geometry[1]=1944;geometry[2]=special>=8?1296:2592;geometry[3]=(special==7||special==9)?(special>=8?728:1456):(special>=8?972:1944);geometry[4]=0;geometry[5]=0;geometry[6]=1;}
 if(front&&special!=6){geometry[0]=geometry[2];geometry[1]=geometry[3];}
 *(float *)(state+0xc4e0)=1.0f;
 if(special==1)*(uint32_t *)(state+4)=1;
 if(candidate) {
  void *helper=dlopen("libtalkman_windows_lsc.so",RTLD_NOW|RTLD_LOCAL);
  void (*reg)(void *,const void *)=dlsym(helper,"talkman_lsc_register");
  if(!helper||!reg)return 7;
  void *ch=dlopen(front?"/vendor/lib/libchromatix_ov5693_snapshot.so":"/vendor/lib/libchromatix_mot_imx230_snapshot.so",RTLD_NOW|RTLD_LOCAL);
  void *(*load)(void)=ch?dlsym(ch,"load_chromatix"):NULL;if(!load)return 8;
  if(special==5) {
   void (*destroy)(void *)=dlsym(lib,"mesh_rolloff44_destroy");if(!destroy)return 15;
   void *held[16];
   for(unsigned i=0;i<16;++i) {
    uint8_t *temporary=calloc(1,0x4000),*private_state=calloc(1,0xf000);
    held[i]=temporary;*(void **)(temporary+0x312c)=private_state;reg(temporary,load());destroy(temporary);
   }
   for(unsigned i=0;i<16;++i)free(held[i]);
  }
  reg(ctx,load());
 }
 uint32_t input[0x178/4]={0};float gains[3]={1.498f,1.f,1.964f};
 if(front){gains[0]=256.f/158.f;gains[2]=256.f/114.f;}
 memcpy((uint8_t *)input+8,gains,sizeof(gains));input[0x14/4]=4085;
 uint32_t untouched[sizeof(input)/4];memcpy(untouched,input,sizeof(input));
 if(awb(ctx,input)!=1||memcmp(untouched,input,sizeof(input)))return 9;
 if(special==4) {
  uint32_t missing[sizeof(input)/4]={0};
  if(awb(ctx,missing)!=1)return 14;
 }
 float native[4*221];for(unsigned c=0;c<4;++c)for(unsigned i=0;i<221;++i)native[c*221+i]=1.f+.1f*c+(float)i/10000.f;
 uint8_t before[0x740];memcpy(before,state+8,sizeof(before));
 uint32_t cfg=(15u<<18)|(11u<<24);memcpy(state+8+0x708,&cfg,4);
 pack(native,state+8);
 if(enabled&&special!=1&&special!=2) {
  struct lsc_request q={LSC_MAGIC,0,171,130,256};struct lsc_reply r;
  if(front){q.red_q8=158;q.blue_q8=114;}
  if(talkman_lsc_query_sensor(front,&q,&r)||r.cct!=(front?3945u:3695u))return 10;
  float hardware[4*221];
  for(unsigned c=0;c<4;++c)scale(r.gains+c*221,hardware+c*221,front?2600:5344,front?1952:3744,geometry[2],geometry[3],front?4:0,front?((special==7||special==9)?248:4):geometry[5],front&&special>=8?2:1);
  uint8_t expected[0x740];memcpy(expected,before,sizeof(expected));memcpy(expected+0x708,&cfg,4);
  /* Calling the original preparation trampoline here would invoke the helper.
   * Independent expectation is Q10 packing, derived from the real packer's ABI.
   */
  for(unsigned i=0;i<221;++i) {
   unsigned q10[4];
   for(unsigned c=0;c<4;++c){float v=hardware[c*221+i]*1024.f;unsigned n=(unsigned)(v+.5f);q10[c]=n<1024?1024:n>8191?8191:n;}
   uint32_t a=q10[0]|(q10[1]<<13),b=q10[2]|(q10[3]<<13);
   memcpy(expected+8+i*4,&a,4);memcpy(expected+0x38c+i*4,&b,4);
  }
  if(memcmp(state+8,expected,sizeof(expected))) {
   for(unsigned i=0;i<sizeof(expected);++i)if(state[8+i]!=expected[i]){fprintf(stderr,"Mismatch cmd byte=%x actual=%x expected=%x\n",i,state[8+i],expected[i]);break;}
   return 11;
  }
  puts("PASS_REAL_ISP44_WINDOWS_LSC all 442 hardware LUT words exactly match original Windows math + real native geometry scaler");
 } else {
  for(unsigned i=0;i<221;++i) {
   unsigned q[4];for(unsigned c=0;c<4;++c)q[c]=(unsigned)(native[c*221+i]*1024.f+.5f);
   uint32_t a=q[0]|q[1]<<13,b=q[2]|q[3]<<13;
   if(*(uint32_t *)(state+8+8+i*4)!=a||*(uint32_t *)(state+8+0x38c+i*4)!=b)return 12;
  }
  puts("PASS_REAL_ISP44_NATIVE_FALLBACK exact unmodified LUT words and immutable source AWB");
 }
 /* Exercise the actual native trigger's public frame metadata, including
  * both Bayer green-row orders. Stream count0 avoids hardware queuing; the
  * original trigger still fills its real metadata, then the wrapper updates
  * only a successfully programmed Windows map's full RAW-domain values.
  */
 if(candidate){
  awb_fn trigger=dlsym(lib,"mesh_rolloff44_trigger_update");if(!trigger)return 16;
  uint8_t *frame=calloc(1,0x10000);if(!frame)return 17;
  uint32_t output[32]={0},private_event[4]={0};output[0x18/4]=(uintptr_t)frame;private_event[1]=(uintptr_t)output;
  *(uint32_t *)(ctx+0x50)=1;memcpy(state+0x748,native,sizeof(native));
  struct lsc_reply metadata;int calibrated=enabled&&special!=1&&special!=2;
  if(calibrated){struct lsc_request q={LSC_META_MAGIC,0,front?158:171,front?114:130,256};if(talkman_lsc_metadata_query(front,&q,&metadata))return 18;}
  for(unsigned even=0;even<2;++even){
   *(uint32_t *)(state+0xee0c)=even;
   if(trigger(ctx,private_event)!=1)return 19;
   const float *planes=calibrated?metadata.gains:native,*map=(const float *)(frame+0x4a08);
   unsigned channels[4]={0,even?1:3,even?3:1,2};
   for(unsigned i=0;i<221;++i)for(unsigned c=0;c<4;++c)if(map[i*4+c]!=planes[channels[c]*221+i]){fprintf(stderr,"Metadata mismatch at%u/%u %f != %f\n",i,c,map[i*4+c],planes[channels[c]*221+i]);return 20;}
  }
  free(frame);puts("PASS_REAL_ISP44_METADATA all884original fullRAW gains and bothBayer green-row orders; wide/binning-independent");
 }
 pthread_mutex_destroy((pthread_mutex_t *)(ctx+0x10));
 if(candidate){void (*destroy)(void *)=dlsym(lib,"mesh_rolloff44_destroy");if(!destroy)return 15;destroy(ctx);}else free(state);
 free(ctx);return 0;
}
