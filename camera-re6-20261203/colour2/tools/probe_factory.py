#!/usr/bin/env python3
"""Replay the WinCore MSM8992 factory, intercepting only its registry sink."""
from pathlib import Path
import sys

from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
from emulate_dcc import Decoder


def factory(d):
    blocks = {}

    def add(emu, pc, size, data):
        block = emu.reg_read(UC_ARM_REG_R1)
        key = emu.reg_read(UC_ARM_REG_R2)
        assert block and key not in blocks
        blocks[key] = (block, d.r32(block))
        emu.reg_write(UC_ARM_REG_R0, 0)
        emu.reg_write(UC_ARM_REG_PC, emu.reg_read(UC_ARM_REG_LR))

    handle = d.u.hook_add(UC_HOOK_CODE, add, begin=0x457f4c, end=0x457f4c)
    try:
        assert d.call(0x450614, d.alloc(0x400), 0, 0, 0) == 0
    finally:
        d.u.hook_del(handle)
    assert len(blocks) == 25
    return blocks


if __name__ == "__main__":
    d = Decoder()
    for key, (ptr, vt) in factory(d).items():
        print(f"{key:08x} vtable={vt:08x} methods=" +
              ",".join(f"{d.r32(vt + 4*i):08x}" for i in range(7)))
