/* Real ISP40 init/config/quantizer functions on private objects, no camera I/O. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <pthread.h>
#include <dlfcn.h>
#include "lsc_client.h"
#include "clark_sensor_abi.h"
typedef int (*init_fn)(void *);
typedef int (*config_fn)(void *,const void *);
static int program_tuple(unsigned front,unsigned gain,uint64_t *components){
 void *h=dlopen(front?"/vendor/lib/libmmcamera_ducati.so":"/vendor/lib/libmmcamera_mot_imx230_longexp.so",RTLD_NOW|RTLD_LOCAL);
 struct ducati_sensor_lib *(*open)(void)=h?dlsym(h,"sensor_open_lib"):NULL;if(!open)return -1;
 struct ducati_sensor_lib *s=open();struct ducati_exposure exposure;struct ducati_reg writes[700];struct ducati_setting setting={.regs=writes};
 if(s->exposure.calculate(gain/256.f,1000,&exposure)||s->exposure.fill(exposure.register_gain,exposure.sensor_digital_gain,1000,4150,0,0,&setting))return -1;
 uint64_t (*get)(void)=dlsym(h,front?"talkman_ducati_components_q8":"talkman_sensor_components_q8");if(!get)return -1;*components=get();if(!*components)return -1;
 return 0;
}
int main(int argc,char **argv){
 if(argc!=5)return 2;unsigned front=atoi(argv[2]),gain=atoi(argv[3]),option=atoi(argv[4]),enabled=option==1;
 void *original=dlopen("/data/local/tmp/talkman-stock-lsc-nov05/original-linear.so",RTLD_NOW|RTLD_LOCAL);
 void *candidate=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!original||!candidate){fprintf(stderr,"%s\n",dlerror());return 3;}
 init_fn initialize=dlsym(original,"linearization40_init"),candidate_init=dlsym(candidate,"linearization40_init");Dl_info info,other;
 if(!initialize||!candidate_init||!dladdr((void *)initialize,&info)||!dladdr((void *)candidate_init,&other))return 4;
 config_fn expected=(config_fn)((uintptr_t)info.dli_fbase+0x1dd5);
 int patched=strstr(argv[1],"candidate")!=NULL;
 config_fn actual=(config_fn)((uintptr_t)other.dli_fbase+(patched?0x2dd5:0x1dd5));
 void *a=calloc(1,0x4000),*b=calloc(1,0x4000);if(!a||!b||!initialize(a)||!candidate_init(b))return 5;
 pthread_mutex_init((pthread_mutex_t *)((uint8_t *)a+0x10),NULL);pthread_mutex_init((pthread_mutex_t *)((uint8_t *)b+0x10),NULL);
 uint8_t *state=*(uint8_t **)((uint8_t *)a+0x312c),*state2=*(uint8_t **)((uint8_t *)b+0x312c);
 uint64_t components;if(program_tuple(front,gain,&components))return 6;
 if(patched){void *helper=dlopen("libtalkman_windows_lsc.so",RTLD_NOW|RTLD_LOCAL);void (*reg)(void *,const void *)=helper?dlsym(helper,"talkman_linear_register"):NULL;
  void *ch=dlopen(front?"/vendor/lib/libchromatix_ov5693_snapshot.so":"/vendor/lib/libchromatix_mot_imx230_snapshot.so",RTLD_NOW|RTLD_LOCAL);void *(*load)(void)=ch?dlsym(ch,"load_chromatix"):NULL;if(!reg||!load)return 7;
  if(option==4){void *held[16];void (*destroy)(void *)=dlsym(candidate,"linearization40_destroy");for(unsigned i=0;i<16;++i){held[i]=calloc(1,0x4000);if(!held[i]||!candidate_init(held[i]))return 12;reg(held[i],load());destroy(held[i]);}for(unsigned i=0;i<16;++i)free(held[i]);enabled=1;}
  reg(b,load());}
 if(option==2)*(uint32_t *)((uint8_t *)b+0x3128)=1;
 struct linear_request q={LINEAR_MAGIC,0,(uint32_t)(components>>32),(uint32_t)components,0};struct linear_reply windows;
 if(talkman_linear_query(front,&q,&windows))return 8;
 /* Native input fixture remains unchanged; the override must be complete. */
 struct linear_curve native[4]={0};
 for(unsigned c=0;c<4;++c){for(unsigned i=0;i<8;++i)native[c].knees[i]=(uint16_t)(128+i*500);for(unsigned i=0;i<9;++i)native[c].base[i]=(uint16_t)(i*500);}
 struct linear_curve untouched[4];memcpy(untouched,native,sizeof(native));
 if(!expected(state,enabled?windows.curves:native)||!actual(state2,native)||memcmp(untouched,native,sizeof(native)))return 9;
 /* Different loaded ELF bases produce different extension-function pointers;
  * compare every actual command word, knee, integer table and applied slope.
  */
 if(memcmp(state+8,state2+8,0x210)){fprintf(stderr,"Original ISP command/table mismatch\n");return 10;}
 if(enabled){
  for(unsigned i=0;i<9;++i)for(unsigned c=0;c<4;++c){uint32_t word=*(uint32_t *)(state2+8+(i*4+c)*4);unsigned slope=(unsigned)(windows.curves[c].delta[i]*512.f+.5f);uint32_t value=windows.curves[c].base[i]|((slope&0x3ffff)<<12);if(word!=value){fprintf(stderr,"Independent Windows Q9 mismatch c=%u i=%u actual=%x expected=%x\n",c,i,word,value);return 11;}}
 }
 printf("PASS_REAL_ISP40_LINEAR sensor=%u gainQ8=%u enabled=%u: all36hardwareLUTwords and 16knee-registerwords match original Windows curves, native source immutable\n",front,gain,enabled);
 void (*destroy)(void *)=dlsym(original,"linearization40_destroy"),(*destroy2)(void *)=dlsym(candidate,"linearization40_destroy");destroy(a);destroy2(b);
 pthread_mutex_destroy((pthread_mutex_t *)((uint8_t *)a+0x10));pthread_mutex_destroy((pthread_mutex_t *)((uint8_t *)b+0x10));free(a);free(b);return 0;
}
