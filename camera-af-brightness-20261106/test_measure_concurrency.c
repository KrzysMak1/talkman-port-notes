/* Host-only software events. No phone, HAL, motor or hardware access.
 * Includes the production observer, rather than reimplementing its locking.
 */
#define _GNU_SOURCE
#include <assert.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>
#include "af_protocol.h"
#include "af_measure_cache.h"
struct af_live {uint8_t *object;};static struct af_live slots[4];
static pthread_mutex_t guard=PTHREAD_MUTEX_INITIALIZER;
static uint32_t get32(const void *p,unsigned off){uint32_t v;memcpy(&v,(const uint8_t *)p+off,4);return v;}
static uint64_t now_us(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return(uint64_t)t.tv_sec*1000000+t.tv_nsec/1000;}
#define LOG(...) ((void)0)
#include "af_measure_event.h"
static pthread_mutex_t test_lock=PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t test_ready=PTHREAD_COND_INITIALIZER;
static unsigned calls;
static int original(void *port,void *event){
 assert(port&&event);assert(!pthread_mutex_trylock(&measure_guard));pthread_mutex_unlock(&measure_guard);
 pthread_mutex_lock(&test_lock);++calls;pthread_cond_broadcast(&test_ready);pthread_mutex_unlock(&test_lock);return 73;
}
struct job {void *port,*event;unsigned delay;};
static void *deliver(void *data){struct job *j=data;usleep(j->delay);assert(af_measure_event(j->port,j->event)==73);return NULL;}
static void put(void *p,unsigned off,uint32_t v){memcpy((uint8_t *)p+off,&v,4);}
int main(void){
 (void)af_measure_install;
 uint8_t *memory=mmap(NULL,0x30000,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS|MAP_32BIT,-1,0);
 assert(memory!=MAP_FAILED&&(uintptr_t)memory+0x30000<=UINT32_MAX);
 void *port=memory,*priv=memory+0x100,*awb=memory+0x200,*ext=memory+0x300,*header=memory+0x400,*hist=memory+0x10000;
 put(port,0x3c,(uintptr_t)priv);put(priv,0,0x1000f);
 float gains[3]={2,1,4};memcpy((uint8_t *)awb+8,gains,12);
 uint32_t event[6]={2,0x10003,1,12,0,(uintptr_t)awb},copy[6];memcpy(copy,event,sizeof(event));
 native_af_event=original;measure_ports[0].port=port;af_measure_clear(&measure_ports[0].measured,0x10003);
 af_measure_cond_init();assert(measure_cond_ok);
 /* A native event must complete while the AF controller mutex is held. */
 pthread_mutex_lock(&guard);pthread_t thread;struct job j={port,event,0};
 pthread_mutex_lock(&test_lock);assert(!pthread_create(&thread,NULL,deliver,&j));
 struct timespec limit;clock_gettime(CLOCK_REALTIME,&limit);++limit.tv_sec;
 int timed=0;while(!calls&&!timed)timed=pthread_cond_timedwait(&test_ready,&test_lock,&limit);
 pthread_mutex_unlock(&test_lock);pthread_mutex_unlock(&guard);pthread_join(thread,NULL);
 assert(!timed&&calls==1&&!memcmp(copy,event,sizeof(event)));
 assert(measure_ports[0].measured.red==128&&measure_ports[0].measured.blue==64);
 /* Same-frame BHIST arrives independently while AF owns its controller. */
 put(ext,8,(uintptr_t)header);put(header,8,77);put(header,12,1u<<10);put(header,0xd8,10);
 put(header,0xdc,(uintptr_t)hist);put(header,0xe0,0x10008);put(header,0xe4,0x10008);put(hist,0x10000,256);
 for(unsigned c=0;c<4;++c)for(unsigned i=0;i<256;++i)put(hist,c*0x4000+i*4,100+i+c);
 event[3]=26;event[5]=(uintptr_t)ext;j.delay=2000;
 struct af_request q={.frame=77};
 pthread_mutex_lock(&guard);assert(!pthread_create(&thread,NULL,deliver,&j));
 assert(af_measure_attach_hist(slots,&q)==1);pthread_mutex_unlock(&guard);pthread_join(thread,NULL);
 assert((q.flags&32)&&q.histogram.bins[3][255]==358&&q.histogram.response_red==128);
 /* A stream epoch change cancels a pending frame join, never reusing it. */
 event[0]=1;event[3]=2;q.frame=78;q.flags=0;
 pthread_mutex_lock(&guard);assert(!pthread_create(&thread,NULL,deliver,&j));
 assert(!af_measure_attach_hist(slots,&q));pthread_mutex_unlock(&guard);pthread_join(thread,NULL);
 assert(!q.flags&&!measure_ports[0].measured.wb_received);
 /* Restore the original slot before the AF object's storage is cleared. */
 *(af_event_fn *)((uint8_t *)port+0x40)=af_measure_event;af_measure_remove(slots);
 memset(slots,0,sizeof(slots));assert(*(af_event_fn *)((uint8_t *)port+0x40)==original&&!measure_ports[0].port);
 assert(af_measure_event(port,event)==73&&calls==4);
 munmap(memory,0x30000);
 puts("PASS_MEASURE_CONCURRENCY AF_mutex_held_during_ISR=true same_frame_join=true epoch_reset=true native_callback_unlocked=true lifetime_restored=true hardware_access=false");return 0;
}
