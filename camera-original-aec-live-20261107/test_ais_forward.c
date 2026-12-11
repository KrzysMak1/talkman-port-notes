#define _GNU_SOURCE
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>
int main(int argc,char **argv){
 if(argc!=3)return 2;void *core=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!core){puts(dlerror());return 3;}
 void *process=dlsym(core,"aec_process");Dl_info info={0};if(!process||!dladdr(process,&info))return 4;
 uintptr_t got=(uintptr_t)info.dli_fbase+strtoul(argv[2],NULL,0);int(*proxy)(void *)=*(void **)got;Dl_info pi={0};
 if(!proxy||!dladdr((void *)proxy,&pi)||!pi.dli_fname||!strstr(pi.dli_fname,"libtalkman_windows_af.so"))return 5;
 void *h=dlopen("/vendor/lib/libAisAdapter.so",RTLD_NOW|RTLD_LOCAL);int(*original)(void *)=h?dlsym(h,"ais_adapter_cmd"):NULL;if(!original||proxy==original)return 6;
 if(proxy(NULL)!=original(NULL))return 7;
 for(unsigned i=0;i<8;++i){uint32_t a[8]={0,0x70000000u+i,0,0,0,0,0x55555555,0xaaaaaaaa},b[8];memcpy(b,a,sizeof(a));int x=original(a),y=proxy(b);if(x!=y||memcmp(a,b,sizeof(a)))return 8;}
 printf("PASS_AIS_FORWARD actual_pinned_qcore_GOT_interposed=true passthrough_cases=9 packet_return_unchanged=true no_valid_AIS_commands_or_hardware_access=true\n");return 0;
}
