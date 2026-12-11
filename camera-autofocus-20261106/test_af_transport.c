/* Closed-loop SOFTWARE fixture over the real isolated Windows AF worker.
 * All measurements here are explicitly synthetic and never enter camera HAL.
 */
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <time.h>
#include <math.h>
#include "af_protocol.h"
static int exchange(int fd,const struct af_request *q,struct af_reply *r){
 return send(fd,q,sizeof(*q),MSG_NOSIGNAL)!=sizeof(*q)||recv(fd,r,sizeof(*r),MSG_TRUNC)!=sizeof(*r)||
 r->magic!=q->magic||r->sequence!=q->sequence;
}
int main(int argc,char **argv){
 if((argc!=3&&argc!=4)||strlen(argv[1])>=100)return 2;
 int fd=socket(AF_UNIX,SOCK_SEQPACKET,0);if(fd<0)return 3;
 struct timeval timeout={2,0};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout));
 struct sockaddr_un address={.sun_family=AF_UNIX};strcpy(address.sun_path,argv[1]);
 if(connect(fd,(void *)&address,sizeof(address)))return 4;
 struct af_request q={.magic=TALKMAN_AF_MAGIC,.version=TALKMAN_AF_VERSION,.command=1,.physical=901,.pixels=1024,
  .viewport={0,0,1,1},.zoom=1,.bf={.config_id=1,.use_max=1}};
 if(argc==4){
  FILE *analysis=fopen(argv[3],"rb");if(!analysis)return 11;
  if(fread(&q.analysis,1,sizeof(q.analysis),analysis)!=sizeof(q.analysis)||fgetc(analysis)!=EOF||fclose(analysis))return 12;
  q.flags|=2;
 }
 struct af_reply r;FILE *out=fopen(argv[2],"wb");if(!out)return 5;
 if(exchange(fd,&q,&r)||r.status||r.input_accepted||fwrite(&r,sizeof(r),1,out)!=1)return 6;
 for(unsigned i=0;i<60;++i){
  if(r.original_result[2]>=621&&r.original_result[2]<=1481)q.physical=r.original_result[2];
  q.command=2;q.sequence=i+1;q.frame=i;q.controls=1;q.bf.h=r.h;q.bf.v=r.v;
  int64_t d=(int32_t)q.physical-1100,contrast=1000000-d*d*4;if(contrast<1000)contrast=1000;
  for(unsigned c=0;c<4;++c)for(unsigned n=0;n<252;++n){q.bf.sum[c][n]=128*1024;q.bf.sharp[c][n]=(uint64_t)contrast;}
  if(exchange(fd,&q,&r)||r.status||!r.input_accepted||fwrite(&r,sizeof(r),1,out)!=1)return 7;
  printf("AF_IPC_FIXTURE frame=%u physical=%u state=%u target=%u grid=%ux%u\n",i,q.physical,r.original_result[0],r.original_result[2],r.h,r.v);
 }
 if(r.original_result[0]!=4||r.original_result[2]!=1114)return 8;
 struct af_request no_stats=q;no_stats.command=0;no_stats.sequence++;
 if(exchange(fd,&no_stats,&r)||r.status||r.input_accepted)return 13;
 unsigned rejected=0;
 for(unsigned i=0;i<14;++i){
  struct af_request bad=q;bad.sequence+=i+1;
  switch(i){case 0:bad.version=1;break;case 1:bad.command=3;break;case 2:bad.physical=620;break;
   case 3:bad.physical=1482;break;case 4:bad.mode=3;break;case 5:bad.range=5;break;
   case 6:bad.flags=32;break;case 7:bad.bf.h=19;break;case 8:bad.bf.v=15;break;
   case 9:bad.flags=8;bad.motion[0][0]=NAN;break;case 10:bad.flags=2;bad.analysis.statistics[0]=NAN;break;
   case 11:bad.viewport[2]=2;break;
   case 12:bad.flags=2;bad.analysis.valid=2;break;
   case 13:bad.flags=2;bad.analysis.statistics[34]=INFINITY;break;}
  if(exchange(fd,&bad,&r)||!r.status)return 9;
  ++rejected;
 }
 printf("PASS_AF_TRANSPORT version=%u original_controller_and_geometry=true synthetic_closed_loop_frames=60 original_histogram_analysis=%s stale_BF_rejected=true rejected_invalid=%u hardware_access=false\n",TALKMAN_AF_VERSION,argc==4?"true":"false",rejected);
 close(fd);return fclose(out)?10:0;
}
