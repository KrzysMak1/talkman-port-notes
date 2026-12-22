from pathlib import Path
import sys, struct, tempfile, hashlib
from scaler import configure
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
env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',b'TALKMAN_ARC_ZOOM':b'2.000000,640,480'}
with tempfile.TemporaryDirectory() as td:
    dest=Path(td)
    w=Render(camera/'rom/talkman-icaros-gpu',dest,files,env)
    assert w.run()==0
    data=(dest/'lowres.bin').read_bytes()
    assert len(data)==640*480*3//2
    assert hashlib.sha256(data).hexdigest()=='00264a99c8bc423a1e2a97980ac01b89deb2eb4089aabfb7fcb198858ac86e4e'
    print('NV12',len(data),hashlib.sha256(data).hexdigest())
    if len(sys.argv)>1:Path(sys.argv[1]).write_bytes(data)
