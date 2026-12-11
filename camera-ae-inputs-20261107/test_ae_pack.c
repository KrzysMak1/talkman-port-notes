/* SOFTWARE fixture only: actual production field mapper, no HAL or hardware. */
#include <stdio.h>
#include "original_af_ae.h"
struct input {uint32_t settled;float seconds,gain;uint32_t analog,digital,requested,lines,version;uint64_t time,now,gain_time;};
_Static_assert(sizeof(struct input)==56,"fixture input ABI");
struct output {uint32_t status,mask;struct original_af_ae ae;};
_Static_assert(sizeof(struct output)==28,"fixture output ABI");
int main(int argc,char **argv){
 if(argc!=3)return 2;
 FILE *in=fopen(argv[1],"rb"),*out=fopen(argv[2],"wb");if(!in||!out)return 3;
 struct input i;unsigned n=0;
 while(fread(&i,sizeof(i),1,in)==1){
  struct af_native_aec sample={0};struct output o={0};
  o.status=af_native_aec_update(&sample,i.settled,i.seconds,i.gain,i.time);
  struct talkman_gain_snapshot gain={.version=i.version,.requested_q8=i.requested,.analog_q8=i.analog,.digital_q8=i.digital,.lines=i.lines,.monotonic_us=i.gain_time};
  o.mask=af_native_aec_pack(&sample,i.now,&gain,&o.ae);
  if(fwrite(&o,sizeof(o),1,out)!=1)return 4;++n;
 }
 if(ferror(in)||fclose(in)||fclose(out))return 5;
 printf("PASS_AF_AE_PACK records=%u hardware_access=false\n",n);return 0;
}
