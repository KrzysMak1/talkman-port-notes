#!/usr/bin/env python3
"""Check production routing and compare the Run3A write/call trace to both baselines."""
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
RE16 = HERE.parents[1]
CAM = RE16.parent / "android-19/device/msft/talkman/camera"
BEFORE = HERE.parent / "tree-before"
PRE_GLUE = RE16 / "p0-aec/orig"

def between(src, start, end):
    return src[src.index(start):src.index(end, src.index(start))]

def glue(root):
    src = (root / "windows_aec/original_aec_engine.h").read_text()
    return between(src, " ae_w8(d,0xaa,1);", " if(ae_u32(ae_u32(e->aec,8),4))")

def compile_run(source, cxx=False):
    with TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        f = tmp / ("test.cpp" if cxx else "test.c")
        f.write_text(source)
        subprocess.run(["c++" if cxx else "cc", "-Wall", "-Wextra", "-Werror",
                        "-I", str(CAM / "windows_aec"), str(f), "-o", str(tmp / "test")],
                       check=True)
        subprocess.run([str(tmp / "test")], check=True)

def test_glue():
    current = (CAM / "windows_aec/original_aec_engine.h").read_text()
    if "static int original_run3a_enabled(" not in current:
        raise AssertionError("P0-2: missing Run3A property")
    src = r'''
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#define PROP_VALUE_MAX 92
static const char *prop;
static int __system_property_get(const char *key, char *out) {
 assert(!strcmp(key, "persist.camera.talkman.run3aglue"));
 if (!prop) return 0;
 strcpy(out, prop);
 return strlen(prop);
}
static unsigned calls[32], ncalls;
static uint32_t cap;
#define FN(type,address) (calls[ncalls++]=(address),call_ ## type)
static uintptr_t call_f1(uintptr_t a){return a;}
static uintptr_t call_f3(uintptr_t a,uintptr_t b,uintptr_t c){
 if(calls[ncalls-1]==0x48ee84)cap=c;
 return a+b;
}
static void call_f6(uintptr_t a,uintptr_t b,uintptr_t c,uintptr_t d,uintptr_t e,uintptr_t f){
 assert(a&&b&&c&&d&&e&&f);
}
static uint32_t ae_u32(uintptr_t p,unsigned o){uint32_t v;memcpy(&v,(void *)(p+o),4);return v;}
static void ae_w32(uintptr_t p,unsigned o,uint32_t v){memcpy((void *)(p+o),&v,4);}
static void ae_w8(uintptr_t p,unsigned o,uint8_t v){memcpy((void *)(p+o),&v,1);}
struct engine { uintptr_t aec,commands; struct {uintptr_t adapter;} wb; int run3a; };
struct request { unsigned locked; };
struct state {uint8_t d[256],r[64],s[1024],st[1024],aec[512],adapter[128];};
'''
    src += between(current, "static int original_run3a_enabled(", "static int original_bracketing_enabled(")
    for name, root in (("current", CAM), ("before", BEFORE), ("pre_glue", PRE_GLUE)):
        src += f'''
static void {name}(struct state *p, unsigned locked) {{
 uintptr_t d=(uintptr_t)p->d,r=(uintptr_t)p->r,s=(uintptr_t)p->s,st=(uintptr_t)p->st;
 struct engine eng={{(uintptr_t)p->aec,(uintptr_t)p->aec,{{(uintptr_t)p->adapter}},original_run3a_enabled()}}, *e=&eng;
 struct request req={{locked}}, *q=&req;
''' + glue(root) + "}\n"
    src += r'''
int main(void) {
 for (unsigned mode=0;mode<10;++mode) for(unsigned mask=0;mask<32;++mask) {
  struct state initial={0};
  ae_w32((uintptr_t)initial.d,0x3c,mode);
  ae_w32((uintptr_t)initial.d,0x4c,mask&16?5:3);
  initial.d[0xa4]=1; initial.d[0x35]=1; initial.d[0xb4]=(mask>>3)&1;
  initial.d[0x13]=7; initial.d[0xaf]=1; initial.aec[0x16c]=1;
  initial.d[0xb2]=1; initial.d[0xb6]=1;
  initial.adapter[0x78]=(mask>>1)&1; initial.s[0x328]=(mask>>2)&1;
  ae_w32((uintptr_t)initial.s,0x38c,300);ae_w32((uintptr_t)initial.s,0x394,400);
  ae_w32((uintptr_t)initial.s,0x39c,500);ae_w32((uintptr_t)initial.s,0x3a0,600);
  for(unsigned test=0;test<4;++test) {
   prop=(const char *[]){NULL,"0","1","invalid"}[test];
   struct state expected=initial, actual=initial;
   ncalls=cap=0;
   (test==1?pre_glue:before)(&expected, mask&1);
   unsigned trace[32], n=ncalls, expected_cap=cap;
   memcpy(trace,calls,n*sizeof(*calls));
   ncalls=cap=0;
   current(&actual,mask&1);
   assert(n==ncalls && cap==expected_cap && !memcmp(trace,calls,n*sizeof(*calls)));
   assert(!memcmp(&actual,&expected,sizeof(actual)));
  }
 }
 puts("P0-2 PASS: 1280 cases, state/gain cap/call trace match both baselines");
}
'''
    compile_run(src)

def test_hal():
    header = (CAM / "QCamera2/HAL3/QCamera3HWI.h").read_text()
    post = (CAM / "QCamera2/HAL3/QCamera3PostProc.cpp").read_text()
    assert "bool talkmanHalArcEnabled() const;" in header, "B5: missing RAW producer guard"
    gate = between((CAM / "QCamera2/HAL3/QCamera3HWI.cpp").read_text(),
                   "bool QCamera3HardwareInterface::talkmanHalArcEnabled",
                   "bool QCamera3HardwareInterface::talkmanFullFieldOfView")
    assert "if (hal_obj->talkmanHalArcEnabled()" in post
    compile_run(r'''
#include <cassert>
#include <cstdio>
#include <cstring>
static bool arc, guard;
static bool talkmanArcEnabled(){return arc;}
static bool property_get_bool(const char *name,bool def){
 assert(!strcmp(name,"persist.camera.talkman.halarcrawguard")&&!def);return guard;
}
struct QCamera3HardwareInterface {
 void *mRawDumpChannel;
 bool talkmanHalArcEnabled() const;
};
''' + gate + r'''
int main(){
 int raw=0;
 for(unsigned i=0;i<8;i++){
  arc=i&1;guard=i&2;bool has_raw=i&4;
  QCamera3HardwareInterface h{has_raw?&raw:nullptr};
  assert(h.talkmanHalArcEnabled()==(arc&&(!guard||has_raw)));
 }
 puts("B5 PASS: 8 RAW-channel/property cases");
}
''', cxx=True)

def test_face():
    live = (CAM / "windows_aec/aec_live.c").read_text()
    assert "persist.camera.talkman.winrearface" in live, "P0-4: missing rear face property"
    functions = between(live, "static int face_enabled(", "static int sensor_limits(")
    compile_run(r'''
#include <assert.h>
#include <stdio.h>
#include <pthread.h>
#include "front_face.h"
#include "physical_timing.h"
#define PROP_VALUE_MAX 92
static int rear,front;
static int __system_property_get(const char *p,char *v){
 if(!strcmp(p,"persist.camera.talkman.winrearface"))v[0]=rear?'1':'0';
 else { assert(!strcmp(p,"persist.camera.talkman.winfrontface")); v[0]=front?'1':'0'; }
 return 1;
}
static uint64_t now_us(void){return 1000;}
static uint32_t get32(const void *p,unsigned o){uint32_t v;memcpy(&v,(const uint8_t *)p+o,4);return v;}
static pthread_mutex_t guard=PTHREAD_MUTEX_INITIALIZER;
static struct ae_state {void *owner;int active,manual;struct talkman_front_face face;
 struct talkman_face_geometry face_geometry;} state[2];
''' + functions + r'''
#define SET(buf,off,v) memcpy((buf)+(off),&(uint32_t){v},4)
int main(void) {
 uint8_t ctx[0x4500]={0}, msg[0x88]={0};
 SET(ctx,0x43b0,6024);SET(ctx,0x43ac,600000000);SET(ctx,0x4398,3320);
 SET(ctx,0x44cc,20);SET(ctx,0x44d0,16);SET(ctx,0x44d4,2560);SET(ctx,0x44d8,1920);
 SET(ctx,0x44ec,1280);SET(ctx,0x44f0,960);
 SET(msg,8,160);SET(msg,12,200);SET(msg,16,400);SET(msg,20,440);SET(msg,0x84,1);
 state[0].owner=ctx;state[0].active=1;
 front=1;
 face_update(ctx,21,msg);assert(!state[0].face.event_us);
 assert(face_enabled(1));
 rear=1;front=0;
 face_update(ctx,21,msg);assert(state[0].face.event_us==1000);
 assert(!face_enabled(1)&&!state[1].face.event_us);
 struct talkman_aec_request q={.profile=0,.version=TALKMAN_AEC_FACE_VERSION,
  .statistics.grid={.h=64,.v=48,.offset_x=20,.offset_y=16,.region_w=40,.region_h=40}};
 uint16_t edges[4];
 assert(talkman_front_face_edges(&state[0].face,&state[0].face_geometry,&q.statistics.grid,1000,edges));
 assert(!memcmp(edges,(uint16_t[]){320,400,1120,1280},sizeof(edges)));
 memcpy(q.reserved,edges,sizeof(edges));struct talkman_windows_face_roi roi={0};
 assert(talkman_windows_face_input(&q,&roi)&&roi.type==1&&roi.left==.125f&&roi.width==.3125f);
 q.profile=1;assert(talkman_windows_face_input(&q,&roi));
 q.profile=2;assert(!talkman_windows_face_input(&q,&roi));
 assert(!talkman_front_face_edges(&state[0].face,&state[0].face_geometry,&q.statistics.grid,251001,edges));
 ctx[0x4458]=1;face_update(ctx,17,msg);face_update(ctx,21,msg);assert(!state[0].face.event_us);
 ctx[0x4458]=0;face_update(ctx,21,msg);assert(state[0].face.event_us);
 SET(ctx,0x44dc,1);face_update(ctx,47,msg);face_update(ctx,21,msg);assert(!state[0].face.event_us);
 SET(ctx,0x44dc,0);SET(msg,0x84,8);face_update(ctx,21,msg);assert(!state[0].face.event_us);
 SET(msg,0x84,1);state[0].manual=1;face_update(ctx,21,msg);assert(!state[0].face.event_us);
 puts("P0-4 PASS: profile gates, ROI, native touch, crop, TTL, count and manual AE");
}
''')

if __name__ == "__main__":
    import sys
    for name in (sys.argv[1:] or ("hal", "glue", "face")):
        {"hal": test_hal, "glue": test_glue, "face": test_face}[name]()
