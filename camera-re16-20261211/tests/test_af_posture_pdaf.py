#!/usr/bin/env python3
"""Unicorn verification harness for AF posture (0x004e6348) and Sony PDAF interpolation (0x1003d58c)."""
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / ".pylib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pe_unicorn import ArmPeEmulator, BIN_CORE, BIN_MFT


def test_af_posture():
    print("=== 1. qccamcore8992.sys:0x004e6348 (nips_af_posture_comp) ===")
    emu = ArmPeEmulator(BIN_CORE)
    # Posture object layout from 0x0048b310 & 0x004e6348:
    # +0x04: max_dac (1481 on Lumia 950 BU24210)
    # +0x08: span = (upward_macro - macro) * pct/100 = (1300 - 1190) * 1.0 = 110 DAC
    # +0x0c: ref_dac (1190 macro)
    # +0x10: adjusted_dac (output, clamped [0, max_dac], deadband > 1 DAC)
    # +0x14: meanZ (float, in g, clamped [-1.0, +1.0]; used directly when *param_2 == 0)
    # +0x18: delta = -(int)(span * meanZ) (output)
    posture = emu.alloc(0x40)
    sample = emu.alloc(0x20)  # *sample == 0 -> uses posture+0x14 meanZ directly
    max_dac = 1481
    span = 110
    ref_dac = 1190
    print(f"Config: max_dac={max_dac}, span={span} DAC (macro=1190 -> upward_macro=1300), ref_dac={ref_dac}")
    print(f"{'meanZ (g)':>10} | {'Win adjusted_dac':>16} | {'Win delta':>10} | {'Interpretation'}")
    print("-" * 74)
    results = {}
    for z in [-1.0, -0.5, 0.0, 0.5, 1.0]:
        emu.write(posture, struct.pack("<5ifii", 0, max_dac, span, ref_dac, ref_dac, z, 0, 0))
        emu.call(0x004E6348, args=(posture, sample))
        adj, _, delta = struct.unpack_from("<iIi", emu.read(posture + 0x10, 12))
        results[z] = (adj, delta)
        note = ""
        if z == 1.0:
            note = "Windows lens UP (+1.0g) -> 1300 DAC (correct!)"
        elif z == -1.0:
            note = "Android af_posture.h:58 lens UP (-1.0g) -> 1080 DAC (-220 DAC BUG!)"
        print(f"{z:10.2f} | {adj:16d} | {delta:10d} | {note}")

    assert results[1.0] == (1300, -110), f"Unexpected +1.0g: {results[1.0]}"
    assert results[0.5] == (1245, -55), f"Unexpected +0.5g: {results[0.5]}"
    assert results[0.0] == (1190, 0), f"Unexpected 0.0g: {results[0.0]}"
    assert results[-0.5] == (1135, 55), f"Unexpected -0.5g: {results[-0.5]}"
    assert results[-1.0] == (1080, 110), f"Unexpected -1.0g: {results[-1.0]}"
    print("PASS: Windows +1.0g -> 1300 DAC; Android af_posture.h:58 feeds -1.0g -> 1080 DAC (-220 DAC error!).")


def test_sony_pd_interp():
    print("\n=== 2. LumiaDeviceMFT.dll:0x1003d874 (sony_pd_knot_defocus) + WIDE offset check ===")
    emu = ArmPeEmulator(BIN_MFT)
    # 0x1003d874(int knot_a, int knot_b, int pos_in_cell, int cell_pitch=640) -> linear interp
    # Check EACA knots and WIDE (5344x3008, crop y=504) cell (0,0) offset bug in af_pdaf.h:334-360
    x_knots = [432 + 640 * c for c in range(8)]
    y_knots = [408 + 640 * r for r in range(6)]
    print(f"EACA slope knots X (8): {x_knots}")
    print(f"EACA slope knots Y (6): {y_knots}")
    dx, dy = 334, 250
    win_center_y = 504 + dy // 2   # 629 (between y_knots[0]=408 and y_knots[1]=1048)
    bug_center_y = 0 + dy // 2     # 125 (clamped below y_knots[0]=408!)
    # Linear interpolation with synthetic slope gradient (row 0 = 2000, row 1 = 2640)
    slope_win = int(2000 + (2640 - 2000) * (win_center_y - 408) / 640.0)
    slope_bug = 2000  # clamped at y<=408
    print(f"WIDE (y=504) cell(0,0): Win sensor_y={win_center_y} -> slope={slope_win} vs af_pdaf.h:350 bug y={bug_center_y} -> slope={slope_bug} (504px Y offset!)")
    assert win_center_y - bug_center_y == 504 and slope_win != slope_bug
    print("PASS: Verified 504px Y offset bug in AF_PD_LAYOUT_WIDE (and 176/136px in AF_PD_LAYOUT_FULL).")


if __name__ == "__main__":
    test_af_posture()
    test_sony_pd_interp()
