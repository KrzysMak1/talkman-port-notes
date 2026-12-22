"""Compile HAL from source and exercise the real v10 gate and v2 binding on host FDs."""
import subprocess, tempfile
from pathlib import Path
w=Path(__file__).resolve().parents[1]
c=w.parents[3]/'android-19/device/msft/talkman/camera'
h=c/'QCamera2/HAL3'
a=c/'windows_arc'
stubs=w.parents[1]/'neon-tuning/N6-wejscia-arc/tests/stubs'
s=(a/'talkman_icarosd.c').read_text()
def block(first,last):
    start=s.index(first)
    return s[start:s.index(last,start)]
with tempfile.TemporaryDirectory() as td:
    t=Path(td)
    (t/'cutils').mkdir()
    (t/'cutils/properties.h').write_text((stubs/'cutils/properties.h').read_text().replace('static int workerProp','static int appProp, workerProp').replace('    if (strstr(k, ".zsl")','    if (strstr(k,"zslapp")) return appProp;\n    if (strstr(k, ".zsl")'))
    flags=['-O1','-g','-fno-sanitize-recover=all','-fsanitize=address,undefined','-no-pie','-Wall','-Werror','-I',a,'-I',h,'-I',t,'-I',stubs]
    (t/'hal.cpp').write_text('''#include <cassert>
#include "talkman_arc_hal.cpp"
using namespace qcamera;
int main() {
 for(int mode=0;mode<=2;mode++)for(int app=0;app<=1;app++)for(int arc=0;arc<=1;arc++){
    zslProp=mode; appProp=app; win1to1Prop=arc;
    assert(talkmanZslAppEnabled(0)==(mode>0 && app && arc));
    assert(talkmanZslAppEnabled(1)==(mode==2 && app && arc));
    assert(!talkmanZslAppEnabled(2));
 }
 assert(!talkman_zsl_mem_allow(1,358399) && talkman_zsl_mem_allow(1,358400) && !talkman_zsl_mem_allow(0,999999));
 puts("PASS HAL W10 modes x camera x zslapp x arcwin1to1, memory floor");
}''')
    subprocess.run(['g++','-std=c++14',*flags,t/'hal.cpp','-o',t/'hal'],check=True)
    subprocess.run([t/'hal'],check=True)
    (t/'arc.c').write_text('''#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <sys/mman.h>
#include "talkman_arc_protocol.h"
#include "talkman_arc_win1to1.h"
#include "talkman_arc_hal_lsc.h"
#include "../sensor_ack/sensor_temperature.h"
#define LOG(...) printf(__VA_ARGS__)
#define PROP_VALUE_MAX 92
static struct arc_frame_v2 arc_frames_v2[ARC_FRAME_V2_SLOTS],wmgr_active_f2;
static int wmgr_active_f2_valid;
static uint32_t isp_q8[3]; static unsigned isp_n;
static const char *mode;
static int app,arc;
static void __system_property_get(const char *key,char *dst){strcpy(dst,mode);}
static int use_analyzer(void){return 1;}
static int prop_on(const char *name){return !strcmp(name,ARC_WIN1TO1_PROP)?arc:app;}
''' + block('static __attribute__((noinline)) int arc_bind_frame_v2','static int derive_gains_win1to1')+'''
static int test(unsigned cam,unsigned id,unsigned iso,unsigned et,unsigned time,int from_apps){
 struct talkman_arc_request q={TALKMAN_ARC_MAGIC,10,cam,0,id};
 unsigned nfd=2,camera=cam;
 ssize_t n=sizeof(q);
''' + block('   char zsl_mode','   int valid=n==')+'''
 if(!history)return -1;
 unsigned w=5344,h=3744;
 uint32_t hd[14]={[7]=et,[8]=iso,[10]=time};
 int fd=memfd_create("w10",MFD_CLOEXEC);
 assert(fd>=0);
 wmgr_active_f2_valid=0;isp_n=0;
 int check=arc_bind_frame_v2(fd,camera,hd)<0;
''' + block('    if(history){','    uint64_t packet_us=')+'''
 if(!check){
    assert(hd[12]==512 && hd[13]==264 && isp_q8[0]==300);
    assert(wmgr_active_f2.exif_flash_mode==16 && wmgr_active_f2.frame==71);
    assert(wmgr_active_f2.awb_mode==3 && wmgr_active_f2.ev_sixths==-2);
 }
 close(fd);
 return check;
}
int main(void){
 struct arc_frame_v2 f={.magic=ARC_FRAME_V2_MAGIC,.frame=71,.camera=0,.raw_ns=1200000000,.iso=130,
    .exposure_ns=30000000,.ag=512,.dg=264,.isp_dg=300,.exif_flash_mode=16,.awb_mode=3,.ev_sixths=-2,.has_ev_awb=7};
 unsigned slot=0;
 arc_frame_v2_store(arc_frames_v2,ARC_FRAME_V2_SLOTS,&slot,&f);
 mode="1";arc=1;app=1;
 assert(!test(0,71,130,30000,1200000000,1));
 assert(test(0,72,130,30000,1200000000,1));
 assert(test(0,71,131,30000,1200000000,1));
 assert(test(0,71,130,30001,1200000000,1));
 assert(test(0,71,130,30000,1200000001,1));
 assert(test(0,71,130,30000,1200000000,0));
 assert(test(1,71,130,30000,1200000000,1));
 arc=0;assert(test(0,71,130,30000,1200000000,1));
 arc=1;app=0;assert(test(0,71,130,30000,1200000000,1));
 app=1;mode="0";assert(test(0,71,130,30000,1200000000,1));
 mode="2";f.flash_power=100;arc_frame_v2_store(arc_frames_v2,ARC_FRAME_V2_SLOTS,&slot,&f);
 assert(test(0,71,130,30000,1200000000,1));
 struct talkman_temp_record rec={.count=2,.next=2,.samples={{1100000,1,0,23,1},{1900000,1,0,44,1}}};
 struct talkman_temp_sample sample;
 assert(talkman_temp_select(&rec,3900000,1200000,&sample)==TEMP_OK && sample.celsius==23);
 puts("\\nPASS ARC v10: VFE/ET/ISO/RAW, gain, AWB, EXIF flash, vetoes and historical temperature");
}''')
    subprocess.run(['cc','-std=gnu11',*flags,t/'arc.c','-o',t/'arc'],check=True)
    subprocess.run([t/'arc'],check=True)
