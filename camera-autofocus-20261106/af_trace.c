/* Bounded read-only capture of the exact selected native BF/AF ABI.
 * Always delegates to the original AF. This does not replace autofocus.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <string.h>
#include <stddef.h>
#include <unistd.h>
#include <fcntl.h>
#include <stdio.h>
#include <dlfcn.h>
#include <sys/system_properties.h>
#include <android/log.h>
typedef void (*af_process_fn)(void *,void *,void *);
struct bf_abi {
 uint32_t config_id,h,v;uint8_t use_max,pad[3];
 uint32_t sum[4][252];uint64_t sharp[4][252];uint32_t count[4][252];
};
_Static_assert(offsetof(struct bf_abi,sum[2])==0x7f0,"real Grsum ABI");
_Static_assert(offsetof(struct bf_abi,sharp[2])==0x1f90,"real GrFV ABI");
_Static_assert(offsetof(struct bf_abi,count[2])==0x3730,"real Grcount ABI");
_Static_assert(sizeof(struct bf_abi)==0x3f10,"bounded real BF payload");
struct trace_frame {uint32_t magic,bytes,pid,frame,mask,native_index,native_mode,reserved;struct bf_abi bf;};
static unsigned traced;
__attribute__((visibility("default")))
void talkman_af_process(void *stats,void *out,void *object,af_process_fn original){
 char flag[PROP_VALUE_MAX]={0};__system_property_get("persist.camera.talkman.aftrace",flag);
 if(stats&&object&&flag[0]=='1'&&!flag[1]&&traced<120){
  uint32_t mask=*(uint32_t *)stats;const struct bf_abi *bf=*(const struct bf_abi **)((uint8_t *)stats+0x14);
  if((mask&4)&&bf&&bf->h>=1&&bf->h<=18&&bf->v>=1&&bf->v<=14){
   struct trace_frame f={.magic=0x31544641,.bytes=sizeof(f),.pid=(uint32_t)getpid(),.frame=((uint32_t *)stats)[1],.mask=mask,.native_index=~0u,.native_mode=~0u};
   void *handle=dlopen("libmmcamera2_q3a_core.so",RTLD_NOW|RTLD_LOCAL|RTLD_NOLOAD);
   int (*get)(void *,void *)=handle?dlsym(handle,"af_get_parameters"):NULL;
   if(get){uint32_t q[128]={1,0};if(get(q,object))f.native_index=q[1];q[0]=5;if(get(q,object))f.native_mode=q[1];}
   if(handle)dlclose(handle);memcpy(&f.bf,bf,sizeof(f.bf));
   char path[160];snprintf(path,sizeof(path),"/data/vendor/camera/talkman-af-%u.bin",f.pid);
   int fd=open(path,O_WRONLY|O_CREAT|O_APPEND|O_CLOEXEC|O_NOFOLLOW,0600);
   if(fd>=0){ssize_t n=write(fd,&f,sizeof(f));close(fd);if(n==sizeof(f))++traced;}
   if(traced<=3)__android_log_print(4,"TalkmanWindowsAF","READ_ONLY_BF frame=%u grid=%ux%u config_id=%u index=%u mode=%u",f.frame,bf->h,bf->v,bf->config_id,f.native_index,f.native_mode);
  }
 }
 original(stats,out,object);
}
