#!/usr/bin/env python3
"""Verify the Clark layout anchors against the exact shipping ARM32 sensor ELF.

No dlopen, phone communication, nor assumption that a different SDK source
snapshot shares its ABI. Checks raw ELF-relative structures and relocation
locations. C static_assert validates the candidate's corresponding offsets.
"""
from pathlib import Path
import hashlib
import json
import struct

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_mot_imx230.so'
b = SRC.read_bytes()
assert b[:7] == b'\x7fELF\x01\x01\x01'
assert struct.unpack_from('<H', b, 18)[0] == 40
phoff = struct.unpack_from('<I', b, 28)[0]
phsize, phnum = struct.unpack_from('<HH', b, 42)
loads = []
for i in range(phnum):
    kind, off, va, pa, size, memsz, flags, align = struct.unpack_from('<8I', b, phoff + phsize*i)
    if kind == 1: loads.append((off,va,size))
def data(va,n):
    matches = [(off + va - base) for off,base,size in loads if base <= va and va+n <= base+size]
    assert len(matches) == 1
    return b[matches[0]:matches[0]+n]
base = 0x6008
u16 = lambda offset: struct.unpack('<H', data(base+offset,2))[0]
u32 = lambda offset: struct.unpack('<I', data(base+offset,4))[0]
f32 = lambda offset: struct.unpack('<f', data(base+offset,4))[0]
checks = []
def check(label,actual,expected):
    assert actual == expected, (label,actual,expected)
    checks.append({'field':label,'actual':actual,'expected':expected})
check('sensor name at 0000',data(base,32).split(b'\0')[0].decode(),'mot_imx230')
check('id register at 00b0',u16(0xb0),0x16)
check('id value at 00b2',u16(0xb2),0x230)
check('output at 061c',list(struct.unpack('<4I',data(base+0x61c,16))),[0,1,1,3])
check('output addresses at 062c',list(struct.unpack('<4H',data(base+0x62c,8))),[0x34c,0x34e,0x342,0x340])
check('exposure addresses at 0634',list(struct.unpack('<3H',data(base+0x634,6))),[0x202,0x204,20])
check('AEC min gain at 063c',f32(0x63c),1.0)
check('AEC max gain at 0640',f32(0x640),126.78125)
check('AEC max line count at 0648',u32(0x648),65515)
check('active array at 0680',list(struct.unpack('<2I4H',data(base+0x680,16))),[5344,4016,8,8,8,8])
for label,off,count in [('init',0xb80,3),('resolution',0xc4c,7),('sequence',0xc6c,7),
                         ('output',0xea0,7),('CSI',0x141c,7),('crop',0x1470,7),('chromatix',0x162c,7)]:
    check(label+' array count at '+hex(off),u16(off),count)
check('resolution sequence at 0c50',list(struct.unpack('<7I',data(base+0xc50,28))),[0,2,4,5,6,3,1])
check('start setting pointer at 0768',u32(0x768),0x7908)
check('start setting metadata at 076c',list(struct.unpack('<H2xIIH',data(base+0x76c,14))),[1,2,1,0])
check('start I2C command',list(struct.unpack('<HHI',data(0x7908,8))),[0x100,1,0])
check('exposure calculate callback at 1630',u32(0x1630),0x10e9)
check('exposure fill callback at 1634',u32(0x1634),0x125d)
check('CSI entry at 0ea4',list(data(base+0xea4,4)),[4,0,0x20,0x43])
check('CSIPHY substructure at entry+128',list(data(base+0xea4+128,4)),[4,0x1b,0x1f,0])
report={'status':'PASS_LAYOUT_ANCHORS','source':str(SRC),'sha256':hashlib.sha256(b).hexdigest(),
        'sensor_open_lib_result_va':hex(base),'checks':checks,
        'limits':'Only named offsets asserted here and in C are proven. Unnamed vendor tail and actual runtime call paths still need a live candidate validation.'}
out=Path(__file__).resolve().parent/'clark-layout-validation.json'
out.write_text(json.dumps(report,indent=2)+'\n')
print('PASS',len(checks),'ELF layout anchors')
