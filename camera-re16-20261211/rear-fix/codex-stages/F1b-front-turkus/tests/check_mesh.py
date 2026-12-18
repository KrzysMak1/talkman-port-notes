"""Would fail if the worker silently discarded the full front map or used GBRG."""
from pathlib import Path
import sys,numpy as np
from fixtures import gain_map,grid
out=Path(sys.argv[1])
scene=Path(__file__).resolve().parents[4]/'phone/scene-1217'
name='FB-przod-bez-nowych/IMG_20261217_185822.dng' if '--fb' in sys.argv else 'FA-przod-wszystko/IMG_20261217_185646.dng'
cm=gain_map(scene/name)
k=(out/'frame0-output0-metadata.kurre').read_bytes()
assert b'GridExists\0\1' in k, 'Analyzer ignored the front GainMap'
for i,ch in enumerate(('R','Gr','Gb','B')):
    key=b'LSC.Gain'+ch.encode()+b'\0'
    p=k.index(key)+len(key)+52
    assert np.array_equal(np.frombuffer(k,'<f4',221,p),cm[:,i]),ch
tex=np.fromfile(next(out.glob('u0002-*33x25*')),np.uint16).reshape(25,33,4)
g=grid(k)
assert np.max(abs(tex/g-tex.min((0,1))))<5
assert np.ptp(tex[:,:,1])>800
print('PASS exact GRBG input and oriented 33x25 AWB x LSCA texture',tex.min((0,1)),tex.max((0,1)))
