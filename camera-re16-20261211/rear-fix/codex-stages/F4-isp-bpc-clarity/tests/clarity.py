"""Recompute the original pass from captured textures, then check NV12 GLES."""
import json,os,struct,sys,subprocess
from pathlib import Path
import numpy as np
stage=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(stage.parents[2]/'v2/tests'))
from pe_unicorn_v2 import ArmPeEmulator,BIN_ICAROS,WORK,UC_ARM_REG_R0,UC_ARM_REG_R1,UC_ARM_REG_R2,UC_ARM_REG_R3,UC_ARM_REG_R6,UC_ARM_REG_PC

def params(front):
    name,offset=('front',0xbd06+888) if front else ('rear',0x2ea92+930)
    dcc=WORK/f'android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-{name}.dcc'
    amount,face=dcc.read_bytes()[offset:offset+2]
    e=ArmPeEmulator(BIN_ICAROS)
    obj=e.alloc(0x200)
    e.write_u32(obj+0x188,amount)
    e.write_u32(obj+0x18c,face)
    e.mu.reg_write(UC_ARM_REG_R6,obj)
    values={}
    def capture(u):
        key=e.read(u.reg_read(UC_ARM_REG_R1),32).split(b'\0')[0].decode()
        assert u.reg_read(UC_ARM_REG_R3)==4 and key not in values
        values[key]=e.read_f32(u.reg_read(UC_ARM_REG_R2))
        u.reg_write(UC_ARM_REG_R0,0)
    e.hook_fn(0x10181a5c,capture)
    e.call(0x1017191e,stop_va=0x1017193e)
    assert e.mu.reg_read(UC_ARM_REG_PC)==0x1017193e and len(values)==11
    return list(values.values())

def bilinear(a,x,y):
    x=np.clip(x,0,a.shape[1]-1)
    y=np.clip(y,0,a.shape[0]-1)
    i,j=x.astype(int),y.astype(int)
    k,l=np.minimum(i+1,a.shape[1]-1),np.minimum(j+1,a.shape[0]-1)
    fx,fy=x-i,y-j
    return (a[j,i]*(1-fx)+a[j,k]*fx)*(1-fy)+(a[l,i]*(1-fx)+a[l,k]*fx)*fy

def shader(y,u,v,g,p):
    cu,cv,s,c,mx,my,low,high,r,amount,mid=p
    u,v=u-cu,v-cv
    a,b=c*u-s*v,s*u+c*v
    dist=np.maximum(0,abs(a)-mx-.25*b)**2+np.maximum(0,abs(.5*b)-my)**2
    weight=np.clip(2048*dist-r,0,high-low)+low
    t=np.pad(y,1,mode='edge')
    b=(t[:,:-2]+2*t[:,1:-1]+t[:,2:])/4
    blur=(b[:-2]+2*b[1:-1]+b[2:])/4
    return np.clip(y+2*amount*weight*(mid-abs(blur-mid))*(blur-g),0,1)

root=Path(sys.argv[1])
for front,scene in enumerate(('A','FA')):
    path=root/scene
    row=json.loads((path/'passes.jsonl').read_text().splitlines()[14])
    assert row['shader']=='24e6f5488bcb14c0'
    p=params(front)
    assert struct.pack('<11f',*p)==bytes.fromhex(row['cb']['0'])[16:60]
    y,uv,out=[np.load(path/(n+'.npy')) for n in ('p0014-0','p0014-1','p0015-0')]
    y,out=y[:,:,0],out[:,:,0]
    gy,gx=y.shape
    grid=np.fromfile(next(path.glob('u*-8-72x54-*.raw')),np.uint16).reshape(54,72)/65535
    ax,ay,bx,by=json.loads((path/'vs.json').read_text())
    x=(np.arange(gx)+.5)/gx
    t=(np.arange(gy)[:,None]+.5)/gy
    sampled=bilinear(grid,(ax*x+bx)*72-.5,(ay*t+by)*54-.5)
    pred=shader(y,uv[:,:,0],uv[:,:,1],sampled,p)
    err=abs(pred-out)
    print(scene,'params',p,'pass15 pixels',y.size,'MAE/max',err.mean(),err.max(),flush=True)
    assert err.max()<1/2048 and err.mean()<0.00025
    # Feed saved NV12 back through the same GPU class as HAL3. Crop a
    # non-aligned area, with the VENUS stride and extra UV padding.
    fullw,fullh=(2592,1944) if front else (5344,3744)
    raw=np.fromfile(stage.parent/'F1b-front-turkus'/('FA-fixed' if front else 'A')/'frame0-output0.bin',np.uint8)
    w,h=(720,406) if front else (1440,1080)
    stride,rows=(w+127)&~127,(h+31)&~31
    data=np.full((rows*3//2,stride),173,np.uint8)
    data[:h,:w]=raw[:fullw*fullh].reshape(fullh,fullw)[800:800+h,800:800+w]
    data[rows:rows+h//2,:w]=raw[fullw*fullh:].reshape(fullh//2,fullw)[400:400+h//2,800:800+w]
    y=data[:h,:w]/255.
    uv=data[rows:rows+h//2,:w].reshape(h//2,w//2,2)/255.
    x=np.arange(w)/2-.25
    t=np.arange(h)[:,None]/2-.25
    u,v=[bilinear(uv[:,:,i],x,t) for i in [0,1]]
    g=np.zeros((54,72))
    for j in range(8):
        for i in range(8):
            g+=bilinear(y,(np.arange(72)+(i+.5)/8)*w/72-.5,(np.arange(54)[:,None]+(j+.5)/8)*h/54-.5)/64
    g=bilinear(np.rint(g*255)/255,(np.arange(w)+.5)*72/w-.5,(np.arange(h)[:,None]+.5)*54/h-.5)
    expect=np.rint(shader(y,u,v,g,p)*255)
    cmd=[sys.argv[2],str(w),str(h),str(front)]
    subprocess.run(cmd,input=data.tobytes(),env=dict(os.environ,F4_NO_DISPLAY='1',
                   __EGL_VENDOR_LIBRARY_FILENAMES='/dev/null'),check=True)
    res=subprocess.run(cmd,input=data.tobytes(),stdout=subprocess.PIPE,check=True)
    actual=np.frombuffer(res.stdout,np.uint8).reshape(data.shape)[:h,:w]
    err=abs(actual-expect)
    print(scene,'NV12 changed',np.sum(actual!=data[:h,:w]),'MAE/max codes',err.mean(),err.max())
    assert err.max()<=1 and err.mean()<.12 and np.sum(actual!=data[:h,:w])>1000
