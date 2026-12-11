/* Research-only process-local Win32 synchronization adapter, backed by real
 * pthread objects. No devices, files, network, fake image results or fake
 * successful unsupported operations. Not installed in the camera stack.
 * Contracts: Microsoft CreateEventA/CreateThread/WaitForMultipleObjectsEx/
 * EnterCriticalSection documentation, recorded in full-plan references.
 */
#ifndef TALKMAN_WIN32_POSIX_PRIVATE_H
#define TALKMAN_WIN32_POSIX_PRIVATE_H
#include <pthread.h>
#include <time.h>
#include <errno.h>
#include <sys/syscall.h>
#include <sched.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <fcntl.h>
#define WIN_WAIT_FAILED 0xffffffffu
#define WIN_TIMEOUT 258u
#ifndef WIN_PRIVATE_TRACE
#define WIN_PRIVATE_TRACE 0
#endif
static unsigned win_trace_count;
#define WIN_TRACE(n,a,b) do{if(WIN_PRIVATE_TRACE&&__atomic_fetch_add(&win_trace_count,1,__ATOMIC_RELAXED)<160)fprintf(stderr,"WIN_SYNC %s tid=%u a=%08x b=%08x\n",n,(unsigned)syscall(SYS_gettid),(unsigned)(uintptr_t)(a),(unsigned)(uintptr_t)(b));}while(0)
static __thread uint32_t win_error;
static pthread_mutex_t win_guard=PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t win_changed;
static pthread_once_t win_once=PTHREAD_ONCE_INIT;
static void win_initialize(void){
 pthread_condattr_t a;if(pthread_condattr_init(&a)||pthread_condattr_setclock(&a,CLOCK_MONOTONIC)||pthread_cond_init(&win_changed,&a))abort();pthread_condattr_destroy(&a);
}
struct win_object {unsigned kind,closed,manual,signaled;int count,maximum,fd;dev_t dev;ino_t ino;pthread_t thread;uint32_t tid,exit_code;uintptr_t proc,arg;};
#ifndef WIN_PRIVATE_HANDLE_HISTORY_CAPACITY
#define WIN_PRIVATE_HANDLE_HISTORY_CAPACITY 128u
#endif
#if WIN_PRIVATE_HANDLE_HISTORY_CAPACITY < 128 || WIN_PRIVATE_HANDLE_HISTORY_CAPACITY > 1024
#error Private handle history must remain bounded to 128..1024 entries
#endif
static struct win_object win_objects[WIN_PRIVATE_HANDLE_HISTORY_CAPACITY];static unsigned win_used;
struct win_critical {void *key;pthread_mutex_t mutex;};
static struct win_critical win_criticals[128];
static struct win_object *win_find(uintptr_t value){
 for(unsigned i=0;i<win_used;i++)if(value==(uintptr_t)(win_objects+i)&&!win_objects[i].closed)return win_objects+i;return NULL;
}
static struct win_object *win_allocate(unsigned kind){
 if(win_used==WIN_PRIVATE_HANDLE_HISTORY_CAPACITY){win_error=8;return NULL;}struct win_object *o=win_objects+win_used++;memset(o,0,sizeof(*o));o->kind=kind;return o;
}
static uintptr_t win_event(uintptr_t security,int manual,int initial,const char *name){
 WIN_TRACE("event",manual,initial);if(security||name){win_error=50;return 0;}pthread_once(&win_once,win_initialize);pthread_mutex_lock(&win_guard);
 struct win_object *o=win_allocate(1);if(o){o->manual=manual!=0;o->signaled=initial!=0;}pthread_mutex_unlock(&win_guard);return(uintptr_t)o;
}
static int win_set_event(uintptr_t handle){
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int good=o&&o->kind==1;
 if(good){o->signaled=1;pthread_cond_broadcast(&win_changed);}else win_error=6;pthread_mutex_unlock(&win_guard);return good;
}
static int win_reset_event(uintptr_t handle){
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int good=o&&o->kind==1;
 if(good)o->signaled=0;else win_error=6;pthread_mutex_unlock(&win_guard);return good;
}
#define WIN_PRIVATE_SEMAPHORE 1
static uintptr_t win_semaphore_ex(uintptr_t security,int32_t initial,int32_t maximum,const uint16_t *name,uint32_t flags,uint32_t access){
 if(security||name||flags||(access!=0x100002&&access!=0x1f0003)){win_error=50;return 0;}
 if(maximum<=0||initial<0||initial>maximum){win_error=87;return 0;}
 pthread_once(&win_once,win_initialize);pthread_mutex_lock(&win_guard);struct win_object *o=win_allocate(2);
 if(o){o->count=initial;o->maximum=maximum;}pthread_mutex_unlock(&win_guard);return(uintptr_t)o;
}
static int win_release_semaphore(uintptr_t handle,int32_t release,int32_t *previous){
 if(release<=0){win_error=87;return 0;}pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int good=0;
 if(!o||o->kind!=2)win_error=6;
 else if(release>o->maximum-o->count)win_error=298;
 else{if(previous)*previous=o->count;o->count+=release;pthread_cond_broadcast(&win_changed);good=1;}
 pthread_mutex_unlock(&win_guard);return good;
}
static int win_ready(struct win_object *o){return o->kind==2?o->count>0:o->signaled!=0;}
static void win_consume(struct win_object *o){if(o->kind==2)--o->count;else if(o->kind==1&&!o->manual)o->signaled=0;}
static uint32_t win_wait_multiple(uint32_t count,const uintptr_t *handles,int all,uint32_t milliseconds,int alertable){
 WIN_TRACE("wait",count,milliseconds);if(!count||count>64||!handles||alertable){win_error=alertable?50:87;return WIN_WAIT_FAILED;}
 pthread_once(&win_once,win_initialize);struct timespec deadline;clock_gettime(CLOCK_MONOTONIC,&deadline);
 deadline.tv_sec+=milliseconds/1000;deadline.tv_nsec+=(milliseconds%1000)*1000000u;if(deadline.tv_nsec>=1000000000){deadline.tv_sec++;deadline.tv_nsec-=1000000000;}
 pthread_mutex_lock(&win_guard);struct win_object *objects[64];uint32_t answer=WIN_WAIT_FAILED;
 for(unsigned i=0;i<count;i++){
  objects[i]=win_find(handles[i]);if(!objects[i]){win_error=6;goto done;}if(objects[i]->kind==4){win_error=50;goto done;}
  for(unsigned j=0;j<i;j++)if(handles[j]==handles[i]){win_error=87;goto done;}
 }
 for(;;){
  unsigned ready_count=0,first=count;
  for(unsigned i=0;i<count;i++)if(win_ready(objects[i])){++ready_count;if(first==count)first=i;}
  if((all&&ready_count==count)||(!all&&first<count)){
   if(all){for(unsigned i=0;i<count;i++)win_consume(objects[i]);answer=0;}else{win_consume(objects[first]);answer=first;}break;
  }
  if(!milliseconds){answer=WIN_TIMEOUT;break;}
  int status=milliseconds==0xffffffffu?pthread_cond_wait(&win_changed,&win_guard):pthread_cond_timedwait(&win_changed,&win_guard,&deadline);
  if(status==ETIMEDOUT){answer=WIN_TIMEOUT;break;}if(status){win_error=87;break;}
 }
 done:pthread_mutex_unlock(&win_guard);return answer;
}
static uint32_t win_wait_single(uintptr_t handle,uint32_t milliseconds){return win_wait_multiple(1,&handle,0,milliseconds,0);}
static uint32_t win_wait_single_ex(uintptr_t handle,uint32_t milliseconds,int alertable){return win_wait_multiple(1,&handle,0,milliseconds,alertable);}
static int win_close(uintptr_t handle){
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int good=o!=NULL;
 if(o){if(o->kind==4&&close(o->fd)){good=0;win_error=6;}o->closed=1;}else win_error=6;
 pthread_mutex_unlock(&win_guard);return good;
}
/* Private read-only mapping of the one observed original optional system asset.
 * The stock backup's Drivers directory exists but dfsmap.bin is absent. This
 * returns the actual filesystem result, never a fabricated successful read.
 * No arbitrary Windows path, write/create, device or overlapped I/O is allowed.
 */
#define WIN_PRIVATE_FILE_READER 1
static const char *win_file_source="/data/local/tmp/parity-stock-gamma-20261113/system-assets/dfsmap.bin";
static uint32_t win_file_errno(int value){switch(value){case ENOENT:return 2;case ENOTDIR:return 3;case EACCES:case EPERM:return 5;default:return 1117;}}
static uintptr_t win_create_file_a(const char *path,uint32_t access,uint32_t sharing,uintptr_t security,uint32_t disposition,uint32_t flags,uintptr_t template_file){
 if(!path||strcmp(path,"\\SystemRoot\\System32\\Drivers\\dfsmap.bin")||access!=0x80000000u||sharing||security||disposition!=3||flags!=0x80||template_file){win_error=50;return 0xffffffffu;}
 int fd=open(win_file_source,O_RDONLY|O_CLOEXEC|O_NOFOLLOW);if(fd<0){win_error=win_file_errno(errno);fprintf(stderr,"PRIVATE_ORIGINAL_ASSET_OPEN dfsmap.bin actual_error=%u\n",win_error);return 0xffffffffu;}
 struct stat st;if(fstat(fd,&st)||!S_ISREG(st.st_mode)||st.st_size<0||st.st_size>16*1024*1024){close(fd);win_error=50;return 0xffffffffu;}
 pthread_mutex_lock(&win_guard);
 for(unsigned i=0;i<win_used;i++)if(!win_objects[i].closed&&win_objects[i].kind==4&&win_objects[i].dev==st.st_dev&&win_objects[i].ino==st.st_ino){pthread_mutex_unlock(&win_guard);close(fd);win_error=32;return 0xffffffffu;}
 struct win_object *o=win_allocate(4);if(o){o->fd=fd;o->dev=st.st_dev;o->ino=st.st_ino;}else close(fd);
 pthread_mutex_unlock(&win_guard);return o?(uintptr_t)o:0xffffffffu;
}
static uint32_t win_file_size(uintptr_t handle,uint32_t *high){
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);struct stat st;uint32_t result=0xffffffffu;
 if(!o||o->kind!=4)win_error=6;
 else if(fstat(o->fd,&st))win_error=win_file_errno(errno);
 else if(st.st_size<0||st.st_size>16*1024*1024)win_error=50;
 else{result=(uint32_t)st.st_size;if(high)*high=0;}
 pthread_mutex_unlock(&win_guard);return result;
}
static int win_read_file(uintptr_t handle,void *buffer,uint32_t bytes,uint32_t *read_bytes,uintptr_t overlapped){
 if(read_bytes)*read_bytes=0;
 if(overlapped||bytes>16*1024*1024){win_error=50;return 0;}if(!read_bytes||(!buffer&&bytes)){win_error=87;return 0;}
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int good=0;
 if(!o||o->kind!=4)win_error=6;
 else{ssize_t n;do{n=read(o->fd,buffer,bytes);}while(n<0&&errno==EINTR);if(n<0)win_error=win_file_errno(errno);else{*read_bytes=(uint32_t)n;good=1;}}
 pthread_mutex_unlock(&win_guard);return good;
}
static void *win_thread_entry(void *value){
 struct win_object *o=value;WIN_TRACE("thread_entry",o->proc,o->arg);pthread_mutex_lock(&win_guard);o->tid=(uint32_t)syscall(SYS_gettid);pthread_cond_broadcast(&win_changed);pthread_mutex_unlock(&win_guard);
 uint32_t code=((uint32_t(*)(uintptr_t))o->proc)(o->arg);
 pthread_mutex_lock(&win_guard);o->exit_code=code;o->signaled=1;pthread_cond_broadcast(&win_changed);pthread_mutex_unlock(&win_guard);return NULL;
}
static uintptr_t win_create_thread(uintptr_t security,size_t stack,uintptr_t proc,uintptr_t argument,uint32_t flags,uint32_t *tid){
 WIN_TRACE("thread",proc,flags);if(security||flags||!proc){win_error=flags||security?50:87;return 0;}pthread_once(&win_once,win_initialize);
 pthread_attr_t a;if(pthread_attr_init(&a)){win_error=8;return 0;}
 if(pthread_attr_setdetachstate(&a,PTHREAD_CREATE_DETACHED)||(stack&&pthread_attr_setstacksize(&a,stack))){pthread_attr_destroy(&a);win_error=87;return 0;}
 pthread_mutex_lock(&win_guard);struct win_object *o=win_allocate(3);
 if(o){o->proc=proc;o->arg=argument;if(pthread_create(&o->thread,&a,win_thread_entry,o)){o->closed=1;o=NULL;win_error=8;}}
 if(o){while(!o->tid)pthread_cond_wait(&win_changed,&win_guard);if(tid)*tid=o->tid;}
 pthread_mutex_unlock(&win_guard);pthread_attr_destroy(&a);return(uintptr_t)o;
}
static int win_set_priority(uintptr_t handle,int priority){
 int nice_value;
 switch(priority){case -15:nice_value=19;break;case -2:nice_value=2;break;case -1:nice_value=1;break;case 0:nice_value=0;break;case 1:nice_value=-1;break;case 2:nice_value=-2;break;case 15:nice_value=-20;break;default:win_error=87;return 0;}
 pthread_mutex_lock(&win_guard);struct win_object *o=win_find(handle);int status=-1;
 if(o&&o->kind==3&&o->tid)status=setpriority(PRIO_PROCESS,o->tid,nice_value);
 pthread_mutex_unlock(&win_guard);if(status)win_error=5;return status==0;
}
static void win_init_critical(void *key){
 WIN_TRACE("init_cs",key,0);pthread_mutex_lock(&win_guard);struct win_critical *slot=NULL;
 for(unsigned i=0;i<128;i++){if(win_criticals[i].key==key)abort();if(!slot&&!win_criticals[i].key)slot=win_criticals+i;}
 if(!slot)abort();pthread_mutexattr_t a;if(pthread_mutexattr_init(&a)||pthread_mutexattr_settype(&a,PTHREAD_MUTEX_RECURSIVE)||pthread_mutex_init(&slot->mutex,&a))abort();pthread_mutexattr_destroy(&a);slot->key=key;pthread_mutex_unlock(&win_guard);
}
static struct win_critical *win_find_critical(void *key){struct win_critical *c=NULL;pthread_mutex_lock(&win_guard);for(unsigned i=0;i<128;i++)if(win_criticals[i].key==key)c=win_criticals+i;pthread_mutex_unlock(&win_guard);if(!c)abort();return c;}
static void win_enter_critical(void *key){WIN_TRACE("enter_cs",key,0);if(pthread_mutex_lock(&win_find_critical(key)->mutex))abort();}
static void win_leave_critical(void *key){WIN_TRACE("leave_cs",key,0);if(pthread_mutex_unlock(&win_find_critical(key)->mutex))abort();}
static void win_delete_critical(void *key){struct win_critical *c=win_find_critical(key);if(pthread_mutex_destroy(&c->mutex))abort();pthread_mutex_lock(&win_guard);c->key=NULL;pthread_mutex_unlock(&win_guard);}
static uint32_t win_get_error(void){return win_error;}
static uint32_t win_tid(void){return(uint32_t)syscall(SYS_gettid);}
static uint32_t win_pid(void){return(uint32_t)getpid();}
static uint64_t win_tick64(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return(uint64_t)t.tv_sec*1000+t.tv_nsec/1000000;}
static int win_frequency(uint64_t *out){if(!out)return 0;*out=1000000000ull;return 1;}
static int win_counter(uint64_t *out){if(!out)return 0;struct timespec t;if(clock_gettime(CLOCK_MONOTONIC,&t))return 0;*out=(uint64_t)t.tv_sec*1000000000ull+t.tv_nsec;return 1;}
static void win_sleep(uint32_t ms){struct timespec t={ms/1000,(ms%1000)*1000000u};while(nanosleep(&t,&t)&&errno==EINTR){}}
#define WIN_PRIVATE_SYSTEM_TIME 1
static void win_system_time(uint16_t *out){
 struct timespec now;struct tm utc;if(!out||clock_gettime(CLOCK_REALTIME,&now)||!gmtime_r(&now.tv_sec,&utc))_Exit(89);
 uint16_t fields[]={utc.tm_year+1900,utc.tm_mon+1,utc.tm_wday,utc.tm_mday,utc.tm_hour,utc.tm_min,utc.tm_sec,now.tv_nsec/1000000};memcpy(out,fields,sizeof(fields));
}
static void win_local_time(uint16_t *out){
 struct timespec now;struct tm local;if(!out||clock_gettime(CLOCK_REALTIME,&now)||!localtime_r(&now.tv_sec,&local))_Exit(89);
 uint16_t fields[]={local.tm_year+1900,local.tm_mon+1,local.tm_wday,local.tm_mday,local.tm_hour,local.tm_min,local.tm_sec,now.tv_nsec/1000000};memcpy(out,fields,sizeof(fields));
}
/* Only pinned Icaros101e1b46 asks GetSystemInfo, then reads solely the DWORD
 * dwNumberOfProcessors at SYSTEM_INFO+20. Supply the ACTUAL Android CPU count.
 * Do not invent Windows memory limits, processor IDs or other unused fields.
 * This is deliberately NOT a general SYSTEM_INFO implementation: any other
 * callsite aborts. Original PE identity is pinned by the private loader. */
#define WIN_ICAROS_CPU_QUERY 1
static void win_fill_cpu_query(void *info){
 long n=sysconf(_SC_NPROCESSORS_ONLN);if(!info||n<1||n>32)_Exit(85);uint32_t count=(uint32_t)n;memcpy((uint8_t *)info+20,&count,4);
}
static void win_icaros_cpu_query(void *info){
 if((uintptr_t)__builtin_return_address(0)!=0x101e1b49u){fprintf(stderr,"UNSUPPORTED_SYSTEM_INFO_CALLER %p\n",__builtin_return_address(0));_Exit(86);}
 win_fill_cpu_query(info);
}
static uintptr_t win_resolve_sync(const char *name){
#define WIN_BIND(n,f) if(!strcmp(name,n))return(uintptr_t)f
 WIN_BIND("InitializeCriticalSection",win_init_critical);WIN_BIND("EnterCriticalSection",win_enter_critical);WIN_BIND("LeaveCriticalSection",win_leave_critical);WIN_BIND("DeleteCriticalSection",win_delete_critical);
 WIN_BIND("CreateEventA",win_event);WIN_BIND("SetEvent",win_set_event);WIN_BIND("ResetEvent",win_reset_event);WIN_BIND("WaitForSingleObject",win_wait_single);WIN_BIND("WaitForSingleObjectEx",win_wait_single_ex);WIN_BIND("WaitForMultipleObjectsEx",win_wait_multiple);WIN_BIND("CloseHandle",win_close);
 WIN_BIND("CreateThread",win_create_thread);WIN_BIND("SetThreadPriority",win_set_priority);WIN_BIND("GetCurrentThreadId",win_tid);WIN_BIND("GetCurrentProcessId",win_pid);WIN_BIND("GetLastError",win_get_error);
 WIN_BIND("GetTickCount64",win_tick64);WIN_BIND("QueryPerformanceCounter",win_counter);WIN_BIND("QueryPerformanceFrequency",win_frequency);WIN_BIND("Sleep",win_sleep);
 WIN_BIND("GetSystemInfo",win_icaros_cpu_query);
 WIN_BIND("CreateFileA",win_create_file_a);WIN_BIND("ReadFile",win_read_file);WIN_BIND("GetFileSize",win_file_size);
 WIN_BIND("CreateSemaphoreExW",win_semaphore_ex);WIN_BIND("ReleaseSemaphore",win_release_semaphore);
 WIN_BIND("GetSystemTime",win_system_time);
 WIN_BIND("GetLocalTime",win_local_time);
#undef WIN_BIND
 return 0;
}
#endif
