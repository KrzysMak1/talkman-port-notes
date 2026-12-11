/* Isolated dynamic-loader/callback ABI tests. Never initialize hardware. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>
static int helper(void *p){Dl_info i={0};return p&&dladdr(p,&i)&&i.dli_fname&&strstr(i.dli_fname,"libtalkman_windows_af.so");}
int main(int argc,char **argv){
 if(argc!=2)return 2;void *core=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!core){puts(dlerror());return 3;}
 uintptr_t(*orig)(void *)=dlsym(core,"stock_aec_LNLaSpx"),(*wrap)(void *)=dlsym(core,"aec_load_function");
 if(!orig||!wrap||orig==wrap||!helper((void *)wrap))return 4;
 uint32_t a[8],b[8];memset(a,0xa5,sizeof(a));memset(b,0xa5,sizeof(b));uintptr_t ar=orig(a),br=wrap(b);
 if(ar-(uintptr_t)a!=br-(uintptr_t)b||ar-(uintptr_t)a!=16)return 5;
 if(a[0]!=b[0]||a[1]!=b[1]||a[3]!=b[3]||a[4]!=b[4]||a[7]!=b[7])return 6;
 if(!helper((void *)b[2])||!helper((void *)b[5])||!helper((void *)b[6])||a[2]==b[2]||a[5]==b[5]||a[6]==b[6])return 7;
 int(*native)(void *,void *,void *)=(void *)a[2],(*proxy)(void *,void *,void *)=(void *)b[2];
 for(unsigned n=0;n<9;++n){uint32_t p[32]={n},oa[2048],ob[2048];memset(oa,0xa5,sizeof(oa));memcpy(ob,oa,sizeof(ob));
  void *param=n%3?p:NULL,*ctx=param?NULL:(n%2?(void *)1:NULL);
  int x=native(param,oa,ctx),y=proxy(param,ob,ctx);if(x!=y||memcmp(oa,ob,sizeof(oa)))return 8;
 }
 printf("PASS_NATIVE_AEC_LOADER real_dlsym_dependency_routing=true original_table_verified=true original_return_unchanged=true callback_passthrough_cases=9 no_init_or_hardware_access=true\n");return 0;
}
