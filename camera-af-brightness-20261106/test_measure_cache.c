/* SOFTWARE FIXTURES ONLY. No Android HAL, sensor or hardware access. */
#include <assert.h>
#include <stdio.h>
#include "af_measure_cache.h"
static struct af_measure_cache cache;
static uint32_t parsed[0x10008/4];
int main(void){
 unsigned checks=0;
 #define CHECK(x) do{assert(x);++checks;}while(0)
 af_measure_clear(&cache,0x1000f);float wb[3]={2,1,4};
 for(unsigned c=0;c<4;++c)for(unsigned i=0;i<256;++i)parsed[c*4096+i]=(c+1)*(i+1);
 parsed[0x10000/4]=256;
 CHECK(!af_measure_find(&cache,5,1000));
 CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),1000));
 CHECK(af_measure_wb(&cache,0x20003,wb,1000));
 CHECK(!af_measure_wb(&cache,0x10003,wb,1000));CHECK(cache.red==128&&cache.blue==64);
 CHECK(af_measure_hist(&cache,0x20003,5,parsed,sizeof(parsed),1200));
 CHECK(af_measure_hist(&cache,0x10003,0,parsed,sizeof(parsed),1200));
 CHECK(af_measure_hist(&cache,0x10003,5,NULL,sizeof(parsed),1200));
 CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed)-4,1200));
 CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),999));
 CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),501001));
 parsed[0x10000/4]=255;CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),1200));parsed[0x10000/4]=256;
 uint32_t first=parsed[0];parsed[0]=0xffffff;CHECK(af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),1200));parsed[0]=first;
 CHECK(!af_measure_hist(&cache,0x10003,5,parsed,sizeof(parsed),1200));
 const struct af_measure_frame *f=af_measure_find(&cache,5,1400);CHECK(f&&f->frame==5&&f->identity==0x10003);
 for(unsigned c=0;c<4;++c)for(unsigned i=0;i<256;++i)CHECK(f->histogram.bins[c][i]==parsed[c*4096+i]);
 parsed[0]=42;CHECK(f->histogram.bins[0][0]==first);
 CHECK(!af_measure_find(&cache,4,1400));CHECK(!af_measure_find(&cache,6,1400));
 CHECK(!af_measure_find(&cache,5,1199));CHECK(!af_measure_find(&cache,5,201201));
 wb[0]=NAN;CHECK(af_measure_wb(&cache,0x10003,wb,1500));CHECK(cache.red==128);
 wb[0]=0;CHECK(af_measure_wb(&cache,0x10003,wb,1500));
 wb[0]=.0625;CHECK(af_measure_wb(&cache,0x10003,wb,1500));
 wb[0]=1;wb[2]=1;CHECK(!af_measure_wb(&cache,0x10003,wb,1500));CHECK(f->histogram.response_red==128&&f->histogram.response_blue==64);
 for(unsigned k=6;k<15;++k)CHECK(!af_measure_hist(&cache,0x10003,k,parsed,sizeof(parsed),1600+k));
 CHECK(!af_measure_find(&cache,5,1800));CHECK(af_measure_find(&cache,14,1800));
 af_measure_clear(&cache,0x2000f);CHECK(!af_measure_find(&cache,14,1800));CHECK(!cache.wb_received);
 CHECK(af_measure_hist(&cache,0x10003,15,parsed,sizeof(parsed),1900));
 printf("PASS_MEASURE_CACHE checks=%u hardware_access=false\n",checks);return 0;
}
