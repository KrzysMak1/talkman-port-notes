/* Original full typed WB writer/serialization. Explicit math fixtures only,
 * no sensor or live frame claim. Exact independent host bytes are required.
 */
#define PRIVATE_ICAROS_EMBEDDED
#include "test_icaros_math.c"
typedef uintptr_t(*meta_f2)(uintptr_t,uintptr_t);
int main(int argc,char **argv){
 if(argc!=4)return 64;alarm(30);
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));
 protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 FILE *out=fopen(argv[3],"wb");if(!out)return 66;
 for(unsigned separate=0;separate<2;separate++){
  uint8_t *source=private_guarded_calloc(1,0xae0);if(!source)return 67;
  if(FN(f3,0x1009f40c)((uintptr_t)source,separate,0))return 68;
  uint32_t values[]={383+separate*10,256,493-separate*10,(uint32_t)-12,0,7};memcpy(source+4,values,sizeof(values));
  uintptr_t stash=FN(f0,0x100bfca0)();if(!stash)return 69;
  if(FN(meta_f2,0x101df5f0)(stash,(uintptr_t)source))return 70;
  uint32_t count=FN(f1,0x100c1210)(stash),size=FN(f1,0x100c11f8)(stash);
  if(!count||count>256||size<32||size>65536)return 71;
  uint8_t *bytes=private_guarded_malloc(size);if(!bytes)return 72;
  if(FN(f5,0x100c1338)(stash,(uintptr_t)bytes,size,0,0))return 73;
  if(fwrite(&size,1,4,out)!=4||fwrite(bytes,1,size,out)!=size)return 74;
  printf("ORIGINAL_TYPED_WB_METADATA separate=%u tags=%u bytes=%u fnv=%08x actual_frame=false\n",separate,count,size,fnv(bytes,size));
  FN(f1,0x100bfcb0)((uintptr_t)&stash);if(stash)return 75;
  private_guarded_free(bytes);private_guarded_free(source);
 }
 if(fclose(out)||private_live_bytes)return 76;
 puts("PASS_ORIGINAL_TYPED_WB_METADATA_FIXTURES guarded_heap_released=true no_live_frame_claim=true");return 0;
}
