#define _GNU_SOURCE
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
static int descriptor=-1;
static time_t retry_after;
static uint32_t sequence;
int talkman_lsc_query(const struct lsc_request *input,struct lsc_reply *output) {
 if(!input||!output)return -1;
 pthread_mutex_lock(&lock);
 int status=-1;
 if(descriptor<0) {
  if(time(NULL)<retry_after)goto done;
  descriptor=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);
  if(descriptor<0)goto failed;
  struct timeval timeout={0,50000};
  if(setsockopt(descriptor,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout))||
     setsockopt(descriptor,SOL_SOCKET,SO_SNDTIMEO,&timeout,sizeof(timeout)))goto failed;
  struct sockaddr_un address={.sun_family=AF_UNIX};strcpy(address.sun_path,LSC_SOCKET);
  if(connect(descriptor,(struct sockaddr *)&address,sizeof(address)))goto failed;
  struct ucred peer;socklen_t size=sizeof(peer);
  if(getsockopt(descriptor,SOL_SOCKET,SO_PEERCRED,&peer,&size)||peer.uid!=1006)goto failed;
 }
 struct lsc_request request=*input;request.magic=LSC_MAGIC;request.sequence=++sequence;
 if(send(descriptor,&request,sizeof(request),MSG_NOSIGNAL)!=sizeof(request)||
    recv(descriptor,output,sizeof(*output),0)!=sizeof(*output)||
    output->magic!=LSC_MAGIC||output->sequence!=sequence||output->status||
    output->cct<1000||output->cct>20000)goto failed;
 for(unsigned i=0;i<4*221;++i)
  if(!isfinite(output->gains[i])||output->gains[i]<.99f||output->gains[i]>=8.0f)goto failed;
 status=0;goto done;
failed:
 if(descriptor>=0)close(descriptor);
 descriptor=-1;retry_after=time(NULL)+5;
done:
 pthread_mutex_unlock(&lock);return status;
}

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
 *(float *)(state+0xc4e0)=1.0f;
 if(special==1)*(uint32_t *)(state+4)=1;
 if(candidate) {
  void *helper=dlopen("libtalkman_windows_lsc.so",RTLD_NOW|RTLD_LOCAL);
  void (*reg)(void *,const void *)=dlsym(helper,"talkman_lsc_register");
  if(!helper||!reg)return 7;
  void *ch=dlopen("/vendor/lib/libchromatix_mot_imx230_snapshot.so",RTLD_NOW|RTLD_LOCAL);
  void *(*load)(void)=ch?dlsym(ch,"load_chromatix"):NULL;if(!load)return 8;
  reg(ctx,load());
 }
 uint32_t input[0x178/4]={0};float gains[3]={1.498f,1.f,1.964f};
 memcpy((uint8_t *)input+8,gains,sizeof(gains));input[0x14/4]=4085;
 uint32_t untouched[sizeof(input)/4];memcpy(untouched,input,sizeof(input));
 if(awb(ctx,input)!=1||memcmp(untouched,input,sizeof(input)))return 9;
 float native[4*221];for(unsigned c=0;c<4;++c)for(unsigned i=0;i<221;++i)native[c*221+i]=1.f+.1f*c+(float)i/10000.f;
 uint8_t before[0x740];memcpy(before,state+8,sizeof(before));
 uint32_t cfg=(15u<<18)|(11u<<24);memcpy(state+8+0x708,&cfg,4);
 pack(native,state+8);
 if(enabled&&special!=1&&special!=2) {
  struct lsc_request q={LSC_MAGIC,0,171,130,256};struct lsc_reply r;
  if(talkman_lsc_query(&q,&r)||r.cct!=3695)return 10;
  float hardware[4*221];
  for(unsigned c=0;c<4;++c)scale(r.gains+c*221,hardware+c*221,5344,3744,geometry[2],geometry[3],0,geometry[5],1);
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
 pthread_mutex_destroy((pthread_mutex_t *)(ctx+0x10));free(ctx);free(state);return 0;
}
