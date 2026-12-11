#include <stdio.h>
#include <dlfcn.h>
#include <stdint.h>
int main(int argc,char **argv){if(argc!=2)return 2;void *lib=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!lib){fprintf(stderr,"%s\n",dlerror());return 3;}uint8_t (*count)(void)=dlsym(lib,"get_num_of_cameras");if(!count)return 4;printf("ACTUAL_CAMERA_NODES %u\n",count());return 0;}
