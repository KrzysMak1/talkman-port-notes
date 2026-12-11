#!/usr/bin/env python3
"""Replay the unmodified Clark LA40 writer, recording native queue packets."""
from hashlib import sha256
import json
from pathlib import Path
import struct

from elftools.elf.elffile import ELFFile
from unicorn import Uc, UC_ARCH_ARM, UC_HOOK_CODE, UC_MODE_THUMB
from unicorn import arm_const as arm

WORK = Path(__file__).resolve().parents[3]
ELF = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_luma_adaptation40.so"
u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
u.ctl_set_cpu_model(arm.UC_CPU_ARM_CORTEX_A15)
u.mem_map(0, 0x10000)
with ELF.open("rb") as source:
    for seg in ELFFile(source).iter_segments():
        if seg["p_type"] == "PT_LOAD":
            u.mem_write(seg["p_vaddr"], seg.data())
u.mem_map(0x10000, 0x10000)
u.reg_write(arm.UC_ARM_REG_C1_C0_2, 0xf00000)
u.reg_write(arm.UC_ARM_REG_FPEXC, 0x40000000)
heap = 0x12000
packets = []
state = 0x11000
done = 0x19000


def copy(emu, pc, count, _):
    global heap
    r0, r1, r2 = (emu.reg_read(reg) for reg in (arm.UC_ARM_REG_R0, arm.UC_ARM_REG_R1, arm.UC_ARM_REG_R2))
    if pc == 0x1070:  # malloc
        result, heap = heap, heap + ((r0+15)&~15)
        assert heap < 0x17000
    elif pc in (0x107c, 0x1028):  # memcpy, memcpy4
        emu.mem_write(r0, bytes(emu.mem_read(r1, r2)))
        result = r0
    else:
        n, size, data, regs = struct.unpack("<HHII", emu.mem_read(r1, 12))
        commands = tuple(struct.iter_unpack("<4I", emu.mem_read(regs, 16*n)))
        payload = bytes(emu.mem_read(data, size))
        packets.append((n, size, commands, payload))
        result = 1
    emu.reg_write(arm.UC_ARM_REG_R0, result)
    emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))


for entry in (0x1070, 0x107c, 0x1028, 0x1088):
    u.hook_add(UC_HOOK_CODE, copy, begin=entry, end=entry)

rows = []
for bank in (0, 1):
    packets.clear()
    payload = struct.pack("<64I", *(x*371 + 217 for x in range(64)))
    u.mem_write(state+0x444, struct.pack("<I", bank)+payload)
    for reg, value in ((arm.UC_ARM_REG_R0, 0x10000), (arm.UC_ARM_REG_R1, state),
                       (arm.UC_ARM_REG_SP, 0x18800), (arm.UC_ARM_REG_LR, done|1)):
        u.reg_write(reg, value)
    u.emu_start(0x21f1, done, count=50000)
    assert u.reg_read(arm.UC_ARM_REG_PC) == done and u.reg_read(arm.UC_ARM_REG_R0) == 1
    address = ((0x910, 0, 4, 1), (0x914, 4, 4, 1))
    assert packets == [(2, 4, address, struct.pack("<I", 0x112+bank)),
                       (1, 256, ((0, 0, 256, 5),), payload),
                       (2, 4, address, struct.pack("<I", 0x100)),
                       (1, 4, ((0x63c, 0, 4, 0),), struct.pack("<I", bank))], [(n, size, cmd, data[:8].hex()) for n, size, cmd, data in packets]
    rows.append({"bank": bank, "data_sha256": sha256(packets[1][3]).hexdigest(),
                 "queued_table_bytes": 256, "cmd_len_by_node": [p[1] for p in packets],
                 "commands": [p[2] for p in packets]})
print(json.dumps(rows, indent=2))
