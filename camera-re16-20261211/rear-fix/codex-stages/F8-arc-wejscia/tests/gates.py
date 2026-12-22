"""Run the actual TNR, OIS and preflash call sites with host property/device adapters."""
from pathlib import Path
import subprocess,sys
cam=Path("android-19/device/msft/talkman/camera")
def part(name,start,end):
    src=(cam/name).read_text()
    i=src.index(start)
    return src[i:src.index(end,i)]
src=r'''
#include <cassert>
#include <cstring>
#include <unistd.h>
#include "talkman_ois_mode.h"
#include "talkman_flash_logic.h"
#define ALOGI(...) ((void)0)
#define LOG(...) ((void)0)
#define PROPERTY_VALUE_MAX 92
#define CAM_QCOM_FEATURE_CPP_TNR (1u<<17)
static int prop,legacy,cmd,fail,count,unlock,ms;
int property_get(const char*,char *p,const char*){p[0]='0'+prop;return 1;}
int property_get_bool(const char*,int){return prop;}
int af_opt_in(const char *p){return strstr(p,".winois") ? legacy : prop;}
struct af_live {int owned;};
int windows_ois_send(char c){cmd=c;return 0;}
#define open(...) 1
#define write(fd,v,n) (cmd=*(v),1)
#define close(fd) ((void)0)
#define OIS_RUNTIME ""
''' +part("windows_af/af_live_bridge.c","static int re16_ois_enabled","static int windows_ois_send")+part("windows_af/af_live_bridge.c","static void windows_ois_apply","static int af_roi_supported")+'''
void ois(af_live *s,unsigned mode){
''' +part("windows_af/af_live_bridge.c","   if(windows_ois_enabled())windows_ois_apply(s,mode);","  s->runmode=mode;")+'''
#undef close
#undef open
#undef write
unsigned tnr(){
    struct {unsigned postprocess_mask[1];} mStreamConfigInfo={{17}};
    int i=0;
''' +part("QCamera2/HAL3/QCamera3HWI.cpp","                    char tnr_val","                }\n            }\n            break;")+'''
    return mStreamConfigInfo.postprocess_mask[0];
}
struct QCameraTorch { static int setTorch(bool on){count++;return fail==count?-1:0;} };
struct Params{bool req;bool isRedeyeReductionEnabled(){return req;}} mParameters;
#define usleep(n) (::ms+=(n)/1000)
#define pthread_mutex_unlock(x) (++unlock)
#define UNKNOWN_ERROR -1
int pre(){
''' +part("QCamera2/HAL/QCamera2HWI.cpp",'    if (property_get_bool("persist.vendor.camera.talkman.re16.redeye"',"    int32_t rc = QCameraTorch::setTorch(true);")+'''
    return 0;
}
int main(){
    for(prop=0;prop<2;++prop){
        assert(tnr()==(prop?0x20011u:17u));
        for(legacy=0;legacy<2;++legacy)for(int owned=0;owned<2;++owned)for(int m=1;m<=3;++m){
            af_live s{owned}; cmd=0; ois(&s,m);
            assert(cmd==((legacy||prop)?(owned?'3'+m:0):(m==2?'2':'1')));
        }
        for(int req=0;req<2;++req){
            mParameters.req=req; ms=count=0;
            assert(!pre() && !unlock);
            assert(count==(prop&&req?8:0) && ms==(prop&&req?760:0));
        }
    }
    prop=1;
    for(fail=1;fail<=8;++fail){count=unlock=0;assert(pre()==-1 && unlock==1);}
}
'''
subprocess.run(['g++','-std=c++11','-I'+str(cam/'QCamera2/util'),'-I'+str(cam/'windows_af'),'-x','c++','-','-o',sys.argv[1]],input=src,text=True,check=True)
subprocess.run([sys.argv[1]],check=True)
print('PASS HAL3 mask, 24 OIS routes, Camera1 pulse gate/timing and failure exit')
