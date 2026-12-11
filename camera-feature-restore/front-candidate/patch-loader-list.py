#!/usr/bin/env python3
"""Make a separate Clark sensor-module list candidate: ov5693 -> ducati.

Changes an unused literal list slot. No alias library, no renamed OV sensor,
no ELF address/section growth. The new true driver is libmmcamera_ducati.so.
Input must be the exact known Clark module blob. Original is never modified.
"""
from pathlib import Path
import hashlib
import json

ROOT=Path(__file__).resolve().parents[2]
source=ROOT/'android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_sensor_modules.so'
b=source.read_bytes()
sha=lambda x:hashlib.sha256(x).hexdigest()
assert sha(b)=='63f6e1aaff21ee148e533f7acce26cd5f8a7abb8187b0e32d06d1af97ae6ea0a'
assert b.count(b'ov5693\0')==1 and b[0x2e780:0x2e787]==b'ov5693\0'
patched=b[:0x2e780]+b'ducati\0'+b[0x2e787:]
assert len(b)==len(patched)
diff=[i for i,(a,c)in enumerate(zip(b,patched))if a!=c]
assert all(0x2e780<=i<0x2e786 for i in diff)
out=Path(__file__).resolve().parent/'libmmcamera2_sensor_modules-ducati-candidate.so'
out.write_bytes(patched)
out.with_suffix('.json').write_text(json.dumps({'source':str(source),'source_sha256':sha(b),
 'output_sha256':sha(patched),'size':len(b),'literal_offset':hex(0x2e780),
 'old':'ov5693','new':'ducati','changed_offsets':[hex(i)for i in diff],
 'installed':False,'meaning':'Unused sensor list entry now loads the real Ducati driver; not an OV5693 alias.'},indent=2)+'\n')
print(sha(patched),out)
