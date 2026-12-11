#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <errno.h>
#include <math.h>
#include <pthread.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/un.h>
#include <time.h>
#include <unistd.h>
#include "lsc_client.h"
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
static int descriptors[2]={-1,-1};
static time_t retries[2];
static uint32_t sequence;
static int connect_worker(unsigned sensor) {
 int descriptor=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);
 if(descriptor<0)return -1;
 struct timeval timeout={0,50000};
 if(setsockopt(descriptor,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout))||
    setsockopt(descriptor,SOL_SOCKET,SO_SNDTIMEO,&timeout,sizeof(timeout)))goto failed;
 struct sockaddr_un address={.sun_family=AF_UNIX};strcpy(address.sun_path,sensor?LSC_FRONT_SOCKET:LSC_SOCKET);
 if(connect(descriptor,(struct sockaddr *)&address,sizeof(address)))goto failed;
 struct ucred peer;socklen_t size=sizeof(peer);
 if(getsockopt(descriptor,SOL_SOCKET,SO_PEERCRED,&peer,&size)||peer.uid!=1006)goto failed;
 return descriptor;
failed:
 close(descriptor);return -1;
}
static int exchange(unsigned sensor,const void *input,uint32_t magic,void *output,size_t bytes) {
 if(sensor>1||!input||!output)return -1;
 pthread_mutex_lock(&lock);
 int descriptor=descriptors[sensor];time_t retry_after=retries[sensor];struct timespec now;clock_gettime(CLOCK_MONOTONIC,&now);
 int status=-1;
 int cached=descriptor>=0;
 if(!cached&&now.tv_sec<retry_after)goto done;
 for(unsigned attempt=0;attempt<2;++attempt) {
  if(descriptor<0){descriptor=connect_worker(sensor);if(descriptor<0)goto failed;}
  struct lsc_request request;memcpy(&request,input,sizeof(request));request.magic=magic;request.sequence=++sequence;
  if(send(descriptor,&request,sizeof(request),MSG_NOSIGNAL)!=(ssize_t)sizeof(request)||
     recv(descriptor,output,bytes,0)!=(ssize_t)bytes) {
   /* An init-managed worker can restart while this process retains its
    * socket. Retry that stale connection once immediately, without the
    * normal absent-worker backoff or a multi-second calibration gap.
    */
   if(cached&&!attempt){close(descriptor);descriptor=-1;continue;}
   goto failed;
  }
  uint32_t *header=output;
  if(header[0]!=magic||header[1]!=sequence||header[2])goto failed;
  status=0;retry_after=0;goto done;
 }
failed:
 if(descriptor>=0)close(descriptor);
 descriptor=-1;retry_after=now.tv_sec+5;
done:
 descriptors[sensor]=descriptor;retries[sensor]=retry_after;
 pthread_mutex_unlock(&lock);return status;
}
static int query_lsc(unsigned sensor,const struct lsc_request *input,struct lsc_reply *output,uint32_t magic) {
 if(exchange(sensor,input,magic,output,sizeof(*output)))return -1;
 if(output->cct<1000||output->cct>20000)return -1;
 for(unsigned i=0;i<4*221;++i)
  if(!isfinite(output->gains[i])||output->gains[i]<.99f||output->gains[i]>=8.0f)return -1;
 return 0;
}
int talkman_lsc_query_sensor(unsigned sensor,const struct lsc_request *input,struct lsc_reply *output){return query_lsc(sensor,input,output,LSC_MAGIC);}
int talkman_lsc_metadata_query(unsigned sensor,const struct lsc_request *input,struct lsc_reply *output){return query_lsc(sensor,input,output,LSC_META_MAGIC);}
int talkman_lsc_query(const struct lsc_request *input,struct lsc_reply *output){return talkman_lsc_query_sensor(0,input,output);}
__attribute__((visibility("default")))
int talkman_color_query(unsigned sensor,const struct color_request *input,struct color_reply *output){
 if(!input||(input->magic!=COLOR_VIEW_MAGIC&&input->magic!=COLOR_STILL_MAGIC)||exchange(sensor,input,input->magic,output,sizeof(*output)))return -1;
 for(unsigned r=0;r<3;++r){int64_t sum=0;for(unsigned c=0;c<3;++c){int32_t v=output->matrix[r*3+c];if(v<-131072||v>131072)return -1;sum+=v;}if(sum<16000||sum>16800)return -1;}
 return 0;
}
int talkman_linear_query(unsigned sensor,const struct linear_request *input,struct linear_reply *output){
 if(exchange(sensor,input,LINEAR_MAGIC,output,sizeof(*output)))return -1;
 for(unsigned c=0;c<4;++c){
  const struct linear_curve *p=output->curves+c;
  if(output->black[c]>=1023||p->padding)return -1;
  for(unsigned i=0;i<9;++i)if(p->base[i]>4095||!isfinite(p->delta[i])||p->delta[i]<0||p->delta[i]>=512)return -1;
  for(unsigned i=0;i<8;++i)if(p->knees[i]>4095||(i&&p->knees[i]<p->knees[i-1]))return -1;
 }
 return 0;
}

#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>
#include <pthread.h>
#include <dlfcn.h>
#include <sys/system_properties.h>
#include <android/log.h>
#include "lsc_client.h"
#include "lsc_patch_layout.h"
#define LOG(...) __android_log_print(4,"TalkmanWindowsLSC",__VA_ARGS__)
typedef int (*update_fn)(void *,void *);
typedef void (*pack_fn)(const float *,void *);
typedef void (*scale_fn)(const float *,float *,int,int,int,int,int,int,int);
struct state {
 const void *context;void *private_state;
 uint32_t fingerprint;
 float awb_gains[3];
 int awb_valid;
 unsigned reports;
 uint32_t last_programmed_gain;
 int metadata_valid;
 unsigned metadata_reports;
 uint32_t metadata_cct,metadata_gain;
 float metadata[4*221];
};
static struct state slots[8];
static pthread_mutex_t guard=PTHREAD_MUTEX_INITIALIZER;
static uint32_t measured_gain_q8(unsigned sensor) {
 void *handle=dlopen(sensor?"/vendor/lib/libmmcamera_ducati.so":"/vendor/lib/libmmcamera_mot_imx230_longexp.so",RTLD_NOW|RTLD_LOCAL|RTLD_NOLOAD);
 if(!handle)return 0;
 uint32_t (*get)(void)=dlsym(handle,sensor?"talkman_ducati_gain_q8":"talkman_sensor_gain_q8");
 uint32_t gain=get?get():0;dlclose(handle);return gain;
}
static int prop(const char *name) {
 char value[PROP_VALUE_MAX]={0};__system_property_get(name,value);
 return value[0]=='1'&&!value[1];
}
static uint32_t fnv(const void *data,unsigned length) {
 const uint8_t *p=data;uint32_t h=2166136261u;
 for(unsigned i=0;i<length;++i)h=(h^p[i])*16777619u;
 return h;
}
static struct state *find_context(const void *ctx) {
 for(unsigned i=0;i<8;++i)if(slots[i].context==ctx)return slots+i;
 return NULL;
}
__attribute__((visibility("default")))
void talkman_lsc_register(void *ctx,const void *chromatix_ptr) {
 if(ctx&&chromatix_ptr) {
  const uint8_t *chromatix=chromatix_ptr;
  if(chromatix) {
   uint32_t fingerprint=fnv(chromatix+0x4080,0x104);
   pthread_mutex_lock(&guard);
   struct state *s=find_context(ctx);
   if(!s)for(unsigned i=0;i<8;++i)if(!slots[i].context){s=slots+i;break;}
   if(s) {
    memset(s,0,sizeof(*s));
    s->context=ctx;s->private_state=*(void **)((uint8_t *)ctx+0x312c);
    s->fingerprint=fingerprint;s->awb_valid=0;s->reports=0;
   }
   pthread_mutex_unlock(&guard);
  }
 }
}
__attribute__((visibility("default")))
int talkman_lsc_chromatix(void *ctx,void *data,update_fn original) {
 if(ctx&&data)talkman_lsc_register(ctx,*(const void *const *)data);
 return original(ctx,data);
}
__attribute__((visibility("default")))
int talkman_lsc_awb(void *ctx,void *data,update_fn original) {
 int result=original(ctx,data);
 if(result&&ctx&&data) {
  float gains[3];memcpy(gains,(uint8_t *)data+8,sizeof(gains));
  int valid=1;for(unsigned i=0;i<3;++i)if(!isfinite(gains[i])||gains[i]<.0625f||gains[i]>32.f)valid=0;
  pthread_mutex_lock(&guard);struct state *s=find_context(ctx);
  int supported=0;
  /* Some manual-AE updates contain no AWB measurement (three zeroes).
   * Preserve the last measured WB until a new valid measurement arrives.
   * Chromatix registration resets the cache for a new sensor session.
   */
  if(s){if(valid){memcpy(s->awb_gains,gains,sizeof(gains));s->awb_valid=1;}supported=s->fingerprint==0x352a339e||s->fingerprint==0x519d04c0||((s->fingerprint==0xcb872a85||s->fingerprint==0xa0973fbe)&&prop("persist.camera.talkman.winfrontlsc"));}
  pthread_mutex_unlock(&guard);
  if(supported&&valid&&prop("persist.camera.talkman.winlsc")) {
   pthread_mutex_lock((pthread_mutex_t *)((uint8_t *)ctx+0x10));
   *(uint32_t *)((uint8_t *)ctx+0x48)=1;
   pthread_mutex_unlock((pthread_mutex_t *)((uint8_t *)ctx+0x10));
  }
 }
 return result;
}
__attribute__((visibility("default")))
void talkman_lsc_destroy(void *ctx,void *unused,void (*original)(void *)) {
 (void)unused;
 pthread_mutex_lock(&guard);struct state *s=find_context(ctx);
 if(s)memset(s,0,sizeof(*s));
 pthread_mutex_unlock(&guard);
 original(ctx);
}
__attribute__((visibility("default")))
void talkman_lsc_publish_metadata(void *ctx,void *data) {
 if(!ctx||!data||!prop("persist.camera.talkman.winlsc")||
    !prop("persist.camera.talkman.windowsgeometry")||
    !*(uint32_t *)((uint8_t *)ctx+0x50)||*(uint32_t *)((uint8_t *)ctx+0x3128))return;
 uint8_t *output=*(uint8_t **)((uint8_t *)data+4);
 uint8_t *frame=output?*(uint8_t **)(output+0x18):NULL;if(!frame)return;
 pthread_mutex_lock(&guard);struct state *s=find_context(ctx);
 if(s&&s->metadata_valid&&s->private_state&&!*(uint32_t *)((uint8_t *)s->private_state+4)&&
    ((s->fingerprint!=0xcb872a85&&s->fingerprint!=0xa0973fbe)||prop("persist.camera.talkman.winfrontlsc"))) {
  /* Native ISP44 frame metadata ABI, independently verified in the original
   * trigger at2f72..2fc2. The public map spans the full RAW active array,
   * irrespective of preview binning, wide crops or digital zoom. Original
   * Windows crop math supplies the front module's four-pixel border.
   */
  float *map=(float *)(frame+0x4a08);
  unsigned even_gr=*(uint32_t *)((uint8_t *)s->private_state+0xee0c)!=0;
  for(unsigned i=0;i<221;++i){map[i*4]=s->metadata[i];map[i*4+1]=s->metadata[(even_gr?1:3)*221+i];map[i*4+2]=s->metadata[(even_gr?3:1)*221+i];map[i*4+3]=s->metadata[2*221+i];}
  if(s->metadata_reports<8||prop("persist.camera.talkman.lscdiag")){
   unsigned front=s->fingerprint==0xcb872a85||s->fingerprint==0xa0973fbe;
   LOG("PUBLISHED_STOCK_LSC sensor=%u mapFnv=%08x cct=%u gainQ8=%u fullRaw=%ux%u",front,fnv(map,4*221*sizeof(float)),s->metadata_cct,s->metadata_gain,front?2592:5344,front?1944:3744);
  }
  ++s->metadata_reports;
 }
 pthread_mutex_unlock(&guard);
}
__attribute__((visibility("default")))
int talkman_lsc_trigger(void *ctx,void *data,update_fn original) {
 int changed=0;
 if(ctx&&prop("persist.camera.talkman.winlsc")) {
  pthread_mutex_lock(&guard);struct state *s=find_context(ctx);
  uint32_t fingerprint=s?s->fingerprint:0;
  pthread_mutex_unlock(&guard);
  int front=fingerprint==0xcb872a85||fingerprint==0xa0973fbe;
  uint32_t gain=measured_gain_q8(front);
  pthread_mutex_lock(&guard);s=find_context(ctx);
  if(s&&(fingerprint==0x352a339e||fingerprint==0x519d04c0||(front&&prop("persist.camera.talkman.winfrontlsc")))&&gain>=256&&gain!=s->last_programmed_gain) {
   s->last_programmed_gain=gain;changed=1;
  }
  pthread_mutex_unlock(&guard);
 }
 if(changed) {
  pthread_mutex_lock((pthread_mutex_t *)((uint8_t *)ctx+0x10));
  *(uint32_t *)((uint8_t *)ctx+0x48)=1;
  pthread_mutex_unlock((pthread_mutex_t *)((uint8_t *)ctx+0x10));
 }
 int result=original(ctx,data);
 if(result)talkman_lsc_publish_metadata(ctx,data);
 return result;
}
__attribute__((visibility("default")))
void talkman_lsc_pack(const float *native,void *command,pack_fn original) {
 if(!native||!command){original(native,command);return;}
 const uint8_t *private_state=(const uint8_t *)command-8;
 struct state snapshot={0};
 pthread_mutex_lock(&guard);
 for(unsigned i=0;i<8;++i)if(slots[i].private_state==private_state) {
  snapshot=slots[i];slots[i].metadata_valid=0;if(slots[i].reports<32)++slots[i].reports;break;
 }
 pthread_mutex_unlock(&guard);
 int front=snapshot.fingerprint==0xcb872a85||snapshot.fingerprint==0xa0973fbe;
 if(!snapshot.context||(!front&&snapshot.fingerprint!=0x352a339e&&snapshot.fingerprint!=0x519d04c0)) {
  original(native,command);return;
 }
 const uint32_t *g=(const uint32_t *)(private_state+0x2b9c);
 uint32_t full_w=g[0],full_h=g[1],out_w=g[2],out_h=g[3],x=g[4],y=g[5],scale=g[6];
 if(prop("persist.camera.talkman.lscdiag")&&snapshot.reports<8)
  LOG("Native geometry fp=%08x full=%ux%u out=%ux%u offset=%u/%u scale=%u flash=%u awb=%d gain=%f",
      snapshot.fingerprint,full_w,full_h,out_w,out_h,x,y,scale,
      *(const uint32_t *)(private_state+4),snapshot.awb_valid,*(const float *)(private_state+0xc4e0));
 if(!prop("persist.camera.talkman.winlsc")||!prop("persist.camera.talkman.windowsgeometry")||
    !snapshot.awb_valid||*(const uint32_t *)(private_state+4)!=0||
    *(const uint32_t *)((const uint8_t *)snapshot.context+0x3128)!=0) {
  original(native,command);return;
 }
 /* The legacy sensor module calls its first mode "full sensor". The stock
  * calibration reference is wider: Windows ff02 is X176..5167 inside ff00.
  * Translate only these proven register windows, not arbitrary aspect ratios.
  */
 if(front) {
  /* Legacy Camera1 reports its selected preview mode as "full sensor";
   * native Camera2 instead reports the unbinned mode. Both must resolve to
   * the same real 2600x1952 calibration reference below.
   */
  if(!prop("persist.camera.talkman.winfrontlsc")||
     !((full_w==2592&&full_h==1944)||(full_w==out_w&&full_h==out_h))||x||y){original(native,command);return;}
  /* Exact physical windows from the original 0A214000 mode register programs.
   * Its calibration includes the four-pixel border outside each side of the
   * public RAW image. Binned modes read the same physical region at2x.
   */
  if(out_w==2592&&(out_h==1944||out_h==1456)){x=4;y=out_h==1944?4:248;scale=1;}
  else if(out_w==1296&&(out_h==972||out_h==728)){x=4;y=out_h==972?4:248;scale=2;}
  else {original(native,command);return;}
  full_w=2600;full_h=1952;
 } else {
  if((full_w!=4992&&full_w!=5344)||full_h!=3744||scale!=1){original(native,command);return;}
  if(out_w==4992&&out_h==3744&&(x==0||x==176)&&y==0)x=176;
  else if(out_w==5344&&out_h==3008&&x==0&&(y==0||y==368))y=368;
  else if(!(out_w==5344&&out_h==3744&&x==0&&y==0)){original(native,command);return;}
  full_w=5344;
 }
 uint32_t config=*(const uint32_t *)((uint8_t *)command+0x708);
 if(((config>>18)&63)+2!=17||((config>>24)&63)+2!=13){original(native,command);return;}
 float gain=*(const float *)(private_state+0xc4e0);
 uint32_t actual_gain=measured_gain_q8(front);
 if(actual_gain>=256&&actual_gain<=65535)gain=actual_gain/256.f;
 float rr=256.f*snapshot.awb_gains[1]/snapshot.awb_gains[0];
 float bb=256.f*snapshot.awb_gains[1]/snapshot.awb_gains[2];
 if(!isfinite(gain)||gain<1.f||gain>255.f||rr<31.5f||rr>=512.5f||bb<31.5f||bb>=512.5f){original(native,command);return;}
 struct lsc_request request={LSC_MAGIC,0,(unsigned)(rr+.5f),(unsigned)(bb+.5f),(unsigned)(gain*256.f+.5f)};
 struct lsc_reply reply,metadata_reply;
 if(talkman_lsc_query_sensor(front,&request,&reply)){original(native,command);return;}
 if(talkman_lsc_metadata_query(front,&request,&metadata_reply)){original(native,command);return;}
 for(unsigned i=0;i<4*221;++i)if(metadata_reply.gains[i]<1.f){original(native,command);return;}
 Dl_info info;
 if(!dladdr((void *)original,&info)||!info.dli_fbase){original(native,command);return;}
 scale_fn scale_table=(scale_fn)((uintptr_t)info.dli_fbase+TALKMAN_LSC_SCALE_OFFSET+1);
 float hardware[4*221];
 for(unsigned c=0;c<4;++c)
  scale_table(reply.gains+c*221,hardware+c*221,full_w,full_h,out_w,out_h,x,y,scale);
 for(unsigned i=0;i<4*221;++i)if(!isfinite(hardware[i])||hardware[i]<.5f||hardware[i]>8.1f){original(native,command);return;}
 original(hardware,command);
 pthread_mutex_lock(&guard);struct state *s=find_context(snapshot.context);
 if(s&&s->private_state==private_state){memcpy(s->metadata,metadata_reply.gains,sizeof(s->metadata));s->metadata_cct=metadata_reply.cct;s->metadata_gain=request.gain_q8;s->metadata_valid=1;}
 pthread_mutex_unlock(&guard);
 if(snapshot.reports<24||prop("persist.camera.talkman.lscdiag"))
  LOG("CONSUMED_STOCK_LSC sensor=%u WindowsCCT=%u response=%u/%u sensorGainQ8=%u strength=%.6f geometry=%ux%u/%u/%u scale=%u; nativeScaler and realISP44 pack",
      front,reply.cct,request.red_q8,request.blue_q8,request.gain_q8,reply.strength,out_w,out_h,x,y,scale);
}

/* Original Windows RAW10 BLC/linearization into the actual ISP40 consumer.
 * No sensor programming here; source gains come from its real register tuple.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <string.h>
#include <pthread.h>
#include <dlfcn.h>
#include <sys/system_properties.h>
#include <android/log.h>
#include "lsc_client.h"
typedef int (*linear_update_fn)(void *,void *);
typedef int (*linear_config_fn)(void *,const void *);
struct linear_state {void *ctx,*private_state;uint32_t fingerprint;uint64_t last_gain;unsigned reports;};
static struct linear_state linear_slots[8];
static pthread_mutex_t linear_guard=PTHREAD_MUTEX_INITIALIZER;
static int linear_prop(const char *key){char value[PROP_VALUE_MAX]={0};__system_property_get(key,value);return value[0]=='1'&&!value[1];}
static uint32_t linear_fnv(const void *ptr,unsigned n){const uint8_t *p=ptr;uint32_t h=2166136261u;for(unsigned i=0;i<n;++i)h=(h^p[i])*16777619u;return h;}
static struct linear_state *linear_find(void *ctx){for(unsigned i=0;i<8;++i)if(linear_slots[i].ctx==ctx)return linear_slots+i;return NULL;}
static int linear_sensor(uint32_t fp){if(fp==0x352a339e||fp==0x519d04c0)return 0;if(fp==0xcb872a85||fp==0xa0973fbe)return 1;return -1;}
static uint64_t linear_gain(unsigned sensor){
 void *handle=dlopen(sensor?"/vendor/lib/libmmcamera_ducati.so":"/vendor/lib/libmmcamera_mot_imx230_longexp.so",RTLD_NOW|RTLD_LOCAL|RTLD_NOLOAD);if(!handle)return 0;
 uint64_t (*get)(void)=dlsym(handle,sensor?"talkman_ducati_components_q8":"talkman_sensor_components_q8");uint64_t pair=get?get():0;dlclose(handle);return pair;
}
__attribute__((visibility("default")))
void talkman_linear_register(void *ctx,const void *chromatix){
 if(!ctx||!chromatix)return;uint32_t fp=linear_fnv((const uint8_t *)chromatix+0x4080,0x104);
 pthread_mutex_lock(&linear_guard);struct linear_state *s=linear_find(ctx);if(!s)for(unsigned i=0;i<8;++i)if(!linear_slots[i].ctx){s=linear_slots+i;break;}
 if(s){memset(s,0,sizeof(*s));s->ctx=ctx;s->private_state=*(void **)((uint8_t *)ctx+0x312c);s->fingerprint=fp;}pthread_mutex_unlock(&linear_guard);
}
__attribute__((visibility("default")))
int talkman_linear_chromatix(void *ctx,void *data,linear_update_fn original){if(ctx&&data)talkman_linear_register(ctx,*(const void *const *)data);return original(ctx,data);}
__attribute__((visibility("default")))
void talkman_linear_destroy(void *ctx,void *unused,void (*original)(void *)){(void)unused;pthread_mutex_lock(&linear_guard);struct linear_state *s=linear_find(ctx);if(s)memset(s,0,sizeof(*s));pthread_mutex_unlock(&linear_guard);original(ctx);}
__attribute__((visibility("default")))
int talkman_linear_trigger(void *ctx,void *data,linear_update_fn original){
 int changed=0;
 if(ctx&&linear_prop("persist.camera.talkman.winlinear")){
  pthread_mutex_lock(&linear_guard);struct linear_state *s=linear_find(ctx);int sensor=s?linear_sensor(s->fingerprint):-1;pthread_mutex_unlock(&linear_guard);
  uint64_t gain=sensor<0?0:linear_gain((unsigned)sensor);
  pthread_mutex_lock(&linear_guard);s=linear_find(ctx);if(s&&gain&&gain!=s->last_gain){s->last_gain=gain;changed=1;}pthread_mutex_unlock(&linear_guard);
 }
 if(changed){pthread_mutex_lock((pthread_mutex_t *)((uint8_t *)ctx+0x10));*(uint32_t *)((uint8_t *)ctx+0x48)=1;pthread_mutex_unlock((pthread_mutex_t *)((uint8_t *)ctx+0x10));}
 return original(ctx,data);
}
__attribute__((visibility("default")))
int talkman_linear_config(void *private_state,const void *native,linear_config_fn original){
 struct linear_state snapshot={0};pthread_mutex_lock(&linear_guard);
 for(unsigned i=0;i<8;++i)if(linear_slots[i].private_state==private_state){snapshot=linear_slots[i];if(linear_slots[i].reports<32)++linear_slots[i].reports;break;}
 pthread_mutex_unlock(&linear_guard);int sensor=linear_sensor(snapshot.fingerprint);
 if(!snapshot.ctx||sensor<0||!linear_prop("persist.camera.talkman.winlinear")||
    *(uint32_t *)((uint8_t *)snapshot.ctx+0x3128))return original(private_state,native);
 uint64_t gain=linear_gain((unsigned)sensor);if(!gain)return original(private_state,native);
 struct linear_request q={LINEAR_MAGIC,0,(uint32_t)(gain>>32),(uint32_t)gain,0};struct linear_reply r;
 if(talkman_linear_query((unsigned)sensor,&q,&r))return original(private_state,native);
 int status=original(private_state,r.curves);
 if(status&&(snapshot.reports<16||linear_prop("persist.camera.talkman.lscdiag")))
  __android_log_print(4,"TalkmanWindowsLinear","CONSUMED_STOCK_LINEAR sensor=%d analogQ8=%u digitalQ8=%u RAW10black=%u/%u/%u/%u; originalWindows curves and realISP40 pack",sensor,q.analog_q8,q.digital_q8,r.black[0],r.black[1],r.black[2],r.black[3]);
 return status;
}
