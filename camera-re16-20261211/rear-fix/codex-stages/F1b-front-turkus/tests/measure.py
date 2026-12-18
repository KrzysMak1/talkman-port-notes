"""Measure every affected RT. Coordinates are in the unmirrored RAW raster."""
import collections,csv,json,sys
from pathlib import Path
import numpy as np
from PIL import Image

root, dest = map(Path,sys.argv[1:3])
scene = Path(__file__).resolve().parents[4]/'phone/scene-1217'
rois = {'bottom':(1554,1594,1684,1652),'right':(2150,1398,2254,1476),
        'wall':(2202,272,2358,388),'dark':(854,1858,984,1896)}
def pixels(p,i,rt=0):
    return np.load(p/f'p{i:04d}-{rt}.npy',mmap_mode='r')
def fmt(a):
    return '/'.join(f'{v:.3f}' for v in np.ravel(a))
def med(a):
    return np.median(a,axis=0)
def nv12(p,w=2592,h=1944):
    a=np.fromfile(p/'frame0-output0.bin',np.uint8)
    return a[:w*h].reshape(h,w,1),a[w*h:].reshape(h//2,w//2,2)
def rgb(a):
    y,u,v=a-[0,128,128]
    return np.clip([y+1.402*v,y-.344136*u-.714136*v,y+1.772*u],0,255)
def summary(p):
    y,uv=nv12(p)
    result=[]
    for name,(x0,y0,x1,y1) in rois.items():
        a=np.r_[np.median(y[y0:y1,x0:x1]),med(uv[y0//2:y1//2,x0//2:x1//2].reshape(-1,2))]
        print(p.name,name,'YUV',fmt(a),'RGB',fmt(rgb(a)))
        result.append(rgb(a))
    print(p.name,'Y>=250 %',round(100*np.mean(y>=250),3))
    return np.array(result)

def cube_check(p,rows):
    # Independent barycentric weights in the tetrahedron enclosing each sample.
    lut=np.fromfile(next(p.glob('u0005-*')),'<f4')
    assert np.allclose(lut,np.linspace(0,1,1024),atol=1e-6)
    cube=np.fromfile(next(p.glob('u0004-*')),'<f4').reshape(33,33,33,4)
    diffs=[]
    for r in rows:
        if not r['shader'].startswith('55424c0'):continue
        i=r['i']
        cb=np.frombuffer(bytes.fromhex(r['cb']['0']),'<f4')
        assert np.allclose(cb[[0,3,4,5,6]],[1/33,1/1089,33,1023/1024,.5/1024])
        mat=cb[8:].reshape(3,4)[:,:3]
        assert np.allclose(mat,[[.299,.587,.114],[-.168736,-.331264,.5],[.5,-.418688,-.081312]],atol=1e-5)
        assert [x[1] for x in r['tex'].values()]==[10,2,41]
        def sample(i,rt=0):
            a=pixels(p,i,rt)[9:88:13,7::31]
            return a.reshape(-1,a.shape[-1])
        a=sample(i-1)[:,[1,0,2]].astype(float)*32*(1-1/4096)
        xyz=np.floor(a).astype(int)
        f=a-xyz
        order=np.argsort(-f,axis=1)
        sorted_f=np.take_along_axis(f,order,axis=1)
        weight=-np.diff(np.c_[np.ones(len(f)),sorted_f,np.zeros(len(f))],axis=1)
        val=np.zeros_like(f)
        for k in range(4):
            x,y,z=np.clip(xyz,0,32).T
            val+=weight[:,k,None]*cube[z,y,x][:,[1,0,2]]
            if k<3:xyz[np.arange(len(f)),order[:,k]]+=1
        pred=np.clip(np.clip(val,0,1)@mat.T+[0,.5,.5],0,1)
        diffs.append(abs(pred-np.c_[sample(i),sample(i,1)])*255)
    e=np.concatenate(diffs)
    print(p.name,'cube samples',len(e),'abs YUV error mean and max /255',fmt(e.mean(0)),fmt(e.max(0)))
    assert e.max()<.5

def measure(p):
    rows=[json.loads(i) for i in (p/'passes.jsonl').read_text().splitlines()]
    assert len(rows)==698 and len(set(r['shader'] for r in rows))==22
    yy,uv=nv12(p)
    bands=collections.Counter()
    parts=collections.defaultdict(list)
    with (dest/(p.name+'-passes.tsv')).open('w') as f:
        out=csv.writer(f,delimiter='\t')
        out.writerow(['draw','ps','rt','width','height','source_y','pitch','DXGI','units',*rois])
        for r in rows:
            ps,i=r['shader'][:7],r['i']
            _,vy,w,h=r['vp']
            key=(ps,w)
            idx=bands[key]
            if i==1:
                stride,base,n=16,0,h
            elif ps in ('1bc8de1','83613b9','77ad7c6'):
                # Ring row starts at (chunk * rows) mod (3 * rows).
                # Omit the repeated forward-filter support row(s) at the seam.
                stride=2592//w
                n=128//stride
                if ps!='1bc8de1' and h<n:
                    assert vy==0 and idx%3==0
                    n=0
                base=idx*128
            else:
                stride=2592//w
                n=80//stride
                base=idx*80-((h-n)//2)*stride
            if n:bands[key]+=1
            for rt,view in r['out'].items():
                a=pixels(p,i,rt)
                assert a.shape[:2]==(h,w)
                if ps=='040334f':
                    target=yy if w==2592 else uv
                    start=idx*n
                    block=target[start:start+n]
                    offset=(h-n)//2
                    assert np.array_equal(a[offset:offset+len(block)],block)
                scale=256 if i==1 else 255 if a.dtype.kind=='f' else 1
                values=[]
                for name,(x0,y0,x1,y1) in rois.items():
                    lo,hi=0,n
                    if h in (96,48):lo=(h-n)//2;hi=lo+n
                    # Select cell centres inside the ROI (mesh nodes at j/162,k/121).
                    xs=np.arange(w)*stride+stride/2
                    ys=base+np.arange(h)*stride+stride/2
                    if i==1:xs=np.linspace(0,2592,w);ys=np.linspace(0,1944,h)
                    left,right=np.searchsorted(xs,[x0,x1])
                    top,bot=np.searchsorted(ys,[y0,y1])
                    b=a[max(top,lo):min(bot,hi),left:right]
                    if not b.size:
                        values.append('');continue
                    if ps in ('f132c15','8f90ae4','3d89647'):
                        b=b.reshape(b.shape[0]//2,2,b.shape[1]//2,2).transpose(0,2,1,3).reshape(-1,4)
                    else:b=b.reshape(-1,b.shape[-1])
                    v=b.astype(float)*scale
                    parts[ps,w,rt,name].append(v)
                    values.append(fmt(med(v)))
                out.writerow([i,r['shader'],rt,w,h,base,stride,view[1],'gain' if i==1 else 'x255',*values])
    assert all(v in (1,16,25) for v in bands.values())
    for ps,w,rt,name in parts:
        if name=='bottom':
            print(p.name,ps,w,rt,*(fmt(med(np.concatenate(parts[ps,w,rt,n]))) for n in ('bottom','right')))
    cube_check(p,rows)

for label in ['FA','FA-fixed']:measure(root/label)
orig,fix=root/'FA',root/'FA-fixed'
for i in [1,2,3,4]:
    for path in orig.glob(f'p{i:04d}-*.npy'):
        assert (path.read_bytes()==(fix/path.name).read_bytes())==(i in (2,3))
u,v=[sorted(p.glob('u*.raw')) for p in (orig,fix)]
assert len(u)==len(v) and len(u)>25
assert [x.name[:5] for x,y in zip(u,v) if x.read_bytes()!=y.read_bytes()]==['u0002']
print('PASS only upload 2 differs among',len(u),'uploads. Draws 2/3 identical, 1/4 changed.')
for tag in (['FA'] if '--fa-only' in sys.argv else ['FA','FB']):
    before,after=summary(root/tag),summary(root/(tag+'-fixed'))
    assert np.max(abs(before[:2]-[[110,118,95],[88,119,98]]))<4
    assert np.max(abs(after[:2]-[[192,175,147],[224,207,181]]))<4
    assert np.all(after[:2,0]>after[:2,1])
    if tag=='FA':
        im=np.asarray(Image.open(scene/'FA-przod-wszystko/IMG_20261217_185646.jpg'))
        for j,(x,y,r,b) in enumerate(rois.values()):
            print('JPEG',fmt(np.median(im[y:b,x:r],axis=(0,1))))
if '--fa-only' not in sys.argv:
    rear=root/'A'
    y,_=nv12(rear,5344,3744)
    im=np.asarray(Image.open(scene/'A-wszystko/IMG_20261217_183618.jpg').convert('YCbCr'))
    print('rear JPEG',im.shape,'LSC',next(rear.glob('u0002*')).name)
    if im.shape[:2]==(3744,4992):
        print('rear Y correlation',np.corrcoef(y[::8,176:5168:8,0].ravel(),im[::8,::8,0].ravel())[0,1])
print('PASS per-draw paper, NV12, colour matrix and LUT')
