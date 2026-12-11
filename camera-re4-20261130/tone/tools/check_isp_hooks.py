#!/usr/bin/env python3
"""Verify relocated pre-existing code and run the new ARM trampolines."""
import json
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/pythonlib"))
from elftools.elf.elffile import ELFFile
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn import arm_const as arm

BASE = 0x100000
TEST = 0x300000
RETURN = TEST + 0x100
HELPER = TEST + 0x200
STACK = TEST + 0x800


def check(row):
    name = f"libmmcamera_isp_{row['module']}.so"
    vendor = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
    with (vendor / name).open("rb") as before, (OUT / "build/isp" / name).open("rb") as after:
        old, new = ELFFile(before), ELFFile(after)
        old_text = old.get_section_by_name(".text")
        new_text = new.get_section_by_name(".text")
        native = bytearray(new_text.data())
        for hook in row["hooks"]:
            position = int(hook["entry"], 16) - new_text["sh_addr"]
            native[position:position+4] = bytes.fromhex(hook["prefix"])
        assert bytes(native) == old_text.data()
        for section in (".plt", ".rodata", ".ARM.exidx", ".ARM.extab"):
            assert new.get_section_by_name(section).data() == old.get_section_by_name(section).data()
        # All pre-existing ISP/bridge entries need the same load bias as .text.
        for segment in old.iter_segments():
            if segment["p_type"] == "PT_LOAD" and segment["p_flags"] & 3 == 1 and segment["p_vaddr"]:
                other = next(s for s in new.iter_segments()
                             if s["p_type"] == "PT_LOAD" and s["p_vaddr"] == segment["p_vaddr"] + row["delta"])
                assert other.data() == segment.data()
        vm = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        vm.mem_map(BASE, 0x20000)
        vm.mem_map(TEST, 4096)
        for segment in new.iter_segments():
            if segment["p_type"] == "PT_LOAD":
                vm.mem_write(BASE + segment["p_vaddr"], segment.data())
        vm.mem_write(HELPER, b"\x70\x47")
        for hook in row["hooks"]:
            entry, back, got = [BASE + int(hook[k], 16) for k in ("entry", "continuation", "got")]
            vm.mem_write(got, struct.pack("<I", HELPER | 1))
            original_arg = arm.UC_ARM_REG_R2 if hook["helper"] == "talkman_ltm_dmi" else arm.UC_ARM_REG_R3
            calls = []

            def call_original(u, pc, size, user):
                calls.append("helper")
                assert u.reg_read(arm.UC_ARM_REG_R0) == 11 and u.reg_read(arm.UC_ARM_REG_R1) == 22
                u.reg_write(arm.UC_ARM_REG_PC, u.reg_read(original_arg))

            def finish_original(u, pc, size, user):
                calls.append("continuation")
                assert u.reg_read(arm.UC_ARM_REG_SP) < STACK
                u.reg_write(arm.UC_ARM_REG_R0, 19)
                u.reg_write(arm.UC_ARM_REG_SP, STACK)
                u.reg_write(arm.UC_ARM_REG_PC, RETURN | 1)

            h1 = vm.hook_add(UC_HOOK_CODE, call_original, begin=HELPER, end=HELPER)
            h2 = vm.hook_add(UC_HOOK_CODE, finish_original, begin=back, end=back)
            vm.reg_write(arm.UC_ARM_REG_SP, STACK)
            vm.reg_write(arm.UC_ARM_REG_LR, RETURN | 1)
            vm.reg_write(arm.UC_ARM_REG_R0, 11)
            vm.reg_write(arm.UC_ARM_REG_R1, 22)
            vm.emu_start(entry | 1, RETURN, count=40)
            assert calls == ["helper", "continuation"]
            assert vm.reg_read(arm.UC_ARM_REG_PC) == RETURN and vm.reg_read(arm.UC_ARM_REG_R0) == 19
            vm.hook_del(h1)
            vm.hook_del(h2)
    print(f"PASS {name} native .text/PLT/rodata/unwind and {len(row['hooks'])} Thumb detours")


if __name__ == "__main__":
    for record in json.loads((OUT / "evidence/isp-hooks.json").read_text()):
        check(record)
