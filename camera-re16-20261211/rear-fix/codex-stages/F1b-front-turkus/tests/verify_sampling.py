"""Verify actual GPU sampling against spatial controls and JPEG colour decoding."""
from pathlib import Path
import numpy as np
from PIL import Image
import sys,json
stage=Path(sys.argv[1])
p=stage/'FA-fixed'
rows=[json.loads(line) for line in (p/'passes.jsonl').read_text().splitlines()]
grid=np.load(p/'p0001-0.npy')*256
lut=np.fromfile(next(p.glob('u0003*')),'<f4')
errors=[]
for row in rows:
    if row['shader'][:7]!='3d89647':continue
    i=row['i']
    vb=np.frombuffer(bytes.fromhex(row['vb']['0']),'<f4').reshape(4,6)
    cb=np.frombuffer(bytes.fromhex(row['cb']['0']),'<f4')
    assert np.allclose(cb[8:],[2592,96,1023/1024,.5/1024])
    assert [v[1] for v in row['tex'].values()]==[54,10,41]
    y,x=np.mgrid[8:88:7,3:2592:13]
    phase=(y%2)*2+(x%2)
    a=np.load(p/f'p{i-1:04d}-0.npy')[y,x,0]
    b=np.load(p/f'p{i:04d}-0.npy')[y,x,0]
    u=(vb[1,4]+(x+.5)/2592*(vb[2,4]-vb[1,4]))*163-.5
    v=(vb[1,5]+(y+.5)/96*(vb[0,5]-vb[1,5]))*122-.5
    u,v=np.clip(u,0,161.99999),np.clip(v,0,120.99999)
    ix,iy=u.astype(int),v.astype(int)
    du,dv=u-ix,v-iy
    e=[]
    for g in (grid,grid[:,::-1],grid[::-1],grid[:,:,[0,2,1,3]]):
        gain=((g[iy,ix,phase]*(1-du)+g[iy,ix+1,phase]*du)*(1-dv)
             +(g[iy+1,ix,phase]*(1-du)+g[iy+1,ix+1,phase]*du)*dv)
        value=(a-cb[phase])*cb[phase+4]*gain
        error=abs(np.interp(value*1023,np.arange(1024),lut)-b)*255
        e.append(error.ravel())
    errors.append(np.stack(e,axis=1))
e=np.concatenate(errors)
print('PS 3d89647 n',len(e),'abs error /255, direct, mirror X, mirror Y, R-B swap')
print('mean',e.mean(0),'max',e.max(0))
assert e[:,0].max()<.15 and np.all(e[:,1:].mean(0)>e[:,0].mean()*4)

scene=Path(__file__).resolve().parents[4]/'phone/scene-1217'
jpg=np.asarray(Image.open(scene/'FA-przod-wszystko/IMG_20261217_185646.jpg')).astype(float)
frame=np.fromfile(stage/'FA/frame0-output0.bin',np.uint8)
y=frame[:2592*1944].reshape(1944,2592).astype(float)
uv=frame[2592*1944:].reshape(972,1296,2).astype(float)-128
# Compare block means over 8x8 cells to suppress chroma siting and JPEG noise.
def cells(a):
    s=a.shape[0]//243
    return a.reshape(243,s,324,s,-1).mean((1,3))
Y=cells(y)[:,:,0]
u,v=cells(uv).transpose(2,0,1)
ref=cells(jpg)
def mae(y,u,v,kr,kb):
    r=y+(2-2*kr)*v
    b=y+(2-2*kb)*u
    g=(y-kr*r-kb*b)/(1-kr-kb)
    return abs(np.clip(np.stack((r,g,b),axis=-1),0,255)-ref).mean()
errs=[mae(Y,u,v,.299,.114),mae(Y,v,u,.299,.114),mae(Y,u,v,.2126,.0722),
      mae((Y-16)*255/219,u*255/224,v*255/224,.299,.114)]
print('8x8 RGB MAE vs phone, BT.601 full UV, VU, 709 full, 601 limited',errs)
assert errs[0]<min(errs[1:]) and errs[0]<1
print('PASS sampling, phase order, orientation and NV12 convention')
