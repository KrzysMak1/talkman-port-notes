/* Isolated SOFTWARE registry fixture, never a production HAL input. */
#define main existing_guards
#include "../camera-wb-presets-20261107/test_awb_bridge.c"
#undef main
int main(int argc,char **argv){
 if(existing_guards()||argc!=2)return 2;
 struct color_original_request {uint32_t header[4];uint8_t raw[112];} q;
 FILE *f=fopen(argv[1],"rb");if(!f||fread(&q,sizeof(q),1,f)!=1)return 3;fclose(f);
 memset(ports,0,sizeof(ports));struct awb_port *s=ports;uint8_t port[32]={0};
 *s=(struct awb_port){.port=port,.profile=0,.active=1,.session=0x10000,.applied_time=now_us()};s->applied.frame=42;memcpy(s->applied.original_output,q.raw,112);
 s->history[0]=(struct applied_entry){.value=s->applied,.time=s->applied_time};s->history_cursor=s->history_count=1;
 float gains[3];for(unsigned c=0;c<3;++c)gains[c]=(float)word(q.raw,44+c*4)/256.f;uint32_t cct=word(q.raw,24);struct talkman_applied_wb out={0};
 if(talkman_awb_applied_v1(0,0x10001,gains,cct,&out)||out.version!=1||out.session!=0x10000||out.frame!=42||memcmp(out.original_output,q.raw,112))return 4;
 if(talkman_awb_applied_v1(0,0,gains,cct,&out))return 5;
 for(unsigned bad=0;bad<10;++bad){
  s->active=1;s->flash=0;s->wb_mode=0;s->applied_time=now_us();s->history[0].time=s->applied_time;unsigned profile=0,session=0x10001,ct=cct;float v[3];memcpy(v,gains,sizeof(v));
  switch(bad){case 0:profile=1;break;case 1:session=0x20001;break;case 2:ct++;break;case 3:v[0]+=.01f;break;case 4:s->active=0;break;case 5:s->flash=1;break;case 6:s->wb_mode=9;break;case 7:s->applied_time-=300000;s->history[0].time=s->applied_time;break;case 8:s->applied_time=0;s->history[0].time=0;s->result=s->applied;s->result_time=now_us();break;case 9:ports[1]=*s;break;}
  memset(&out,0xaa,sizeof(out));struct talkman_applied_wb old=out;
  if(!talkman_awb_applied_v1(profile,session,v,ct,&out)||memcmp(&old,&out,sizeof(out)))return 6;
  memset(ports+1,0,sizeof(ports[1]));
 }
 /* A later publication must not hide an older original update still
  * travelling through the real ISP pipeline. */
 s->active=1;s->flash=0;s->wb_mode=0;s->applied_time=now_us();s->history[0].time=s->applied_time;
 s->history[1]=s->history[0];s->history[1].value.frame=43;put(s->history[1].value.original_output,24,cct+100);s->history_cursor=s->history_count=2;
 if(talkman_awb_applied_v1(0,0x10001,gains,cct,&out)||out.frame!=42)return 8;
 if(talkman_awb_applied_v1(0,0x10001,gains,cct+100,&out)||out.frame!=43)return 9;
 disconnect(s);if(!talkman_awb_applied_v1(0,0x10001,gains,cct,&out))return 10;
 puts("PASS_APPLIED_WB original112_bytes=true matching_live_gain_CCT_session=true computed_only_rejected=true stale_flash_manual_ambiguity_rejected=true native_guards=26 snapshot_guards=15 delayed_original_update_matched=true epoch_history_cleared=true hardware_access=false");return 0;
}
