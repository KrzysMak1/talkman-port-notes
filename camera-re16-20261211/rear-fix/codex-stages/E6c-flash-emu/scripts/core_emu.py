#!/usr/bin/env python3
"""core_emu.py - E6c: minimalny Unicorn dla funkcji czystych z qccamcore8992.sys (ARM Thumb-2, A15+VFP) - oryginalny kod z MainOS.
Importy -> atrapy 'bx lr' (R0=0). Uzywane do potwierdzenia wzoru AUTO (0x63cef0, 0x63ceb4, 0x63c518)."""
import hashlib, struct
from pathlib import Path
import pefile
from unicorn import *
from unicorn.arm_const import *
SHA = None
P = Path(__file__).resolve().parent.parent / 'inputs' / 'qccamcore8992.sys'
BASE = 0x400000; STACK = 0x50000000; HEAP = 0x60000000; STOP = 0x70000000


class Core:
    def __init__(self):
        data = P.read_bytes(); self.sha = hashlib.sha256(data).hexdigest()
        pe = pefile.PE(data=data); img = pe.get_memory_mapped_image()
        uc = self.uc = Uc(UC_ARCH_ARM, UC_MODE_THUMB); uc.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        uc.reg_write(UC_ARM_REG_C1_C0_2, 0xf00000); uc.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
        uc.mem_map(BASE, (pe.OPTIONAL_HEADER.SizeOfImage + 0xfff) & ~0xfff); uc.mem_write(BASE, img)
        uc.mem_map(STACK, 0x100000); uc.mem_map(HEAP, 0x400000); uc.mem_map(STOP, 0x1000); uc.mem_write(STOP, b'\x70\x47')
        self.heap = HEAP + 0x1000

    def alloc(self, n):
        p = self.heap; self.heap += (n + 15) & ~15; return p

    def w32(self, a, v): self.uc.mem_write(a, struct.pack('<I', v & 0xffffffff))
    def r32(self, a): return struct.unpack('<I', bytes(self.uc.mem_read(a, 4)))[0]

    def call(self, addr, *args, max_insn=200000):
        uc = self.uc
        for i, r in enumerate((UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3)):
            uc.reg_write(r, (args[i] if i < len(args) else 0) & 0xffffffff)
        uc.reg_write(UC_ARM_REG_SP, STACK + 0xff000); uc.reg_write(UC_ARM_REG_LR, STOP | 1)
        uc.emu_start(addr | 1, STOP, count=max_insn)
        assert uc.reg_read(UC_ARM_REG_PC) & ~1 == STOP, 'limit instrukcji'
        return uc.reg_read(UC_ARM_REG_R0)


def strobe_py(a):
    """wzor z 0x63cef0 (float32 w kolejnosci instrukcji)"""
    import struct as s
    f = lambda x: s.unpack('<f', s.pack('<f', x))[0]
    fv4 = f(float((a['lines_per_frame'] * a['preview_fps_q8']) & 0xffffffff))
    fv2 = f(float(a['snap_fps_q8'])); fv1 = f(float((a['cur_lines'] << 8) & 0xffffffff)); fv3 = f(float(a['gain0_q8']))
    lhs = f(f(f(256.0 / fv2) * fv3) * 0.00390625); rhs = f(f(fv1 / fv4) * f(a['cur_gain']))
    return int(lhs <= rhs), lhs, rhs
