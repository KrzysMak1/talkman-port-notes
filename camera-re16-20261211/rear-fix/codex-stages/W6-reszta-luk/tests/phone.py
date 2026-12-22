"""Replay only the recorded phone series and the production gate expressions."""
import re,subprocess,tempfile
from pathlib import Path
w=Path(__file__).resolve().parents[1]
p=w.parents[2]/'phone'
d=Path('android-19/device/msft/talkman/camera')
logs=[f for pattern in ['X*logcat*','AFZOOM*logcat*','AEDARK*logcat*'] for f in p.glob(pattern)]
offsets=[]
for f in logs:
    log=f.read_text(errors='replace')
    offsets+=re.findall(r'RE16_SRGB_IOCTL [^\n]+? off=([0-9a-f/]+)',log)
    if f.name.startswith(('AFZOOM','AEDARK')):
        invalid=[i for i,line in enumerate(log.splitlines(),1) if 'invalid crop info' in line]
        print(f.name,'invalid crop',invalid)
    if f.name.startswith('AFZOOM'):
        assert invalid==[4824]
        assert log.index('invalid crop info') < log.index('ORIGINAL_AF_CROP')
assert len(offsets)>=788 and '000/000/000' not in offsets
print('PASS sRGB',len(offsets),'nonzero',offsets.count('7f0/7f0/7f0'),'7f0')
assert 'capQ8=8189' in (p/'X3c-wbcap.logcat.txt').read_text()
assert 'meminfo-unreadable' in (p/'X8a-worker1.logcat.txt').read_text()
src=(d/'windows_gamma/isp_ioctl_observer.c').read_text()
gate=src[src.index(' int vib_on=re16_ioctl_prop_on'):src.index(' int abfoff_on=re16_ioctl_prop_on')]
with tempfile.TemporaryDirectory() as t:
    subprocess.run(['cc','-std=c11','-x','c','-','-o',t+'/gate'],input='''
#include <string.h>
#define TALKMAN_RE16_VIBRANCE_PROP "v"
#define TALKMAN_RE16_SRGB_PROP "s"
#define TALKMAN_RE16_LA40_PROP "a"
#define TALKMAN_LTMWIN_PROP "l"
#define TALKMAN_RE16_LTMHW_PROP "h"
static int mask;
static int re16_ioctl_prop_on(const char *s){
 if(!strcmp(s,"persist.vendor.camera.talkman.re16.yboost"))return mask&2;
 return *s=='v'?mask&1:*s=='l'?mask&4:*s=='h'?mask&8:0;
}
int main(){for(mask=0;mask<16;mask++){
'''+gate+'''
if (!!vib_on!=((mask&3)==1) || !!ltmhw_on!=((mask&12)==8)) return 1;
}}''',text=True,check=True)
    subprocess.run([t+'/gate'],check=True)
print('PASS 16 combinations of YBoost/Vibrance and LTM gates')
