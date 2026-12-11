/* Isolated native HAL3 metadata inspection; never opens a streaming camera. */
#include <stdio.h>
#include <stdint.h>
#include <dlfcn.h>
#include <hardware/camera_common.h>
#include <system/camera_metadata.h>
int main(void){
 void *lib=dlopen("/vendor/lib/hw/camera.msm8992.so",RTLD_NOW|RTLD_LOCAL);
 if(!lib){fprintf(stderr,"dlopen: %s\n",dlerror());return 2;}
 camera_module_t *m=dlsym(lib,"HMI");if(!m||!m->get_camera_info||!m->get_number_of_cameras)return 3;
 int count=m->get_number_of_cameras();printf("REAL_CAMERA_COUNT %d\n",count);if(count!=2)return 4;
 for(int id=0;id<count;++id){struct camera_info info={0};int s=m->get_camera_info(id,&info);printf("CAMERA %d status=%d device_api=%x facing=%d orientation=%d\n",id,s,info.device_version,info.facing,info.orientation);if(s)return 5;
  if(!info.static_camera_characteristics)return 6;
  dump_camera_metadata(info.static_camera_characteristics,1,2);
 }
 puts("PASS_NATIVE_HAL3_METADATA_ONLY");return 0;
}
