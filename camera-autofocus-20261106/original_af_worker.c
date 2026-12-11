/* Original Windows autofocus in an isolated, camera-UID process.
 * No camera/actuator nodes, ioctl, motor writes, or synthetic sensor source.
 * Development sockets and the explicit system-wide windows-af.sock endpoint
 * use the same authenticated protocol. Motor commands remain in the HAL.
 */
#define main calibration_worker_main
#include "../camera-lsc-20261105/native_lsc_worker.c"
#undef main
#include "original_af_engine.h"
#include "af_protocol.h"
static int reset_af(struct original_af_engine *e) {
 if(e->adapter)FN(f1,0x48b41c)(e->adapter);
 memset((void *)e->adapter,0,0xdc);
 if(FN(f3,0x48b200)(e->adapter,e->tuning+0x1f8,(uintptr_t)e->lens)!=e->adapter||FN(f1,0x48b310)(e->adapter))return 1;
 FN(f1,0x48c71c)(e->settings);
 *(uint8_t *)(e->statistics+0x2e4)=0;
 memset((void *)(e->statistics+0x314),0,5);
 return 0;
}
static int rectangle(const float *p) {
 return isfinite(p[0])&&isfinite(p[1])&&isfinite(p[2])&&isfinite(p[3])&&
 p[0]>=0&&p[1]>=0&&p[2]>0&&p[3]>0&&p[0]+p[2]<=1.00001f&&p[1]+p[3]<=1.00001f;
}
static int process_af(struct original_af_engine *e,const struct af_request *q,struct af_reply *r) {
 if(q->magic!=TALKMAN_AF_MAGIC||q->version!=TALKMAN_AF_VERSION||q->command>2||q->mode>2||q->range>4||
 q->flags&~31u||q->controls&~7u||q->roi_type||q->physical<621||q->physical>1481||q->busy>1||
 q->reserved[0]||q->reserved[1]||q->reserved[2]||q->pad||!rectangle(q->viewport)||
 !isfinite(q->zoom)||q->zoom<1||q->zoom>16||((q->flags&1)&&!rectangle(q->roi)))return 1;
 for(unsigned k=0;k<2;++k)if(q->flags&(8u<<k))for(unsigned c=0;c<3;++c)
  if(!isfinite(q->motion[k][c])||fabsf(q->motion[k][c])>1000)return 2;
 if(q->flags&2){
  if(q->analysis.valid>1)return 3;
  for(unsigned i=0;i<35;++i)if(!isfinite(q->analysis.statistics[i])||q->analysis.statistics[i]<-1||q->analysis.statistics[i]>1e9f)return 3;
 }
 if(q->command==1&&reset_af(e))return 4;
 uintptr_t settings=e->settings+0xbc,s=e->statistics;
 *(uint32_t *)settings=q->mode;*(uint32_t *)(settings+4)=q->range;
 *(uint8_t *)(settings+0x30)=!!(q->flags&1);
 if(q->flags&1)memcpy((void *)(settings+0x18),q->roi,16);
 memcpy((void *)(e->settings+0x338),q->viewport,16);memcpy((void *)(e->settings+0x348),&q->zoom,4);
 for(unsigned k=0;k<2;++k){*(uint8_t *)(settings+0x54+k*0x10)=!!(q->flags&(8u<<k));
  if(q->flags&(8u<<k))memcpy((void *)(settings+0x58+k*0x10),q->motion[k],12);}
 *(uint32_t *)(s+0x2dc)=q->physical;*(uint8_t *)(s+0x2e0)=(uint8_t)q->busy;
 *(uint8_t *)(s+0x2e4)=0;
 /* Original4b6318 checks channel pointers/counts, not input.valid. Without
  * clearing these flags an inactive/control-only packet can accidentally
  * reuse a previous BF payload (the receive buffer has already changed).
  */
 if(q->command!=2)memset((void *)(s+0x314),0,5);
 if(q->command==2&&original_af_bind_bf(e,&q->bf,q->pixels,q->physical,q->busy))return 5;
 uint32_t ae[5]={300,0,0,0,0},controls[2]={0};struct original_ae_analysis analysis;
 if(q->flags&4)memcpy(ae,q->ae,20);
 memcpy(&analysis,(q->flags&2)?(const void *)&q->analysis:(const void *)(e->aec+0x194),sizeof(analysis));
 uint8_t *control=(uint8_t *)controls;for(unsigned i=0;i<3;++i)control[i]=!!(q->controls&(1u<<i));
 uintptr_t input=FN(f1,0x4943e8)(s),config=FN(f1,0x48d610)(e->settings);
 FN(lsc_f8,0x48b500)(e->adapter,q->command==2,input,0,config,(uintptr_t)ae,(uintptr_t)controls,(uintptr_t)&analysis);
 r->input_accepted=!!*(uint8_t *)(*(uintptr_t *)(e->adapter+8)+0x14);
 FN(af_f2,0x48b9d8)(e->adapter,config);
 memcpy(r->original_result,(const void *)(e->adapter+0x7c),32);
 memcpy(r->window,(const void *)(e->adapter+0x9c),24);
 memcpy(r->scale_window,(const void *)(e->adapter+0xb8),24);
 if(!r->h||r->h>18||!r->v||r->v>14)return 6;
 if(r->original_result[2]!=0xffffffffu&&(r->original_result[2]<621||r->original_result[2]>1481))return 7;
 if(r->original_result[3]>50)return 8;
 for(unsigned c=0;c<4;++c)if(!isfinite(r->window[c])||r->window[c]<0||r->window[c]>1.0001f)return 9;
 return 0;
}
int main(int argc,char **argv) {
 if(argc!=2||strlen(argv[1])>=100||
   (strcmp(argv[1],"/data/vendor/camera/windows-af.sock")&&strncmp(argv[1],"/data/vendor/camera/talkman-af-test-",36)))return 64;
 setvbuf(stdout,NULL,_IONBF,0);
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin","/vendor/etc/camera/windows-rear.dcc","/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 65;
 struct original_af_engine e={0};if(original_af_construct(&e))return 66;
 if(geteuid()==0&&(setgroups(0,NULL)||setgid(1006)||setuid(1006)))return 67;
 int server=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);if(server<0)return 68;
 struct sockaddr_un address={.sun_family=AF_UNIX};strcpy(address.sun_path,argv[1]);
 umask(0077);unlink(argv[1]);if(bind(server,(void *)&address,sizeof(address))||listen(server,1))return 69;
 printf("ORIGINAL_AF_TEST_READY pid=%d owner_NVM=true motor_output=false socket=%s\n",getpid(),argv[1]);
 for(;;){
  int client=accept4(server,NULL,NULL,SOCK_CLOEXEC);if(client<0){if(errno==EINTR)continue;return 70;}
  struct ucred peer;socklen_t length=sizeof(peer);
  if(getsockopt(client,SOL_SOCKET,SO_PEERCRED,&peer,&length)||(peer.uid!=0&&peer.uid!=1006)){close(client);continue;}
  struct af_request q;ssize_t n;
  while((n=recv(client,&q,sizeof(q),MSG_TRUNC))>0){
   if(n!=sizeof(q))break;
   struct af_reply r={.magic=TALKMAN_AF_MAGIC,.sequence=q.sequence,.frame=q.frame};
   r.status=(uint32_t)process_af(&e,&q,&r);
   if(send(client,&r,sizeof(r),MSG_NOSIGNAL)!=sizeof(r))break;
  }
  close(client);
 }
}
