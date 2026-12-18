#define main test_old_af
#include "../../af/tests/test_bridge.c"
#undef main

static unsigned false_completion;
static void count_focus(void *o, int status, int force)
{
    (void)o;
    if (status == 2 && force)
        ++false_completion;
}

static int accept_crop(void *params, void *out, void *obj)
{
    (void)params;
    (void)out;
    (void)obj;
    return 1;
}

static int accept_mode(void *params, void *out, void *obj)
{
    (void)out;
    put32(obj, 0x3d5c, get32(params, 8));
    return 1;
}

int main(void)
{
    reset_slots();
    setprop("persist.camera.talkman.windowsaf", "1");
    setprop("persist.camera.talkman.afvideocaf", "1");
    setprop("persist.vendor.camera.talkman.re16.afresume", "1");
    pack=fake_pack;
    focus_status=count_focus;
    uint8_t out[0xc90];
    uint8_t *obj=obj_new();
    struct af_live *s=find(obj,1);
    s->owned=1;
    s->runmode=2;
    s->phase=3;
    s->caf=1;
    uint32_t param[8]={9,0,2};
    put32(obj,0x3d5c,3);
    put32(obj,0x5984,63);
    talkman_af_set(param,out,obj,accept_mode);
    assert(s->phase==2 && !s->caf && !false_completion);
    assert(get32(obj,0x3d5c)==2);
    param[2]=3;
    talkman_af_set(param,out,obj,accept_mode);
    assert(s->phase==2 && !s->caf_hold && !false_completion);
    static struct talkman_bf_frame bf_data;
    struct talkman_bf_frame *bf=&bf_data;
    uint32_t stats[8]={4,64,0,0,0,(uint32_t)(uintptr_t)bf};
    bf->config_id=62;
    talkman_af_process_live(stats,out,obj,fake_process);
    assert(s->phase==2 && !false_completion);
    bf->config_id=63;
    talkman_af_process_live(stats,out,obj,fake_process);
    assert(s->phase==0 && original_calls==1 && !false_completion);
    reset_slots();
    s=find(obj,1);
    s->owned=1;
    s->roi_ok=1;
    s->runmode=1;
    setprop("persist.camera.talkman.afvideocaf", "1");
    setprop("persist.vendor.camera.talkman.re16.videocropaf", "1");
    setprop("persist.vendor.camera.talkman.re16.afresume", "1");
    put32(obj,0x3d5c,3);
    put32(obj,0x3b64,2672);
    put32(obj,0x3b60,1504);
    uint32_t crop[12]={21,0,376,212,1920,1080,9,0,1900,1080,1920,1080};
    talkman_af_set(crop,out,obj,accept_crop);
    assert(s->video_crop && af_view_supported(s));
    assert(!af_caf_controls(s->runmode,1));
    s->roi_active=1;
    assert(!af_view_supported(s));
    s->roi_active=0;
    put32(obj,0x3d5c,2);
    assert(!af_view_supported(s));
    free(obj);
}
