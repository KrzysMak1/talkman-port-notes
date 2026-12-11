/* Execute the actual original autofocus, private fixture process only.
 * No camera/actuator open, ioctl, firmware upload or production installation.
 */
#define main calibration_worker_main
#include "../camera-lsc-20261105/native_lsc_worker.c"
#undef main
typedef uintptr_t (*af_f2)(uintptr_t,uintptr_t);
int main(int argc,char **argv){
 if(argc!=2&&argc!=3)return 2;
 int full=argc==3&&!strcmp(argv[2],"full");
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin","/vendor/etc/camera/windows-rear.dcc","/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 void *nvm=read_file("/data/vendor/camera/windows-owner-parsed-nvm.bin",1932);if(!nvm||fnv(nvm,1932)!=OWNER_NVM_FNV)return 4;
 uintptr_t color=0;
 /* The real factory converter needs AFblock21 as well asIQ6. */
 uintptr_t wrapper=FN(f0,0x456c88)(),parser=*(uint32_t *)(wrapper+4);void *dcc=read_file("/vendor/etc/camera/windows-rear.dcc",DCC_SIZE);
 if(!dcc||fnv(dcc,DCC_SIZE)!=DCC_FNV||FN(f4,0x49b348)(parser,(uintptr_t)dcc,DCC_SIZE,0))return 5;
 color=FN(f5,0x482848)(get_block(parser,6),get_block(parser,0x21),(uintptr_t)nvm,0,0);if(!color)return 6;
 const uint16_t *cal=(const uint16_t *)(color+0x1f8+74);
 if(cal[0]!=621||cal[1]!=901||cal[2]!=1190||cal[3]!=1300||cal[4]!=1481)return 7;
 uint32_t lens[4]={0x5e8a98,(uint32_t)cal[0]|(uint32_t)cal[1]<<16,(uint32_t)cal[2]|(uint32_t)cal[4]<<16,0};
 uintptr_t af=(uintptr_t)calloc(1,0xdc);if(FN(f3,0x48b200)(af,color+0x1f8,(uintptr_t)lens)!=af||FN(f1,0x48b310)(af))return 8;
 uintptr_t controller=*(uint32_t *)(af+4),settings=(uintptr_t)calloc(1,0x3ac);FN(f1,0x48c71c)(settings);
 uintptr_t stats=FN(f0,0x490ab4)(),aec=FN(f3,0x488524)(color+4,0,0);if(!stats||!aec)return 9;
 uint64_t fv[4][252];uint32_t sums[4][252],slots[4]={0,2,3,4};
 *(uint8_t *)(stats+0x2e4)=1;*(uint32_t *)(stats+0x29c)=1024;*(uint8_t *)(stats+0x2a0)=252;
 for(unsigned c=0;c<4;++c){*(uintptr_t *)(stats+0x2a4+slots[c]*8)=(uintptr_t)sums[c];*(uintptr_t *)(stats+0x2a8+slots[c]*8)=(uintptr_t)fv[c];*(uint8_t *)(stats+0x314+slots[c])=1;}
 uint32_t control[2]={1,0},ae[5]={300,0,0,0,0};uint32_t current=901;
 FILE *out=fopen(argv[1],"wb");if(!out)return 10;
 for(unsigned i=0;i<60;++i){
  uint32_t next=*(uint32_t *)(controller+0x34);if(next>=621&&next<=1481)current=next;
  int64_t distance=(int32_t)current-1100;int64_t contrast=1000000-distance*distance*4;if(contrast<1000)contrast=1000;
  *(uint32_t *)(stats+0x2dc)=current;*(uint8_t *)(stats+0x2e0)=0;
  uintptr_t private_stats=*(uintptr_t *)(af+8),sum_array=*(uintptr_t *)(private_stats+4);
  uint32_t regions=*(uint32_t *)(sum_array+4);
  if(full){if(!regions||regions>252)return 13;*(uint8_t *)(stats+0x2a0)=(uint8_t)regions;}
  for(unsigned c=0;c<4;++c)for(unsigned n=0;n<252;++n){fv[c][n]=(uint64_t)contrast;sums[c][n]=128*1024;}
  uintptr_t input=FN(f1,0x4943e8)(stats),config=FN(f1,0x48d610)(settings);
  FN(lsc_f8,0x48b500)(af,1,input,0,config,(uintptr_t)ae,(uintptr_t)control,aec+0x194);
  if(full)FN(af_f2,0x48b9d8)(af,config);
  uint32_t normalized=**(uint32_t **)(*(uintptr_t *)(*(uintptr_t *)(af+8)+8)+0x38);
  uint32_t row[16]={i,current,(uint32_t)contrast,normalized};memcpy(row+4,(const void *)(af+0x7c),32);memcpy(row+12,(const void *)(controller+0x30),16);
  if(fwrite(row,sizeof(row),1,out)!=1)return 11;
  if(full){uint32_t tail[8];memcpy(tail,(const void *)(af+0x9c),24);tail[6]=regions;tail[7]=*(uint32_t *)(sum_array+4);if(fwrite(tail,sizeof(tail),1,out)!=1)return 11;}
  printf("ORIGINAL_AF frame=%u current=%u status=%u action=%u target=%u normalizedFV=%u\n",i,current,row[4],row[5],row[6],normalized);
 }
 return fclose(out)?12:0;
}
