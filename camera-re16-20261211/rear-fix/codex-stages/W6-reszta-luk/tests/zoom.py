from pathlib import Path
import tempfile,subprocess,re
hal=Path('android-19/device/msft/talkman/camera/QCamera2/HAL3')
src=(hal/'talkman_arc_hal.cpp').read_text()
fn=src[src.index('bool fovRect('):src.index('void dropZslLocked()')]
log=Path('camera-re16-20261211/phone/AFZOOM-20261219.logcat.txt').read_text()
cases=re.findall(r'ARC_APPLIED .*?zoom=([.0-9]+) window=\[(\d+),(\d+)\]\[(\d+),(\d+)\]',log)
assert len(cases)==3
test='''
#include <stdint.h>
#include <cassert>
#include <cmath>
#include <algorithm>
'''+fn+'''
int main(){
 uint32_t x,y,w,h;
'''
for (zoom,x,y,right,bottom),cw,ch in zip(cases,[4992,2368,1250],[3744,1776,938]):
    test+=f'''
 assert(fovRect(0,4992,3744,x,y,w,h));
 float z{cw}=rearArcZoom((5344-{cw})/2,(3744-{ch})/2,{cw},{ch});
 assert(fabsf(z{cw}-{zoom}f)<0.00001f);
 assert(zoomArcRect(z{cw},x,y,w,h));
 assert(x=={x} && y=={y} && x+w=={right} && y+h=={bottom});
'''
test+='''
 assert(!rearArcZoom(0,0,1000,1000));
 assert(!rearArcZoom(2670,0,4,3744));
 assert(!rearArcZoom(1672,872,2000,2000));
 assert(rearArcZoom(0,368,5344,3008)==1.f);
 assert(!rearArcZoom(-1,0,5344,3744));
 assert(!rearArcZoom(0,0,0,0));
 assert(!rearArcZoom(0,0,2147483647,3744));
 assert(!rearArcZoom(2670,1870,4,4));
 assert(!zoomArcRect(0,x,y,w,h) && !zoomArcRect(NAN,x,y,w,h));
 assert(fovRect(0,1920,1080,x,y,w,h) && zoomArcRect(2,x,y,w,h));
 assert(x==1336 && y==1120 && w==2672 && h==1504);
}'''
with tempfile.TemporaryDirectory() as t:
    subprocess.run(['c++','-std=c++14','-fsanitize=undefined','-fno-sanitize-recover=all','-x','c++','-','-o',t+'/zoom'],input=test,text=True,check=True)
    subprocess.run([t+'/zoom'],check=True)
print('PASS AFZOOM 3/3, 16:9, invalid/off-centre and overflow')
