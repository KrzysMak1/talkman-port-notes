"""Call the installed service's ARM code, then the F1b Analyzer + Mesa."""
from analyze import monitor,analyze
from worker import Worker,work,vendor,camera,scene,R0,SP,LR,PC,done
from fixtures import other,gain_map,dng_pixels,grid
from pathlib import Path
import numpy as np
import struct,sys,hashlib,os
from unicorn import UC_HOOK_CODE
stage=Path(__file__).resolve().parents[1]
b=stage.parent/'F1b-front-turkus'
elf=vendor.parents[2]/'symbols/vendor/bin/talkman-icarosd'
def load(front):
    env={b'TALKMAN_VCOMP_THREADS':b'1',b'TALKMAN_ARC_INPUTS':b'1',b'TALKMAN_ISP_DG_Q8':b'256',
         b'TALKMAN_ARC_WIN_3A':b'1',b'TALKMAN_ARC_LSC_FD':b'11'}
    files={b'icaros':(vendor/'windows-icaros-mapped.bin').read_bytes(),
           b'crt':(vendor/'windows-crt-mapped.bin').read_bytes()}
    if front:
        p=scene/'FA-przod-wszystko'
        dng=p/'IMG_20261217_185646.dng'
        files.update({b'dcc':(vendor/'windows-front.dcc').read_bytes(),
              b'nvm':(work/'camera-lsc-20261105/private/front-owner-parsed-nvm.bin').read_bytes(),
              b'factory':(vendor/'windows-factory-front.bin').read_bytes(),
              b'packet':(p/'arc-dump-front.packet').read_bytes(),
              b'lsc':gain_map(dng).tobytes()})
        assert files[b'packet'][56:]==dng_pixels(dng)
    else:
        other(scene,files,env,work,vendor,'A')
    return files,env

class IQ(Worker):
    def call(self,n,a,b,c,d):
        if n=='pwrite':
            assert (a,c,d)==(16,8,48)
            self.write_gains=self.memory[b:b+8]
            return c
        if n=='mmap' and a==0x400000:
            self.map(a,b)
            return a
        if n in ('open','__open_2'):
            assert self.string(a)==self.nvmname
            self.offset=0
            return 9
        if n in ('fstat','fstat64'):
            assert a==9
            self.memory[b:b+104]=bytes(104); self.put(b+16,0o100640)
            struct.pack_into('<Q',self.memory,b+48,len(self.files[b'nvm']))
            return 0
        if n in ('read','__read_chk'):
            assert a==9
            z=self.files[b'nvm'][self.offset:self.offset+c]
            self.memory[b:b+len(z)]=z
            self.offset+=len(z)
            return len(z)
        if n=='close':return 0
        if n=='vsnprintf':
            fmt=self.string(c)
            z=fmt % self.read(d)
            assert len(z)<b
            self.memory[a:a+len(z)+1]=z+b'\0'
            return len(z)
        if n=='__system_property_get':
            name=self.string(a)
            value={b'persist.vendor.camera.talkman.re16.srgb':b'1',b'persist.vendor.camera.talkman.re16.wbcap':b'1',b'ro.board.platform':b'msm8992'}.get(name,b'')
            if os.environ.get('F8_DEFAULT_CAP')=='1' and name.startswith(b'persist.'):value=b''
            self.memory[b:b+len(value)+1]=value+b'\0'
            return len(value)
        return super().call(n,a,b,c,d)
    def bind(self,front,files,env,control):
        folder=scene/('FA-przod-wszystko' if front else 'A-wszystko')
        dng=(folder/('dngwin-meta-front.bin' if front else 'dngwin-meta-rear.bin')).read_bytes()
        assert dng[:4]==b'DWM1' and len(dng)==1296
        raw=files[b'packet']
        ts,=struct.unpack_from('<Q',raw,40)
        records=[struct.unpack_from('<IIQII',dng,i) for i in range(16,len(dng),80)]
        [(valid,flags,_,ag,dg)]=[r for r in records if r[2]==ts]
        assert valid and flags&1
        import re
        log=(folder/'logcat.txt').read_text(errors='replace')
        et,iso=map(int,re.findall(r'ARC_RAW_SIGNAL camera=%d exposure_ns=(\d+) iso=(\d+)'%front,log)[-1])
        assert 'raw_ns=%s'%ts in log
        if control:ag//=2 # synthetic perturbation, never mark as register evidence
        print('DWM1 camera',front,'ts',ts,'et',et,'iso',iso,'Q8',ag,dg,'control',control)
        # Reconstruct the v1 request before the in-place gain write. Both
        # archives predate driver-frame logging. 1 is a test serial only.
        head=raw[:48]+bytes(8)
        hd=self.store(head)
        addr=self.locals['arc_frames']
        for shift in (1,0):
            self.w(SP,0x801ff000);self.w(LR,done|1)
            struct.pack_into('<QQ8I',self.memory,addr,ts+shift,et,0x31463341,front,1,iso,ag,dg,0,0)
            for i,v in enumerate((16,front,hd)):self.w(R0+i,v)
            self.u.emu_start(self.locals['arc_bind_frame'],done,count=100000)
            assert self.r(PC)==done and self.r(R0)==1-shift
            if shift:
                assert self.memory[hd:hd+56]==head and not hasattr(self,'write_gains')
                assert self.read(self.locals['isp_n'])==0
        assert self.write_gains==struct.pack('<II',ag,dg)==self.memory[hd+48:hd+56]
        assert self.read(self.locals['isp_n'])==1
        files[b'packet']=raw[:48]+self.write_gains+raw[56:]
        self.files[b'packet']=files[b'packet']
        env[b'TALKMAN_ISP_DG_Q8']=str(self.read(self.locals['isp_q8'])).encode()
    def compute(self,front):
        self.nvmname=b'/data/vendor/camera/windows-owner-'+(b'front-' if front else b'')+b'parsed-nvm.bin'
        self.files[b'/vendor/etc/camera/windows-iq-mapped.bin']=(vendor/'windows-iq-mapped.bin').read_bytes()
        self.files[b'/vendor/etc/camera/windows-'+(b'front' if front else b'rear')+b'.dcc']=self.files[b'dcc']
        data=self.store(self.files[b'packet'])
        dst=self.alloc(3536)
        self.w(SP,0x801ff000);self.w(LR,done|1)
        for i,v in enumerate((front,data,data+56,dst)):self.w(R0+i,v)
        hits=[]
        def record(u,pc,size,user):
            hits.append(pc)
            if pc==0x4d5420:self.mesh=self.r(R0)+0x5c
        for pc in (0x493368,0x493a2c,0x4977b8,0x4d5420):
            self.u.hook_add(UC_HOOK_CODE,record,begin=pc,end=pc)
        try:
            self.u.emu_start(self.locals['arc_compute_lsc'],done,count=1500000000)
        finally:
            print('ARM IQ',front,hex(self.r(PC)),hex(self.r(LR)),self.last,'rc',self.r(R0),'hits',list(map(hex,hits)))
        assert self.r(PC)==done and self.r(R0)==0
        assert hits==[0x493368,0x493a2c,0x4977b8,0x4d5420]
        self.direct={}
        for i,ch in enumerate(('R','Gr','B','Gb')):
            ptr=self.read(self.mesh+0x2c+4*i)
            self.direct[ch]=self.memory[ptr:ptr+884]
        return self.memory[dst:dst+3536]
def run(out,front,variant):
    out.mkdir(exist_ok=True,parents=True)
    files,env=load(front)
    if variant!='before':
        iq=IQ(elf,out,files.copy(),{})
        if variant in ('after','control'):iq.bind(front,files,env,variant=='control')
        lsc=iq.compute(front)
        def arr(x):return np.frombuffer(x,'<f').reshape(-1,4)
        print('LSC range',arr(lsc).min(0),arr(lsc).max(0),'delta max',abs(arr(lsc)-arr(files[b'lsc'])).max())
        (out/'lsc.f32').write_bytes(lsc)
        files[b'lsc']=lsc
        if variant=='grid':return
    vm=Worker(camera/'rom/talkman-icaros-direct-analyzer',out,files,env)
    trace=monitor(vm)
    rc=vm.run()
    assert rc==0
    nv=(out/'frame0-output0.bin').read_bytes()
    k=(out/'frame0-output0-metadata.kurre').read_bytes()
    if variant=='before':
        assert nv==(b/('FA-fixed' if front else 'A-check')/'frame0-output0.bin').read_bytes()
    else:
        for ch,plane in iq.direct.items():
            key=b'LSC.Gain'+ch.encode()+b'\0'
            pos=k.index(key)+len(key)+52
            assert k[pos:pos+884]==plane,ch
        print('PASS 884 qccamcore floats at Icaros LSC keys, orientation verified')
    assert b'GridExists\0\1' in k and np.isfinite(grid(k)).all()
    analyze(out,files,env,nv,k,trace)
    print('NV12',len(nv),hashlib.sha256(nv).hexdigest())
if __name__=='__main__':run(Path(sys.argv[1]),int(sys.argv[2]),sys.argv[3])
