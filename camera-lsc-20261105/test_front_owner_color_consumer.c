/* Calls the real ISP AWB consumer on private fixture objects; no camera opens. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <dlfcn.h>
typedef int (*consume_fn)(void *,void *,void *);
int main(int argc,char **argv){
    if(argc!=5){fprintf(stderr,"usage: test-consumer plugin.so chromatix.so output.bin existingOverride\n");return 2;}
    void *ch=dlopen(argv[2],RTLD_NOW|RTLD_LOCAL);
    if(!ch){fprintf(stderr,"chromatix: %s\n",dlerror());return 3;}
    void *(*load)(void)=dlsym(ch,"load_chromatix");if(!load)return 4;
    void *lib=dlopen(argv[1],RTLD_NOW|RTLD_LOCAL);
    if(!lib){fprintf(stderr,"ISP: %s\n",dlerror());return 5;}
    consume_fn consume=dlsym(lib,"color_correct40_save_awb_params");if(!consume)return 6;
    uint32_t *ctx=calloc(1,0x4000),*state=calloc(1,0x2000);
    if(!ctx||!state)return 7;
    ctx[0x88/4]=1;ctx[0x1c/4]=(uintptr_t)load();ctx[0x312c/4]=(uintptr_t)state;
    const uint8_t *fingerprint=(const uint8_t *)ctx[0x1c/4]+0x4080;uint32_t hash=2166136261u;
    for(unsigned i=0;i<0x104;++i)hash=(hash^fingerprint[i])*16777619u;
    printf("CHROMATIX pointer=%p fingerprint=%08x first=%08x cct0=%u\n",(void *)ctx[0x1c/4],hash,*(uint32_t *)ctx[0x1c/4],*(uint32_t *)fingerprint);
    pthread_mutex_init((pthread_mutex_t *)((uint8_t *)ctx+0x10),NULL);
    uint32_t awb[0x178/4]={0},event[6]={0};
    float gains[3]={1.498f,1.0f,1.964f};memcpy((uint8_t *)awb+8,gains,12);awb[0x14/4]=4085;
    awb[0x150/4]=(unsigned)atoi(argv[4]);
    if(awb[0x150/4]){
        unsigned fixture=awb[0x150/4];awb[0x150/4]=1;if(fixture==1)ctx[0x88/4]=0;if(fixture==2)state[0xcbc/4]=1;
        float matrix[9]={1,0,0,0,1,0,0,0,1};
        if(fixture==3||fixture==5||fixture==6||fixture==7){
            FILE *f=fopen(fixture==7?"/data/local/tmp/talkman-stock-lsc-nov05/front-owner-color.bin":fixture==6?"/data/local/tmp/talkman-camera-resume/windows-owner-rear-color.bin":fixture==5?"/data/local/tmp/talkman-camera-resume/windows-front-0-color.bin":"/data/local/tmp/talkman-camera-resume/windows-rear-raw.bin","rb");if(!f)return 11;
            if(fseek(f,64+((171-32)*481+130-32)*36,SEEK_SET))return 12;
            int32_t q[9];if(fread(q,sizeof(q),1,f)!=1)return 13;fclose(f);
            for(unsigned i=0;i<9;++i)matrix[i]=(float)q[i]/16384.0f;
        }
        memcpy((uint8_t *)awb+0x154,matrix,36);
    }
    event[5]=(uintptr_t)awb;
    uint32_t saved_awb[sizeof(awb)/4],saved_event[6];memcpy(saved_awb,awb,sizeof(awb));memcpy(saved_event,event,sizeof(event));
    int status=consume((void *)1,ctx,event);
    if(status!=1||memcmp(saved_awb,awb,sizeof(awb))||memcmp(saved_event,event,sizeof(event)))return 8;
    FILE *out=fopen(argv[3],"wb");if(!out)return 9;
    if(fwrite(state,0x2000,1,out)!=1||fclose(out))return 10;
    printf("PASS actual ISP consumer status=%d existing=%u cct=%u override=%u hw=",status,awb[0x150/4],state[0xcb0/4],state[0xcb4/4]);
    for(unsigned i=0;i<9;++i){int32_t v=state[(0xd4c/4)+i]&4095;if(v&2048)v-=4096;printf("%d,",v);}puts("");
    pthread_mutex_destroy((pthread_mutex_t *)((uint8_t *)ctx+0x10));free(ctx);free(state);
    return 0;
}
