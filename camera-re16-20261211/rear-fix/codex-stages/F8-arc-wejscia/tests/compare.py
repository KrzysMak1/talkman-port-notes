"""Compare complete host JPEG, decoded RGB and original Icaros results."""
import hashlib,json,sys
from pathlib import Path
import numpy as np
from PIL import Image
root=Path(sys.argv[1])
stage=Path(__file__).resolve().parents[1]
def rgb(folder):
    with Image.open(folder/'render.jpg') as img:
        assert img.format=='JPEG'
        return np.asarray(img.convert('RGB'))
for scene in ['A','FA']:
    folder=root/(scene+'-before')
    base=json.loads((folder/'values.json').read_text())
    assert base['ri_arg']==([237] if scene=='A' else [255])
    assert base['process']==base['run3a']==1 and base['ri']==[0] and base['adaptive']==[1]
    ref=rgb(folder)
    for variant in ('before','b2','after','control'):
        current=root/(scene+'-'+variant)
        info=json.loads((current/'values.json').read_text())
        archive=json.loads((stage/'replay'/current.name/'values.json').read_text())
        # A different host libjpeg can encode the same pixels differently.
        assert {k:v for k,v in info.items() if k!='jpeg'}=={k:v for k,v in archive.items() if k!='jpeg'}
        assert info['jpeg']==hashlib.sha256((current/'render.jpg').read_bytes()).hexdigest()
        assert info['nv12']==hashlib.sha256((current/'frame0-output0.bin').read_bytes()).hexdigest()
        if variant=='before':continue
        diff=np.abs(np.subtract(rgb(current),ref,dtype=np.int16))
        changes=sorted(k for k in info if info[k]!=base[k])
        changed=np.count_nonzero(diff.any(axis=2))
        if variant=='control':
            assert {'LutY','LutUV','ri_arg','lsca','nv12','jpeg'}.issubset(changes)
            assert info['AnalogGain']*2==base['AnalogGain'] and info['DigitalGainISPPreStats']==512
            assert changed>0
        else:
            assert not changes and changed==0
            assert (folder/'render.jpg').read_bytes()==(current/'render.jpg').read_bytes()
        print(scene,variant,'JPEG',info['jpeg'][:16],'changed pixels',changed,'MAE %.5f'%diff.mean(),
              'max',diff.max(),'changed keys',changes)
print('PASS JPEG, RGB, CCM, gamma, Y/UV LUTs, RI, 33x25 LSCA and gain sensitivity')
