/* Exercise real Windows-math workers with sockets held across their restart.
 * These isolated processes have no camera or sensor I/O and do not replace
 * the init-managed workers. No synthetic HAL or image data is involved.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <signal.h>
#include <sys/wait.h>
#include <unistd.h>
#include "lsc_client.h"
static char reconnect_sockets[2][108];
#undef LSC_SOCKET
#undef LSC_FRONT_SOCKET
#define LSC_SOCKET reconnect_sockets[0]
#define LSC_FRONT_SOCKET reconnect_sockets[1]
#include "lsc_client.c"
static pid_t owned_worker;
static void cleanup(void){if(owned_worker>0){kill(owned_worker,SIGTERM);waitpid(owned_worker,NULL,0);owned_worker=0;}for(unsigned i=0;i<2;++i)if(reconnect_sockets[i][0])unlink(reconnect_sockets[i]);}
static int start_worker(unsigned front){
 if(access(reconnect_sockets[front],F_OK)==0)return -1;
 owned_worker=fork();if(owned_worker<0)return -1;
 if(!owned_worker){
  const char *image="/vendor/etc/camera/windows-iq-mapped.bin";
  if(front)execl("/vendor/bin/talkman-stock-lscd","talkman-stock-lscd","front",image,"/vendor/etc/camera/windows-front.dcc","/data/vendor/camera/windows-owner-front-parsed-nvm.bin",reconnect_sockets[front],NULL);
  else execl("/vendor/bin/talkman-stock-lscd","talkman-stock-lscd",image,"/vendor/etc/camera/windows-rear.dcc","/data/vendor/camera/windows-owner-parsed-nvm.bin",reconnect_sockets[front],NULL);
  _exit(127);
 }
 for(unsigned i=0;i<500;++i){if(access(reconnect_sockets[front],F_OK)==0)return 0;if(waitpid(owned_worker,NULL,WNOHANG)==owned_worker){owned_worker=0;return -1;}usleep(10000);}
 return -1;
}
int main(void){
 setvbuf(stdout,NULL,_IONBF,0);atexit(cleanup);
 for(unsigned i=0;i<2;++i)snprintf(reconnect_sockets[i],sizeof(reconnect_sockets[i]),"/data/vendor/camera/reconnect-proof-%u-%u.sock",(unsigned)getpid(),i);
 for(unsigned front=0;front<2;++front){
  if(start_worker(front))return 2;
  struct lsc_request q={LSC_MAGIC,0,front?158:171,front?114:130,256};struct lsc_reply before,after;
  if(talkman_lsc_query_sensor(front,&q,&before))return 3;
  kill(owned_worker,SIGTERM);waitpid(owned_worker,NULL,0);owned_worker=0;unlink(reconnect_sockets[front]);
  if(start_worker(front))return 4;
  struct timespec begin,end;clock_gettime(CLOCK_MONOTONIC,&begin);
  if(talkman_lsc_query_sensor(front,&q,&after))return 5;
  clock_gettime(CLOCK_MONOTONIC,&end);
  if(before.cct!=after.cct||memcmp(before.gains,after.gains,sizeof(before.gains)))return 6;
  struct linear_request l={LINEAR_MAGIC,0,2048,256,0};struct linear_reply b;
  if(talkman_linear_query(front,&l,&b)||b.black[0]!=65)return 7;
  double ms=(end.tv_sec-begin.tv_sec)*1000.0+(end.tv_nsec-begin.tv_nsec)/1000000.0;
  printf("PASS_REAL_WORKER_RECONNECT sensor=%u firstQueryAfterRestart=%.3fms originalLSCunchanged black=%u\n",front,ms,b.black[0]);
  kill(owned_worker,SIGTERM);waitpid(owned_worker,NULL,0);owned_worker=0;unlink(reconnect_sockets[front]);
 }
 return 0;
}
