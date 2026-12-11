#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include "lsc_protocol.h"
int main(int argc,char **argv){
 if(argc!=3)return 2;int fd=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);if(fd<0)return 3;
 struct sockaddr_un address={.sun_family=AF_UNIX};if(strlen(argv[1])>=sizeof(address.sun_path))return 4;strcpy(address.sun_path,argv[1]);
 if(connect(fd,(struct sockaddr *)&address,sizeof(address)))return 5;
 const unsigned gains[8][2]={{256,256},{512,256},{1024,256},{2048,256},{4096,256},{2048,512},{2048,1024},{2048,2048}};
 FILE *f=fopen(argv[2],"wb");if(!f)return 6;
 for(unsigned i=0;i<8;++i){
  struct linear_request request={LINEAR_MAGIC,i+1,gains[i][0],gains[i][1],0};struct linear_reply reply;
  if(send(fd,&request,sizeof(request),MSG_NOSIGNAL)!=sizeof(request)||recv(fd,&reply,sizeof(reply),0)!=sizeof(reply)||reply.magic!=LINEAR_MAGIC||reply.sequence!=i+1||reply.status)return 7;
  if(fwrite(&reply,sizeof(reply),1,f)!=1)return 8;
  printf("ORIGINAL_LINEAR AG=%u DG=%u RAW10=%u/%u/%u/%u firstISP12=%u\n",gains[i][0],gains[i][1],reply.black[0],reply.black[1],reply.black[2],reply.black[3],reply.curves[0].knees[0]);
 }
 fclose(f);close(fd);return 0;
}
