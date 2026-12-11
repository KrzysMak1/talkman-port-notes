"""Construct the original LSC generator for an offline 17x13 output domain.

This uses the stock DCC reference domain, not an assumed live Android crop.
No table is installed. Geometry ABI evidence is preserved in disassembly.
"""
from pathlib import Path
import json, struct, hashlib
from lsc_oracle import LSC, P

d = LSC().convert_lsc()
width, height = struct.unpack('<HH', d.u.mem_read(d.lsc+0x70,4))
assert width > 0 and height > 0
begin = len(d.allocs)
# The adapter reorders its arguments before entering this factory. The
# initialization stores output dimensions at +10c/+110, reference pixels at
# +114/+118, and the real RI tuning pointer at +f4. Zero crop selects full
# stock reference pixels in original 0x4d5bb0, not a fabricated sensor mode.
core = d.call(0x4d4d94, d.lsc+4, 0, 0, 17, 13, width, height, d.lsc+0x54,
              budget=30000000)
assert core, 'stock LSC generator factory failed'
raw = bytes(d.u.mem_read(core,0x140))
assert struct.unpack_from('<II',raw,0x10c)==(17,13)
assert struct.unpack_from('<II',raw,0x114)==(width,height)
nodes=[]
for address,size in d.allocs[begin:]:
    data=bytes(d.u.mem_read(address,size))
    name='generator-'+hex(address)+'.bin'
    (P/name).write_bytes(data)
    nodes.append(dict(address=hex(address),bytes=size,file=name,
                      sha256=hashlib.sha256(data).hexdigest()))
(P/'stock-generator-construction.json').write_text(json.dumps(dict(
    status='PASS',factory='0x4d4d94',core=hex(core),
    stock_reference_pixels=[width,height],offline_output_grid=[17,13],
    live_Android_crop_validated=False,installed_to_phone=False,nodes=nodes,
    imports=dict(d.stats)),indent=2)+'\n')
print('PASS original LSC generator constructed:',hex(core),'reference',width,height,
      'offline output 17x13; live crop remains unvalidated')
