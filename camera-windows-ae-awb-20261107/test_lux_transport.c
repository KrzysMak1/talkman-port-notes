/* Isolated software AF/BF/lens fixture with recorded real ISP histograms.
 * Never connects to a production socket or opens a hardware node. */
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include "af_protocol.h"
static int exchange(int fd,struct af_request *q,struct af_reply *r){
 return send(fd,q,sizeof(*q),MSG_NOSIGNAL)!=sizeof(*q)||recv(fd,r,sizeof(*r),MSG_TRUNC)!=sizeof(*r)||
 r->magic!=q->magic||r->sequence!=q->sequence||r->frame!=q->frame;
}
int main(int argc,char **argv){
 if(argc!=5||strncmp(argv[1],"/data/vendor/camera/talkman-af-test-",36)||strlen(argv[1])>=100)return 2;
 int fd=socket(AF_UNIX,SOCK_SEQPACKET,0);if(fd<0)return 3;
 struct timeval timeout={2,0};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout));
 struct sockaddr_un a={.sun_family=AF_UNIX};strcpy(a.sun_path,argv[1]);if(connect(fd,(void *)&a,sizeof(a)))return 4;
 FILE *in=fopen(argv[2],"rb"),*ae=fopen(argv[3],"rb"),*out=fopen(argv[4],"wb");if(!in||!out||!ae)return 5;
 struct af_request q={.magic=TALKMAN_AF_MAGIC,.version=TALKMAN_AF_VERSION,.command=1,.flags=4,.physical=901,.pixels=1024,
 .viewport={0,0,1,1},.zoom=1,.bf={.config_id=1,.use_max=1}};
 struct af_reply r={0};
 if(fread(q.ae,sizeof(q.ae),1,ae)!=1)return 13;
 if(exchange(fd,&q,&r)||r.status||r.input_accepted)return 6;
 if(fwrite(&q,sizeof(q),1,out)!=1||fwrite(&r,sizeof(r),1,out)!=1)return 7;
 for(unsigned n=0;n<60;++n){
  if(fread(&q.histogram,sizeof(q.histogram),1,in)!=1){rewind(in);if(fread(&q.histogram,sizeof(q.histogram),1,in)!=1)return 8;}
  if(r.original_result[2]>=621&&r.original_result[2]<=1481)q.physical=r.original_result[2];
  if(fread(q.ae,sizeof(q.ae),1,ae)!=1){rewind(ae);if(fread(q.ae,sizeof(q.ae),1,ae)!=1)return 14;}
  q.command=2;q.flags=100;q.reserved[0]=500000;q.frame=n+1;q.sequence=n+1;q.controls=1;q.bf.h=r.h;q.bf.v=r.v;
  int64_t delta=(int32_t)q.physical-1100,contrast=1000000-delta*delta*4;if(contrast<1000)contrast=1000;
  for(unsigned c=0;c<4;++c)for(unsigned i=0;i<252;++i){q.bf.sum[c][i]=128*1024;q.bf.sharp[c][i]=contrast;}
  if(exchange(fd,&q,&r)||r.status||!r.input_accepted||!r.reserved||r.lux_valid!=1)return 9;
  if(fwrite(&q,sizeof(q),1,out)!=1||fwrite(&r,sizeof(r),1,out)!=1)return 10;
 }
 unsigned invalid=0;
 for(unsigned n=0;n<13;++n){
  struct af_request bad=q;bad.sequence+=n+1;
  switch(n){case 0:bad.version=2;break;case 1:bad.flags|=2;break;case 2:bad.command=0;break;
   case 3:bad.histogram.response_red=31;break;case 4:bad.histogram.response_blue=513;break;
   case 5:bad.histogram.bins[0][0]=0xffffff;break;case 6:memset(bad.histogram.bins[1],0,1024);break;
   case 7:bad.flags|=128;break;case 8:bad.reserved[1]=1;break;
   case 9:bad.reserved[0]=0;break;case 10:bad.reserved[0]=0x80000000u;break;
   case 11:bad.flags&=~4u;break;case 12:bad.flags&=~64u;break;}
  if(exchange(fd,&bad,&r)||!r.status)return 11;++invalid;
 }
 close(fd);fclose(in);fclose(ae);if(fclose(out))return 12;
 printf("PASS_AF_AE_TRANSPORT version=%u original_AF_frames=61 rejected=%u hardware_access=false\n",TALKMAN_AF_VERSION,invalid);return 0;
}
