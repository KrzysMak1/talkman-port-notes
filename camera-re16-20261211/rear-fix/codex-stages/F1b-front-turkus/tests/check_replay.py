"""Acceptance: a real full-frame Analyzer render, correlated with the FA still."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

out = Path(sys.argv[1])
scene = Path(__file__).resolve().parents[3].parent / 'phone/scene-1217/FA-przod-wszystko'
frame = out/'frame0-output0.bin'
assert frame.is_file() and frame.stat().st_size == 7558272, 'missing full NV12'
assert (out/'frame0-output0-metadata.kurre').stat().st_size > 300000
raw = np.fromfile(frame, np.uint8)
y = raw[:2592*1944].reshape(1944,2592)
jpg = np.asarray(Image.open(scene/'IMG_20261217_185646.jpg').convert('YCbCr'))
for name, crop in [('aligned', y), ('mirror', y[:,::-1]), ('flip', y[::-1])]:
    score = np.corrcoef(crop[::8,::8].flatten(), jpg[::8,::8,0].flatten())[0,1]
    print('Y correlation', name, score)
    assert score > .98 if name == 'aligned' else score < .95
