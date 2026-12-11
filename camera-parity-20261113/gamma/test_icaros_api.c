/* Original public API lifecycle with original MFT-observed initialization1/1.
 * Isolated process, guarded imports; no camera, device nodes or hardware hooks.
 * Calibration is read only. Successful init alone is NOT camera/pixel parity.
 */
#define PRIVATE_ICAROS_EMBEDDED
#include "test_icaros_math.c"
#include <signal.h>
typedef uintptr_t(*api_f2)(uintptr_t,uintptr_t);
static uint8_t *private_binary(const char *path,size_t *size){
 FILE *f=fopen(path,"rb");if(!f||fseek(f,0,SEEK_END))return NULL;long n=ftell(f);if(n<=0||n>16*1024*1024||fseek(f,0,SEEK_SET))return NULL;
 uint8_t *data=malloc((size_t)n);if(!data||fread(data,1,(size_t)n,f)!=(size_t)n||fclose(f))return NULL;*size=(size_t)n;return data;
}
int main(int argc,char **argv){
 int debug=argc>=6&&!strcmp(argv[argc-1],"--debug");int inputs=argc-debug;
 if(inputs<5||inputs>7)return 64;alarm(debug?180:30);setvbuf(stdout,NULL,_IONBF,0);
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 if(debug){puts("PRIVATE_DEBUG_READY; original PE mapped, no camera access");raise(SIGSTOP);}
 size_t dcc_size=0,nvm_size=0;uint8_t *dcc=private_binary(argv[3],&dcc_size),*nvm=private_binary(argv[4],&nvm_size);if(!dcc||!nvm)return 66;
 uintptr_t api=0,status=FN(f1,0x101e1630)((uintptr_t)&api);if(status||!api)return 67;printf("ORIGINAL_API_NEW_OK\n");
 status=FN(f3,0x101e1d60)(api,(uintptr_t)dcc,dcc_size);printf("ORIGINAL_API_DCC status=%08x bytes=%u\n",(unsigned)status,(unsigned)dcc_size);if(status)return 68;
 status=FN(f3,0x101e1f14)(api,(uintptr_t)nvm,nvm_size);printf("ORIGINAL_API_NVM_SET status=%08x bytes=%u (input semantics still require verification)\n",(unsigned)status,(unsigned)nvm_size);if(status)return 69;
 if(inputs>=6){
  size_t stats_size=0;uint8_t *stats=private_binary(argv[5],&stats_size);if(!stats||stats_size!=16)return 72;
  uint8_t params[16];FN(f1,0x100a38f4)((uintptr_t)params);memcpy(params+4,stats+4,12);free(stats);
  status=FN(api_f2,0x101e3188)(api,(uintptr_t)params);
  printf("ORIGINAL_API_STATS_SET status=%08x fields=%u/%u/%u/%u/%u/%u/%u/%u\n",(unsigned)status,params[4],params[5],params[6],params[7],*(uint16_t *)(params+8),*(uint16_t *)(params+10),*(uint16_t *)(params+12),*(uint16_t *)(params+14));
  if(status||memcmp((void *)(api+0xec),params+4,12))return 73;
 }
 if(inputs>=7){
  size_t isp_size=0;uint8_t *isp=private_binary(argv[6],&isp_size);if(!isp||isp_size!=40)return 74;
  uint8_t params[40];FN(f1,0x10044ca4)((uintptr_t)params);memcpy(params+4,isp+4,36);free(isp);
  status=FN(api_f2,0x101e3084)(api,(uintptr_t)params);
  printf("ORIGINAL_API_ISP_SET status=%08x original_dimensions=%u/%u\n",(unsigned)status,*(uint32_t *)(params+28),*(uint32_t *)(params+32));
  if(status||memcmp((void *)(api+0xc4),params+4,36))return 75;
 }
 /* MFT10024a5c..10024a6a passes exactly r1=1,r2=1 into API vtable+8.
  * The boolean's meaning is not guessed or called a GPU flag. */
 status=FN(f3,0x101e1b0c)(api,1,1);printf("ORIGINAL_API_INIT_MFT_1_1 status=%08x\n",(unsigned)status);
 uintptr_t deleted=FN(f1,0x101e1654)(api);printf("ORIGINAL_API_DELETE status=%08x\n",(unsigned)deleted);free(dcc);free(nvm);
 if(status||deleted)return 70;unsigned live_critical=0;
 for(unsigned i=0;i<win_used;i++)if(!win_objects[i].closed)return 71;
 for(unsigned i=0;i<128;i++)if(win_criticals[i].key)live_critical++;
 printf("PRIVATE_LIFECYCLE actual_handles=%u all_closed=true live_critical_sections=%u\n",win_used,live_critical);
 if(live_critical)return 76;
 puts("PASS_ORIGINAL_API_INIT_LIFECYCLE no_pixel_or_full_calibration_claim=true");return 0;
}
