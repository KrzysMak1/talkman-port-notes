"""Archived A/FA RAW, synthetic WB preset. Compare compiled daemon against
direct injection at WinCore Run3A's settings input, including full 17x13 mesh."""
import sys,os,struct,tempfile,hashlib
from pathlib import Path
w=Path(__file__).resolve().parents[1]
sys.path[:0]=[str(w.parent/x/'tests') for x in ('F8-arc-wejscia','F1b-front-turkus')]
from replay import load,IQ,elf,R0,UC_HOOK_CODE
class Probe(IQ):
    def call(self,n,a,b,c,d):
        if n=='__system_property_get' and self.string(a)==b'persist.vendor.camera.talkman.re16.arclscwb':
            self.memory[b:b+2]=bytes([48+int(self.active),0])
            return 1
        return super().call(n,a,b,c,d)
def run(front,mode,active,oracle=False,delta=0,wb=None):
    files,env=load(front)
    raw=bytearray(files[b'packet'])
    h=list(struct.unpack_from('<14I',raw))
    h[8]=0xe5000000|((mode+1)<<12)|(h[8]&4095)
    struct.pack_into('<14I',raw,0,*h)
    files[b'packet']=bytes(raw)
    with tempfile.TemporaryDirectory() as td:
        x=Probe(elf,Path(td),files,{})
        x.active=active
        addr=x.locals['wmgr_active_f2']
        x.put(x.locals['wmgr_active_f2_valid'],1)
        struct.pack_into('<QQ8I8BII',x.memory,addr,(h[10]+(h[11]<<32))+delta,h[7]*1000,
            0x32463341,front,71,h[8]&4095,h[12],h[13],256,16,1,0,0,mode if wb is None else wb,0,0,7,0,0,0)
        seen=[]
        def record(u,pc,size,user):
            ptr=x.r(R0+2)
            if oracle:x.put(ptr,mode)
            seen.append(x.read(ptr))
        x.u.hook_add(UC_HOOK_CODE,record,begin=0x4977b8,end=0x4977b8)
        grid=x.compute(front)
        want=mode if oracle or (active and delta==0 and wb is None and 1<=mode<=4) else 0
        print('cam',front,'preset',mode,'oracle',oracle,'expected',want,'got',seen,'mesh',hashlib.sha256(grid).hexdigest()[:16],flush=True)
        assert seen==[want] and len(grid)==3536
        return grid
for front in (0,1):
    for mode in (3,1,2,4):
        assert run(front,mode,True)==run(front,mode,False,True)
    base=run(front,3,False)
    for args in [(3,1,None),(3,0,4),(5,0,None),(0,0,None)]:
        assert run(front,args[0],True,False,*args[1:])==base
print('PASS A/FA, 8 preset grids vs original WinCore, disabled, AUTO, mismatched time/preset and mode 5')
