#define _GNU_SOURCE
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
int main(int argc,char **argv){
 if(argc!=6)return 2;unsigned size=atoi(argv[4]),reply=atoi(argv[5]);if(!size||size>129000||!reply||reply>1000)return 3;
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");if(!in||!out)return 4;void *q=malloc(size),*r=malloc(reply);
 int fd=socket(AF_UNIX,SOCK_SEQPACKET|SOCK_CLOEXEC,0);struct sockaddr_un a={.sun_family=AF_UNIX};if(strlen(argv[1])>=sizeof(a.sun_path))return 5;strcpy(a.sun_path,argv[1]);if(fd<0||connect(fd,(void *)&a,sizeof(a)))return 6;
 unsigned n=0;while(fread(q,size,1,in)==1){if(send(fd,q,size,MSG_NOSIGNAL)!=(ssize_t)size||recv(fd,r,reply,MSG_TRUNC)!=(ssize_t)reply||fwrite(r,reply,1,out)!=1)return 7;++n;}
 fclose(in);fclose(out);close(fd);printf("PASS_SOCKET_REPLAY records=%u\n",n);return 0;
}
