from pathlib import Path
D=Path('work/android/device/msft/talkman/camera')
p=D/'windows_af/Android.mk';s=p.read_text();s=s.replace('../windows_aec/native_controls.c','../windows_aec/native_controls.c ../windows_aec/aec_live.c');p.write_text(s)
p=D/'windows_aec/native_controls.c';s=p.read_text();s=s.replace('#include "physical_timing.h"','#include "physical_timing.h"\n#include "aec_live.h"')
s=s.replace(' int reconfigure=0;\n if(parameter&&ctx&&word(parameter,0)==40){pthread_mutex_lock(&guard);for(unsigned i=0;i<4;++i)if(contexts[i].object==ctx)reconfigure=1;pthread_mutex_unlock(&guard);}', ' int tracked=0,reconfigure=0;\n if(parameter&&ctx){pthread_mutex_lock(&guard);for(unsigned i=0;i<4;++i)if(contexts[i].object==ctx)tracked=1;pthread_mutex_unlock(&guard);reconfigure=tracked&&word(parameter,0)==40;}')
s=s.replace(' if(reconfigure&&result)talkman_aec_mode_event_v1(ctx,40);',' if(reconfigure&&result)talkman_aec_mode_event_v1(ctx,40);\n if(tracked)talkman_windows_aec_native(ctx,word(parameter,0),out,result);')
s=s.replace(' talkman_aec_mode_close_v1(ctx);\n pthread_mutex_lock', ' talkman_aec_mode_close_v1(ctx);\n talkman_windows_aec_close(ctx);\n pthread_mutex_lock')
s=s.replace('exposure_changed=false','exposure_override=property-gated-original-Windows-AEC')
p.write_text(s)
p=D/'windows_awb/windows_awb_bridge.c';s=p.read_text();pos=s.index('static void disconnect(')
s=s[:pos]+'''/* Resolve from the already loaded pinned AF/AEC helper. No new dependency
 * cycle and no original worker wait on this MCT callback. */
static int (*ae_mode)(void);
static void (*ae_stream)(unsigned,uint64_t,uint32_t,unsigned);
static void (*ae_manual)(unsigned,uint64_t,int);
static void (*ae_submit)(unsigned,uint64_t,uint32_t,int,const struct talkman_exposure_program *,const void *,const void *);
static pthread_once_t ae_once=PTHREAD_ONCE_INIT;
static void ae_resolve(void){
 void *h=dlopen("/vendor/lib/libtalkman_windows_af.so",RTLD_NOW|RTLD_LOCAL|RTLD_NOLOAD);if(!h)return;
 ae_mode=dlsym(h,"talkman_windows_aec_mode_v1");ae_stream=dlsym(h,"talkman_windows_aec_stream_v1");
 ae_manual=dlsym(h,"talkman_windows_aec_manual_v1");ae_submit=dlsym(h,"talkman_windows_aec_submit_v1");
 dlclose(h);
}
''' +s[pos:]
s=s.replace('static void clear_stream(struct awb_port *s){disconnect(s);', 'static void clear_stream(struct awb_port *s){if(ae_stream&&s->profile>=0&&s->start)ae_stream(s->profile,s->start,s->session,2);disconnect(s);')
s=s.replace(' s->ae_manual=manual;++s->ae_generation;', ' s->ae_manual=manual;if(ae_manual&&s->profile>=0)ae_manual(s->profile,s->start,manual);++s->ae_generation;')
s=s.replace(' int selected=mode();if(!selected)return original?original(port,event):0;', ' pthread_once(&ae_once,ae_resolve);\n int selected=mode(),ae_selected=ae_mode?ae_mode():0;if(!selected&&!ae_selected)return original?original(port,event):0;')
s=s.replace('   LOG("ORIGINAL_AWB_SESSION', '   if(ae_stream&&s->profile>=0)ae_stream(s->profile,s->start,s->session,0);\n   LOG("ORIGINAL_AWB_SESSION')
s=s.replace('if(kind==1&&direction==1&&type==1)s->active=1;', 'if(kind==1&&direction==1&&type==1){s->active=1;if(ae_stream&&s->profile>=0)ae_stream(s->profile,s->start,s->session,1);}')
s=s.replace('     int status=enqueue(s,header,now_us());if(status&&s->unavailable++<3)LOG', '''     if(ae_selected&&ae_submit&&s->active&&s->profile>=0&&!s->ae_manual&&!s->flash){
      const void *bg=(const void *)(uintptr_t)word(header,0xa0),*hist=(const void *)(uintptr_t)word(header,0xdc);
      struct talkman_gain_snapshot gain;struct talkman_exposure_program program;
      if(bg&&hist&&!word(bg,0x3cc24)&&!snapshot(s->profile,&gain,&program)&&program.version==2)
       ae_submit(s->profile,s->start,word(header,8),windows_mode(s->wb_mode),&program,bg,hist);
     }
     int status=selected?enqueue(s,header,now_us()):0;if(status&&s->unavailable++<3)LOG''')
p.write_text(s)
