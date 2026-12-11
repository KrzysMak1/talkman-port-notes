/* Actual vendor/MCT init/deinit, isolated process. No sensor or HAL access. */
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
int main(int argc,char **argv){
 if(argc!=2)return 2;void *h=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!h){fprintf(stderr,"load: %s\n",dlerror());return 3;}
 void *(*create)(const char *)=dlsym(h,"mct_port_create");void(*destroy)(void *)=dlsym(h,"mct_port_destroy");
 int(*init)(void *,void *)=dlsym(h,"awb_port_init");void(*done)(void *)=dlsym(h,"awb_port_deinit");
 if(!create||!destroy||!init||!done)return 4;Dl_info module={0};if(!dladdr((void *)init,&module))return 5;
 for(unsigned i=0;i<12;++i){
  void *p=create("awb_sink");if(!p)return 6;uint32_t identity=0x10000u;
  if(!init(p,&identity))return 7;uintptr_t event=*(uintptr_t *)((uint8_t *)p+0x40);Dl_info info={0};
  if(!dladdr((void *)event,&info)||!info.dli_fname||!strstr(info.dli_fname,"libtalkman_windows_awb.so"))return 8;
  done(p);if(*(uintptr_t *)((uint8_t *)p+0x40)!=(uintptr_t)module.dli_fbase+0x14509u)return 9;destroy(p);
 }
 printf("PASS_NATIVE_AWB_HOOK init_deinit_cycles=12 original_addresses_unchanged=true event_restored=true hardware_access=false\n");return 0;
}
