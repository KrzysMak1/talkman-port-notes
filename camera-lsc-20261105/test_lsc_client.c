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
