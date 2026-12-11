#!/usr/bin/env python3
"""Replay Clark WB40's converter and Gamma44's calls to the DMI queue."""
from hashlib import sha256
import json
from pathlib import Path
import struct

from elftools.elf.elffile import ELFFile
from unicorn import Uc, UC_ARCH_ARM, UC_HOOK_CODE, UC_MODE_THUMB
from unicorn import arm_const as arm

WORK = Path(__file__).resolve().parents[3]
LIB = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
REGS = (arm.UC_ARM_REG_R0, arm.UC_ARM_REG_R1, arm.UC_ARM_REG_R2, arm.UC_ARM_REG_R3)
STATE, CTX, STACK, DONE = (0x11000, 0x13000, 0x1E000, 0x1F000)


def load(name, directory=LIB):
    path = directory / f"libmmcamera_isp_{name}.so"
    u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
    u.ctl_set_cpu_model(arm.UC_CPU_ARM_CORTEX_A15)
    u.mem_map(0, 0x20000)
    with path.open("rb") as source:
        for seg in ELFFile(source).iter_segments():
            if seg["p_type"] == "PT_LOAD":
                u.mem_write(seg["p_vaddr"], seg.data())
    u.reg_write(arm.UC_ARM_REG_C1_C0_2, 0xf00000)
    u.reg_write(arm.UC_ARM_REG_FPEXC, 0x40000000)
    return u, sha256(path.read_bytes()).hexdigest()


def call(u, entry, *args):
    u.reg_write(arm.UC_ARM_REG_SP, STACK)
    u.reg_write(arm.UC_ARM_REG_LR, DONE | 1)
    for reg, value in zip(REGS, args):
        u.reg_write(reg, value)
    if len(args) > 4:
        u.mem_write(STACK, struct.pack("<" + "I" * (len(args)-4), *args[4:]))
    u.emu_start(entry | 1, DONE, count=50000)
    assert u.reg_read(arm.UC_ARM_REG_PC) == DONE
    return u.reg_read(arm.UC_ARM_REG_R0)


def ret(u, value):
    u.reg_write(arm.UC_ARM_REG_R0, value)
    u.reg_write(arm.UC_ARM_REG_PC, u.reg_read(arm.UC_ARM_REG_LR))


def unpack(u, fmt, addr):
    return struct.unpack(fmt, u.mem_read(addr, struct.calcsize(fmt)))


def wb():
    u, digest = load("wb40")
    samples = ((256, 256, 256), (255, 257, 259), (384, 640, 512), (8190, 8191, 8192))
    byte_hash = sha256()
    for codes in samples:
        u.mem_write(STATE, bytes(16) + struct.pack("<4f", *(x/256 for x in codes), 1.0))
        call(u, 0x1100, STATE)
        r, g, b = (((x+1)//2) & 0xFFF for x in codes)
        actual = bytes(u.mem_read(STATE, 8))
        assert actual == struct.pack("<II", g | (b << 16), r)
        byte_hash.update(actual)
    return {"elf_sha256": digest, "compared_bytes": 8 * len(samples),
            "words_sha256": byte_hash.hexdigest(), "unity": ["0x00800080", "0x00000080"]}


def gamma():
    u, digest = load("gamma44")
    bridge = WORK / "camera-parity-20261113/gamma/gamma-bridge-build.json"
    hook = next(h for h in json.loads(bridge.read_text())["hook_layout"]
                if h["helper"] == "talkman_gamma_queue")
    assert hook["entry"] == "0x3d90"
    # Restore the four displaced prologue bytes in Unicorn memory only.
    u.mem_write(0x3d90, bytes.fromhex(hook["original_prefix"]))
    util, util_digest = load("sub_module")
    native_calls = []
    queued = []
    heap = 0x14000

    def capture(emu, pc, size, _):
        args = tuple(emu.reg_read(reg) for reg in REGS)
        sp = emu.reg_read(arm.UC_ARM_REG_SP)
        native_calls.append((pc, args, unpack(emu, "<3I", sp),
                             bytes(emu.mem_read(args[0], args[1]))))
        ret(emu, 1)

    def gamma_copy(emu, pc, size, _):
        dst, src, count = (emu.reg_read(reg) for reg in REGS[:3])
        emu.mem_write(dst, bytes(emu.mem_read(src, count)))
        ret(emu, dst)

    u.hook_add(UC_HOOK_CODE, gamma_copy, begin=0x2350, end=0x2350)

    def util_boundary(emu, pc, size, _):
        nonlocal heap
        r0, r1, r2 = (emu.reg_read(reg) for reg in REGS[:3])
        if pc == 0x1910:  # PLT allocation
            result = heap
            heap += (r0 + 15) & ~15
            assert heap < STACK
        elif pc in (0x191c, 0x1af0):  # PLT clear/copy
            emu.mem_write(r0, bytes(r2) if pc == 0x191c else bytes(emu.mem_read(r1, r2)))
            result = r0
        else:  # Queue handoff
            count, length, data, commands = unpack(emu, "<HHII", r1)
            queued.append((unpack(emu, "<" + "I" * (4*count), commands),
                           bytes(emu.mem_read(data, length))))
            result = 1
        ret(emu, result)

    for entry in (0x23bc, 0x23c8):
        u.hook_add(UC_HOOK_CODE, capture, begin=entry, end=entry)
    for entry in (0x1910, 0x191c, 0x1af0, 0x1ae4):
        util.hook_add(UC_HOOK_CODE, util_boundary, begin=entry, end=entry)

    regs = (0x910, 0, 4, 1, 0x914, 4, 4, 1, 0x10, 12, 0x400, 5,
            0x910, 8, 4, 1, 0x914, 4, 4, 1)
    compared = 0
    selections = {}
    for bank in (0, 7):
        native_calls.clear()
        queued.clear()
        u.mem_write(STATE+0x87c, struct.pack("<I", bank))
        payloads = [struct.pack("<256I", *(channel*1024+i for i in range(256)))
                    for channel in range(3)]
        for offset, payload in zip((0xc80, 0x1080, 0x880), payloads):
            u.mem_write(STATE+offset, payload)
        assert call(u, 0x3d90, CTX, STATE) == 1
        assert len(native_calls) == 4
        selectors = []
        for i, (pc, args, stack, payload) in enumerate(native_calls[:3]):
            assert pc == 0x23bc and args[1:] == (0x400, 9 + 2*i + (bank & 1), 5)
            assert stack == (0x910, 0x914, CTX) and payload == payloads[i]
            util.mem_write(STATE, payload)
            assert call(util, 0x539c, STATE, *args[1:], *stack) == 1
            selector = 0x100 + args[2]
            expected = struct.pack("<3I", selector, 0, 0x100) + payload
            assert queued[-1] == (regs, expected)
            selectors.append(hex(selector))
            compared += len(expected) + 4*len(regs)
        assert native_calls[3][0] == 0x23c8
        assert native_calls[3][1][1:] == (4, 0, 0x638)
        assert native_calls[3][2] == (1, 0, CTX)
        assert native_calls[3][3] == struct.pack("<I", bank)
        assert unpack(u, "<I", STATE+0x87c) == (bank ^ 7,)
        selections[bank] = selectors
    return {"elf_sha256": digest, "sub_module_sha256": util_digest,
            "bank_by_g_b_r": selections, "compared_dmi_bytes": compared}


if __name__ == "__main__":
    print(json.dumps({"wb": wb(), "gamma": gamma()}, indent=2))
