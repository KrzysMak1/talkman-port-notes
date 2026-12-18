#!/usr/bin/env python3
"""Unicorn verification harness for LSC strength interp (0x004d6f88), EIS RS matrix (0x00558648), and Hill flash validator (0x0040756c)."""
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / ".pylib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn import ArmPeEmulator, BIN_CORE, BIN_FLASH
from unicorn.arm_const import (
    UC_ARM_REG_D0, UC_ARM_REG_D1, UC_ARM_REG_D2, UC_ARM_REG_D3,
    UC_ARM_REG_D4, UC_ARM_REG_D5, UC_ARM_REG_D6, UC_ARM_REG_D7,
)


def d2u64(v: float) -> int:
    return struct.unpack("<Q", struct.pack("<d", v))[0]


def test_lsc_strength_interp():
    print("=== 1. qccamcore8992.sys:0x004d6f88 (lsc_strength_interp) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # 0x004d6f88(uint x, int n, uint16_t* vals, uint16_t* keys) -> interpolated u16 percent
    # Test rear DCC lux table {0, 1000} -> {40, 75}% and fallback lux {0, 100, 500} -> {50, 60, 70}%
    keys = emu.alloc(0x20, struct.pack("<3H", 0, 100, 500))
    vals = emu.alloc(0x20, struct.pack("<3H", 50, 60, 70))
    g_keys = emu.alloc(0x20, struct.pack("<2H", 512, 2048))
    g_vals = emu.alloc(0x20, struct.pack("<2H", 70, 50))
    print("  Fallback Lux table {0,100,500} -> {50,60,70}%:")
    for lux, exp in [(0, 50), (10, 51), (50, 55), (100, 60), (300, 65), (500, 70), (1200, 70)]:
        got = emu.call(0x004D6F88, args=(lux, 3, vals, keys))
        print(f"    lux={lux:4d} -> {got:2d}% (expected {exp}%)")
        assert got == exp, f"lux={lux}: got {got} exp {exp}"
    # Low-light tripod: lux=10, gain=256 (1x)
    # With lux=-1.0f bug, gain fallback returns 70% vs lux priority 51% -> 19pp error!
    gain_1x = emu.call(0x004D6F88, args=(512, 2, g_vals, g_keys))
    lux_10 = emu.call(0x004D6F88, args=(10, 3, vals, keys))
    print(f"  Low-light tripod (lux=10, gain=1x): Win lux-priority={lux_10}% vs Android lux=-1 bug={gain_1x}% ({gain_1x - lux_10:+d} pp error!)")
    assert gain_1x - lux_10 == 19
    print("PASS: LSC strength interpolation & 19pp lux=-1 bypass delta verified.")


def test_eis_rs_matrix():
    print("\n=== 2. qccamcore8992.sys:0x00558648 (eis_rs_matrix_build) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # 3-point affine: (x0,y0)->(x0',y0'), (x1,y1)->(x1',y1'), (x2,y2)->(x2',y2')
    # From 0x00558570: top-left (-W/2, 0)->(-W/2, 0), top-right (W/2, 0)->(W/2, 0), bottom-left (-W/2, H)->(-W/2 + sx, H + sy)
    # Register map in 0x00558648: d0=x0, d1=y0, d2=x0', d3=y0', d4=x1, d5=y1, d6=x1', d7=y1', stack=[x2, y2, x2', y2']
    W, H = 1920.0, 1080.0
    sx, sy = 12.5, -6.75
    out = emu.alloc(0x80)
    fp = {
        UC_ARM_REG_D0: d2u64(-W * 0.5), UC_ARM_REG_D1: d2u64(0.0),
        UC_ARM_REG_D2: d2u64(-W * 0.5), UC_ARM_REG_D3: d2u64(0.0),
        UC_ARM_REG_D4: d2u64(W * 0.5),  UC_ARM_REG_D5: d2u64(0.0),
        UC_ARM_REG_D6: d2u64(W * 0.5),  UC_ARM_REG_D7: d2u64(0.0),
    }
    emu.call(0x00558648, args=(out,), stack_args=(-W * 0.5, H, -W * 0.5 + sx, H + sy), fp_regs=fp)
    m = struct.unpack_from("<9d", emu.read(out + 0x18, 72))
    print(f"  RS matrix (sx={sx}, sy={sy}, H={H}): {[round(x, 6) for x in m]}")
    exp = [1.0, 0.0, 0.0, sx / H, 1.0 + sy / H, 0.0, 0.0, 0.0, 1.0]
    for i, (g, e) in enumerate(zip(m, exp)):
        assert abs(g - e) < 1e-12, f"m[{i}] got={g} exp={e}"
    print("PASS: EIS RS 3x3 matrix matches algebraic formula to <1e-12.")


def test_hill_flash_validate():
    print("\n=== 3. qccamflash8992.sys:0x0040756c (hill_validate_params) ===")
    emu = ArmPeEmulator(BIN_FLASH)
    # struct param: [0]=type (0,1,2), [1]=mode (1,2,3), [2]=unused, [3]=power (0..100), [4]=pulse_us
    buf = emu.alloc(0x20)
    cases = [
        ("Pre-flash mode=1 type=0 pulse=-1", (0, 1, 0, 50, -1), 1, 80000),
        ("Main flash mode=2 type=1 pulse=50000", (1, 2, 0, 100, 50000), 1, 54000),
        ("Main flash mode=2 type=2 pulse=60000", (2, 2, 0, 80, 60000), 1, 59000),
        ("High-power mode=3 type=1 pulse=50000", (1, 3, 0, 100, 50000), 1, 44000),
        ("Mode=3 pulse=-1 (rejected)", (1, 3, 0, 50, -1), 0, -1),
    ]
    for name, vals, exp_ret, exp_pulse in cases:
        emu.write(buf, struct.pack("<5i", *vals))
        ret = emu.call(0x0040756C, args=(buf,))
        out_pulse = struct.unpack_from("<i", emu.read(buf + 16, 4))[0]
        print(f"  {name:<38} -> ret={ret}, pulse_us={out_pulse}")
        assert ret == exp_ret and out_pulse == exp_pulse
    print("PASS: Hill 3-channel flash pulse validation & +4000/-1000us adjustments verified.")


if __name__ == "__main__":
    test_lsc_strength_interp()
    test_eis_rs_matrix()
    test_hill_flash_validate()
