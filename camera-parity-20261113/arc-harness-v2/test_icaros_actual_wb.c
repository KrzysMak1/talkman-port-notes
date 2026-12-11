/* Actual completed owner-AWB -> original kernel full-WB mapping -> original
 * Icaros typed writer. Unbound fields retain EXPLICIT original defaults;
 * this is NOT complete live3A/CCM/gamma/pixel/frame parity. No camera calls. */
#define PRIVATE_ICAROS_EMBEDDED
#include "test_icaros_math.c"
typedef uintptr_t(*actual_meta_f2)(uintptr_t,uintptr_t);
struct actual_wb_input {uint32_t profile,sequence,frame,bytes;uint8_t compact[113],padding[3];};
_Static_assert(sizeof(struct actual_wb_input)==132,"private completed WB packet");
int main(int argc,char **argv){
 if(argc!=7)return 64;alarm(30);
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV)||!load_image(argv[3]))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));
 protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 FILE *in=fopen(argv[4],"rb"),*out=fopen(argv[5],"wb"),*full=fopen(argv[6],"wb");if(!in||!out||!full)return 66;
 struct actual_wb_input q;unsigned count=0;
 while(fread(&q,sizeof(q),1,in)==1){
  if(q.profile>1||!q.sequence||!q.frame||q.bytes!=113||q.compact[112]>1||q.padding[0]||q.padding[1]||q.padding[2])return 67;
  uint8_t *results=private_guarded_calloc(1,0x1a80);if(!results)return 68;uintptr_t wb=(uintptr_t)(results+0x68);
  if(FN(f3,0x1009f40c)(wb,0,0))return 69; /* Explicit Icaros mono-WB defaults. */
  FN(f3,0x48efa4)((uintptr_t)results,(uintptr_t)q.compact,0);
  if(results[0x1970]!=q.compact[112]||results[0x19b8]!=q.compact[112]||results[0x1a68]!=q.compact[112])return 70;
  if(fwrite((void *)wb,1,0xae0,full)!=0xae0)return 71;
  uintptr_t stash=FN(f0,0x100bfca0)();if(!stash)return 72;
  if(FN(actual_meta_f2,0x101df5f0)(stash,wb))return 73;
  uint32_t tags=FN(f1,0x100c1210)(stash),size=FN(f1,0x100c11f8)(stash);if(tags!=60||size<32||size>65536)return 74;
  uint8_t *encoded=private_guarded_malloc(size);if(!encoded)return 75;
  if(FN(f5,0x100c1338)(stash,(uintptr_t)encoded,size,0,0))return 76;
  uint32_t header[4]={q.profile,q.sequence,q.frame,size};
  if(fwrite(header,1,sizeof(header),out)!=sizeof(header)||fwrite(encoded,1,size,out)!=size)return 77;
  printf("ACTUAL_WB_ORIGINAL_TYPED_METADATA profile=%u sequence=%u frame=%u actualSkip=%u tags=%u bytes=%u fnv=%08x unbound_fields=original-defaults full_frame_parity=false\n",q.profile,q.sequence,q.frame,q.compact[112],tags,size,fnv(encoded,size));
  FN(f1,0x100bfcb0)((uintptr_t)&stash);if(stash)return 78;
  private_guarded_free(encoded);private_guarded_free(results);count++;
 }
 if(count!=8||ferror(in)||fclose(in)||fclose(out)||fclose(full)||private_live_bytes)return 79;
 puts("PASS_ACTUAL_WB_TYPED_ORIGINAL_BRIDGE cases8 guarded_heap_released=true no_hardware_access=true full_calibration_claim=false");return 0;
}
