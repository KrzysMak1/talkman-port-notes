#!/usr/bin/env python3
"""Replay the Windows branches that motivated RE16 items 8 and 9."""

import ctypes
import math
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

RE16 = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(RE16 / '.pylib'), str(RE16 / 'tests')]
from pe_unicorn import ArmPeEmulator, BIN_CORE
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (
    UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1,
    UC_ARM_REG_R2, UC_ARM_REG_R3, UC_ARM_REG_S0,
)


def word(value):
    return struct.pack('<I', value)


def f32(value):
    return struct.pack('<f', value)


def decode_f32(raw):
    return struct.unpack('<f', raw)[0]


def gamma_flag():
    emu = ArmPeEmulator(BIN_CORE)
    adapter = emu.alloc(0x2c)
    inputs = emu.alloc(12, struct.pack('<3I', 0, 256, 256))
    settings = emu.alloc(0x20)
    curve = emu.alloc(256)
    control = emu.alloc(4)
    descriptor = emu.alloc(0x30)
    fixture = bytes(range(256))

    def fill_iir_curve(uc, _pc, _size, _data):
        # Isolate resampling from the IIR-generated input curve.
        uc.mem_write(curve, fixture)
        uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))

    emu.mu.hook_add(UC_HOOK_CODE, fill_iir_curve, begin=0x4b6ac4, end=0x4b6ac4)
    for ev in (0.0, 1.0, -1.0):
        for flag in (0, 1):
            emu.write(settings + 0x10, f32(ev))
            emu.write(descriptor + 0xc, word(flag) + struct.pack('<4I', 0, 256, 8, curve))
            emu.call(0x48bba8, args=(adapter, inputs, settings, descriptor), stack_args=(control,))
            scale = decode_f32(emu.read(adapter + 8, 4))
            assert scale == (-1 if not flag and ev >= 0 else 1) * 2 ** ev
            expected = bytes(min(255, int(i * scale)) for i in range(256)) if scale > 1 else fixture
            assert emu.read(curve, 256) == expected, (ev, flag, scale)
    print('PASS: gamma EV=0 descriptor 0/1 yields identical 256 bytes; +1 EV differentiates')


def tone_luma():
    emu = ArmPeEmulator(BIN_CORE)
    state = emu.alloc(0x9000)
    emu.write(state + 0xbc, word(3))
    emu.write(state + 0x745, b'\x32')
    emu.write(state + 0x7a4, word(393))
    emu.write(state + 0x8e48, word(256))
    emu.write(state + 0x8998, word(19))
    for luma in (25, 50, 100):
        emu.write(state + 0x8144, word(luma) * 256)
        emu.call(0x64054c, args=(state,))
        index = decode_f32(word(emu.mu.reg_read(UC_ARM_REG_S0)))
        expected = 393 + math.log10(50 / luma) / 0.012837225
        assert abs(index - expected) < 0.0001, index
        if luma == 25:
            assert index > 393
    # Eligible newest ring slot (SOF 16 at SOF 19, delay 3) overrides row 393.
    emu.write(state + 0xb8, word(0x10001))
    emu.write(state + 0x18, word(16) + word(100))
    emu.write(state + 0x8144, word(50) * 256)
    emu.call(0x64054c, args=(state,))
    assert decode_f32(word(emu.mu.reg_read(UC_ARM_REG_S0))) == 100
    print('PASS: WinCore 393 can grow through luma correction; delayed integer row wins')


def ltm_strength():
    emu = ArmPeEmulator(BIN_CORE)
    state, chroma, strength, iface, methods = (
        emu.alloc(n) for n in (0x2200, 0xe854, 4, 4, 0xa0)
    )
    emu.write(state + 0xb78, word(iface))
    emu.write(iface, word(methods))
    gain_api, index_api, count_api = (emu.alloc(4) for _ in range(3))
    for slot, stub in ((0x3c, gain_api), (0x9c, index_api), (0, count_api)):
        emu.write(methods + slot, word(stub | 1))
    gain, index, frames, settled = 0, 0, 0, 0

    def mock(uc, pc, _size, _data):
        r0, r1, r2, r3 = [uc.reg_read(reg) for reg in (
            UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3)]
        if pc == 0x55ae54:
            assert r3 <= r1
            emu.write(r0, emu.read(r2, r3))
        elif pc == gain_api:
            emu.write(r1, word(8) + word(gain))
        elif pc == index_api:
            emu.write(r1, word(index))
        elif pc == count_api:
            emu.write(r1, word(frames))
            emu.write(r2, word(settled))
        uc.reg_write(UC_ARM_REG_R0, 0)
        uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR))

    for address in (0x55ae54, 0x426700, gain_api, index_api, count_api):
        emu.mu.hook_add(UC_HOOK_CODE, mock, begin=address, end=address)
    gamma = RE16.parent / 'android-19/device/msft/talkman/camera/windows_gamma'
    with tempfile.TemporaryDirectory() as work:
        library = Path(work) / 'ltm.so'
        subprocess.run([os.environ.get('CC', 'cc'), '-shared', '-fPIC', '-ffp-contract=off',
                        '-I', str(gamma), '-x', 'c', '-', '-o', str(library)], check=True,
                       text=True, input='''
#include "windows_ltm_algo.h"
float strength(float gain, int index, int prior, unsigned count, int settled,
               float previous, unsigned gts, unsigned start, unsigned end,
               int lux_start, int lux_end) {
    return windows_ltm_strength_params(gain, index, prior, count, settled, previous,
                                       gts, start, end, lux_start, lux_end);
}
''')
        compare = ctypes.CDLL(str(library)).strength
        compare.restype = ctypes.c_float
        compare.argtypes = [ctypes.c_float, ctypes.c_int, ctypes.c_int, ctypes.c_uint,
                            ctypes.c_int, ctypes.c_float, ctypes.c_uint, ctypes.c_uint,
                            ctypes.c_uint, ctypes.c_int, ctypes.c_int]
        # Unequal thresholds exercise all five blended fields independently of donor defaults.
        a = (256, 450, 3900, 5, 20)
        b = (320, 550, 4600, 8, 24)
        emu.write(chroma + 0xe49c, word(1))
        emu.write(chroma + 0xe7b0, struct.pack('<5i', *a))
        emu.write(chroma + 0xe4d4, struct.pack('<5i', *b))
        cases = 0
        for weight in (0, .25, .5, 1):
            emu.write(chroma + 0xe4c8, f32(weight))
            emu.write(state + 0xc34, word(0) + f32(0))
            prior, previous = 0, 0
            params = tuple(int(x * weight + y * (1 - weight) + .5) for x, y in zip(a, b))
            for frames, (gain, index) in enumerate([(256, 10), (462, 17), (512, 29),
                  (2048, 30), (4100, 30), (5000, 55), (700, 54)] * 4, 1):
                settled = int(frames < 19 or frames % 2 == 0)
                assert emu.call(0x526014, args=(state, chroma, strength)) == 0
                assert struct.unpack('<5i', emu.read(state + 0xc40, 20)) == params
                actual = compare(gain / 256, index, prior, frames, settled, previous, *params)
                assert f32(actual) == emu.read(strength, 4), (weight, frames, actual)
                prior, previous = index, actual
                cases += 1
    print(f'PASS: LTM C strength matches Windows at the float32 bit level in {cases} cases')


if __name__ == '__main__':
    gamma_flag()
    tone_luma()
    ltm_strength()
