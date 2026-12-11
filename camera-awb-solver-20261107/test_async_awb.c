/* SOFTWARE MCT fixture + real original math on a private test socket only.
 * No HAL/hardware traffic and no synthetic input sent to production workers.
 */
#define main bridge_guard_test_main
#define TALKMAN_AWB_SOCKET_REAR "/data/vendor/camera/talkman-awb-test-async"
#include "test_awb_bridge.c"
#undef main
#include <signal.h>
int main(int argc,char **argv){
 if(argc!=4)return 2;int pid=atoi(argv[1]);if(pid<=1)return 3;
 FILE *in=fopen(argv[2],"rb"),*expected=fopen(argv[3],"rb");struct talkman_awb_request q;struct talkman_awb_reply oracle;
 if(!in||!expected||fread(&q,sizeof(q),1,in)!=1||fread(&oracle,sizeof(oracle),1,expected)!=1)return 4;fclose(in);fclose(expected);
 uint8_t port[128]={0},event[32]={0},data[256]={0};struct awb_port *s=ports;
 native_event=forward;*s=(struct awb_port){.port=port,.profile=0,.active=1,.session=0x10000,.epoch=++next_epoch};
 pthread_once(&thread_once,start_math);if(!thread_ready)return 5;
 /* Stop only the dedicated PRIVATE math process, while the actor is waiting
  * on its socket. Native MCT events must still forward without its deadline. */
 if(kill(pid,SIGSTOP))return 6;
 pthread_mutex_lock(&guard);s->queued=q;s->queued_time=now_us();s->pending=1;pthread_cond_signal(&ready);pthread_mutex_unlock(&guard);usleep(20000);
 put(event,0,2);put(event,4,0x10001);put(event,8,0);put(event,12,12);put(event,20,(uintptr_t)data);
 float sentinel[3]={1.1f,1,1.3f};memcpy(data+8,sentinel,12);uint64_t begin=now_us();int rc=observe(port,event);uint64_t elapsed=now_us()-begin;
 /* Always resume the private process, even when an assertion fails. */
 pthread_mutex_lock(&guard);disconnect(s);pthread_mutex_unlock(&guard);kill(pid,SIGCONT);
 if(rc!=73||elapsed>=20000||memcmp(data+8,sentinel,12))return 7;
 usleep(120000);pthread_mutex_lock(&guard);int stale=s->result_time!=0;
 s->queued=q;s->queued_time=now_us();s->pending=1;pthread_cond_signal(&ready);pthread_mutex_unlock(&guard);if(stale)return 8;
 int pass=0;
 for(unsigned i=0;i<100;++i){usleep(2000);pthread_mutex_lock(&guard);if(s->result_time){pass=!memcmp(&s->result,&oracle,sizeof(oracle));pthread_mutex_unlock(&guard);break;}pthread_mutex_unlock(&guard);}
 pthread_mutex_lock(&guard);clear_stream(s);s->port=NULL;pthread_mutex_unlock(&guard);
 if(!pass)return 9;
 printf("PASS_ASYNC_AWB native_forward_us=%llu paused_private_worker=true stale_epoch_discarded=true full_reply_matches_original=true hardware_access=false\n",(unsigned long long)elapsed);return 0;
}
