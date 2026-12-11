/* Real native MCT GET dispatch/copyback with an explicit recording sink.
 * The 4992x3744 result below is a SOFTWARE fixture, never a HAL measurement.
 * No sensor, camera nodes, motor or ioctl is opened by this process.
 */
#define _GNU_SOURCE
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>
static uint8_t stream[0x8500];
static unsigned calls,lookups;
static uint8_t *expected_pipeline,*pending;
__attribute__((visibility("default")))
void *mct_pipeline_get_stream(void *p,void *info){
 if(p!=expected_pipeline||!info)return NULL;
 ++lookups;return stream;
}
static uint32_t u32(void *p,unsigned o){uint32_t v;memcpy(&v,(uint8_t *)p+o,4);return v;}
static void w32(void *p,unsigned o,uint32_t v){memcpy((uint8_t *)p+o,&v,4);}
static int recording_sink(void *p,uint32_t identity,void *event){
 (void)identity;
 if(p!=expected_pipeline||u32(event,0)!=1||u32(event,12)!=6)return 0;
 uint8_t *parm=(void *)(uintptr_t)u32(event,20);
 if(!parm||u32(parm,0)!=49)return 0;
 uint8_t *data=(void *)(uintptr_t)u32(parm,4);
 if(data!=pending+0xb10fc)return 0;
 w32(data,0,4992);w32(data,4,3744);++calls;return 1;
}
int main(int argc,char **argv){
 if(argc!=3)return 64;
 void *h=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!h){puts(dlerror());return 65;}
 void *known=dlsym(h,"mct_pipeline_new");Dl_info info;
 if(!known||!dladdr(known,&info))return 66;
 int (*dispatch)(void *,void *)=(void *)((uintptr_t)info.dli_fbase+0x60a1);
 unsigned accepted=(unsigned)strtoul(argv[2],NULL,0);
 for(unsigned n=0;n<2;++n){
  unsigned alias=n?20:14;calls=lookups=0;
  uint8_t *p=calloc(1,0x1048),*wire=calloc(1,0x106f88);pending=calloc(1,0x106f88);
  if(!p||!wire||!pending)return 67;
  expected_pipeline=p;w32(p,0xc60,42);w32(p,0xc,1);
  w32(p,0xc38,(uintptr_t)wire);w32(p,0xe18,(uintptr_t)pending);w32(p,0xff8,(uintptr_t)recording_sink);
  w32(stream,0x24,6);w32(stream,0x28,0x2a0006);
  wire[49]=1;
  uint8_t message[128]={0};w32(message,0x58,4);w32(message,8,0x08000000u+alias);w32(message,0x10,42);
  int result=dispatch(message,p);
  int want=alias==accepted;
  if(want&&(!result||calls!=1||lookups<2||u32(wire,0xb10fc)!=4992||u32(wire,0xb1100)!=3744)){
   printf("FAIL accepted=%u result=%d calls=%u lookups=%u output=%ux%u\n",alias,result,calls,lookups,u32(wire,0xb10fc),u32(wire,0xb1100));return 68;
  }
  if(!want&&(result||calls||u32(wire,0xb10fc)||u32(wire,0xb1100)))return 69;
  printf("PASS_NATIVE_GET alias=%u accepted=%d calls=%u software_result=%ux%u hardware=false\n",alias,want,calls,u32(wire,0xb10fc),u32(wire,0xb1100));
  free(p);free(wire);free(pending);
 }
 dlclose(h);puts("PASS_QUERY_DISPATCH actual_native_dispatch_and_copyback=true hardware_access=false");return 0;
}
