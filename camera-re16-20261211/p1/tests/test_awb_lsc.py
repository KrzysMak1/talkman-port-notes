#!/usr/bin/env python3
"""Probe the donor AWB controls and exact float hand-off to LSC."""
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tests"))
from pe_unicorn import ArmPeEmulator, BIN_CORE
from unicorn.arm_const import UC_ARM_REG_R2, UC_ARM_REG_S0


def put_words(emu, address, *values):
    emu.write(address, struct.pack(f"<{len(values)}I", *values))


def get_word(emu, address):
    return struct.unpack("<I", emu.read(address, 4))[0]


def float_bits(value):
    return struct.unpack("<I", struct.pack("<f", value))[0]


def read_s0(emu):
    return struct.unpack("<f", struct.pack("<I", emu.mu.reg_read(UC_ARM_REG_S0)))[0]


def test_awb_call():
    emu = ArmPeEmulator(BIN_CORE)
    # Isolate the original adapter dispatcher. Record the solver's incoming
    # arguments using a tiny Thumb stub and return a nonzero solver status.
    for address in (0x496B24, 0x496768, 0x4995C8, 0x499718, 0x499478):
        emu.write(address, b"\x70\x47")  # bx lr
    emu.write(0x4B9570, b"\x01\x20\x70\x47")  # movs r0, #1; bx lr
    adapter, stats, settings = (emu.alloc(n) for n in (0x1C18, 0x144, 16))
    exposure, controls, aperture = (emu.alloc(n) for n in (8, 16, 2))
    emu.write(aperture, struct.pack("<H", 240))
    put_words(emu, adapter + 0x364, aperture, 1)
    put_words(emu, adapter + 0x408, 0, 5, 8)
    put_words(emu, adapter + 0xB8, 0x10203040)
    put_words(emu, exposure, 0, 0xFFFFFFFF)

    def call():
        emu.call(0x4977B8, (adapter, stats, settings, exposure), (controls, 0, 0, 256))

    put_words(emu, controls, 1, 0)
    call()
    assert emu.read(adapter + 0x78, 1) == b"\x01"
    assert get_word(emu, adapter + 0xC8) == 0

    put_words(emu, controls, 0, 1)
    call()
    assert emu.read(adapter + 0x78, 1) == b"\x00"
    assert get_word(emu, adapter + 0xC8) == 0x10203040
    assert emu.mu.reg_read(UC_ARM_REG_R2) == 1
    assert abs(read_s0(emu) - 2.4) < 1e-6

    put_words(emu, exposure, 190, 0)
    call()
    assert abs(read_s0(emu) - 1.9) < 1e-6
    print("PASS AWB: skip vs a new solver pass, normal branch copy, DCC 2.40 and override 1.90")


def test_lsc_input():
    emu = ArmPeEmulator(BIN_CORE)
    awb = emu.alloc(0x74)
    results = emu.alloc(0x2000)
    nips = emu.alloc(0x18)
    plugin = emu.alloc(0xC)
    stats = emu.alloc(0x168)
    lsc = emu.alloc(0x1D4)
    put_words(emu, nips + 0x14, results)
    put_words(emu, plugin + 4, nips)
    put_words(emu, stats + 0x124, 512, 288)
    # +0x54 is deliberately dissimilar to illuminance at +0x48.
    lux_bits = float_bits(12.25)
    put_words(emu, awb + 0x48, lux_bits, 0, 0, 256, 256)
    emu.call(0x48EFA4, (results, awb))
    assert get_word(emu, results + 0x710) == 256
    results_data = emu.call(0x442E80, (plugin,))
    assert results_data == results + 8
    lsc_inputs = emu.call(0x49F978, (lsc, stats, results_data, 0), (0,))
    assert lsc_inputs == lsc + 0x10
    assert get_word(emu, lsc_inputs) == lux_bits
    assert get_word(emu, lsc_inputs + 8) == 576
    print("PASS LSC: original AWB +0x48 delivered verbatim to LSC and Q8 gain product=576")


def test_lsc_strength_route():
    emu = ArmPeEmulator(BIN_CORE)
    core, grid_list, grid, tuning, analysis = (emu.alloc(n) for n in (0x140, 16, 36, 24, 256))
    grid_slot = emu.alloc(4, struct.pack("<I", grid))
    put_words(emu, core + 0xDC, grid_list)
    put_words(emu, core + 0xF4, tuning)
    put_words(emu, grid_list, 1, 0, 0, grid_slot)
    put_words(emu, grid, 17 | (13 << 16))
    put_words(emu, grid + 0x14, grid, grid, grid, grid)
    emu.write(analysis, b"\x01")
    # Stub forced mesh selection and mesh application. Keep original
    # float handling, table selection and interpolation between those calls.
    for address in (0x4D63D4, 0x4D5910):
        emu.write(address, b"\x00\x20\x70\x47")

    def strength(lux):
        emu.call(0x4D5420, (core, 4300, 512, 0), (0, analysis, 0, 0, 0, 0),
                 {UC_ARM_REG_S0: float_bits(lux)})
        return read_s0(emu)

    assert abs(strength(10.0) - 0.51) < 1e-6
    assert abs(strength(-1.0) - 0.70) < 1e-6
    # Synthetic tuning tables take priority over the built-in defaults.
    keys = emu.alloc(4, struct.pack("<2H", 0, 100))
    values = emu.alloc(4, struct.pack("<2H", 40, 60))
    put_words(emu, tuning + 0xC, 2, keys, values)
    assert abs(strength(10.0) - 0.42) < 1e-6
    print("PASS LSC: per-frame priorities tuned lux=0.42, built-in lux=0.51, gain fallback=0.70")


if __name__ == "__main__":
    test_awb_call()
    test_lsc_input()
    test_lsc_strength_route()
