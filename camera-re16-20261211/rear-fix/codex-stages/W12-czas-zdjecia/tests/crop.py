from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
c=w.parents[3]/'android-19/device/msft/talkman/camera'
h=c/'QCamera2/HAL3'
stubs=w.parents[1]/'neon-tuning/N6-wejscia-arc/tests/stubs'
with tempfile.TemporaryDirectory() as td:
    t=Path(td)
    (t/'cutils').mkdir()
    (t/'cutils/properties.h').write_text((stubs/'cutils/properties.h').read_text().replace('    if (strstr(k, "arcworker"))','    if (strstr(k,"arcjpegonce")) return 1;\n    if (strstr(k, "arcworker"))'))
    (t/'crop.cpp').write_text('''#include <cassert>
#include <vector>
#include "talkman_arc_hal.cpp"
using namespace qcamera;
int main(int argc,char **argv){
 constexpr unsigned w=4992,h=3744,sw=5344,pitch=w+16;
 std::vector<uint8_t> in(sw*h*3/2),out(pitch*h*3/2+64,0xa5);
 FILE *f=fopen(argv[1],"rb"); assert(f&&fread(in.data(),1,in.size(),f)==in.size());fclose(f);
 TalkmanArcTarget t={}; t.width=w;t.height=h;t.base=out.data();t.yStride=t.uvStride=pitch;
 t.yOffset=16;t.uvOffset=pitch*h+48;
 for (int nv=0;nv<2;nv++) {
   t.nv21=nv;resample(in.data(),sw,h,176,0,w,h,t);
   for(unsigned y=0;y<h*3/2;y++) {
     auto r=t.base+(y<h?t.yOffset:t.uvOffset-pitch*h)+y*pitch;
     for(unsigned x=0;x<w;x++) assert(r[x]==in[sw*y+176+(x^(y>=h?nv:0))]);
     for(unsigned x=w;x<pitch;x++) assert(r[x]==0xa5);
   }
 }
 puts("PASS E8 vs HAL exact 4992x3744 window, Y/UV, NV12 and NV21, padded strides");
}''')
    subprocess.run(['g++','-std=c++14','-O1','-fsanitize=address,undefined','-no-pie','-I',h,'-I',t,'-I',stubs,t/'crop.cpp','-o',t/'crop'],check=True)
    subprocess.run([t/'crop',w.parent/'F1b-front-turkus/A/frame0-output0.bin'],check=True)
