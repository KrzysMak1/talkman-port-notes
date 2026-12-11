/* Private original Icaros+CRT pure math only. No device nodes or HAL APIs. */
#define main saved_lsc_worker_main
#include "native_lsc_worker.c"
#undef main
struct pe_import {uintptr_t slot;const char *module,*name;};
struct pe_export {const char *name;uintptr_t address;};
#include "icaros_math_images.h"
#include "win32_posix_private.h"
#include "win32_stack_private.h"
#include "dcc_key_format_private.h"
#include "private_crt_memory.h"
#include "private_vcomp.h"
#ifdef PRIVATE_D3D11
#include "private_d3d11.h"
#endif
static uintptr_t forbidden_import(void) {fprintf(stderr,"UNBOUND_WINDOWS_OS caller=%p private math process stopped safely\n",__builtin_return_address(0));_Exit(80);return 0;}
static int map_extra(const char *path,uintptr_t base,size_t size,uint32_t expected) {
 void *raw=read_file(path,size);if(!raw||fnv(raw,size)!=expected){free(raw);return 1;}
 void *p=mmap((void *)base,(size+4095)&~4095u,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS|0x100000,-1,0);
 if(p==MAP_FAILED){free(raw);return 2;}if((uintptr_t)p!=base){munmap(p,(size+4095)&~4095u);free(raw);return 3;}
 memcpy(p,raw,size);free(raw);if(base==ICAROS_BASE&&win_bind_icaros_stack(p,size))return 4;return 0;
}
static void protect_extra(uintptr_t base,size_t size,const struct section *sections,size_t count) {
 if(mprotect((void *)base,(size+4095)&~4095u,PROT_READ))abort();
 for(size_t i=0;i<count;i++){
  const struct section *s=sections+i;int prot=PROT_READ;
  if(s->flags&0x80000000u)prot|=PROT_WRITE;if(s->flags&0x20000000u)prot|=PROT_EXEC;
  if((prot&PROT_WRITE)&&(prot&PROT_EXEC))abort();
  if(mprotect((void *)(base+s->rva),(s->size+4095)&~4095u,prot))abort();
 }
 __builtin___clear_cache((char *)base,(char *)(base+size));
}
static uintptr_t resolve_extra(const struct pe_import *p) {
 const char *name=p->name;
 if(!strcasecmp(p->module,"msvcr120.dll")){
  const char *maths[]={"pow","powf","exp","expf","log","logf","log10","sin","sinf","cos","cosf","atan2f","ceil","ceilf","floor","floorf","tanh","modff","_isnan","strcpy_s","strncpy_s","strcat_s","strstr","_itoa_s"};
  for(unsigned k=0;k<sizeof(maths)/sizeof(maths[0]);k++)if(!strcmp(name,maths[k]))
   for(unsigned i=0;i<sizeof(crt_exports)/sizeof(crt_exports[0]);i++)if(!strcmp(name,crt_exports[i].name))return crt_exports[i].address;
  if(!strcmp(name,"memset"))return(uintptr_t)private_checked_memset;if(!strcmp(name,"memcpy"))return(uintptr_t)private_checked_memcpy;
  if(!strcmp(name,"memmove"))return(uintptr_t)private_checked_memmove;if(!strcmp(name,"memcmp"))return(uintptr_t)memcmp;
  if(!strcmp(name,"strlen"))return(uintptr_t)strlen;if(!strcmp(name,"strnlen"))return(uintptr_t)strnlen;
  if(!strcmp(name,"strcmp"))return(uintptr_t)strcmp;if(!strcmp(name,"strncmp"))return(uintptr_t)strncmp;
  if(!strcmp(name,"malloc")||!strcmp(name,"_malloc_crt")||!strcmp(name,"??2@YAPAXI@Z"))return(uintptr_t)private_guarded_malloc;
  if(!strcmp(name,"_calloc_crt"))return(uintptr_t)private_guarded_calloc;
  if(!strcmp(name,"free")||!strcmp(name,"??3@YAXPAX@Z"))return(uintptr_t)private_guarded_free;
  if(!strcmp(name,"_aligned_malloc"))return(uintptr_t)private_aligned_malloc;if(!strcmp(name,"_aligned_free"))return(uintptr_t)private_guarded_free;
  if(!strcmp(name,"vsprintf_s"))return(uintptr_t)private_arc_key_format;
  if(!strcmp(name,"sprintf_s"))return(uintptr_t)private_error_name_format;
  if(!strcmp(name,"_snprintf_s"))return(uintptr_t)private_dng_time_format;
 }
#ifdef PRIVATE_D3D11
 if(!strcasecmp(p->module,"d3d11.dll")&&!strcmp(name,"D3D11CreateDevice"))return(uintptr_t)PRIVATE_D3D11_CREATE;
#endif
 uintptr_t vcomp=private_vcomp_resolve(p->module,name);if(vcomp)return vcomp;
 uintptr_t sync=win_resolve_sync(name);if(sync)return sync;
 return(uintptr_t)forbidden_import;
}
#ifndef PRIVATE_ICAROS_EMBEDDED
int main(int argc,char **argv) {
 if(argc!=4&&argc!=5)return 64;
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));
 protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 if(argc==5){
  alarm(15);setvbuf(stdout,NULL,_IONBF,0);
  for(unsigned i=0;i<12;i++){
   uintptr_t api=0;uintptr_t status=FN(f1,0x101e1630)((uintptr_t)&api);
   if(status||!api){fprintf(stderr,"FACTORY_FAILED iteration=%u status=%08x\n",i,(unsigned)status);return 79;}
   if(FN(f1,0x101e1654)(api))return 78;
  }
  for(unsigned i=0;i<win_used;i++)if(!win_objects[i].closed)return 77;
  for(unsigned i=0;i<128;i++)if(win_criticals[i].key)return 76;
  printf("PASS_ORIGINAL_ICAROS_FACTORY_LIFECYCLE iterations12 handles%u all_closed=true critical_sections_released=true\n",win_used);return 0;
 }
 FILE *out=fopen(argv[3],"wb");if(!out)return 66;
 uint16_t curve[256];for(unsigned gamma=20;gamma<=200;gamma+=10){
  FN(f3,0x1009f370)((uintptr_t)curve,0,gamma);if(fwrite(curve,1,sizeof(curve),out)!=sizeof(curve))return 67;
 }
 for(unsigned separate=0;separate<2;separate++){
  uint8_t result[0xae0]={0};if(FN(f3,0x1009f40c)((uintptr_t)result,separate,0))return 68;
  for(unsigned c=0;c<3;c++)if(fwrite(result + 0x1e + c*512,1,512,out)!=512)return 69;
 }
 if(fclose(out))return 70;puts("PASS_ORIGINAL_ICAROS_CRT_NATIVE gamma19+TAWB2; hardware_access=false");return 0;
}
#endif
