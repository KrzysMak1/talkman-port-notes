/* Exact original ARM autofocus over recorded real BF inputs. No motor output.
 * Histogram analysis, AE and motion below deliberately remain constructor
 * defaults: this is an input/ABI replay, not an optical autofocus test.
 */
#define main calibration_worker_main
#include "../camera-lsc-20261105/native_lsc_worker.c"
#undef main
#include "original_af_engine.h"
int main(int argc,char **argv){
 if(argc!=3)return 2;
 if(initialize_math("/vendor/etc/camera/windows-iq-mapped.bin","/vendor/etc/camera/windows-rear.dcc","/data/vendor/camera/windows-owner-parsed-nvm.bin"))return 3;
 struct original_af_engine e={0};int status=original_af_construct(&e);if(status)return 10+status;
 FILE *in=fopen(argv[1],"rb"),*out=fopen(argv[2],"wb");if(!in||!out)return 4;
 struct {uint32_t frame,index,physical,pixels;struct talkman_bf_frame bf;} record;
 unsigned frames=0;
 while(fread(&record,sizeof(record),1,in)==1){
  if(record.index>999||record.physical!=621+860*(999-record.index)/1000)return 5;
  if(original_af_bind_bf(&e,&record.bf,record.pixels,record.physical,0))return 6;
  uint32_t row[8+504]={record.frame,record.physical};
  if(original_af_normalized(&e,row+8,row+8+252))return 7;
  uint32_t ae[5]={300,0,0,0,0},control[2]={record.frame>=31?1u:0u,0};
  uintptr_t input=FN(f1,0x4943e8)(e.statistics),settings=FN(f1,0x48d610)(e.settings);
  FN(lsc_f8,0x48b500)(e.adapter,1,input,0,settings,(uintptr_t)ae,(uintptr_t)control,e.aec+0x194);
  memcpy(row+2,(const void *)(e.adapter+0x7c),24);
  if(fwrite(row,sizeof(row),1,out)!=1)return 8;
  ++frames;
 }
 if(ferror(in)||!feof(in))return 9;
 printf("ORIGINAL_AF_REAL_INPUT_REPLAY frames=%u output=disabled unchanged_camera=true\n",frames);
 return fclose(out)||fclose(in)?20:0;
}
