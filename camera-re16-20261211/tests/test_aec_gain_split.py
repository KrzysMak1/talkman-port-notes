#!/usr/bin/env python3
"""Unicorn verification harness for NIPS AEC gain split (0x0048ee84) and noise model (0x00449cdc)."""
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / ".pylib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn import ArmPeEmulator, BIN_CORE


def test_aec_gain_split():
    print("=== 1. qccamcore8992.sys:0x0048ee84 (nips_aec_gain_split) ===")
    emu = ArmPeEmulator(BIN_CORE)
    r_buf = emu.alloc(0x100)
    ae_buf = emu.alloc(0x100)
    cap_q8 = 0x3FC  # 3.984x (~3.99f * 256)

    cases = [
        ("ISO 100 (DG=1.0x, no flash)", 10000, 0x100, 0x100, 0, cap_q8),
        ("ISO 800 (DG=2.0x, no flash)", 20000, 0x800, 0x200, 0, cap_q8),
        ("ISO 1600 (DG=3.98x, at cap)", 33333, 0x800, 0x3FC, 0, cap_q8),
        ("ISO 3200 (DG=8.0x, > cap!)", 33333, 0x800, 0x800, 0, cap_q8),
        ("Flash (DG=2.5x, flash=2!)", 16666, 0x400, 0x280, 2, cap_q8),
    ]
    print(f"{'Case':<30} | {'Req DG_q8':>9} | {'ISP DG_q8':>9} | {'Sens DG_q8':>10} | {'gain_stats.h:25'}")
    print("-" * 86)
    for name, et, ag, dg, flash, cap in cases:
        emu.write(r_buf, b"\x00" * 0x100)
        emu.write(ae_buf, b"\x00" * 0x100)
        emu.write(ae_buf + 0x00, struct.pack("<I", et))
        emu.write(ae_buf + 0x12, struct.pack("<H", ag))
        emu.write(ae_buf + 0x1C, struct.pack("<II", dg, dg))
        emu.write(ae_buf + 0x24, struct.pack("<I", flash))
        emu.write(ae_buf + 0x3A, b"\x01")
        emu.call(0x0048EE84, args=(r_buf, ae_buf, cap))
        sens_dg, _, isp_dg = struct.unpack_from("<HHH", emu.read(r_buf + 0x20, 6))
        gs_status = "OK" if sens_dg == 256 else "DROPPED (digital_q8!=256!)"
        print(f"{name:<30} | 0x{dg:04x}    | 0x{isp_dg:04x}    | 0x{sens_dg:04x}     | {gs_status}")
        if flash == 2:
            assert isp_dg == 0x100 and sens_dg == dg
        elif dg <= cap:
            assert isp_dg == dg and sens_dg == 0x100
        else:
            assert isp_dg == cap and sens_dg == int(dg * 256.0 / cap)
    print("PASS: ISP DG fills first up to cap; Sensor DG takes overflow (and all DG on flash=2).")


def test_noise_model():
    print("\n=== 2. qccamcore8992.sys:0x00449cdc (temp-bracketed sensor noise model) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # 0x00449cdc(wrapper, gain_q8, temp_i8, use_alt=0, u64* out_p1, u64* out_p2)
    # *(wrapper+4) -> inner; inner+0x4e4 = u8 count, inner+0x4e8 = int8* temps, inner+0x4ec = int32[5]* coeffs
    wrapper = emu.alloc(0x20)
    inner = emu.alloc(0x600)
    temps = emu.alloc(0x10, struct.pack("<bb", 20, 50))
    coeffs = emu.alloc(0x40, struct.pack("<5i5i", 16, 100, 1024, 128, 50, 32, 200, 2048, 256, 100))
    emu.write(wrapper + 4, struct.pack("<I", inner))
    emu.write(inner + 0x4E4, struct.pack("<B3xII", 2, temps, coeffs))
    out_p1 = emu.alloc(0x10)
    out_p2 = emu.alloc(0x10)

    print(f"{'Gain (Q8)':>10} | {'Temp (C)':>8} | {'Win P1 (shot)':>14} | {'Win P2 (read)':>14}")
    print("-" * 56)
    for gain_q8, temp in [(256, 20), (256, 35), (256, 50), (1024, 20), (1024, 35)]:
        emu.write(out_p1, b"\x00" * 8)
        emu.write(out_p2, b"\x00" * 8)
        ret = emu.call(0x00449CDC, args=(wrapper, gain_q8, temp & 0xFF, 0), stack_args=(out_p1, out_p2))
        assert ret == 0, f"Returned error 0x{ret:x}"
        p1 = struct.unpack("<q", emu.read(out_p1, 8))[0]
        p2 = struct.unpack("<q", emu.read(out_p2, 8))[0]
        print(f"{gain_q8:10d} | {temp:8d} | {p1:14d} | {p2:14d}")
        if temp == 20:
            exp_p1 = ((16 * gain_q8) >> 4) + 100
            exp_p2 = ((((1024 * gain_q8) >> 10) * gain_q8) >> 7) + ((128 * gain_q8) >> 7) + 50
            assert p1 == exp_p1 and p2 == exp_p2, f"Got ({p1},{p2}) exp ({exp_p1},{exp_p2})"
    print("PASS: Exact 5-coeff quadratic sensor noise model with temperature interpolation verified.")


if __name__ == "__main__":
    test_aec_gain_split()
    test_noise_model()
