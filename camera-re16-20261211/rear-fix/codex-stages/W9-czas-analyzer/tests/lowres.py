from pathlib import Path
import sys, struct, tempfile, hashlib
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'F1b-front-turkus/tests'))
from worker import Worker,work,vendor,scene,camera,SP
from fixtures import other
class Render(Worker):
    def call(self,n,a,b,c,d):
        n=n.removesuffix('_unlocked')
        if n=='sscanf' and self.string(b)==b'%f,%u,%u':
            zoom,w,h=self.string(a).split(b',')
            self.memory[c:c+4]=struct.pack('<f',float(zoom))
            self.put(d,int(w));self.put(self.read(self.r(SP)),int(h));return 3
        if n=='fopen' and self.string(b)!=b'rb':
            key=Path(self.string(a).decode()).name
            k=self.alloc(4)
            self.fp[k]=open(self.out/key,'xb')
            return k
        return super().call(n,a,b,c,d)

files={b'icaros':(vendor/'windows-icaros-mapped.bin').read_bytes(),b'crt':(vendor/'windows-crt-mapped.bin').read_bytes()}
other(scene,files,{},work,vendor,'A')
# Flat bright square on dark Bayer. Measure both projected sides independently.
raw=np.full((3744,5344),100,dtype="<u2")
raw[1472:2272,2272:3072]=700
files[b"packet"]=files[b"packet"][:56]+raw.tobytes()
env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',b'TALKMAN_ARC_ZOOM':b'2.000000,1920,1344'}
with tempfile.TemporaryDirectory() as td:
    dest=Path(td)
    w=Render(camera/'rom/talkman-icaros-gpu',dest,files,env)
    assert w.run()==0
    data=(dest/'lowres.bin').read_bytes()
    assert len(data)==1920*1344*3//2
    y=np.frombuffer(data,'u1',1920*1344).reshape(1344,1920)[132:1212]
    def span(line):
        dark,light=np.median(line[:90]),np.median(line[len(line)//2-50:len(line)//2+50])
        assert light-dark>30,(light,dark)
        edges=np.where(line>(dark+light)/2)[0]
        print('edges',edges[0],edges[-1],'levels',dark,light)
        return edges[-1]-edges[0]+1
    dx,dy=span(y[540]),span(y[:,960])
    print('square 800px projected',dx,dy,'ratio',dx/dy)
    assert abs(dx-dy)<5 and 565<=dx<=625
