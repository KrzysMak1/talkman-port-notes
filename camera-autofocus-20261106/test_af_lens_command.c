/* Native command ABI test. Only a recording callback; no hardware access. */
#include <stdio.h>
#include <string.h>
#include "af_lens_command.h"
static unsigned callbacks;static int result=1;static uint32_t target;
static int recording_callback(void *p,int32_t port){
 const uint32_t *out=p;const struct talkman_native_af_move *move=(const void *)((const uint8_t *)p+0x3c);
 ++callbacks;
 if(port!=0x1234||out[0]!=42||out[1]!=1||out[2]!=16||out[0xc8c/4]!=0||
  move->move!=1||move->current_index!=673||move->use_dac!=1||move->intervals!=1||
  move->position[0]!=target||move->delay_us[0]!=20000)return 0;
 for(unsigned i=1;i<47;++i)if(move->position[i]||move->delay_us[i])return 0;
 return result;
}
int main(void){
 const uint32_t positions[]={621,901,1114,1190,1300,1481};
 for(unsigned i=0;i<6;++i){target=positions[i];if(talkman_af_send_physical(recording_callback,0x1234,0,42,673,target,20))return 2;}
 result=0;if(talkman_af_send_physical(recording_callback,0x1234,0,42,673,target,20)!=-2)return 3;
 unsigned before=callbacks;
 if(talkman_af_send_physical(recording_callback,0x1234,0,42,673,620,20)!=-1||
 talkman_af_send_physical(recording_callback,0x1234,0,42,673,1482,20)!=-1||
 talkman_af_send_physical(recording_callback,0x1234,0,42,673,901,51)!=-1||
 talkman_af_send_physical(recording_callback,0x1234,0,42,1000,901,20)!=-1||
 talkman_af_send_physical(NULL,0x1234,0,42,673,901,20)!=-1||
 talkman_af_send_physical(recording_callback,0,0,42,673,901,20)!=-1||callbacks!=before)return 4;
 printf("PASS_AF_COMMAND_ABI owner_physical_positions=6 callback_failure_propagated=true invalid_rejected=6 hardware_access=false\n");
 return 0;
}
