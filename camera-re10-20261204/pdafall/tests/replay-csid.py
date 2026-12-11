#!/usr/bin/env python3
"""Replay the three-channel record constructor and CID cfg function in own W10M."""
from pathlib import Path
import struct
import sys

work = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(work / 'camera-re5-20261130/tools'))
from sensor_registers import REAR, Sensor
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R2, UC_ARM_REG_R5, UC_ARM_REG_R6

d = Sensor(REAR)
mode = d.alloc(0x8a4)
feedback = d.alloc(0x100)
d.w32(mode + 0x878, 2)  # RAW10
d.w32(mode + 0xa0, 0)    # non-multipass
chip_offset = d.r32(0x408408)  # ldr r4, literal at 0x4080c2
non_multipass = d.r32(0x40840c)  # ldr r3, literal at 0x4080c0
d.u.mem_write(non_multipass, b'\x00')
context = d.alloc(chip_offset + 4)
d.w32(context + chip_offset, 0xeaca)
for reg, val in ((UC_ARM_REG_R2, feedback), (UC_ARM_REG_R5, mode), (UC_ARM_REG_R6, context)):
    d.u.reg_write(reg, val)
stop = d.u.hook_add(UC_HOOK_CODE, lambda u, *_: u.emu_stop(), begin=0x408330, end=0x408330)
d.u.emu_start(0x408033, d.stop, count=2000)
d.u.hook_del(stop)
assert d.r32(mode + 0xb0) == 3
for index, expected in enumerate(((0x2b, 2, 2, 0x21), (0x12, 2, 1, 0x22), (0x36, 2, 1, 0x22))):
    record = mode + 0xb4 + index * 0x7c
    dt, decode, route = (d.r32(record + offset) for offset in (0x68, 0x70, 0x74))
    cid_cfg = d.alloc(16)
    d.u.mem_write(cid_cfg, struct.pack('<IIII', 0, dt, decode, route))
    cfg = d.call(0x41da98, cid_cfg)
    assert (dt, decode, route, cfg) == expected
    print(f'PASS Windows EACA record={index} dt=0x{dt:02x} decode={decode} route={route} cfg=0x{cfg:02x}')
d.w32(cid_cfg + 12, 3)
assert d.call(0x41da98, cid_cfg) == 0x23
print('PASS Windows cfg function, counterfactual route=3 gives cfg=0x23')
