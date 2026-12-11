#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdint.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/time.h>
#include "../android/device/msft/talkman/camera/windows_awb/awb_protocol.h"
/* Deliberately independent test wire ABI; production contract must match. */
#define GMAGIC 0x314d4757u
struct query {uint32_t magic,version,sequence,frame;};
struct answer {uint32_t magic,version,sequence,frame,status,analog_q8,digital_q8,flag,control;float ev;uint8_t bytes[256];uint16_t rgb[768];};
_Static_assert(sizeof(struct answer)==1832,"gamma answer wire");
int main(int argc,char **argv){
 if(argc!=4&&argc!=5)return 2;int fd=socket(AF_UNIX,SOCK_SEQPACKET,0);if(fd<0)return 3;
 struct timeval t={1,0};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&t,sizeof(t));
 struct sockaddr_un a={.sun_family=AF_UNIX};if(strlen(argv[1])>=sizeof(a.sun_path))return 4;strcpy(a.sun_path,argv[1]);if(connect(fd,(void *)&a,sizeof(a)))return 5;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 6;
 struct talkman_awb_request q;struct talkman_awb_reply wb;
 if(fread(&q,sizeof(q),1,in)!=1)return 7;fclose(in);
 unsigned gains[][2]={{256,256},{256,256},{256,256},{2048,256},{2048,256},{2048,256},{2048,256},{2048,256},{2048,1024},{2048,1024},{2048,1024},{2048,1024},{2048,1024},{512,256},{512,256},{512,256},{512,256},{512,256}};
 for(unsigned i=0;i<18;i++){
  q.version=2;q.windows_mode=q.kelvin=0;q.frame=q.sequence=i+1;q.analog_q8=gains[i][0];q.digital_q8=gains[i][1];
  if(argc==4&& (send(fd,&q,sizeof(q),0)!=sizeof(q)||recv(fd,&wb,sizeof(wb),MSG_TRUNC)!=sizeof(wb)||wb.status))return 8;
  struct query g={GMAGIC,1,q.sequence,q.frame};struct answer r,again;
  int sent; if(argc==5){q.magic=GMAGIC;sent=send(fd,&q,sizeof(q),0)==sizeof(q);}else sent=send(fd,&g,sizeof(g),0)==sizeof(g);
  if(!sent||recv(fd,&r,sizeof(r),MSG_TRUNC)!=sizeof(r)){fprintf(stderr,"FAIL_GAMMA_QUERY missing response frame=%u\n",q.frame);return 9;}
  if(r.magic!=GMAGIC||r.version!=1||r.sequence!=q.sequence||r.frame!=q.frame||r.status||r.analog_q8!=q.analog_q8||r.digital_q8!=q.digital_q8||r.control||r.ev||r.flag>1)return 10;
  if(fwrite(&r,sizeof(r),1,out)!=1)return 11;
  if(send(fd,&g,sizeof(g),0)!=sizeof(g)||recv(fd,&again,sizeof(again),MSG_TRUNC)!=sizeof(again)||memcmp(&r,&again,sizeof(r)))return 12;
  g.frame++;
  if(send(fd,&g,sizeof(g),0)!=sizeof(g)||recv(fd,&again,sizeof(again),MSG_TRUNC)!=sizeof(again)||!again.status)return 13;
  for(unsigned c=0;c<3;c++)for(unsigned n=0;n<256;n++)if(r.rgb[c*256+n]!=(r.bytes[n]*257u>>4))return 14;
 }
 fclose(out);close(fd);puts("PASS_GAMMA_SOCKET 18frames/18idempotent/18stale-rejected real normalized WB statistics; no camera I/O");return 0;
}
