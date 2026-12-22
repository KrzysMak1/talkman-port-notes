"""Compile the W11 fallback and memory probe from their actual source fragments."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
c=w.parents[3]/'android-19/device/msft/talkman/camera'
a=c/'windows_arc'
hal=(c/'QCamera2/HAL3/talkman_arc_hal.cpp').read_text()
s=(a/'talkman_icarosd.c').read_text()
inc=(a/'talkman_arc_hal_lsc.inc').read_text()
def snippet(s,start,end):
    n=s.index(start)
    return s[n:s.index(end,n)]
with tempfile.TemporaryDirectory() as td:
    t=Path(td)
    def run(name,src):
        file=t/(name+'.cpp')
        file.write_text(src)
        subprocess.run(['g++','-std=c++14','-I',a,'-Werror','-Wall','-pthread','-fsanitize=address,undefined','-no-pie',file,'-o',t/name],check=True)
        subprocess.run([t/name],check=True)
    run('lsc','''
#include <assert.h>
#include <unistd.h>
#include <sys/mman.h>
#include "talkman_arc_protocol.h"
#include "talkman_arc_hal_lsc.h"
#define LOG(...) ((void)0)
static talkman_arc_hal_lsc hal_maps[8];
static int mfd_with(const char*,const void* src,size_t len){
 int fd=memfd_create("map",0); assert(write(fd,src,len)==(ssize_t)len);return fd;
}
'''+inc[inc.index('static int find_hal_lsc_for_camera'):]+'''
#define ARC_FRONT_COLOR_PROP "front"
static bool prop_on(const char*){return false;}
int get(unsigned camera,unsigned version,int fd,int history,int hal_grid=-1){
 talkman_arc_request q={TALKMAN_ARC_MAGIC,version,camera,56,71};
 int fds[]={fd,0,42}; int from_apps=1,win1to1=1,lsc_request=version==7;
 unsigned w=camera?2592:5344,h=camera?1944:3744;
'''+snippet(s,'       if(hal_grid<0&&(from_apps||win1to1)&&!lsc_request','       if(history&&used_lsc<0)')+'''
 return used_lsc;
}
int main(){
 int fd=memfd_create("packet",0);
 for(unsigned c:{0u,1u}){
   uint64_t ns=123456;
   assert(pwrite(fd,&ns,8,40)==8);
   hal_maps[0].camera=c;hal_maps[0].raw_ns=ns;
   for(int i=0;i<884;i++) hal_maps[0].gains[i]=1+i/100.f;
   assert(talkman_arc_lsc_valid(hal_maps));
   assert(get(c,10,fd,1,55)==55);
   assert(get(c,10,fd,0)<0);
   assert(get(1-c,10,fd,1)<0);
   for(unsigned v:{1u,10u}){
    int out=get(c,v,fd,v==10);assert(out>=0);
    float buf[884];assert(pread(out,buf,sizeof buf,0)==sizeof buf);
    assert(!memcmp(buf,hal_maps[0].gains,sizeof buf));close(out);
   }
   hal_maps[0].raw_ns++;
   assert(get(c,10,fd,1)<0);
 }
 close(fd);
}
'''.replace('int main(){','#include <initializer_list>\nint main(){'))
    print('PASS v1/v10 both cameras, 884 floats, timestamp, version, RAW precedence')
    run('lag','''
#include <cassert>
#include <cstdint>
#include <pthread.h>
static int reads;static uint64_t t;
static uint64_t nowMs(){return t;}
static bool zslMemAvailableOk(void*,void*){return ++reads==1;}
#define property_get_int32(a,b) 0
#define talkman_zsl_clamp_lag_ms(a) (a)
'''+snippet(hal,'int32_t talkmanZslAppLag()', 'bool talkmanArcHalLscEnabled')+'''
int main(){
 for(t=100;t<1100;t++)assert(talkmanZslAppLag()==0);
 assert(reads==1);assert(talkmanZslAppLag()==-1);assert(reads==2);
 t=2099;assert(talkmanZslAppLag()==-1 && reads==2);
 t=0;assert(talkmanZslAppLag()==-1 && reads==3);
}
''')
    print('PASS positive/negative cache, expiry and clock reset')
assert 'check==9?1001:10+check' in s and 'r.status=1002;' in s
