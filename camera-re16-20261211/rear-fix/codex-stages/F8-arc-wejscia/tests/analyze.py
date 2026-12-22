"""Read back the values consumed and produced by Icaros. Host JPEG like F3."""
from PIL import Image
import numpy as np
import struct,hashlib,json
from fixtures import grid
from worker import UC_HOOK_CODE,SP,R0

def digest(data):
    return hashlib.sha256(data).hexdigest()

def monitor(vm):
    result={'process':0, 'ri':[], 'ri_arg':[], 'adaptive':[], 'run3a':0}
    stats=[]
    def hook(u,pc,size,user):
        if pc==0x10104c54:stats.append(vm.r(R0+1))
        if pc==0x10104804:result['process']+=1
        if pc==0x10104e6e:
            assert vm.r(R0+2)==vm.r(SP)+0x30
            result['ri_arg'].append(vm.r(R0+1))
        if pc==0x10104ea0:
            assert vm.string(vm.r(R0+2))==b'UseAdaptiveRIControl'
            result['adaptive'].append(vm.r(R0+1))
        if pc==0x10104e70:result['ri'].append(vm.memory[vm.r(SP)+0x30])
        if pc==0x100400b8:
            assert stats==[vm.r(R0+1)] and stats[0] and vm.r(R0+2)==0
            result['run3a']+=1
    for pc in (0x10104804,0x10104c54,0x10104e6e,0x10104e70,0x10104ea0,0x100400b8):
        vm.u.hook_add(UC_HOOK_CODE,hook,begin=pc,end=pc)
    return result

def analyze(out,files,env,nv,k,trace):
    def item(name,size):
        key=name.encode()+b'\0'
        pos=k.index(key)
        assert struct.unpack_from('<I',k,pos-4)[0]==size,name
        return k[pos+len(key):pos+len(key)+size]
    info=dict(trace)
    assert trace['process']==trace['run3a']==1 and trace['adaptive']==[1] and trace['ri']==[0]
    print('Icaros hooks: same statistics at 0x10104c54 and Run3A',trace)
    info['ccm']=[struct.unpack('<i',item('SRGBMatrix.'+x+'in'+y,4))[0] for x in 'RGB' for y in 'RGB']
    for name in ['sRGBGammaLut','LutY','LutUV']:
        lut=item(name,8192+52)
        assert struct.unpack_from('<I',lut)[0]==4096
        info[name]=digest(lut[52:])
    info['lsca']=digest(grid(k).tobytes())
    _,_,w,h,_,_,_,et,iso,_,ts,ag,dg=struct.unpack_from('<10IQ2I',files[b'packet'])
    info['raw_ns']=ts
    for field,v,size in [('AnalogGain',ag,2),('DigitalGainSensor',dg,2),
                         ('DigitalGainISPPreStats',int(env[b'TALKMAN_ISP_DG_Q8']),2),
                         ('ExposureTimeUs',et,4),('ISOValue',iso,4)]:
        actual=int.from_bytes(item('R.AEC.'+field,size),'little')
        assert v==actual,(field,v,actual)
        info[field]=actual
    info['nv12']=digest(nv)
    assert len(nv)==w*h*3//2
    yuv=np.empty((h,w,3),dtype=np.uint8)
    yuv[:,:,0]=np.frombuffer(nv,'u1',w*h).reshape(h,w)
    yuv[:,:,1:]=np.frombuffer(nv,'u1',offset=w*h).reshape(h//2,w//2,2).repeat(2,0).repeat(2,1)
    jpeg=out/'render.jpg'
    Image.frombytes('YCbCr',(w,h),yuv.tobytes()).save(jpeg,'JPEG',quality=95,subsampling=2)
    info['jpeg']=digest(jpeg.read_bytes())
    print('RESULT',info)
    (out/'values.json').write_text(json.dumps(info,indent=2,sort_keys=True)+'\n')
