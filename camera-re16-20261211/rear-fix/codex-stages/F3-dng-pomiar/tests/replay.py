"""Run F1b's loader. Extend its libc ABI with real host memfd output and a timer origin."""
import time,os,sys,struct,hashlib
from pathlib import Path
stage=Path(__file__).resolve().parents[1]
f1b=stage.parent/'F1b-front-turkus'
sys.path.insert(0,str(f1b/'tests'))
import worker
if os.getenv('GL_DETAIL')=='1':
    from gl_detail import Profiled
    worker.Mesa=Profiled
class Timed(worker.Worker):
    def __init__(self,path,out,files,env):
        self.fd=os.memfd_create('nv12')
        env[b'TALKMAN_ARC_START_US']=os.environ['ORIGIN'].encode()
        env[b'TALKMAN_ARC_OUTPUT_FD']=b'12'
        env[b'TALKMAN_D3D11_TRACE']=b'0'
        super().__init__(path,out,files,env)
        self.err=self.alloc(4)
    def call(self,n,a,b,c,d):
        if n=='printf' and hasattr(self.gl,'report') and self.string(a).startswith(b'ORIGINAL_ENGINE_INIT'):
            print('Mesa by end of init',self.gl.count['glCompileShader'],self.gl.count['glLinkProgram'])
        if n=='strtoull':
            v=int(self.string(a))
            self.w(worker.R0+1,v>>32)
            return v
        if n=='__errno':return self.err
        if n=='pwrite':
            assert a==12
            return os.pwrite(self.fd,memoryview(self.memory)[b:b+c],d)
        return super().call(n,a,b,c,d)
    def run(self):
        rc=super().run()
        if rc:return rc
        if hasattr(self.gl,'report'):self.gl.report()
        w,h=struct.unpack_from('<II',self.files[b'packet'],8)
        pixels=os.pread(self.fd,w*h*3//2,0)
        ref=f1b/('A' if w==5344 else 'FA-fixed')/'frame0-output0.bin'
        assert pixels==ref.read_bytes() and os.fstat(self.fd).st_size==len(pixels)
        print('NV12',hashlib.sha256(pixels).hexdigest())
        from PIL import Image
        import numpy as np
        j=os.memfd_create('jpeg')
        with os.fdopen(j,'wb') as out:
            t=time.monotonic_ns()
            yuv=np.empty((h,w,3),dtype=np.uint8)
            yuv[:,:,0]=np.frombuffer(pixels,'u1',w*h).reshape(h,w)
            yuv[:,:,1:]=np.frombuffer(pixels,'u1',offset=w*h).reshape(h//2,w//2,2).repeat(2,0).repeat(2,1)
            Image.frombytes('YCbCr',(w,h),yuv.tobytes()).save(out,'JPEG',quality=95,subsampling=2)
            out.flush()
            print('HOST jpeg_us=%d bytes=%d'%((time.monotonic_ns()-t)//1000,out.tell()))
            assert os.pread(j,2,0)==b'\xff\xd8' and os.pread(j,2,out.tell()-2)==b'\xff\xd9'
        return rc
worker.Worker=Timed
sys.exit(worker.main())
