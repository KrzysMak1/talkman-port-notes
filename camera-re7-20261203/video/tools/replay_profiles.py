"""Replay Windows parameter selection up to the profile API boundary."""
from pathlib import Path
from uuid import UUID
import json
import os
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(WORK / p) for p in (
    "tools/pythondeps", "windows-rear-camera-20261030/pythonlib",
    "camera-parity-20261113/gamma", "camera-parity-20261113/full-plan/slowmo-20261124")]
from read_windows_system_file import NTFS, read_system
from inspect_slowmo import PE, DEFAULT
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB, UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                               UC_ARM_REG_R5, UC_ARM_REG_SP, UC_ARM_REG_PC, UC_ARM_REG_LR)

STACK = 0x30000000
REGS = (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3)

def machine(pe):
    u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
    end = max(va + max(vsize, size) for _, va, vsize, _, size in pe.secs)
    u.mem_map(pe.base, ((end - pe.base + 0xfff) & ~0xfff))
    for _, va, _, raw, size in pe.secs:
        if size:
            u.mem_write(va, pe.b[raw:raw + size])
    u.mem_map(STACK, 0x1000)
    u.reg_write(UC_ARM_REG_SP, STACK)
    return u

def location(pe, va):
    return {"va": hex(va), "file_offset": hex(pe.off(va))}

def replay_app():
    pe = PE(DEFAULT)
    rows = []
    for fps, bitrate in ((24, 0x2600000), (25, 0x2900000), (30, 0x3200000)):
        u = machine(pe)
        u.mem_write(STACK + 0x24, struct.pack("<I", fps))
        u.reg_write(UC_ARM_REG_R5, STACK + 0x80)

        def lookup(uc, addr, size, data):
            # Stand-in object for the get_Video WinRT dispatch in this fragment.
            uc.reg_write(UC_ARM_REG_R0, STACK + 0x80)
            uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))

        u.hook_add(UC_HOOK_CODE, lookup, begin=0x6a4d64, end=0x6a4d64)
        u.emu_start(0x7309b7, 0x730a4a, count=70)
        dispatch, obj, value, slot = [u.reg_read(reg) for reg in REGS]
        assert u.reg_read(UC_ARM_REG_PC) == 0x730a4a
        assert (dispatch, value, slot) == (0x47d5a4, bitrate, 6)
        rows.append(dict(fps=fps, bitrate=value, slot=slot,
                         setter_call=location(pe, 0x730a4a)))
    return rows

def subtype_guid(pe, va):
    return str(UUID(bytes_le=pe.read(va, 16)))

def replay_factory():
    with (WORK / "windows-display-20261125/36.MainOS.ntfs").open("rb") as image:
        data, _ = read_system(NTFS(image), "Windows/System32/Windows.Media.dll")
    with os.fdopen(os.memfd_create("media-profile"), "w+b") as handle:
        handle.write(data)
        handle.flush()
        pe = PE(f"/proc/self/fd/{handle.fileno()}")
    rows = []
    table = 0x10256170
    for level in range(1, 10):
        branch = table + 2 * struct.unpack("<H", pe.read(table + 2 * level, 2))[0]
        if branch not in (0x10256320, 0x102563fc, 0x102564d8):
            continue
        u = machine(pe)
        u.reg_write(UC_ARM_REG_R1, level)
        inputs = {}

        def capture(uc, addr, size, data):
            r0, r1, r2, r3 = [uc.reg_read(reg) for reg in REGS]
            first_stack_arg = struct.unpack("<I", uc.mem_read(STACK, 4))[0]
            caller = (uc.reg_read(UC_ARM_REG_LR) & ~1) - 4
            if addr == 0x1024f6bc:
                inputs["audio"] = dict(bitrate=r1, channels=r2, sample_rate=r3,
                                       bits=first_stack_arg, subtype_guid=subtype_guid(pe, r0),
                                       call=location(pe, caller))
                uc.reg_write(UC_ARM_REG_R0, 0)  # Simulate successful audio properties factory.
                uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))
            else:
                inputs["video"] = dict(subtype=pe.read(r0, 4).decode("ascii"),
                                       bitrate=r1, width=r2, height=r3, fps=first_stack_arg,
                                       call=location(pe, caller))
                uc.emu_stop()  # Capture the video factory call, no COM or encoding.
        for addr in (0x1024f6bc, 0x10252dd8):
            u.hook_add(UC_HOOK_CODE, capture, begin=addr, end=addr)
        u.emu_start(0x10256167, 0, count=90)
        assert inputs["audio"]["bitrate"] == 192000 and inputs["audio"]["sample_rate"] == 48000
        assert inputs["audio"]["channels"] == 2 and inputs["video"]["fps"] == 30
        rows.append(dict(enum=level, branch=location(pe, branch), **inputs))
    assert [(r["enum"], r["video"]["width"], r["video"]["bitrate"]) for r in rows] == [
        (1, 1920, 18000000), (2, 1280, 9000000), (8, 3840, 36000000)]
    assert all(r["video"]["subtype"] == "H264" for r in rows)
    return rows

print(json.dumps(dict(app_uhd=replay_app(), media_create_mp4=replay_factory()), indent=2))
