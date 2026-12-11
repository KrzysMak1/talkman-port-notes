#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>
#include "talkman_arc_hdr_temperature.h"
#include "talkman_arc_wait.h"

static void reap(pid_t pid)
{
 int status;
 assert(pid>0 && waitpid(pid,&status,0)==pid);
 assert(WIFEXITED(status) && WEXITSTATUS(status)==0);
}

static void test(const char *scalar,const char *frames,int worker)
{
 struct arc_hdr_temperature *sample=mmap(NULL,sizeof(*sample),PROT_READ|PROT_WRITE,
                                        MAP_SHARED|MAP_ANONYMOUS,-1,0);
 assert(sample!=MAP_FAILED && !sample->ready);
 pid_t natural=fork();
 if(!natural){
  if(scalar)assert(setenv("TALKMAN_SENSOR_TEMP",scalar,1)==0);
  else assert(unsetenv("TALKMAN_SENSOR_TEMP")==0);
  if(frames)assert(setenv("TALKMAN_SENSOR_TEMP_FRAMES",frames,1)==0);
  else assert(unsetenv("TALKMAN_SENSOR_TEMP_FRAMES")==0);
  assert(arc_hdr_temperature_save(sample,worker)==0);
  _exit(0);
 }
 reap(natural);
 assert(sample->ready && sample->worker==worker);
 pid_t art=fork();
 if(!art){
  assert(setenv("TALKMAN_SENSOR_TEMP","99",1)==0);
  assert(setenv("TALKMAN_SENSOR_TEMP_FRAMES","99,99,99",1)==0);
  assert(arc_hdr_temperature_restore(sample)==0);
  const char *s=getenv("TALKMAN_SENSOR_TEMP");
  const char *f=getenv("TALKMAN_SENSOR_TEMP_FRAMES");
  assert(scalar?(s&&!strcmp(scalar,s)):!s);
  assert(frames?(f&&!strcmp(frames,f)):!f);
  _exit(0);
 }
 reap(art);
 assert(munmap(sample,sizeof(*sample))==0);
}

int main(void)
{
 assert(arcfast_mode("0")==ARCFAST_OFF);
 assert(arcfast_mode("1")==ARCFAST_ON);
 assert(arcfast_mode("2")==ARCFAST_SECOND);
 struct arc_hdr_temperature invalid={0};
 assert(setenv("TALKMAN_SENSOR_TEMP","123456789",1)==0);
 assert(arc_hdr_temperature_save(&invalid,0)==-1 && !invalid.ready);
 assert(unsetenv("TALKMAN_SENSOR_TEMP")==0);
 test("41",NULL,0);
 test(NULL,"41,-128,42",1);
 test(NULL,NULL,0);
 assert(!getenv("TALKMAN_SENSOR_TEMP") && !getenv("TALKMAN_SENSOR_TEMP_FRAMES"));
 puts("PASS separate children reused identical scalar, per-frame vector and T20");
 return 0;
}
