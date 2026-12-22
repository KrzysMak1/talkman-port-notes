"""Both DCCs, the whole Icaros CalculateVibranceStrength function, no stubs."""
import ctypes as C
import random, struct, sys
from pathlib import Path
root=Path(__file__).resolve().parents[4]
sys.path[:0]=[str(root/'.pylib'),str(root/'v2/tests')]
from pe_unicorn_v2 import ArmPeEmulator,BIN_ICAROS,WORK,UC_ARM_REG_PC
e=ArmPeEmulator(BIN_ICAROS)
obj,table,out=e.alloc(128),e.alloc(0x600),e.alloc(8)
e.write_u32(obj+0x54,table)
fn=C.CDLL(sys.argv[1]).color
fn.argtypes=[C.c_uint]*4+[C.POINTER(C.c_float)]
fn.restype=C.c_uint
rng=random.Random(950)
pairs=[(256,x+k) for x in [256,512,1024,2048,4096,8192,16384,32768] for k in (0,1,-1) if x+k>=256]
pairs+=[(4096,65535),(2047,513),(257,2041)]+[(rng.randint(256,4096),rng.randint(256,5000)) for _ in range(512)]
for cam,(name,offset) in enumerate([('rear',0x2ea92),('front',0xbd06)]):
    data=(WORK/f'android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{name}.dcc').read_bytes()[offset+712:offset+761]
    assert data[0]==8
    e.write_u32(table+0x574,data[0])
    for i in range(3):
        e.write_u32(table+0x578+4*i,e.alloc(16,data[1+16*i:17+16*i]))
    diff=legacy=0
    for a,d in pairs:
        e.write(out,b'\xff'*8)
        assert e.call(0x100cf1e8,(obj,a,d,out),(out+4,))==0
        assert e.mu.reg_read(UC_ARM_REG_PC)==0x7fff0000
        expected=struct.pack('<ff',e.read(out,1)[0]/100,e.read(out+4,1)[0]/100)
        prev=(C.c_float*3)()
        for active in (0,1,0):
            arr=(C.c_float*3)()
            assert fn(cam,a,d,active,arr)==a*d>>8
            if active:
                assert arr[2]==prev[2]
                if bytes(arr)[:8]!=expected:
                    if not diff: print('first mismatch',cam,a,d,list(arr),struct.unpack('<ff',expected))
                    diff+=1
            elif prev[0]: assert bytes(prev)==bytes(arr)
            else:
                prev=arr
                legacy+=int(bytes(prev)[:8]!=expected)
    print(name,len(pairs),'legacy mismatches',legacy,'enabled mismatches',diff)
    assert legacy>0 and diff==0
