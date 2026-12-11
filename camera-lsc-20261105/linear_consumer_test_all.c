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
static int descriptors[2]={-1,-1};
static time_t retries[2];
static uint32_t sequence;
static int exchange(unsigned sensor,const void *input,uint32_t magic,void *output,size_t bytes) {
 if(sensor>1||!input||!output)return -1;
 pthread_mutex_lock(&lock);
 int descriptor=descriptors[sensor];time_t retry_after=retries[sensor];struct timespec now;clock_gettime(CLOCK_MONOTONIC,&now);
 int status=-1;
 if(descriptor<0) {
  if(now.tv_sec<retry_after)goto done;
  descriptor=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);
  if(descriptor<0)goto failed;
  struct timeval timeout={0,50000};
  if(setsockopt(descriptor,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout))||
     setsockopt(descriptor,SOL_SOCKET,SO_SNDTIMEO,&timeout,sizeof(timeout)))goto failed;
  struct sockaddr_un address={.sun_family=AF_UNIX};strcpy(address.sun_path,sensor?LSC_FRONT_SOCKET:LSC_SOCKET);
  if(connect(descriptor,(struct sockaddr *)&address,sizeof(address)))goto failed;
  struct ucred peer;socklen_t size=sizeof(peer);
  if(getsockopt(descriptor,SOL_SOCKET,SO_PEERCRED,&peer,&size)||peer.uid!=1006)goto failed;
 }
 struct lsc_request request;memcpy(&request,input,sizeof(request));request.magic=magic;request.sequence=++sequence;
 if(send(descriptor,&request,sizeof(request),MSG_NOSIGNAL)!=sizeof(request)||
    recv(descriptor,output,bytes,0)!=(ssize_t)bytes)goto failed;
 uint32_t *header=output;
 if(header[0]!=magic||header[1]!=sequence||header[2])goto failed;
 status=0;goto done;
failed:
 if(descriptor>=0)close(descriptor);
 descriptor=-1;retry_after=now.tv_sec+5;
done:
 descriptors[sensor]=descriptor;retries[sensor]=retry_after;
 pthread_mutex_unlock(&lock);return status;
}
int talkman_lsc_query_sensor(unsigned sensor,const struct lsc_request *input,struct lsc_reply *output) {
 if(exchange(sensor,input,LSC_MAGIC,output,sizeof(*output)))return -1;
 if(output->cct<1000||output->cct>20000)return -1;
 for(unsigned i=0;i<4*221;++i)
  if(!isfinite(output->gains[i])||output->gains[i]<.99f||output->gains[i]>=8.0f)return -1;
 return 0;
}
int talkman_lsc_query(const struct lsc_request *input,struct lsc_reply *output){return talkman_lsc_query_sensor(0,input,output);}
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

/* Real ISP40 init/config/quantizer functions on private objects, no camera I/O. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <dlfcn.h>
#include "lsc_client.h"
#include "clark_sensor_abi.h"
typedef int (*init_fn)(void *);
typedef int (*config_fn)(void *,const void *);
static int program_tuple(unsigned front,unsigned gain,uint64_t *components){
 void *h=dlopen(front?"/vendor/lib/libmmcamera_ducati.so":"/vendor/lib/libmmcamera_mot_imx230_longexp.so",RTLD_NOW|RTLD_LOCAL);
 struct ducati_sensor_lib *(*open)(void)=h?dlsym(h,"sensor_open_lib"):NULL;if(!open)return -1;
 struct ducati_sensor_lib *s=open();struct ducati_exposure exposure;struct ducati_reg writes[700];struct ducati_setting setting={.regs=writes};
 if(s->exposure.calculate(gain/256.f,1000,&exposure)||s->exposure.fill(exposure.register_gain,exposure.sensor_digital_gain,1000,4150,0,0,&setting))return -1;
 uint64_t (*get)(void)=dlsym(h,front?"talkman_ducati_components_q8":"talkman_sensor_components_q8");if(!get)return -1;*components=get();if(!*components)return -1;
 return 0;
}
int main(int argc,char **argv){
 if(argc!=5)return 2;unsigned front=atoi(argv[2]),gain=atoi(argv[3]),option=atoi(argv[4]),enabled=option==1;
 void *original=dlopen("/data/local/tmp/talkman-stock-lsc-nov05/original-linear.so",RTLD_NOW|RTLD_LOCAL);
 void *candidate=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!original||!candidate){fprintf(stderr,"%s\n",dlerror());return 3;}
 init_fn initialize=dlsym(original,"linearization40_init"),candidate_init=dlsym(candidate,"linearization40_init");Dl_info info,other;
 if(!initialize||!candidate_init||!dladdr((void *)initialize,&info)||!dladdr((void *)candidate_init,&other))return 4;
 config_fn expected=(config_fn)((uintptr_t)info.dli_fbase+0x1dd5);
 int patched=strstr(argv[1],"candidate")!=NULL;
 config_fn actual=(config_fn)((uintptr_t)other.dli_fbase+(patched?0x2dd5:0x1dd5));
 void *a=calloc(1,0x4000),*b=calloc(1,0x4000);if(!a||!b||!initialize(a)||!candidate_init(b))return 5;
 pthread_mutex_init((pthread_mutex_t *)((uint8_t *)a+0x10),NULL);pthread_mutex_init((pthread_mutex_t *)((uint8_t *)b+0x10),NULL);
 uint8_t *state=*(uint8_t **)((uint8_t *)a+0x312c),*state2=*(uint8_t **)((uint8_t *)b+0x312c);
 uint64_t components;if(program_tuple(front,gain,&components))return 6;
 if(patched){void *helper=dlopen("libtalkman_windows_lsc.so",RTLD_NOW|RTLD_LOCAL);void (*reg)(void *,const void *)=helper?dlsym(helper,"talkman_linear_register"):NULL;
  void *ch=dlopen(front?"/vendor/lib/libchromatix_ov5693_snapshot.so":"/vendor/lib/libchromatix_mot_imx230_snapshot.so",RTLD_NOW|RTLD_LOCAL);void *(*load)(void)=ch?dlsym(ch,"load_chromatix"):NULL;if(!reg||!load)return 7;
  if(option==4){void *held[16];void (*destroy)(void *)=dlsym(candidate,"linearization40_destroy");for(unsigned i=0;i<16;++i){held[i]=calloc(1,0x4000);if(!held[i]||!candidate_init(held[i]))return 12;reg(held[i],load());destroy(held[i]);}for(unsigned i=0;i<16;++i)free(held[i]);enabled=1;}
  reg(b,load());}
 if(option==2)*(uint32_t *)((uint8_t *)b+0x3128)=1;
 struct linear_request q={LINEAR_MAGIC,0,(uint32_t)(components>>32),(uint32_t)components,0};struct linear_reply windows;
 if(talkman_linear_query(front,&q,&windows))return 8;
 /* Native input fixture remains unchanged; the override must be complete. */
 struct linear_curve native[4]={0};
 for(unsigned c=0;c<4;++c){for(unsigned i=0;i<8;++i)native[c].knees[i]=(uint16_t)(128+i*500);for(unsigned i=0;i<9;++i)native[c].base[i]=(uint16_t)(i*500);}
 struct linear_curve untouched[4];memcpy(untouched,native,sizeof(native));
 if(!expected(state,enabled?windows.curves:native)||!actual(state2,native)||memcmp(untouched,native,sizeof(native)))return 9;
 /* Different loaded ELF bases produce different extension-function pointers;
  * compare every actual command word, knee, integer table and applied slope.
  */
 if(memcmp(state+8,state2+8,0x210)){fprintf(stderr,"Original ISP command/table mismatch\n");return 10;}
 if(enabled){
  for(unsigned i=0;i<9;++i)for(unsigned c=0;c<4;++c){uint32_t word=*(uint32_t *)(state2+8+(i*4+c)*4);unsigned slope=(unsigned)(windows.curves[c].delta[i]*512.f+.5f);uint32_t value=windows.curves[c].base[i]|((slope&0x3ffff)<<12);if(word!=value){fprintf(stderr,"Independent Windows Q9 mismatch c=%u i=%u actual=%x expected=%x\n",c,i,word,value);return 11;}}
 }
 printf("PASS_REAL_ISP40_LINEAR sensor=%u gainQ8=%u enabled=%u: all36hardwareLUTwords and 16knee-registerwords match original Windows curves, native source immutable\n",front,gain,enabled);
 void (*destroy)(void *)=dlsym(original,"linearization40_destroy"),(*destroy2)(void *)=dlsym(candidate,"linearization40_destroy");destroy(a);destroy2(b);
 pthread_mutex_destroy((pthread_mutex_t *)((uint8_t *)a+0x10));pthread_mutex_destroy((pthread_mutex_t *)((uint8_t *)b+0x10));free(a);free(b);return 0;
}
