#!/usr/bin/env python3
"""Exercise AVStream stabilization negotiation and WinCore margin arithmetic."""
import json
import math
import struct

from ois_replay import DCC, Decoder, PE, ret, sha, UC_HOOK_CODE
from emulate_dcc import Decoder as Core
from unicorn.arm_const import (UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                               UC_ARM_REG_SP, UC_ARM_REG_PC)

BIN = DCC.parent.parent / 'windows-camera-audio'
AVS = BIN / 'qccamavs8992.sys'
CORE = BIN / 'qccamcore8992.sys'


def hook(u, address, fn):
    u.hook_add(UC_HOOK_CODE, fn, begin=address, end=address)


def negotiate():
    av = Decoder(AVS)
    u = av.u
    pe = PE(AVS)
    observed = []
    obj, channel, device, vtable, nv12 = (av.alloc(n) for n in (0x1bc, 0x50, 0x10, 0x1d4, 0x20))
    av.w32(obj + 0xc, device)
    av.w32(obj + 0x38, channel)
    av.w32(device, vtable)
    av.w32(device + 8, nv12)
    av.w32(channel + 0x48, 7)

    def set_mode(_u, _addr, _size, name):
        channel_id = u.reg_read(UC_ARM_REG_R1)
        enable = u.reg_read(UC_ARM_REG_R2)
        w = u.reg_read(UC_ARM_REG_R3)
        sp = u.reg_read(UC_ARM_REG_SP)
        assert channel_id == 7
        args = [w, av.r32(sp)] if name == 'DIS' else [w, av.r32(sp), av.r32(sp + 4), av.r32(sp + 8)]
        observed.append([name, enable, args])
        ret(u)

    def size_query(_u, *_):
        requested = u.reg_read(UC_ARM_REG_R1)
        w, h = struct.unpack('<II', u.mem_read(requested + 8, 8))
        assert av.r32(requested + 4) == 0x3231564e
        av.w32(u.reg_read(UC_ARM_REG_R3), w * h * 3 // 2)
        ret(u)

    for slot, stub, name in ((0x1c8, 0x30000100, 'DIS'), (0x1d0, 0x30000110, 'EIS')):
        av.w32(vtable + slot, stub | 1)
        u.hook_add(UC_HOOK_CODE, set_mode, name, begin=stub, end=stub)
    av.w32(nv12 + 0x1c, 0x30000121)
    hook(u, 0x30000120, size_query)
    hook(u, 0x42b974, lambda *_: ret(u))
    table = list(struct.iter_unpack('<4I', pe.read(0x4410d8, 10 * 16)))
    tests = [(0, 1920, 1080), (2, 1280, 720), (2, 1920, 1080), (4, 2112, 1188),
             (8, 1408, 792), (8, 2112, 1188), (8, 1920, 1080), (8, 3840, 2160)]
    output = []
    for flag, w, h in tests:
        av.w32(channel + 0x10, w)
        av.w32(channel + 0x14, h)
        av.w32(channel + 0x34, 0)
        av.w32(channel + 0x38, 0)
        u.mem_write(obj + 0x1b8, bytes([flag]))
        observed.clear()
        assert av.call(0x4a8244, obj) == 0
        assert observed[:2] == [['EIS', 0, [w, h, w, h]], ['DIS', 0, [w, h]]]
        if flag in (4, 8) and (match := next((row for row in table if row[2:] == (w, h)), None)):
            assert observed[-1] == (['DIS', 1, list(match[:2])] if flag == 4 else ['EIS', 1, list(match)])
        elif flag == 8:
            assert len(observed) == 2
        output.append(dict(control_flags=flag, size=[w, h], calls=observed[:]))
    return dict(file_offset=hex(pe.off(0x4a8244)), table_file_offset=hex(pe.off(0x4410d8)),
                sha256=sha(pe.b), table=table, runs=output)


def margins():
    core = Core()
    u = core.u
    pe = PE(CORE)
    addr = core.alloc(0x600)
    hook(u, 0x426700, lambda *_: ret(u))
    hook(u, 0x55765a, lambda *_: u.reg_write(UC_ARM_REG_PC, core.stop))
    result = []
    for width, height, input_width, input_height, virtual in (
        (1920, 1080, 2112, 1188, 0.), (1920, 1080, 2112, 1188, .025),
        (1280, 720, 1408, 792, .05), (1920, 1080, 2200, 1200, .05)):
        u.mem_write(addr + 0x550, struct.pack('<d', virtual))
        u.mem_write(addr + 0x560, struct.pack('<4I', width, height, input_width, input_height))
        core.call(0x5574b8, addr, 1)
        x, y = struct.unpack('<2d', u.mem_read(addr + 0x1a8, 16))
        scale, = struct.unpack('<d', u.mem_read(addr + 0x1c0, 8))
        half_x, half_y = (input_width - width) / 2, (input_height - height) / 2
        physical = min(half_x / width, half_y / height)
        assert math.isclose(scale, (physical + virtual) / physical)
        assert math.isclose(x, half_x / 2 * scale) and math.isclose(y, half_y / 2 * scale)
        result.append(dict(output=[width, height], input=[input_width, input_height], virtual=virtual,
                           scale=scale, core_margin=[x, y]))
    return dict(file_offset=hex(pe.off(0x5574b8)), sha256=sha(pe.b), runs=result)


if __name__ == '__main__':
    print(json.dumps(dict(avstream=negotiate(), wincore=margins()), indent=2))
