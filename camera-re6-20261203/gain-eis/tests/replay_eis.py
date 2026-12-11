"""Replay AVStream negotiation, WinCore margins and two timestamped gyro requests."""
import json
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / "camera-re5-20261130/tools"))
from eis_replay import Core, hook, margins, negotiate, ret
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                               UC_ARM_REG_SP, UC_ARM_REG_PC)


def gyro_windows():
    # Supply synthetic boundaries at the per-frame provider interface. The
    # original caller must forward each interval unmodified to sample retrieval.
    core = Core()
    u = core.u
    obj, owner, vtable = (core.alloc(n) for n in (0x600, 4, 0x658))
    core.w32(obj + 4, owner)
    core.w32(owner, vtable)
    u.mem_write(obj + 0x560, struct.pack("<4I", 1920, 1080, 2112, 1188))
    windows = ((0x1_0001_0000, 0x1_0001_6000),
               (0x1_0000_E000, 0x1_0002_1000))
    observed = []

    def window(uc, _addr, _size, idx):
        assert uc.reg_read(UC_ARM_REG_R1) == 23
        uc.mem_write(uc.reg_read(UC_ARM_REG_R2), struct.pack("<QQ", *windows[idx]))
        ret(uc)

    def fetch(uc, *_):
        sp = uc.reg_read(UC_ARM_REG_SP)
        start = uc.reg_read(UC_ARM_REG_R2) | uc.reg_read(UC_ARM_REG_R3) << 32
        end, count, samples = struct.unpack("<QII", uc.mem_read(sp, 16))
        observed.append([start, end])
        core.w32(count, 1)
        uc.mem_write(samples, struct.pack("<iiiIQ", -1, 2, 3, 0, (start + end) // 2))
        ret(uc)

    for idx, slot in enumerate((0x220, 0x224)):
        addr = 0x30000100 + 0x10 * idx
        core.w32(vtable + slot, addr | 1)
        u.hook_add(UC_HOOK_CODE, window, idx, begin=addr, end=addr)
    core.w32(vtable + 0x654, 0x30000121)
    hook(u, 0x30000120, fetch)
    hook(u, 0x426700, lambda *_: ret(u))
    hook(u, 0x55786a, lambda *_: u.reg_write(UC_ARM_REG_PC, core.stop))
    core.call(0x5574b8, obj, 23)
    assert observed == [list(w) for w in windows]
    assert [core.r32(obj + offset) for offset in (0x558, 0x55c)] == [1, 1]
    return dict(frame=23, synthetic_rs_and_3dr_windows=observed,
                fetch_va=["0x5576f6", "0x5577f8"],
                counts=[1, 1], matrix_executed=False)


if __name__ == "__main__":
    print(json.dumps(dict(avstream=negotiate(), wincore=margins(),
                          gyro=gyro_windows()), indent=2))
