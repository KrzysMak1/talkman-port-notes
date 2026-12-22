"""Reconstruct BG/BHIST from the two 17 December DNGs. 13 December has only a preview proxy."""
import pathlib,struct,re,numpy as np
from PIL import Image
e5=pathlib.Path(__file__).resolve().parents[2]/'E5-la40-color/tests/micopt-oracle.py'
src=e5.read_text().split('\nok = True\n')[0]
assert 'def make(' in src
exec(compile(src,str(e5),'exec')) # same Windows schedule as E5, no main loop
def dng(path,cam):
    data=path.read_bytes()
    assert data[:8]==b'II*\0\x08\0\0\0'
    fields={tag:v for tag,t,n,v in struct.iter_unpack('<HHII',data[10:10+12*struct.unpack_from('<H',data,8)[0]])}
    w,h=fields[256],fields[257]
    assert (fields[258],fields[259],fields[278],fields[50717])==(16,1,1,1023)
    assert fields[33422]==(0x1020001 if cam else 0x2010100)
    rows=np.frombuffer(data,'<u4',h,fields[273])
    assert np.all(np.diff(rows)==w*2)
    raw=np.frombuffer(data,'<u2',h*w,int(rows[0])).reshape(h,w)
    assert raw.max()<=1023
    black=np.frombuffer(data,'<u4',8,fields[50714]).reshape(4,2)
    black=black[:,0]//black[:,1]
    num,den=struct.unpack_from('<II',data,fields[33434])
    # Recorded ISO, estimated AG at base ISO50 and unity DG.
    gain=max(256,round(fields[34855]*256/50))
    lanes=(1,2,0,3) if cam else (0,3,1,2) # R B Gr Gb
    pix=[np.maximum(0,raw[i//2::2,i%2::2].astype('i4')-int(black[i]))>>2 for i in lanes]
    return pix,round(num*1e6/den),gain
def preview(path):
    im=np.asarray(Image.open(path).convert('RGB').resize((640,480)),dtype='i4')
    log=path.with_suffix('.logcat.txt').read_text(errors='replace')
    m=re.search(r'NATIVE_AEC_SOF profile=0 .*? gain=([.\d]+) time=([.\d]+)',log)
    assert 'ORIGINAL_AEC_APPLIED' not in log
    return [im[:,:,c] for c in (0,2,1,1)],round(float(m[2])*1e6),round(float(m[1])*256)
def request(cam,path):
    q=bytearray((D/f'requests-{cam}.bin').read_bytes()[:128760])
    arr,us,gain=preview(path) if path.suffix=='.png' else dng(path,cam)
    h,w=arr[0].shape
    rh,rw=h//48,w//64
    y,x=(h-rh*48)//2,(w-rw*64)//2
    struct.pack_into('<3I',q,176,us,gain,256)
    struct.pack_into('<7I4H',q,208,64,48,x*2,y*2,rh*rw*4,2*rh,2*rw,*([255]*4))
    q[244:124660]=bytes(124660-244)
    for c,plane in enumerate(arr):
        a=plane[y:y+48*rh,x:x+64*rw]
        sums=a.reshape(48,rh,64,rw).sum((1,3))
        hist=np.bincount(a.ravel(),minlength=256)
        assert hist.sum()==rh*rw*3072 and len(hist)==256
        struct.pack_into('<3072I',q,244+c*15552,*sums.ravel())
        struct.pack_into('<3072I',q,244+(4+c)*15552,*([rh*rw]*3072))
        struct.pack_into('<256I',q,124660+c*1024,*hist)
    print(path.name,'us',us,'AG estimate',gain,'BG',64,48,'count per cell',rw*rh,flush=True)
    return q
for cam,file in [(0,'scene-1213/R06-la40.png'),(0,'scene-1217/A-wszystko/IMG_20261217_183556.dng'),
                 (1,'scene-1217/FA-przod-wszystko/IMG_20261217_185624.dng')]:
    record=request(cam,RE16/'phone'/file)
    caps=struct.unpack_from('<12I',record,48)
    outputs={}
    for cap in (256,4096,8189):
        a=make(cam,list(caps))
        mic=a.d.call(0x49aab4,a.t+4)
        assert mic
        struct.pack_into('<II',record,188,0,cap)
        results=[]
        for i in range(4):
            out,config,lut=run3a(a,bytes(record),mic)
            wb=bytes(a.d.u.mem_read(a.awb+8,112))
            limited,target=[struct.unpack_from('<3I',wb,k) for k in (0,44)]
            assert lut is not None and len(lut)==256
            assert lut[0]==0 and max(lut)>200
            if i==0: assert lut==bytes(range(256))
            results.append((limited,target,lut))
        outputs[cap]=results
        print('  cap',cap,'WB',limited,'target',target,'MICOPT',list(lut[::32]),flush=True)
        a.d.call(0x49ab4c,mic,0,0)
    assert outputs[4096]==outputs[8189]
    assert outputs[8189][-1][2][128]==(123 if file.endswith("png") else 138 if cam else 137)
    assert all(x==y for x,y,_ in outputs[8189])
    assert any(x!=y for x,y,_ in outputs[256])
for file,expected in [('FA-przod-wszystko',[(116,117),(216,217)]),('A-wszystko',[(468,469),(468,470)])]:
    log=(RE16/'phone/scene-1217'/file/'logcat.txt').read_text(errors='replace')
    pairs=[tuple(map(int,m)) for m in re.findall(r'ORIGINAL_AEC_APPLIED .*?sourceFrame=(\d+) nativeFrame=(\d+)',log)]
    assert set(expected)<=set(pairs)
    print(file,'recorded AE decisions',len(pairs),'pairs',expected)
print('PASS scene reconstruction, solver caps and MICOPT')
