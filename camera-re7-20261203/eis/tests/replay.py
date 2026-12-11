"""Replay WinCore EIS locally with synthetic Windows-domain sensor inputs."""
import ctypes as C
import json
import math
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "camera-re5-20261130/tools"))
from eis_replay import Core, CORE, hook, ret
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                               UC_ARM_REG_SP, UC_ARM_REG_D0, UC_ARM_REG_PC)


class Replay:
    def __init__(self, width, height, trace=False):
        self.core = core = Core()
        self.u = u = core.u
        self.obj, owner, vtable, self.matrix = (core.alloc(n) for n in (0x600, 4, 0x658, 36))
        core.w32(self.obj + 4, owner)
        core.w32(owner, vtable)
        hook(u, 0x426700, lambda *_: ret(u))
        for index, slot in enumerate((0x220, 0x224)):
            va = 0x30000100 + 16 * index
            core.w32(vtable + slot, va | 1)
            u.hook_add(UC_HOOK_CODE, self.window, index, begin=va, end=va)
        core.w32(vtable + 0x654, 0x30000121)
        hook(u, 0x30000120, self.fetch)
        assert core.call(0x5573c4, self.obj) == 0
        self.write(0x560, "<4I", width, height, width * 11 // 10, height * 11 // 10)
        if trace:
            for va in (0x558648, 0x557d46, 0x5579bc, 0x557cba, 0x557ec4, 0x5583d2, 0x55846c):
                hook(u, va, self.trace)

    def write(self, offset, fmt, *values):
        self.u.mem_write(self.obj + offset, struct.pack(fmt, *values))

    def read(self, offset, fmt):
        return struct.unpack(fmt, self.u.mem_read(self.obj + offset, struct.calcsize(fmt)))

    def trace(self, u, va, _size, _data):
        sp = u.reg_read(UC_ARM_REG_SP)
        doubles = lambda offset, n: struct.unpack("<" + str(n) + "d", u.mem_read(sp + offset, 8*n))
        if va == 0x558648:
            print("RS args", [struct.unpack("<d", struct.pack("<Q", u.reg_read(UC_ARM_REG_D0 + i)))[0] for i in range(8)], doubles(0, 4))
        elif va == 0x557d46:
            print("RS", self.read(0x18, "<9d"), "3D", self.read(0xc0, "<9d"), "q", doubles(72, 4))
        elif va == 0x5579bc:
            print("RS integral", struct.unpack("<3i", u.mem_read(sp + 32, 12)))
        elif va == 0x557cba:
            print("spread", self.read(0x1a0, "<d"), "state", self.read(0x198, "<d"), "bias", self.read(0x57c, "<3i"), "K scale", self.read(0x1c8, "<d"))
        elif va == 0x557ec4:
            print("corners", doubles(128, 12), doubles(296, 8), "too far", struct.unpack("<I", u.mem_read(sp+24,4)))
        elif va == 0x5583d2:
            print("next alpha", self.read(0x198, "<d"))
        else:
            print("combined", self.read(0x108, "<9d"), "saved", self.read(0x150, "<9d"))

    def window(self, uc, _addr, _size, index):
        start, end, _ = self.inputs[index]
        uc.mem_write(uc.reg_read(UC_ARM_REG_R2), struct.pack("<QQ", start, end))
        ret(uc)

    def fetch(self, uc, *_):
        start = uc.reg_read(UC_ARM_REG_R2) | uc.reg_read(UC_ARM_REG_R3) << 32
        sp = uc.reg_read(UC_ARM_REG_SP)
        end, count, ptr = struct.unpack("<QII", uc.mem_read(sp, 16))
        index = 0 if count == self.obj + 0x558 else 1
        expected_start, expected_end, samples = self.inputs[index]
        assert (start, end) == (expected_start, expected_end)
        self.core.w32(count, len(samples))
        for i, (ts, x, y, z) in enumerate(samples):
            uc.mem_write(ptr + i * 24, struct.pack("<iiiIQ", x, y, z, 0, ts))
        ret(uc)

    def frame(self, frame, rs, dr):
        self.inputs = (rs, dr)
        status = self.core.call(0x5574b8, self.obj, frame)
        if status:
            if status != 29:
                raise RuntimeError(f"window error {status}")
            return status, b""
        self.u.mem_write(self.matrix, b"\0" * 36)
        status = self.core.call(0x5578f8, self.obj, self.matrix)
        return status, bytes(self.u.mem_read(self.matrix, 36))


def windows(frame, amplitude):
    epoch = 5_000_000_000 + frame * 33_333_333
    result = []
    for step, count in ((4_123_456, 6), (5_100_000, 8)):
        samples = []
        for i in range(count):
            values = [int(amplitude * math.sin((frame * 2 + i + axis * 3) * .17))
                      for axis in range(3)]
            samples.append((epoch + i * step, *values))
        result.append((epoch + step // 5, samples[-1][0] - step // 7, samples))
    return result


if __name__ == "__main__":
    replay = Replay(1920, 1080, trace=True)
    for frame in (0, 15, 16, 17, 18, 19, 20, 21):
        rc, data = replay.frame(frame, *windows(frame, 70000))
        print(frame, rc, struct.unpack("<9f", data))
