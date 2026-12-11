/* Original native Gamma44 RAM-only initialization and packer test. */
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>
#include <pthread.h>
int main(int argc,char **argv){
 if(argc!=3&&argc!=4)return 64;void *h=dlopen(argc==4?argv[3]:"/vendor/lib/libmmcamera_isp_gamma44.so",RTLD_NOW|RTLD_LOCAL);if(!h){puts(dlerror());return 65;}
 int(*init)(void *,void *)=dlsym(h,"gamma44_init");void(*destroy)(void *,void *)=dlsym(h,"gamma44_destroy");
 void *store=dlsym(h,"gamma44_store_single_HW_write");if(!store||!init||!destroy)return 66;
 uint8_t *ctx=calloc(1,0x3140);if(!ctx||pthread_mutex_init((void *)(ctx+0x10),NULL))return 67;
 if(!init((void *)1,ctx))return 68;uint8_t *private=*(void **)(ctx+0x312c);if(!private)return 69;
 printf("NATIVE_GAMMA_DEFAULTS table=%u contrast=%u effect=%u bestshot=%u hdr=%u tone=%u\n",*(uint32_t *)(private+0x3e80),*(uint32_t *)(private+0x3e94),*(uint32_t *)(private+0x3ea0),*(uint32_t *)(private+0x3ea8),*(uint16_t *)(private+0x3ec8),*(uint32_t *)(ctx+0x3114));
 void(*pack)(void *,const uint16_t *)=(void *)((uintptr_t)store-0x5bc);
 FILE *in=fopen(argv[1],"rb"),*out=fopen(argv[2],"wb");if(!in||!out)return 70;
 uint16_t rgb[768];uint8_t packed[0xc04];unsigned cases=0;
 while(fread(rgb,1,sizeof(rgb),in)==sizeof(rgb)){
  memset(packed,0,sizeof(packed));pack(packed,rgb);if(fwrite(packed+4,1,0xc00,out)!=0xc00)return 71;cases++;
 }
 if(ferror(in)||fclose(in)||fclose(out))return 72;destroy((void *)1,ctx);pthread_mutex_destroy((void *)(ctx+0x10));free(ctx);dlclose(h);
 printf("PASS_ORIGINAL_NATIVE_GAMMA_PACK cases=%u no_hardware_queues=true\n",cases);return 0;
}
