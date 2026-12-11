/* Isolated original Icaros DCC -> sharpening parameter math. No HAL/device I/O.
 * Owner NVM is deliberately not supplied here; this test proves ONLY the DCC
 * subset and explicit gain/scalar inputs. No full NR or optical parity claim. */
#define PRIVATE_ICAROS_EMBEDDED
#include "test_icaros_math.c"
int main(int argc,char **argv){
 if(argc!=5&&(argc!=6||strcmp(argv[5],"--bm3d")))return 64;alarm(45);
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 uint32_t key_args[3]={0xffffffffu,0x80000000u,0x7fffffffu};char key[64];
 if(private_dcc_key_format(key,sizeof(key),"%d,%d,%d",key_args)!=25||strcmp(key,"-1,-2147483648,2147483647"))return 66;
 FILE *input=fopen(argv[3],"rb"),*output=fopen(argv[4],"wb");if(!input||!output)return 67;
 if(fseek(input,0,SEEK_END))return 68;long size=ftell(input);if(size<=0||size>16*1024*1024||fseek(input,0,SEEK_SET))return 69;
 uint8_t *raw=malloc((size_t)size),*obj=calloc(1,0x70);if(!raw||!obj||fread(raw,1,(size_t)size,input)!=(size_t)size||fclose(input))return 70;
 FN(f1,0x100ce0b4)((uintptr_t)obj);
 uintptr_t status=FN(f4,0x100ce52c)((uintptr_t)obj,(uintptr_t)raw,(uintptr_t)size,0);if(status){fprintf(stderr,"ORIGINAL_DETAIL_INIT_FAILED %08x\n",(unsigned)status);return 71;}
 uint32_t gains[][2]={{256,256},{512,256},{1024,256},{2048,256},{4096,256},{2048,512},{2048,1024},{2048,2048}};
 uint32_t exposure_us[]={1000,15000,66666,1000000};unsigned cases=0;
 if(argc==5){for(unsigned s=0;s<4;s++)for(unsigned g=0;g<8;g++){
  uint8_t out[256];memset(out,0xa5,sizeof(out));status=FN(f5,0x100cebc4)((uintptr_t)obj,gains[g][0],gains[g][1],exposure_us[s],(uintptr_t)out);
  if(status)return 72;for(unsigned i=7;i<sizeof(out);i++)if(out[i]!=0xa5)return 73;
  if(fwrite(out,1,7,output)!=7)return 74;cases++;
 }
 }else{
  typedef uintptr_t(*detail_f9)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
  int temperatures[]={-10,20,50};
  for(unsigned flag=0;flag<2;flag++)for(unsigned temp=0;temp<3;temp++)for(unsigned complexity=0;complexity<2;complexity++)for(unsigned g=0;g<8;g++){
   uint8_t out[0x400];memset(out,0xa5,sizeof(out));FN(f1,0x10181db8)((uintptr_t)out);
   status=FN(detail_f9,0x100cf448)((uintptr_t)obj,exposure_us[g%4],gains[g][0],gains[g][1],g%2?384:256,flag,(uintptr_t)temperatures[temp],complexity,(uintptr_t)out);
   if(status){fprintf(stderr,"ORIGINAL_BM3D_STATUS %08x case%u\n",(unsigned)status,cases);return 79;}
   for(unsigned i=0x234;i<sizeof(out);i++)if(out[i]!=0xa5)return 80;
   if(fwrite(out,1,0x234,output)!=0x234)return 81;cases++;
  }
 }
 if(argc==5)for(unsigned g=0;g<8;g++){
  uint8_t out[256];memset(out,0xa5,sizeof(out));status=FN(f4,0x100cee5c)((uintptr_t)obj,gains[g][0],gains[g][1],(uintptr_t)out);
  if(status)return 76;for(unsigned i=1;i<sizeof(out);i++)if(out[i]!=0xa5)return 77;
  if(fwrite(out,1,1,output)!=1)return 78;
 }
 FN(f1,0x100ce120)((uintptr_t)obj);free(obj);free(raw);if(fclose(output))return 75;
 printf("PASS_ORIGINAL_ICAROS_DCC_DETAIL kind=%s cases=%u NVM_supplied=false hardware_access=false\n",argc==5?"sharpen+noise":"bm3d",cases);return 0;
}
