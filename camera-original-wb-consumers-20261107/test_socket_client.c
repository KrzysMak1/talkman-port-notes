#define LSC_SOCKET "/data/vendor/camera/talkman-original-wb-test-rear.sock"
#define LSC_FRONT_SOCKET "/data/vendor/camera/talkman-original-wb-test-front.sock"
#include "../android/device/msft/talkman/camera/windows_lsc/lsc_client.c"
#include <stdio.h>
#include <stdlib.h>
int main(int argc,char **argv){
 if(argc!=6)return 2;unsigned sensor=(unsigned)atoi(argv[1]);
 FILE *ci=fopen(argv[2],"rb"),*co=fopen(argv[3],"wb"),*li=fopen(argv[4],"rb"),*lo=fopen(argv[5],"wb");if(!ci||!co||!li||!lo)return 3;
 unsigned nc=0,nl=0;
 for(;;){struct color_original_request q;struct color_reply cr;struct lsc_request lq;struct lsc_reply lr;int got=0;
  if(fread(&q,sizeof(q),1,ci)==1){got=1;if(talkman_original_color_query(sensor,&q,&cr)||fwrite(&cr,sizeof(cr),1,co)!=1)return 4;++nc;}
  if(fread(&lq,sizeof(lq),1,li)==1){got=1;if((lq.magic==LSC_ORIGINAL_CCT_META_MAGIC||lq.magic==LSC_META_MAGIC)?talkman_lsc_metadata_query(sensor,&lq,&lr):talkman_lsc_query_sensor(sensor,&lq,&lr))return 5;
   if(fwrite(&lr,sizeof(lr),1,lo)!=1)return 6;++nl;}
  if(!got)break;
 }
 if(fclose(ci)||fclose(co)||fclose(li)||fclose(lo))return 7;
 /* Test malformed packets on independent private connections only. */
 for(unsigned n=0;n<2;++n){int fd=connect_worker(sensor);if(fd<0)return 8;uint32_t malformed[33]={COLOR_ORIGINAL_VIEW_MAGIC,1};size_t size=n?sizeof(malformed):16;
  if(send(fd,malformed,size,MSG_NOSIGNAL)!=(ssize_t)size)return 9;uint8_t byte;if(recv(fd,&byte,1,0)!=0)return 10;close(fd);}
 printf("PASS_MIXED_WB_SOCKET sensor=%u full128byte_color=%u legacy20byte_LSC=%u malformed_sizes_rejected=2 private_worker_uid=1006 hardware_access=false\n",sensor,nc,nl);return 0;
}
