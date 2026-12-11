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
int talkman_lsc_query_sensor(unsigned sensor,const struct lsc_request *input,struct lsc_reply *output) {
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
 descriptor=-1;retry_after=now.tv_sec+5;
done:
 descriptors[sensor]=descriptor;retries[sensor]=retry_after;
 pthread_mutex_unlock(&lock);return status;
}
int talkman_lsc_query(const struct lsc_request *input,struct lsc_reply *output){return talkman_lsc_query_sensor(0,input,output);}

#include <stdio.h>
#include <stdlib.h>
#include "lsc_client.h"
int main(int argc,char **argv) {
 if(argc!=2&&argc!=4)return 2;
 unsigned front=argc==4?atoi(argv[2]):0,gain=argc==4?atoi(argv[3]):256;
 struct lsc_request q={LSC_MAGIC,0,171,130,256};struct lsc_reply r;
 if(front){q.red_q8=158;q.blue_q8=114;}q.gain_q8=gain;
 if(talkman_lsc_query_sensor(front,&q,&r))return 3;
 if(r.cct!=(front?3945u:3695u))return 4;
 FILE *f=fopen(argv[1],"wb");if(!f)return 5;
 if(fwrite(&r,sizeof(r),1,f)!=1||fclose(f))return 6;
 printf("PASS_ORIGINAL_STOCK_LSC_IPC WindowsCCT=%u strength=%f native R=%f Gr=%f B=%f Gb=%f\n",
        r.cct,r.strength,r.gains[0],r.gains[221],r.gains[442],r.gains[663]);return 0;
}
