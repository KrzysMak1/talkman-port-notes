#include <android/api-level.h>
#include <stdio.h>
#include <stdint.h>
#include <pthread.h>
#include <dlfcn.h>
#include <errno.h>
static void *worker(void *value){return value;}
int main(int argc,char **argv){if(argc!=2)return 2;int before=android_get_application_target_sdk_version();void *lib=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);if(!lib){fprintf(stderr,"%s\n",dlerror());return 3;}
 if(android_get_application_target_sdk_version()!=before)return 4;int (*enable)(void)=dlsym(lib,"talkman_camera_legacy_enable");if(!enable||enable())return 5;
 pthread_t t;void *result=NULL;if(pthread_create(&t,NULL,worker,(void *)0xabcd)||pthread_join(t,&result)||result!=(void *)0xabcd)return 6;
 int stale=pthread_join(t,NULL);if(stale!=ESRCH)return 7;
 printf("PASS target_before=%d target_after=%d real_thread_result=%p stale_join_error=%d(ESRCH) no_fake_success\n",before,android_get_application_target_sdk_version(),result,stale);return 0;}
