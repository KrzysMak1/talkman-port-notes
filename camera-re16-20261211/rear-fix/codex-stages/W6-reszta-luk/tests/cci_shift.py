"""Run the W1 register decoder from the N6 patch in isolation, with and without W6."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
src=(w.parents[1]/'neon-tuning/N6-wejscia-arc/pending/kernel-cci-sof-ack.patch').read_text()
path=src.splitlines()[1].split(' b/')[1]
chunk='\n'*103+''.join(line[1:] for line in src.split('@@')[2].splitlines(True) if line.startswith((' ','+')))
wr=Path('android-19/device/msft/talkman/camera/sensors/imx230_long_exposure/imx230_longexp_wrapper.c')
assert '{0x3028, (uint16_t)shift, 0}' in wr.read_text()
with tempfile.TemporaryDirectory() as t:
    f=Path(t)/path
    f.parent.mkdir(parents=True)
    f.write_text(chunk)
    for fixed in [False, True]:
        if fixed:
            subprocess.run(['patch','-s','-F0','-p1','-d',t],input=(w/'pending/cci-imx230-shift.patch').read_bytes(),check=True)
        s=f.read_text()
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
print('PASS W1 decoder reproduced missing 0x3028, pending W6 shifts 0..7, front unchanged')
