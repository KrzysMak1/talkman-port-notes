#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <stdint.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/time.h>
#include "../android/device/msft/talkman/camera/windows_awb/awb_protocol.h"
int main(int argc,char **argv){
 if(argc!=3)return 2;int fd=socket(AF_UNIX,SOCK_SEQPACKET,0);if(fd<0)return 3;
 struct timeval t={1,0};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&t,sizeof(t));
 struct sockaddr_un a={.sun_family=AF_UNIX};if(strlen(argv[1])>=sizeof(a.sun_path))return 4;strcpy(a.sun_path,argv[1]);if(connect(fd,(void *)&a,sizeof(a)))return 5;
 FILE *in=fopen(argv[2],"rb");if(!in)return 6;
 uint32_t expected[4],seq=0;
 while(fread(expected,sizeof(expected),1,in)==1){struct talkman_kelvin_request q={TALKMAN_KELVIN_MAGIC,1,++seq,expected[0]};struct talkman_kelvin_reply r={0};
  if(send(fd,&q,sizeof(q),0)!=sizeof(q)||recv(fd,&r,sizeof(r),MSG_TRUNC)!=sizeof(r))return 7;
  if(r.magic!=q.magic||r.sequence!=q.sequence||r.status||r.kelvin!=q.kelvin||memcmp(r.gains_q8,expected+1,12)){fprintf(stderr,"K=%u status=%u got=%u/%u/%u expected=%u/%u/%u\n",q.kelvin,r.status,r.gains_q8[0],r.gains_q8[1],r.gains_q8[2],expected[1],expected[2],expected[3]);return 8;}
 }
 for(unsigned i=0;i<4;++i){struct talkman_kelvin_request q={TALKMAN_KELVIN_MAGIC,i==0?2:1,++seq,i==1?1999:i==2?10001:0};struct talkman_kelvin_reply r={0};
  if(send(fd,&q,sizeof(q),0)!=sizeof(q)||recv(fd,&r,sizeof(r),MSG_TRUNC)!=sizeof(r)||!r.status||r.gains_q8[0]||r.gains_q8[1]||r.gains_q8[2])return 9;
 }
 printf("PASS_KELVIN_SOCKET exact_original_gain_cases=%u invalid_rejected=4 hardware_access=false\n",seq-4);fclose(in);close(fd);return 0;
}
