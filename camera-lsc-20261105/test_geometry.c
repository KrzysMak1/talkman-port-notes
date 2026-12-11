/* Inspect actual sensor descriptors in an isolated process; never opens camera. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>
#include "clark_sensor_abi.h"
static int get16(const struct ducati_setting *s,unsigned a) {
 int hi=-1,lo=-1;for(unsigned i=0;i<s->size;++i){
  if(s->regs[i].address==a)hi=s->regs[i].value;
  if(s->regs[i].address==a+1)lo=s->regs[i].value;}
 return hi<0||lo<0?-1:hi*256+lo;
}
static int geometry_register(unsigned a) {
 return (a>=0x0344&&a<=0x034f)||(a>=0x040c&&a<=0x040f)||
        (a>=0x3a23&&a<=0x3a26)||(a>=0x3a2f&&a<=0x3a36);
}
int main(int argc,char **argv) {
 if(argc!=2&&argc!=3)return 2;
 int full_raw=argc==3&&atoi(argv[2]);
 void *original=dlopen("/vendor/lib/libmmcamera_mot_imx230_clark.so",RTLD_NOW|RTLD_LOCAL);
 void *candidate=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);
 if(!original||!candidate){fprintf(stderr,"%s\n",dlerror());return 3;}
 struct ducati_sensor_lib *(*open)(void)=dlsym(original,"sensor_open_lib");
 int (*apply)(struct ducati_sensor_lib *)=dlsym(candidate,"talkman_apply_windows_geometry");
 if(!open||!apply)return 4;
 struct ducati_sensor_lib *lib=open(),before=*lib;
 struct ducati_reg saved[7][256];
 for(unsigned i=0;i<7;++i){
  if(before.resolutions.setting[i].size>256)return 5;
  memcpy(saved[i],before.resolutions.setting[i].regs,before.resolutions.setting[i].size*8);
 }
 if(apply(lib))return 6;
 for(unsigned i=0;i<7;++i){
  const struct ducati_setting *old=&before.resolutions.setting[i],*now=&lib->resolutions.setting[i];
  if(memcmp(old->regs,saved[i],old->size*8))return 7;
  for(unsigned j=0;j<old->size;++j)if(!geometry_register(old->regs[j].address)){
   int found=0;for(unsigned k=0;k<now->size;++k)
    if(!memcmp(&old->regs[j],&now->regs[k],8)){found=1;break;}
   if(!found){fprintf(stderr,"Non-geometry register changed mode=%u addr=%x\n",i,old->regs[j].address);return 8;}
  }
  struct ducati_mode_info a=before.modes.mode[i],b=lib->modes.mode[i];
  a.width=b.width;a.height=b.height;a.x_offset=b.x_offset;a.y_offset=b.y_offset;if(memcmp(&a,&b,sizeof(a)))return 9;
  if(i<2){
   int full=full_raw&&i==0;
   if(get16(now,0x0344)!=(full?0:176)||get16(now,0x0348)!=(full?5343:5167)||get16(now,0x034c)!=(full?5344:4992)||
      get16(now,0x0346)!=136||get16(now,0x034a)!=3879||get16(now,0x034e)!=3744||
      get16(now,0x040e)!=3744||get16(now,0x3a23)!=(full?5344:4992)||get16(now,0x3a25)!=3744)return 10;
  }
  if(i==2||i==5)if(get16(now,0x034e)!=3008||get16(now,0x040e)!=3008)return 11;
 }
 /* Every other descriptor field, including power/CSI/lens/gain/exposure, stays exact. */
 struct ducati_sensor_lib expected=before;
 expected.resolutions=lib->resolutions;expected.modes=lib->modes;expected.pixel_array.height=3744;
 if(full_raw){expected.crops.mode[0].left=176;expected.crops.mode[0].right=176;}
 if(memcmp(&expected,lib,sizeof(expected)))return 12;
 if(apply(lib))return 13;
 puts("PASS_WINDOWS_GEOMETRY real original descriptor; Windows ff02 4992x3744 and ff01 5344x3008 including secondary geometry; every non-geometry register and power/CSI/clock/exposure field unchanged");
 return 0;
}
