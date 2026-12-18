#define _GNU_SOURCE
/* Host test (32-bit) of the RE16 B2/B3 changes in windows_af/af_live_bridge.c.
 * The bridge source is included directly; properties are a table, the HAL
 * "original" callbacks are fakes. Drives the real state machine entry points. */
#include <android/log.h>
char test_log[1<<16];
#include <sys/system_properties.h>
static const char *props[16][2];static unsigned nprops;
static void setprop(const char *k,const char *v){for(unsigned i=0;i<nprops;i++)if(!strcmp(props[i][0],k)){props[i][1]=v;return;}props[nprops][0]=k;props[nprops++][1]=v;}
int __system_property_get(const char *name,char *value){
 for(unsigned i=0;i<nprops;i++)if(!strcmp(props[i][0],name)){strcpy(value,props[i][1]);return (int)strlen(value);}
 value[0]=0;return 0;}
#include "../../../../android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c"
/* AEC timing provider is another library; the test has none. */
int talkman_aec_timing_v1(unsigned profile,uint64_t start,uint64_t now,unsigned lines,struct talkman_aec_timing *out){(void)profile;(void)start;(void)now;(void)lines;(void)out;return -1;}
#include <assert.h>

static int fails;
#define CHECK(c) do{if(!(c)){printf("FAIL line %d: %s\n",__LINE__,#c);fails++;}}while(0)
static int original_calls;
static void fake_process(void *a,void *b,void *c){(void)a;(void)b;(void)c;original_calls++;}
static int fake_set_to_preview(void *p,void *out,void *obj){(void)p;(void)out;
 put32(obj,0x3b64,2496);put32(obj,0x3b60,1872);return 0;}

static void fake_pack(void *o,void *out){(void)o;(void)out;}
static void fake_focus(void *o,int a,int b){(void)o;(void)a;(void)b;}
static uint8_t *obj_new(void){uint8_t *o=calloc(1,0x9000);return o;}

static void reset_slots(void){memset(slots,0,sizeof(slots));test_log[0]=0;original_calls=0;nprops=0;}

int main(void){
    pack=fake_pack;focus_status=fake_focus;   /* donor utilities (libmmcamera2_q3a_core) */
    uint8_t out[0xc90];uint32_t stats[8];struct talkman_bf_frame *bf=calloc(1,sizeof(*bf));

    /* B3: phase 2 never answered -> watchdog hands over after 120 frames */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->phase=2;
        bf->config_id=999;put32(obj,0x3c18,5);
        for(unsigned f=1;f<=AF_RESTORE_WAIT_FRAMES;f++){
            memset(stats,0,sizeof(stats));stats[0]=4;stats[1]=f;stats[5]=(uint32_t)(uintptr_t)bf;
            talkman_af_process_live(stats,out,obj,fake_process);
        }
        CHECK(s->phase==2);CHECK(original_calls==0);
        stats[1]=200;talkman_af_process_live(stats,out,obj,fake_process);
        printf("B3 watchdog: phase=%d original_calls=%d\n",s->phase,original_calls);
        CHECK(s->phase==0);CHECK(original_calls==1);CHECK(strstr(test_log,"RESTORE_WAIT_TIMEOUT")!=NULL);
        free(obj);
    }
    /* B3 kill switch (prop read once, in restore(), not per frame) */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");setprop("persist.camera.talkman.afrestorewait","0");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->phase=1;bf->config_id=999;
        restore(s,out,"test",1);
        CHECK(s->phase==2&&s->restore_wait_off==1);
        for(unsigned f=2;f<=300;f++){memset(stats,0,sizeof(stats));stats[0]=4;stats[1]=f;stats[5]=(uint32_t)(uintptr_t)bf;
            talkman_af_process_live(stats,out,obj,fake_process);}
        printf("B3 kill switch: phase=%d original_calls=%d restore_wait=%u\n",s->phase,original_calls,s->restore_wait);
        CHECK(s->phase==2);CHECK(original_calls==0);CHECK(s->restore_wait==0);free(obj);
    }
    /* B3: normal exit when the BF echoes the restored generation */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->phase=2;s->restore_wait=50;
        put32(obj,0x3c18,77);bf->config_id=77;memset(stats,0,sizeof(stats));stats[0]=4;stats[1]=1;stats[5]=(uint32_t)(uintptr_t)bf;
        talkman_af_process_live(stats,out,obj,fake_process);
        CHECK(s->phase==0);CHECK(s->restore_wait==0);CHECK(original_calls==1);free(obj);
    }
    /* B2a: readout change during a CAF session started without native modes */
    for(int variant=0;variant<2;variant++){
        reset_slots();setprop("persist.camera.talkman.windowsaf","1");
        if(variant)setprop("persist.camera.talkman.afreadout","0");
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->phase=1;s->caf=1;s->native_modes=0;
        put32(obj,0x3b64,4992);put32(obj,0x3b60,3744);put32(obj,0x3d5c,3);
        uint32_t param[8]={3,0,0,0,0,0,0,0};
        talkman_af_set(param,out,obj,fake_set_to_preview);
        printf("B2a variant=%s: phase=%d log=%s\n",variant?"afreadout=0":"default",s->phase,strstr(test_log,"NATIVE_AF_READOUT")?"READOUT":"-");
        if(!variant){CHECK(s->phase==2);CHECK(strstr(test_log,"sensor-readout-change")!=NULL);CHECK(strstr(test_log,"from=4992x3744 to=2496x1872")!=NULL);}
        else{CHECK(s->phase==1);CHECK(strstr(test_log,"RESTORE_NATIVE")==NULL);}
        free(obj);
    }
    /* B2a: no restore when the readout did not change */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->phase=1;
        put32(obj,0x3b64,2496);put32(obj,0x3b60,1872);uint32_t param[8]={3};
        talkman_af_set(param,out,obj,fake_set_to_preview);
        CHECK(s->phase==1);CHECK(strstr(test_log,"RESTORE_NATIVE")==NULL);free(obj);
    }
    /* B2b: a refused begin() is now explained in the log (once per reason) */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=0;
        const int a=begin(s,out,0);const int b=begin(s,out,0);
        printf("B2b begin=%d/%d refusal=%s\n%s",a,b,s->refusal,test_log);
        CHECK(a==0&&b==0);CHECK(s->refusal[0]!=0);
        const char *first=strstr(test_log,"ORIGINAL_AF_BEGIN_REFUSED");CHECK(first!=NULL);
        CHECK(first&&strstr(first+1,"ORIGINAL_AF_BEGIN_REFUSED")!=NULL);   /* every tap is logged */
        free(obj);
    }

    /* review 1: locked single (tap) AF, phase 3, readout change: no restore without native modes */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->phase=3;s->caf=0;s->native_modes=0;
        put32(obj,0x3b64,4992);put32(obj,0x3b60,3744);uint32_t param[8]={3};
        talkman_af_set(param,out,obj,fake_set_to_preview);
        printf("review1 single phase3: phase=%d\n",s->phase);
        CHECK(s->phase==3);CHECK(strstr(test_log,"RESTORE_NATIVE")==NULL);free(obj);
    }
    /* review 3: readout change while in phase 2 re-arms the wait and refreshes the backup */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->phase=2;s->restore_wait=100;
        put32(obj,0x3b64,4992);put32(obj,0x3b60,3744);put32(obj,0x3c18+8,0xabcd);   /* donor's new config */
        uint32_t param[8]={3};talkman_af_set(param,out,obj,fake_set_to_preview);
        printf("review3 phase2 readout: phase=%d wait=%u backup=%x\n",s->phase,s->restore_wait,get32(s->backup,8));
        CHECK(s->phase==2&&s->restore_wait==0&&get32(s->backup,8)==0xabcd);free(obj);
    }
    /* review 2: timeout keeps the stale config out of begin(), 2nd timeout disables Windows CAF */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->full=1;s->roi_ok=1;put32(obj,0x3d5c,3);bf->config_id=999;put32(obj,0x3c18+8,0x1111);
        for(int round=0;round<2;round++){
            s->phase=2;s->restore_wait=0;
            for(unsigned f=1;f<=AF_RESTORE_WAIT_FRAMES+1;f++){memset(stats,0,sizeof(stats));stats[0]=4;stats[1]=f;stats[5]=(uint32_t)(uintptr_t)bf;
                talkman_af_process_live(stats,out,obj,fake_process);}
            printf("review2 round %d: phase=%d stale=%d timeouts=%d caf_off=%d\n",round,s->phase,s->cfg_stale,s->wait_timeouts,s->caf_off);
            CHECK(s->phase==0&&s->cfg_stale==1);
            if(round==0){CHECK(s->caf_off==0);
                const int b=begin(s,out,1);CHECK(b==0&&!strcmp(s->refusal,"config-stale"));
                put32(obj,0x3c18+8,0x2222);}   /* donor rebuilt its config */
        }
        CHECK(s->wait_timeouts==2&&s->caf_off==1);CHECK(strstr(test_log,"CAF_DISABLED_AFTER_TIMEOUTS")!=NULL);
        const int b=begin(s,out,1);CHECK(b==0&&!strcmp(s->refusal,"caf-disabled-after-timeouts"));
        free(obj);
    }
    /* review 4: ROI fallback only for roi-* reasons, previous roi state restored when it fails */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");setprop("persist.camera.talkman.afroifallback","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=0;   /* not-owned: no fallback */
        uint32_t param[8]={6};s->roi_ok=0;s->roi_why=2;
        talkman_af_set(param,out,obj,fake_set_to_preview);
        CHECK(strstr(test_log,"ORIGINAL_AF_ROI_FALLBACK")==NULL);CHECK(s->roi_ok==0);
        /* owned but fallback begin still fails (later check): roi_ok / roi_active restored */
        test_log[0]=0;s->owned=1;s->roi_ok=0;s->roi_why=1;s->roi_active=1;s->full=1;
        talkman_af_set(param,out,obj,fake_set_to_preview);
        printf("review4: roi_ok=%d roi_active=%d fallbackLog=%s\n",s->roi_ok,s->roi_active,strstr(test_log,"ORIGINAL_AF_ROI_FALLBACK")?"yes":"no");
        CHECK(strstr(test_log,"reason=roi-invalid-request")!=NULL);
        CHECK(s->roi_ok==0&&s->roi_active==1&&s->roi_fallback==0);
        free(obj);
    }
    /* minor: every tap refusal is logged (CAF refusals only once) */
    reset_slots();setprop("persist.camera.talkman.windowsaf","1");
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=0;
        begin(s,out,0);begin(s,out,0);begin(s,out,1);begin(s,out,1);
        unsigned n=0;for(const char *p=test_log;(p=strstr(p,"ORIGINAL_AF_BEGIN_REFUSED"));p++)n++;
        printf("minor: refusal log lines=%u (expect 2 single + 1 caf = 3)\n",n);
        CHECK(n==3);free(obj);
    }
    /* minor: no NATIVE_AF_READOUT log with windowsaf=0 */
    reset_slots();
    {
        uint8_t *obj=obj_new();struct af_live *s=find(obj,1);s->object=obj;s->owned=1;s->native_modes=1;
        put32(obj,0x3b64,4992);put32(obj,0x3b60,3744);uint32_t param[8]={3};
        talkman_af_set(param,out,obj,fake_set_to_preview);
        CHECK(strstr(test_log,"NATIVE_AF_READOUT")==NULL);free(obj);
    }
    printf(fails?"FAILED (%d)\n":"ALL PASS\n",fails);
    return fails?1:0;
}
