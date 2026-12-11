/* MSVC VCOMP (OpenMP runtime) for the original Icaros ARC pipes. On Windows
 * Icaros runs its parallel regions on VCOMP120 teams (one member per core,
 * Lumia 950 = 6 cores). Same semantics here: a persistent worker pool,
 * _vcomp_fork runs the outlined body on every member and returns after all
 * finished; static loops are split exactly as MSVC/Wine vcomp does. Nested
 * regions and ifval==0 run on one member. TALKMAN_VCOMP_THREADS overrides the
 * team size (1 = previous single-member behaviour, for bit-exact A/B checks). */
#ifndef PRIVATE_VCOMP_H
#define PRIVATE_VCOMP_H
#include <pthread.h>
#include <stdatomic.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#define PRIVATE_VCOMP_MAX 16
typedef void (*vcomp_body)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,
 uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
struct private_vcomp_team {vcomp_body body;uintptr_t a[16];int members;};
static __thread int vcomp_thread_num,vcomp_team_size=1,vcomp_in_parallel,vcomp_nthreads_var;
/* Team hand-off like a real OpenMP runtime: members spin briefly on an atomic
 * generation before sleeping, the forking thread spins for completion. */
static pthread_mutex_t vcomp_lock=PTHREAD_MUTEX_INITIALIZER,vcomp_fork_lock=PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t vcomp_start=PTHREAD_COND_INITIALIZER,vcomp_done=PTHREAD_COND_INITIALIZER;
static int vcomp_workers;static _Atomic unsigned vcomp_generation;static _Atomic int vcomp_pending,vcomp_sleepers,vcomp_master_sleeping;
static struct private_vcomp_team *_Atomic vcomp_team;
#define PRIVATE_VCOMP_SPIN 40000
static int private_vcomp_default(void){
 static int n;if(!n){const char *e=getenv("TALKMAN_VCOMP_THREADS");long c=e?atol(e):sysconf(_SC_NPROCESSORS_CONF);
  if(c<1)c=1;if(c>PRIVATE_VCOMP_MAX)c=PRIVATE_VCOMP_MAX;n=(int)c;}
 return n;
}
static int private_omp_get_max_threads(void){return vcomp_nthreads_var?vcomp_nthreads_var:private_vcomp_default();}
static int private_omp_get_thread_num(void){return vcomp_thread_num;}
static int private_omp_get_num_threads(void){return vcomp_team_size;}
static void private_omp_set_num_threads(int n){if(n>0)vcomp_nthreads_var=n>PRIVATE_VCOMP_MAX?PRIVATE_VCOMP_MAX:n;}
static void private_omp_set_dynamic(int d){(void)d;}
static void private_vcomp_run(const struct private_vcomp_team *t,int num){
 int saved_num=vcomp_thread_num,saved_size=vcomp_team_size,saved_in=vcomp_in_parallel;
 vcomp_thread_num=num;vcomp_team_size=t->members;vcomp_in_parallel=1;
 t->body(t->a[0],t->a[1],t->a[2],t->a[3],t->a[4],t->a[5],t->a[6],t->a[7],t->a[8],t->a[9],t->a[10],t->a[11],t->a[12],t->a[13],t->a[14],t->a[15]);
 vcomp_thread_num=saved_num;vcomp_team_size=saved_size;vcomp_in_parallel=saved_in;
}
static inline void private_vcomp_relax(void){__asm__ volatile("yield":::"memory");}
static void *private_vcomp_worker(void *arg){
 int id=(int)((uintptr_t)arg&0xff);unsigned seen=(unsigned)((uintptr_t)arg>>8);
 for(;;){
  unsigned g;int spins=0;
  while((g=atomic_load(&vcomp_generation)&0xffffffu)==seen){
   if(++spins<PRIVATE_VCOMP_SPIN){private_vcomp_relax();continue;}
   pthread_mutex_lock(&vcomp_lock);atomic_fetch_add(&vcomp_sleepers,1);
   while((atomic_load(&vcomp_generation)&0xffffffu)==seen)pthread_cond_wait(&vcomp_start,&vcomp_lock);
   atomic_fetch_sub(&vcomp_sleepers,1);pthread_mutex_unlock(&vcomp_lock);spins=0;
  }
  seen=g;struct private_vcomp_team *t=atomic_load(&vcomp_team);
  if(!t||id>=t->members)continue;
  private_vcomp_run(t,id);
  if(atomic_fetch_sub(&vcomp_pending,1)==1&&atomic_load(&vcomp_master_sleeping)){pthread_mutex_lock(&vcomp_lock);pthread_cond_broadcast(&vcomp_done);pthread_mutex_unlock(&vcomp_lock);}
 }
 return NULL;
}
static void private_vcomp_fork(int ifval,int nargs,void *wrapper,...){
 struct private_vcomp_team t;memset(&t,0,sizeof(t));t.body=(vcomp_body)(uintptr_t)wrapper;
 va_list ap;va_start(ap,wrapper);if(nargs<0||nargs>16)abort();
 for(int i=0;i<nargs;i++)t.a[i]=va_arg(ap,uintptr_t);
 va_end(ap);
 t.members=ifval&&!vcomp_in_parallel?private_omp_get_max_threads():1;
 if(t.members<=1){t.members=1;private_vcomp_run(&t,0);return;}
 pthread_mutex_lock(&vcomp_fork_lock);
 while(vcomp_workers<t.members-1){
  pthread_attr_t a;pthread_t th;int id=vcomp_workers+1;
  if(pthread_attr_init(&a)||pthread_attr_setdetachstate(&a,PTHREAD_CREATE_DETACHED)||pthread_attr_setstacksize(&a,4u<<20)||
     pthread_create(&th,&a,private_vcomp_worker,(void *)(((uintptr_t)(atomic_load(&vcomp_generation)&0xffffffu)<<8)|(uintptr_t)id)))abort();
  pthread_attr_destroy(&a);vcomp_workers++;
 }
 atomic_store(&vcomp_pending,t.members-1);atomic_store(&vcomp_team,&t);atomic_fetch_add(&vcomp_generation,1);
 if(atomic_load(&vcomp_sleepers)){pthread_mutex_lock(&vcomp_lock);pthread_cond_broadcast(&vcomp_start);pthread_mutex_unlock(&vcomp_lock);}
 private_vcomp_run(&t,0);
 int spins=0;
 while(atomic_load(&vcomp_pending)){
  if(++spins<PRIVATE_VCOMP_SPIN){private_vcomp_relax();continue;}
  pthread_mutex_lock(&vcomp_lock);atomic_store(&vcomp_master_sleeping,1);
  while(atomic_load(&vcomp_pending))pthread_cond_wait(&vcomp_done,&vcomp_lock);
  atomic_store(&vcomp_master_sleeping,0);pthread_mutex_unlock(&vcomp_lock);
 }
 atomic_store(&vcomp_team,NULL);
 pthread_mutex_unlock(&vcomp_fork_lock);
}
/* Wine dlls/vcomp/main.c semantics. */
static void private_vcomp_for_static_simple_init(unsigned first,unsigned last,int step,int increment,unsigned *begin,unsigned *end){
 int num_threads=vcomp_team_size,thread_num=vcomp_thread_num;unsigned iterations,per_thread,remaining;
 if(num_threads==1){*begin=first;*end=last;return;}
 if(step<=0){*begin=0;*end=increment?~0u:1;return;}
 if(increment)iterations=1+(last-first)/(unsigned)step;else{iterations=1+(first-last)/(unsigned)step;step=-step;}
 per_thread=iterations/num_threads;remaining=iterations-per_thread*num_threads;
 if((unsigned)thread_num<remaining)per_thread++;
 else if(per_thread)first+=remaining*step;
 else{*begin=first;*end=first-step;return;}
 *begin=first+per_thread*thread_num*step;*end=*begin+(per_thread-1)*step;
}
static void private_vcomp_for_static_init(int first,int last,int step,int chunksize,unsigned *loops,int *begin,int *end,int *next,int *lastchunk){
 int num_threads=vcomp_team_size,thread_num=vcomp_thread_num;unsigned iterations,num_chunks,per_thread,remaining;
 if(num_threads==1&&chunksize!=1){*loops=1;*begin=first;*end=last;*next=0;*lastchunk=first;return;}
 if(first==last){*loops=!thread_num;if(!thread_num){*begin=first;*end=last;*next=0;*lastchunk=first;}return;}
 if(step<=0){*loops=0;return;}
 if(first<last)iterations=1+(unsigned)(last-first)/step;else{iterations=1+(unsigned)(first-last)/step;step=-step;}
 if(chunksize<1)chunksize=1;
 num_chunks=(unsigned)(((uint64_t)iterations+chunksize-1)/chunksize);per_thread=num_chunks/num_threads;remaining=num_chunks-per_thread*num_threads;
 *loops=per_thread+((unsigned)thread_num<remaining);*begin=first+thread_num*chunksize*step;*end=*begin+(chunksize-1)*step;
 *next=chunksize*num_threads*step;*lastchunk=first+(int)(num_chunks-1)*chunksize*step;
}
static void private_vcomp_for_static_end(void){}
static void private_vcomp_barrier(void){if(vcomp_team_size>1)abort();}
static uintptr_t private_vcomp_resolve(const char *module,const char *name){
 if(strcasecmp(module,"VCOMP120.DLL"))return 0;
 if(!strcmp(name,"omp_get_max_threads"))return (uintptr_t)private_omp_get_max_threads;
 if(!strcmp(name,"omp_get_thread_num"))return (uintptr_t)private_omp_get_thread_num;
 if(!strcmp(name,"omp_get_num_threads"))return (uintptr_t)private_omp_get_num_threads;
 if(!strcmp(name,"omp_set_num_threads"))return (uintptr_t)private_omp_set_num_threads;
 if(!strcmp(name,"omp_set_dynamic"))return (uintptr_t)private_omp_set_dynamic;
 if(!strcmp(name,"_vcomp_fork"))return (uintptr_t)private_vcomp_fork;
 if(!strcmp(name,"_vcomp_for_static_simple_init"))return (uintptr_t)private_vcomp_for_static_simple_init;
 if(!strcmp(name,"_vcomp_for_static_init"))return (uintptr_t)private_vcomp_for_static_init;
 if(!strcmp(name,"_vcomp_for_static_end"))return (uintptr_t)private_vcomp_for_static_end;
 if(!strcmp(name,"_vcomp_barrier"))return (uintptr_t)private_vcomp_barrier;
 return 0;
}
#endif
