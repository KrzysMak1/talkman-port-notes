#!/usr/bin/env python3
"""Verify the mode argument used by the rehosted Windows CCM entry."""

import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tests"))
from pe_unicorn import ArmPeEmulator, BIN_CORE
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_SP


def main():
    emu = ArmPeEmulator(BIN_CORE)
    flags = []

    def stub_callee(mu, address, size, data):
        if address == 0x48FFC4:
            sp = mu.reg_read(UC_ARM_REG_SP)
            flags.append(struct.unpack("<I", emu.read(sp + 8, 4))[0])
        mu.reg_write(UC_ARM_REG_PC, mu.reg_read(UC_ARM_REG_LR))

    for callee in (0x48FFC4, 0x4B767C, 0x4902B4, 0x490344):
        emu.mu.hook_add(UC_HOOK_CODE, stub_callee, begin=callee, end=callee)

    core, ae, wb, mode = (emu.alloc(n) for n in (0x300, 32, 92, 32))
    for value in (0, 1, 2, 4):
        emu.write(mode + 4, struct.pack("<I", value))
        emu.call(0x48FEF8, args=(core, ae, 0, wb), stack_args=(mode,))
    assert flags == [0, 0, 1, 1], flags
    print("PASS 0x48fef8 fifth argument: mode 0/1/2/4 -> desaturation flag 0/0/1/1")


if __name__ == "__main__":
    main()
