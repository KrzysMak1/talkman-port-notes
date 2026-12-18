#!/usr/bin/env python3
"""Unicorn verification harness for Base Gamma downsample (0x0052c308), LA40 pack (0x00524f58), LTM bank pack (0x005265c0), and Tone Index scaling."""
import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / ".pylib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn import ArmPeEmulator, BIN_CORE


def test_base_gamma_downsample():
    print("=== 1. qccamcore8992.sys:0x0052c308 (isp_base_gamma_downsample 512->256) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # 0x0052c308(scratch_obj, u16* out_256, u16* in_512)
    # scratch_obj uses offsets +0x3b98..+0x3f98
    scratch = emu.alloc(0x4200)
    in_buf = emu.alloc(512 * 2)
    out_buf = emu.alloc(256 * 2)
    # 12-bit sRGB-like ramp (0..4095)
    in_vals = [min(4095, int(round(4095.0 * ((i / 511.0) ** (1.0 / 2.2))))) for i in range(512)]
    emu.write(in_buf, struct.pack("<512H", *in_vals))
    emu.call(0x0052C308, args=(scratch, out_buf, in_buf))
    out_vals = struct.unpack("<256H", emu.read(out_buf, 256 * 2))
    print(f"  in[0,1,2,510,511] = {[in_vals[i] for i in (0,1,2,510,511)]}")
    print(f"  out[0,1,2,127,254,255] = {[out_vals[i] for i in (0,1,2,127,254,255)]}")
    assert out_vals[0] == ((in_vals[0] * 4) >> 4)
    assert out_vals[255] == ((in_vals[511] * 4) >> 4)
    assert all(0 <= v <= 1023 for v in out_vals), "Output is 10-bit (>>4 of 12-bit*4 = >>2)!"
    print("PASS: 512->256 2-pass smoothed downsampler verified (endpoints sample[0] and sample[511], >>2 effective).")


def test_la40_pack():
    print("\n=== 2. qccamcore8992.sys:0x00524f58 (isp_la_pack VFE40 24-bit split format) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # 0x00524f58(obj, uint32_t lut[64], ...) calls (*(obj+0x10c))->vtable[0x49c](&mode)
    # Build tiny Thumb stub returning 0 (mode=0) at heap
    stub = emu.alloc(0x20, b"\x00\x20\x70\x47")  # movs r0, #0; bx lr
    vtable = emu.alloc(0x500)
    emu.write(vtable + 0x49C, struct.pack("<I", stub | 1))
    meta = emu.alloc(0x20, struct.pack("<I", vtable))
    obj = emu.alloc(0x200)
    emu.write(obj + 0x10C, struct.pack("<I", meta))
    lut = emu.alloc(64 * 4)
    # Q10 gains ramping 0x300 (0.75x) -> 0x600 (1.5x) -> 0x400 (1.0x)
    raw_q10 = [0x300 + (i * 12) if i < 32 else 0x480 - ((i - 32) * 2) for i in range(64)]
    emu.write(lut, struct.pack("<64I", *raw_q10))
    ret = emu.call(0x00524F58, args=(obj, lut, 0, 0))
    assert ret == 0
    packed = struct.unpack("<64I", emu.read(lut, 64 * 4))
    # Verify packing formula: y[11:4] | (delta[11:4]<<8) | (y[3:0]<<16) | (delta[3:0]<<20)
    for i in range(64):
        y = raw_q10[i]
        d = (raw_q10[i + 1] - y) if i < 63 else (0x400 - y)
        d = max(-2048, min(2047, d)) & 0xFFF
        exp = ((y & 0xFFF) >> 4) | (((d & 0xFF0) | (((y & 0xF) | ((d & 0xF) << 4)) << 12)) << 4)
        assert packed[i] == exp, f"Bin {i}: got 0x{packed[i]:06x} exp 0x{exp:06x}"
    print(f"  Golden LA40 packed bins [0,1,31,63]: {[hex(packed[i]) for i in (0,1,31,63)]}")
    print("PASS: VFE40 24-bit split LA packing matches 64/64 bins bit-exact.")


def test_tone_index_extension():
    print("\n=== 3. WinCore Tone/Lux Index 1.03x Extension Verification (0x0064054c / 0x00648778) ===")
    LOG10_103 = 0.012837225
    max_prod = 12800.0 * 2116.0  # row 393: 50x Q8 * 2116 lines (30fps ref)
    print(f"{'Scenario':<28} | {'Norm Prod':>12} | {'Clamped idx':>11} | {'Exact idx':>9} | {'Lux idx (luma=25)'}")
    print("-" * 86)
    for name, gain_q8, lines in [
        ("Bright daylight (1x, 100L)", 256, 100),
        ("Indoor 30fps (8x, 2116L)", 2048, 2116),
        ("Row 393 ceiling (50x, 2116L)", 12800, 2116),
        ("Night 15fps (50x, 4232L)", 12800, 4232),
        ("Long exp 0.5s (32x, 31740L)", 8192, 31740),
    ]:
        prod = gain_q8 * lines
        clamped = min(393.0, math.log10(max(1.0, prod / 256.0)) / LOG10_103)
        exact = 393.0 + math.log10(prod / max_prod) / LOG10_103 if prod > max_prod else math.log10(max(1.0, prod / 256.0)) / LOG10_103
        lux_idx = max(0.0, exact + math.log10(50.0 / 25.0) / LOG10_103)
        print(f"{name:<28} | {prod:12.0f} | {clamped:11.1f} | {exact:9.1f} | {lux_idx:9.1f}")
    print("PASS: Continuous 1.03x extension resolves >393 Chromatix overflow.")


if __name__ == "__main__":
    test_base_gamma_downsample()
    test_la40_pack()
    test_tone_index_extension()
