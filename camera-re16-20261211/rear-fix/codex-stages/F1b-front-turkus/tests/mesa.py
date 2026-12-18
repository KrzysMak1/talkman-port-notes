"""Translate ARM pointers at the EGL/GLES ABI only. Capture the active viewport,
SRV/RTV identities, D3D constants and uploaded texture bytes for each draw."""
import ctypes as C
import re, json, struct, os
import numpy as np

P=C.c_void_p
I=C.c_int
class Mesa:
    def __init__(self,vm,gamma):
        self.vm=vm
        self.egl=C.CDLL('libEGL.so.1')
        self.gl=C.CDLL('libGLESv2.so.2')
        self.handles={0:None}
        self.sigs={}
        self.pbo=self.row=self.index=self.upload=0
        self.trace=(vm.out/'passes.jsonl').open('w',buffering=1)
        self.capture=os.getenv('NO_DUMP')!='1'
        for ret,name,sig in re.findall(r'X\((\w+\*?),(gl\w+),\(([^)]*)\)\)',(gamma/'private_d3d11_gles.h').read_text()):
            self.sigs[name]=[] if sig=='void' else sig.split(',')
            getattr(self.gl,name).restype={'void':None,'void*':P}.get(ret,I)
        self.gl.glGetString.restype=C.c_char_p
    def call(self,n):
        if n.startswith('egl'):return self.egl_call(n)
        vm=self.vm
        sig=self.sigs[n]
        r=vm.args(len(sig))
        args=r.copy()
        for i,k in enumerate(sig):
            if '*' not in k:continue
            if k.count('*')==2:
                assert r[1]==1
                args[i]=C.byref(P(vm.host+vm.read(r[i])))
            elif n in ('glVertexAttribPointer','glDrawElementsBaseVertex') or (n=='glReadPixels' and self.pbo):
                args[i]=P(r[i])
            else: args[i]=P(vm.host+r[i]) if r[i] else None
        if n=='glBindBuffer' and r[0]==0x88eb:self.pbo=r[1]
        if n=='glPixelStorei' and r[0]==0xcf2:self.row=r[1]
        if n=='glBindTexture':self.texture=r[1]
        if n=='glTexSubImage2D' and self.capture:
            x,y,w,h,fmt,t,p=r[2:]
            sz={0x1903:1,0x8227:2,0x1908:4}[fmt]*{0x1401:1,0x1403:2,0x1406:4,0x140b:2}[t]
            data=np.ndarray((h,w,sz),np.uint8,vm.memory,p,((self.row or w)*sz,sz,1))
            self.upload+=1
            data.tofile(vm.out/f'u{self.upload:04d}-{self.texture}-{w}x{h}-{fmt:x}-{t:x}.raw')
        result=getattr(self.gl,n)(*args)
        if n=='glMapBufferRange' and result:
            assert r[3]==1
            addr=vm.alloc(r[2])
            C.memmove(vm.host+addr,result,r[2])
            return addr
        if n in ('glDrawElementsBaseVertex','glDrawArrays','glDispatchCompute') and self.capture:
            self.dump(n=='glDispatchCompute')
        return result
    def egl_call(self,n):
        sig={'eglGetDisplay':'h','eglInitialize':'hpp','eglChooseConfig':'hppip',
             'eglCreateContext':'hhhp','eglCreatePbufferSurface':'hhp','eglBindAPI':'i',
             'eglGetError':'','eglMakeCurrent':'hhhh'}[n]
        f=getattr(self.egl,n)
        vm=self.vm
        a=vm.args(len(sig))
        vals=[P(self.handles[x]) if k=='h' else P(vm.host+x) if k=='p' else x for k,x in zip(sig,a)]
        if n=='eglChooseConfig':
            cfg=P()
            vals[2]=C.byref(cfg)
        handle=n.startswith('eglCreate') or n=='eglGetDisplay'
        f.restype=P if handle else I
        result=f(*vals)
        if n=='eglChooseConfig':
            self.handles[2]=cfg.value
            vm.put(a[2],2)
        if n=='eglMakeCurrent':print('GL renderer',self.gl.glGetString(0x1f01))
        if handle and result:
            result,self.handles[len(self.handles)+10]=len(self.handles)+10,result
        return result
    def dump(self,compute):
        vm=self.vm
        g=self.gl
        get=vm.read
        gs=vm.locals['gs']
        stage=gs+228*(2 if compute else 1)
        def sha(p):
            shader=get(p)
            return vm.string(get(get(shader+112))).decode()[:16] if shader else ''
        def view(v):
            res=get(v+100)
            return get(res+60+4*get(v+108)), get(v+104), get(res+68),get(res+72)
        def buf(b):
            start=get(b+88)
            return vm.memory[start:start+get(b+92)].hex()
        def slots(p,func,limit=16):
            return {i:func(get(p+i*4)) for i in range(limit) if get(p+i*4)}
        self.index+=1
        target=stage+196 if compute else gs+684
        xywh=struct.unpack_from('<4i',vm.memory,gs+720)
        row=dict(i=self.index,shader=sha(stage),vs='' if compute else sha(gs),vp=xywh,
                 tex=slots(stage+4,view),cb=slots(stage+132,buf),out=slots(target,view,8),
                 vb=slots(gs+740,buf,1) if not compute else {},upload=self.upload)
        if compute:g.glMemoryBarrier(0xffffffff)
        err=g.glGetError()
        assert not err, (self.index,hex(err))
        prev=I();g.glGetIntegerv(0x8caa,C.byref(prev))
        fbo=I();g.glGenFramebuffers(1,C.byref(fbo))
        g.glBindFramebuffer(0x8ca8,fbo.value)
        for i,(tex,fmt,w,h) in row['out'].items():
            if not compute:x,y,w,h=xywh
            else:x=y=0
            g.glFramebufferTexture2D(0x8ca8,0x8ce0,0xde1,tex,0)
            g.glReadBuffer(0x8ce0)
            assert g.glCheckFramebufferStatus(0x8ca8)==0x8cd5
            channels={2:4,10:4,11:4,16:2,28:4,34:2,35:2,41:1,49:2,54:1,56:1,61:1}[fmt]
            dtype,t=(np.uint8,0x1401) if fmt in (28,49,61) else (np.uint16,0x1403) if fmt in (11,35,56) else (np.float32,0x1406)
            data=np.empty((h,w,4),dtype)
            g.glReadPixels(x,y,w,h,0x1908,t,P(data.ctypes.data))
            err=g.glGetError()
            assert not err,(self.index,hex(err),fmt)
            np.save(vm.out/f'p{self.index:04d}-{i}.npy',data[:,:,:channels])
        g.glBindFramebuffer(0x8ca8,prev.value)
        g.glDeleteFramebuffers(1,C.byref(fbo))
        print(json.dumps(row),file=self.trace)
        if self.index<=30 or self.index%100==0:print('pass',self.index,row['shader'],xywh,row['out'])
