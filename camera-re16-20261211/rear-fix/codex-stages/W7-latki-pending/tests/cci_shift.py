"""W6 cci_shift.py with the original and integrated kernel files as inputs."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
path=Path("android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c")
wr=Path('android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c')
assert '{0x3028, (uint16_t)shift, 0}' in wr.read_text()
with tempfile.TemporaryDirectory() as t:
    for fixed,f in [(False,w/'orig'/path),(True,path)]:
        s=f.read_text().split('static void talkman_cci_ack_after_write(',1)[1]
        body=s[s.index('for (i = 0; i < size; i++)'):s.index('if (!hold_rel || !lines)')]
        test='''
#include <assert.h>
int main(void) {
 for (int cam=0; cam<2; cam++) for (int n=0;n<8;n++) {
    struct reg { unsigned reg_addr,reg_data; } regs[]={
       {0x0104,1},{0x3028,n},{0x0202,11},{0x0203,165},{0x0104,0}};
    unsigned i,ag=0,dg=0,lines=0,shift=0,hold_rel=0,size=5;
    '''+body+'''
    assert(hold_rel && lines==2981 && !ag && !dg);
    assert(shift==(FIXED && !cam?n:0));
 }
}'''
        subprocess.run(['cc','-std=c11','-DFIXED='+str(int(fixed)),'-x','c','-','-o',t+'/case'],input=test,text=True,check=True)
        subprocess.run([t+'/case'],check=True)
print('PASS W1 decoder reproduced missing 0x3028, integrated W7 shifts 0..7, front unchanged')
