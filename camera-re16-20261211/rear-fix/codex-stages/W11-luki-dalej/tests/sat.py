"""Actual legacy bridge expressions vs R1 at Icaros CalculateVibranceStrength -> knee lookup."""
from pathlib import Path
import tempfile,ctypes as ct,subprocess,sys,random,struct
w=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(w/'scripts'))
from arm import e,WORK,CAM,UC_ARM_REG_R1,UC_ARM_REG_PC,UC_HOOK_CODE
color=CAM/'windows_color'
src=(color/'windows_color_bridge.c').read_text()
legacy=src[src.index(' }else if(!yboost){')+len(' }else if(!yboost){'):src.index(' memcpy((uint8_t *)copied_awb+0x154')].rstrip()[:-1]
copy=next(line for line in src.splitlines() if 'state+0xcec,' in line)
with tempfile.TemporaryDirectory() as td:
    path=Path(td)/'test.c'
    path.write_text('''
#include "windows_saturation.h"
#include <string.h>
#define PROP_VALUE_MAX 92
static int active;
static int __system_property_get(const char *k,char *v){
 strcpy(v,strstr(k,".winsat") || (active && strstr(k,".satq8"))?"1":"0");return 1;
}
unsigned probe(unsigned sensor,unsigned a,unsigned d,int flag,float *out){
 active=flag;
 uint64_t components=((uint64_t)a<<32)|d;
 float native_matrix[9]={1,0,0,0,1,0,0,0,1},base_matrix[9],saturation=1;
 memcpy(base_matrix,native_matrix,sizeof(base_matrix));
 unsigned got=0;
 unsigned char state[0xcec+36];
 int original_gain=1,re16_vib=0,re16_srgb=0;
''' + src[src.index(' float saturation=1;')+len(' float saturation=1;'):src.index(' int yboost=yboost_enabled();')] + legacy.replace('saturation=windows_sat_gain','got=total;saturation=windows_sat_gain') + copy + '''
 memcpy(out,state+0xcec,36);memcpy(out+9,native_matrix,36);return got;
}
''')
    subprocess.run(['cc','-I',color,'-shared','-fPIC','-O2','-Wall','-Werror',path,'-o',path.with_suffix('.so')],check=True)
    fn=ct.CDLL(str(path.with_suffix('.so'))).probe
    obj,table,out=e.alloc(128),e.alloc(0x600),e.alloc(8)
    e.write_u32(obj+0x54,table)
    q=[]
    e.mu.hook_add(UC_HOOK_CODE,lambda cpu,*_:q.append(cpu.reg_read(UC_ARM_REG_R1)),begin=0x100ce068,end=0x100ce068)
    rng=random.Random(950)
    pairs=[(257,2041),(2047,513),(4096,65535)]+[(rng.randint(256,4096),rng.randint(256,5000)) for _ in range(1024)]
    identity=struct.pack('9f',1,0,0,0,1,0,0,0,1)
    for cam,(name,offset) in enumerate([('rear',0x2ea92),('front',0xbd06)]):
        data=(WORK/f'android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{name}.dcc').read_bytes()[offset+712:offset+761]
        e.write_u32(table+0x574,data[0])
        for i in range(3):e.write_u32(table+0x578+4*i,e.alloc(16,data[1+16*i:17+16*i]))
        errors=[0,0]; leak=[0,0]
        for a,d in pairs:
            q.clear()
            assert e.call(0x100cf1e8,(obj,a,d,out),(out+4,))==0
            assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000 and len(q)==2 and q[0]==q[1]
            for active in (0,1,0):
                buf=(ct.c_float*18)()
                got=fn(cam,a,d,active,buf)
                if not active:
                    assert got==(a*d+128)//256 and bytes(buf)[:36]==bytes(buf)[36:]
                errors[active]+=int(got!=q[0]);leak[active]+=int(bytes(buf)[:36]!=identity)
        print(name,len(pairs),'Q8 errors OFF twice/ON',errors,'CCM changed OFF twice/ON',leak)
        assert errors[0] and leak[0] and not errors[1] and not leak[1]
