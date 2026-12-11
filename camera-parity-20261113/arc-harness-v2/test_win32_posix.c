/* Private concurrency test. No original algorithm calls, no camera access. */
#define main saved_lsc_worker_main
#include "native_lsc_worker.c"
#undef main
#include "win32_posix_private.h"
#include <sys/resource.h>
static uint32_t key,counter,main_tid;static uintptr_t gate;
static uint32_t run_count(uintptr_t argument){
 if(win_tid()==main_tid||win_wait_single(gate,3000))return 1;
 for(unsigned i=0;i<1000;i++){win_enter_critical(&key);win_enter_critical(&key);counter++;win_leave_critical(&key);win_leave_critical(&key);}
 return(uint32_t)argument;
}
#define CHECK(c,n) do{if(!(c)){fprintf(stderr,"FAIL_WIN_SYNC case%d\n",n);return n;}}while(0)
int main(void){
 CHECK(win_resolve_sync("CreateEventA")&&win_resolve_sync("CreateThread")&&!win_resolve_sync("unsupported"),1);
 uintptr_t automatic=win_event(0,0,0,NULL),manual=win_event(0,1,1,NULL);CHECK(automatic&&manual,2);
 CHECK(win_wait_single(automatic,0)==WIN_TIMEOUT,3);CHECK(win_set_event(automatic),4);CHECK(!win_wait_single(automatic,0),5);CHECK(win_wait_single(automatic,0)==WIN_TIMEOUT,6);
 CHECK(!win_wait_single(manual,0)&&!win_wait_single(manual,0)&&win_reset_event(manual)&&win_wait_single(manual,0)==WIN_TIMEOUT,7);
 uintptr_t pair[]={automatic,manual};CHECK(win_set_event(automatic),8);CHECK(win_wait_multiple(2,pair,1,0,0)==WIN_TIMEOUT,9);
 CHECK(!win_wait_single(automatic,0),10);CHECK(win_set_event(automatic)&&win_set_event(manual)&&!win_wait_multiple(2,pair,1,0,0),11);
 CHECK(win_wait_single(automatic,0)==WIN_TIMEOUT&&!win_wait_single(manual,0),12);
 uintptr_t duplicate[]={manual,manual};CHECK(win_wait_multiple(2,duplicate,0,0,0)==WIN_WAIT_FAILED&&win_get_error()==87,13);
 CHECK(win_close(automatic)&&win_wait_single(automatic,0)==WIN_WAIT_FAILED&&win_get_error()==6,14);
 CHECK(!win_event(0,0,0,"unsupported-named")&&win_get_error()==50,15);
 CHECK(!win_create_thread(0,0,(uintptr_t)run_count,0,4,NULL)&&win_get_error()==50,16);
 gate=win_event(0,1,0,NULL);main_tid=win_tid();win_init_critical(&key);uintptr_t threads[4];uint32_t ids[4];
 for(unsigned i=0;i<4;i++){threads[i]=win_create_thread(0,0,(uintptr_t)run_count,i+17,0,ids+i);CHECK(threads[i]&&ids[i]&&ids[i]!=main_tid,17);}
 CHECK(win_set_priority(threads[0],-1)&&getpriority(PRIO_PROCESS,ids[0])==1,24);
 CHECK(win_set_event(gate),18);CHECK(!win_wait_multiple(4,threads,1,5000,0),19);CHECK(counter==4000,20);
 for(unsigned i=0;i<4;i++){CHECK(win_find(threads[i])->exit_code==i+17,21);CHECK(win_close(threads[i]),22);}
 win_delete_critical(&key);CHECK(win_close(gate)&&win_close(manual),23);
 CHECK(win_resolve_sync("GetSystemInfo"),25);
#ifdef WIN_ICAROS_CPU_QUERY
 uint8_t info[40];memset(info,0xa5,sizeof(info));win_fill_cpu_query(info);uint32_t processors;memcpy(&processors,info+20,4);
 CHECK(processors==(uint32_t)sysconf(_SC_NPROCESSORS_ONLN)&&processors>0&&processors<=32,26);
 for(unsigned i=0;i<sizeof(info);i++)if(i<20||i>=24)CHECK(info[i]==0xa5,27);
#else
 CHECK(0,26);
#endif
 CHECK(win_resolve_sync("CreateFileA")&&win_resolve_sync("ReadFile")&&win_resolve_sync("GetFileSize"),28);
#ifdef WIN_PRIVATE_FILE_READER
 char source[]="/data/local/tmp/parity-file-reader-XXXXXX";int fd=mkstemp(source);CHECK(fd>=0,29);
 const uint8_t expected[]={0,1,0xff,0x12,0,0x7f};CHECK(write(fd,expected,sizeof(expected))==sizeof(expected)&&!close(fd),30);
 win_file_source=source;
 const char *original="\\SystemRoot\\System32\\Drivers\\dfsmap.bin";
 CHECK(win_create_file_a(original,0x40000000u,0,0,3,0x80,0)==0xffffffffu&&win_get_error()==50,31);
 CHECK(win_create_file_a("/data/vendor/camera/other",0x80000000u,0,0,3,0x80,0)==0xffffffffu&&win_get_error()==50,32);
 uintptr_t file=win_create_file_a(original,0x80000000u,0,0,3,0x80,0);CHECK(file&&file!=0xffffffffu,33);
 CHECK(win_create_file_a(original,0x80000000u,0,0,3,0x80,0)==0xffffffffu&&win_get_error()==32,34);
 uint32_t high=0xa5a5a5a5;CHECK(win_file_size(file,&high)==sizeof(expected)&&high==0,35);
 uint8_t actual[12];memset(actual,0xa5,sizeof(actual));uint32_t count=99;
 CHECK(win_read_file(file,actual,sizeof(actual),&count,0)&&count==sizeof(expected)&&!memcmp(actual,expected,sizeof(expected)),36);
 for(unsigned i=sizeof(expected);i<sizeof(actual);i++)CHECK(actual[i]==0xa5,37);
 CHECK(win_read_file(file,actual,1,&count,0)&&count==0,38);
 CHECK(!win_read_file(file,actual,1,&count,1)&&count==0&&win_get_error()==50,39);
 CHECK(win_close(file)&&!win_close(file)&&win_get_error()==6,40);
 CHECK(!unlink(source)&&win_create_file_a(original,0x80000000u,0,0,3,0x80,0)==0xffffffffu&&win_get_error()==2,41);
 CHECK(win_file_size(file,NULL)==0xffffffffu&&win_get_error()==6,42);
#else
 CHECK(0,29);
#endif
 CHECK(win_resolve_sync("CreateSemaphoreExW")&&win_resolve_sync("ReleaseSemaphore"),43);
#ifdef WIN_PRIVATE_SEMAPHORE
 uintptr_t sem=win_semaphore_ex(0,2,3,NULL,0,0x100002);CHECK(sem,44);
 CHECK(!win_wait_single(sem,0)&&!win_wait_single(sem,0)&&win_wait_single(sem,0)==WIN_TIMEOUT,45);
 int32_t previous=-1;CHECK(win_release_semaphore(sem,2,&previous)&&previous==0,46);
 CHECK(!win_release_semaphore(sem,2,&previous)&&win_get_error()==298,47);
 CHECK(!win_wait_single(sem,0)&&!win_wait_single(sem,0)&&win_wait_single(sem,0)==WIN_TIMEOUT,48);
 CHECK(!win_release_semaphore(sem,0,&previous)&&win_get_error()==87,49);
 CHECK(!win_semaphore_ex(0,4,3,NULL,0,0x100002)&&win_get_error()==87,50);
 CHECK(!win_semaphore_ex(0,0,3,NULL,1,0x100002)&&win_get_error()==50,51);
 CHECK(win_close(sem)&&!win_release_semaphore(sem,1,NULL)&&win_get_error()==6,52);
#else
 CHECK(0,44);
#endif
 CHECK(win_resolve_sync("GetSystemTime"),53);
#ifdef WIN_PRIVATE_SYSTEM_TIME
 uint16_t utc[8];struct timespec before,after;CHECK(!clock_gettime(CLOCK_REALTIME,&before),54);
 win_system_time(utc);CHECK(!clock_gettime(CLOCK_REALTIME,&after),54);
 struct tm tm={0};tm.tm_year=utc[0]-1900;tm.tm_mon=utc[1]-1;tm.tm_mday=utc[3];tm.tm_hour=utc[4];tm.tm_min=utc[5];tm.tm_sec=utc[6];
 time_t actual_utc=timegm(&tm);CHECK(actual_utc>=before.tv_sec&&actual_utc<=after.tv_sec&&utc[2]<=6&&utc[7]<=999,55);
#else
 CHECK(0,54);
#endif
 puts("PASS_WIN32_POSIX_SYNC cases55 actual_threads4 recursive_updates4000 CPU_query files semaphores actual_UTC_time");return 0;
}
