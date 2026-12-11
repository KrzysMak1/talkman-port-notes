/* Guarded original single autofocus integration. Full Windows parity is NOT
 * claimed: continuous/manual/zoom/face modes remain native; unavailable AE,
 * histogram and motion inputs retain original constructor defaults.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <unistd.h>
#include <errno.h>
#include <dlfcn.h>
#include <pthread.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/time.h>
#include <time.h>
#include <sys/system_properties.h>
#include <android/log.h>
#include "af_geometry.h"
#include "af_lens_command.h"
#ifndef AF_SOCKET
#define AF_SOCKET "/data/vendor/camera/windows-af.sock"
#endif
#define LOG(...) __android_log_print(4,"TalkmanWindowsAF",__VA_ARGS__)
typedef int (*set_fn)(void *,void *,void *);
typedef void (*process_fn)(void *,void *,void *);
static pthread_mutex_t guard=PTHREAD_RECURSIVE_MUTEX_INITIALIZER_NP;
struct af_live {
 uint8_t *object;int fd,owned,full,roi_ok,roi_active,phase;uint16_t roi[4];uint32_t physical,sequence,last_frame,frames,last_status;
 uint64_t settling,deadline;struct af_geometry geometry;uint8_t backup[0xf8];
};
static struct af_live slots[4];
static void (*pack)(void *,void *);static void (*focus_status)(void *,int,int);
static uint32_t get32(const void *p,unsigned o){uint32_t v;memcpy(&v,(const uint8_t *)p+o,4);return v;}
static void put32(void *p,unsigned o,uint32_t v){memcpy((uint8_t *)p+o,&v,4);}
static uint64_t now_us(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000u+t.tv_nsec/1000u;}
static int enabled(void){char v[PROP_VALUE_MAX]={0};__system_property_get("persist.camera.talkman.windowsaf",v);return v[0]=='1'&&!v[1];}
static struct af_live *find(void *obj,int create){
 for(unsigned i=0;i<4;++i)if(slots[i].object==obj)return slots+i;
 if(create)for(unsigned i=0;i<4;++i)if(!slots[i].object){slots[i].object=obj;slots[i].fd=-1;return slots+i;}
 return NULL;
}
static int utilities(void){
 if(pack&&focus_status)return 1;
 void *h=dlopen("libmmcamera2_q3a_core.so",RTLD_NOW|RTLD_LOCAL|RTLD_NOLOAD);if(!h)return 0;
 pack=dlsym(h,"af_util_pack_output");focus_status=dlsym(h,"af_util_update_focus_status");dlclose(h);
 return pack&&focus_status;
}
static void disconnect_worker(struct af_live *s){if(s->fd>=0)close(s->fd);s->fd=-1;}
static int exchange(struct af_live *s,struct af_request *q,struct af_reply *r){
 if(s->fd<0){
  int fd=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);if(fd<0)return -1;
  struct timeval t={0,100000};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&t,sizeof(t));setsockopt(fd,SOL_SOCKET,SO_SNDTIMEO,&t,sizeof(t));
  struct sockaddr_un a={.sun_family=AF_UNIX};strcpy(a.sun_path,AF_SOCKET);
  struct ucred peer;socklen_t length=sizeof(peer);
  if(connect(fd,(void *)&a,sizeof(a))||getsockopt(fd,SOL_SOCKET,SO_PEERCRED,&peer,&length)||peer.uid!=1006){close(fd);return -2;}
  s->fd=fd;
 }
 q->magic=TALKMAN_AF_MAGIC;q->version=TALKMAN_AF_VERSION;q->sequence=++s->sequence;
 q->physical=s->physical;q->viewport[2]=q->viewport[3]=1;q->zoom=1;
 if(s->roi_active){
  uint32_t w=get32(s->object,0x3b64),h=get32(s->object,0x3b60);if(!w||!h)return -4;
  q->flags|=1;q->roi[0]=(float)s->roi[0]/w;q->roi[1]=(float)s->roi[1]/h;
  q->roi[2]=(float)s->roi[2]/w;q->roi[3]=(float)s->roi[3]/h;
 }
 if(send(s->fd,q,sizeof(*q),MSG_NOSIGNAL)!=sizeof(*q)||recv(s->fd,r,sizeof(*r),MSG_TRUNC)!=sizeof(*r)||
  r->magic!=q->magic||r->sequence!=q->sequence||r->frame!=q->frame||r->status){disconnect_worker(s);return -3;}
 return 0;
}
static void clear_output(struct af_live *s,void *out,uint32_t frame){memset(s->object+0x4cb0,0,0xc90);memset(out,0,0xc90);put32(s->object,0x1c,frame);}
static void config_output(struct af_live *s){
 memcpy(s->object+0x54ec,s->object+0x3c18,0xf8);put32(s->object,0x4cb8,get32(s->object,0x4cb8)|256);put32(s->object,0x4cb4,1);
}
static void publish(struct af_live *s,void *out,int status){
 /* Native callers own the current/previous status cache; the utility only
  * writes the outgoing status structure. Maintain both native domains.
  */
 put32(s->object,0xc,(uint32_t)status);focus_status(s->object,status,1);put32(s->object,0x10,(uint32_t)status);pack(s->object,out);
}
static void restore(struct af_live *s,void *out,const char *reason,uint32_t frame){
 disconnect_worker(s);s->phase=2;s->frames=0;clear_output(s,out,frame);
 memcpy(s->object+0x3c18,s->backup,0xf8);uint32_t gen=frame?frame:1;put32(s->object,0x3c18,gen);
 config_output(s);publish(s,out,2);LOG("RESTORE_NATIVE frame=%u reason=%s generation=%u",frame,reason,gen);
}
static int move(struct af_live *s,const struct af_reply *r,uint32_t frame){
 uint32_t action=r->original_result[1],target=r->original_result[2],delay=r->original_result[3];
 if(!action||target==0xffffffffu||target==s->physical)return 0;
 if(action!=2||target<621||target>1481||delay>50)return -1;
 talkman_native_move_cb cb=(talkman_native_move_cb)(uintptr_t)get32(s->object,0x596c);
 uint32_t index=get32(s->object,0x10d4);if(index>999)return -2;
 if(talkman_af_send_physical(cb,(int32_t)get32(s->object,0x5968),get32(s->object,0x8794),frame,index,target,delay))return -3;
 /* ACK is the real MCT actuator return. Keep exact physical DAC separately;
  * the native compatibility cache remains in its own0..999 index domain.
  */
 s->physical=target;int mapped=999-(int)(((target-621)*1000u+430u)/860u);if(mapped<0)mapped=0;if(mapped>999)mapped=999;
 put32(s->object,0x10d4,(uint32_t)mapped);s->settling=now_us()+(uint64_t)delay*1000u;
 LOG("ORIGINAL_LENS_ACK frame=%u physical=%u settling_ms=%u native_index=%d",frame,target,delay,mapped);return 0;
}
static int begin(struct af_live *s,void *out){
 if(!utilities()||!s->owned||!s->full||!s->roi_ok||get32(s->object,0x3d5c)!=2)return 0;
 uint32_t index=get32(s->object,0x10d4);if(index>999)return 0;
 if(!s->physical)s->physical=621+860*(999-index)/1000u;
 struct af_request q={.command=1};struct af_reply r={0};q.frame=get32(s->object,0x5984);
 if(exchange(s,&q,&r))return 0;
 struct af_geometry g;
 /* Config IDs are the requesting SOF, not arbitrary generation numbers.
  * The real AF port also uses this field as skip-until-frame scheduling.
  */
 if(af_geometry_make(&g,&r,get32(s->object,0x3b64),get32(s->object,0x3b60),q.frame?q.frame:1)){disconnect_worker(s);return 0;}
 if(!s->phase||s->phase==2)memcpy(s->backup,s->object+0x3c18,0xf8);
 s->geometry=g;s->phase=1;s->frames=0;s->last_frame=0;s->last_status=~0u;s->deadline=now_us()+6000000u;
 clear_output(s,out,q.frame);af_geometry_config(&g,s->object+0x3c18);config_output(s);
 if(move(s,&r,q.frame)){restore(s,out,"initial-actuator-ACK",q.frame);return 1;}
 publish(s,out,3);
 LOG("ORIGINAL_AF_BEGIN frame=%u physical=%u ROI=%u/%u/%u/%u grid=%ux%u pixels=%u generation=%u touch=%d requested=%u/%u/%u/%u aux=original-constructor-defaults",q.frame,s->physical,g.left,g.top,g.width,g.height,g.h,g.v,g.pixels,g.generation,s->roi_active,s->roi[0],s->roi[1],s->roi[2],s->roi[3]);return 1;
}
__attribute__((visibility("default")))
int talkman_af_set(void *parameter,void *out,void *obj,set_fn original){
 if(!parameter||!out||!obj)return original(parameter,out,obj);
 pthread_mutex_lock(&guard);struct af_live *s=find(obj,1);unsigned type=get32(parameter,0);
 if(s&&type==2){Dl_info info={0};const void *p=(void *)(uintptr_t)get32(parameter,16);s->owned=p&&dladdr(p,&info)&&info.dli_fname&&strstr(info.dli_fname,"libactuator_talkman_bu24210_")!=NULL;s->roi_ok=1;}
 if(s&&type==13){
  /* The pinned ELF copies exactly0x4c bytes from parameter+8 to context3d10.
   * Its first rectangle at+0x10 is already CAMIF coordinates from the port.
   * Preserve the caller's rectangle, not the donor's expanded BF window.
   * Face/multiple regions require their original semantics and stay native.
   */
  uint32_t kind=get32(parameter,12),count=get32(parameter,20),w=get32(obj,0x3b64),h=get32(obj,0x3b60);
  uint16_t roi[4]={0};memcpy(roi,(const uint8_t *)parameter+24,8);
  int active=count==1&&(kind==0||kind==2),ok=(kind==0||kind==2)&&count<=1;
  if(active)ok=ok&&w&&h&&roi[2]&&roi[3]&&(uint32_t)roi[0]+roi[2]<=w&&(uint32_t)roi[1]+roi[3]<=h;
  if((s->phase==1||s->phase==3)&&(!ok||active!=s->roi_active||(active&&memcmp(roi,s->roi,8))))
   restore(s,out,"ROI-change",get32(obj,0x5984));
  s->roi_ok=ok;s->roi_active=ok&&active;memcpy(s->roi,roi,8);
 }
 if(s&&type==21){uint32_t w=get32(obj,0x3b64),h=get32(obj,0x3b60);s->full=w&&h&&!get32(parameter,8)&&!get32(parameter,12)&&get32(parameter,16)==w&&get32(parameter,20)==h&&!get32(parameter,24)&&!get32(parameter,28);}
 /* Actual pinned enum:11=CANCEL,12=BESTSHOT,13=ROI,14=no-op. Public
  * headers from other Qualcomm versions insert STOP and shift these values.
  * Camera2 repeats unchanged mode/scene settings with its preview requests.
  */
 if(s&&(s->phase==1||s->phase==3)&&(!enabled()||(type==9&&get32(parameter,8)!=get32(obj,0x3d5c))||type==10||type==11||(type==12&&get32(parameter,8)!=get32(obj,0x4824))||(type==21&&!s->full))){
  LOG("ORIGINAL_AF_CONTROL type=%u value=%u mode=%u fullViewport=%d",type,get32(parameter,8),get32(obj,0x3d5c),s->full);
  restore(s,out,"control-or-mode-change",get32(obj,0x5984));
 }
 if(s&&type==6&&enabled()&&begin(s,out)){pthread_mutex_unlock(&guard);return 1;}
 if(s&&type==6&&enabled())LOG("NATIVE_AF_REQUEST mode=%u owner=%d fullViewport=%d sensor=%ux%u crop=%u/%u/%u/%u pp=%u/%u/%u/%u out=%u/%u",get32(obj,0x3d5c),s->owned,s->full,get32(obj,0x3b64),get32(obj,0x3b60),get32(obj,0x5940),get32(obj,0x5944),get32(obj,0x5948),get32(obj,0x594c),get32(obj,0x5950),get32(obj,0x5954),get32(obj,0x5958),get32(obj,0x595c),get32(obj,0x5960),get32(obj,0x5964));
 int result=original(parameter,out,obj);
 /* SOF controls still arrive if the port withholds missing/synchronizing
  * statistic buffers; a frame-count-only timeout cannot recover that case.
  */
 if(s&&s->phase==1&&s->deadline&&type==27&&now_us()>s->deadline)
  restore(s,out,"SOF-watchdog",get32(obj,0x5984));
 pthread_mutex_unlock(&guard);return result;
}
__attribute__((visibility("default")))
void talkman_af_process_live(void *stats,void *out,void *obj,process_fn original){
 if(!stats||!out||!obj){original(stats,out,obj);return;}
 pthread_mutex_lock(&guard);struct af_live *s=find(obj,0);
 if(!s||!s->phase){pthread_mutex_unlock(&guard);original(stats,out,obj);return;}
 uint32_t frame=get32(stats,4);const struct talkman_bf_frame *bf=(const void *)(uintptr_t)get32(stats,0x14);
 if(s->phase==2){
  if((get32(stats,0)&4)&&bf&&bf->config_id==get32(obj,0x3c18)){s->phase=0;pthread_mutex_unlock(&guard);original(stats,out,obj);return;}
  clear_output(s,out,frame);config_output(s);publish(s,out,2);pthread_mutex_unlock(&guard);return;
 }
 if(!enabled()){restore(s,out,"disabled",frame);pthread_mutex_unlock(&guard);return;}
 if(s->phase==3){clear_output(s,out,frame);publish(s,out,s->last_status==4?1:2);pthread_mutex_unlock(&guard);return;}
 clear_output(s,out,frame);++s->frames;
 if(!(get32(stats,0)&4)||!bf||!af_geometry_accept(&s->geometry,bf)||now_us()<s->settling||
  (s->last_frame&&(int32_t)(frame-s->last_frame)<=0)){
  if(s->frames>90)restore(s,out,"configuration-or-statistics-timeout",frame);
  else{
   if((s->frames<=3||s->frames%30==0)&&(get32(stats,0)&4)&&bf)
    LOG("WAIT_ORIGINAL_WINDOW frame=%u generation=%u expected=%u grid=%ux%u expectedGrid=%ux%u count=%u expectedCount=%u",frame,bf->config_id,s->geometry.generation,bf->h,bf->v,s->geometry.h,s->geometry.v,bf->count[0][0],s->geometry.pixels/4);
   if(s->frames<=3)config_output(s);publish(s,out,3);
  }
  pthread_mutex_unlock(&guard);return;
 }
 s->last_frame=frame;struct af_request q={.command=2,.frame=frame,.pixels=s->geometry.pixels,.controls=1};struct af_reply r={0};
 memcpy(&q.bf,bf,sizeof(q.bf));
 if(exchange(s,&q,&r)||!r.input_accepted){restore(s,out,"original-worker-input",frame);pthread_mutex_unlock(&guard);return;}
 struct af_geometry next;
 if(af_geometry_make(&next,&r,get32(obj,0x3b64),get32(obj,0x3b60),s->geometry.generation)){
  restore(s,out,"original-window",frame);pthread_mutex_unlock(&guard);return;
 }
 if(memcmp(&next,&s->geometry,sizeof(next))){next.generation=frame?frame:1;s->geometry=next;af_geometry_config(&next,s->object+0x3c18);config_output(s);LOG("ORIGINAL_AF_WINDOW frame=%u ROI=%u/%u/%u/%u grid=%ux%u pixels=%u generation=%u",frame,next.left,next.top,next.width,next.height,next.h,next.v,next.pixels,next.generation);}
 if(move(s,&r,frame)){restore(s,out,"actuator-ACK",frame);pthread_mutex_unlock(&guard);return;}
 uint32_t state=r.original_result[0];int status=state==4?1:(state==5?2:3);publish(s,out,status);
 if(state==4||state==5){s->deadline=0;s->phase=3;} /* Android single AF stays locked until cancel/new trigger. */
 if(state!=s->last_status){LOG("ORIGINAL_AF_STATE frame=%u state=%u physical=%u inputAccepted=1 generation=%u",frame,state,s->physical,s->geometry.generation);s->last_status=state;}
 pthread_mutex_unlock(&guard);
}
__attribute__((visibility("default")))
void talkman_af_done(void *obj,int success,void (*original)(void *,int)){
 if(!obj){original(obj,success);return;}
 pthread_mutex_lock(&guard);uint32_t dac=get32(obj,0x3500),physical=get32(obj,0x3504);original(obj,success);
 struct af_live *s=find(obj,0);if(s&&success){uint32_t index=get32(obj,0x10d4);if(dac&&physical>=621&&physical<=1481)s->physical=physical;else if(index<=999)s->physical=621+860*(999-index)/1000u;}
 pthread_mutex_unlock(&guard);
}
__attribute__((visibility("default")))
void talkman_af_roi(void *obj,void *unused,void (*original)(void *)){
 (void)unused;original(obj);pthread_mutex_lock(&guard);struct af_live *s=find(obj,0);
 if(s){
  if(s->phase==1||s->phase==3){
   if(!s->roi_ok)restore(s,s->object+0x4cb0,"unsupported-ROI",get32(obj,0x5984));
   else{af_geometry_config(&s->geometry,s->object+0x3c18);config_output(s);}
  }
 }
 pthread_mutex_unlock(&guard);
}
__attribute__((visibility("default")))
void talkman_af_destroy(void *obj,void *unused,void (*original)(void *)){
 (void)unused;pthread_mutex_lock(&guard);struct af_live *s=find(obj,0);if(s){disconnect_worker(s);memset(s,0,sizeof(*s));}
 pthread_mutex_unlock(&guard);original(obj);
}
