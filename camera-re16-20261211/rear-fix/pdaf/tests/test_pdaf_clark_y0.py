#!/usr/bin/env python3
"""P0-5: which PD window origin (reg 0x3150..0x3157) does each Clark IMX230 mode
program, and does af_pdaf.h use the same y0 for the layouts that carry that
mode's data? Reads the REAL libmmcamera_mot_imx230.so mode tables (same
descriptor layout as camera-re16-20261211/pdaf/tests/test_pdaf_unicorn.py)."""
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path.insert(0, str(WORK / "camera-re16-20261211/v2/tests"))
from pe_unicorn_v2 import CAM, run_host_c

SO = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_mot_imx230.so"
raw = SO.read_bytes()


def rows(desc):
    ptr, cnt, _at, _dt, _dly = struct.unpack_from("<IH2xIIH", raw, desc)
    start = ptr - 0x1000
    return [struct.unpack_from("<HH", raw, start + 8 * i) for i in range(cnt)]


def word(regs, hi):
    return (regs.get(hi, 0) << 8) | regs.get(hi + 1, 0)


def clark_pd_window(mode):
    regs = dict(rows(0x5B8C + 20 * mode))
    if 0x3152 not in regs:
        return None
    return dict(x0=word(regs, 0x3150), y0=word(regs, 0x3152), dx=word(regs, 0x3154), dy=word(regs, 0x3156),
                crop_y=word(regs, 0x0346), out_h=word(regs, 0x034e))  # absent high bytes = 0


def host_y0():
    out = run_host_c("""
#include <stdio.h>
#include "af_pdaf.h"
int main(void) {
    printf("%d %d %d %d %d\\n", af_pd_window_y0(AF_PD_LAYOUT_FULL), af_pd_window_y0(AF_PD_LAYOUT_FULL_WIN_5344),
           af_pd_window_y0(AF_PD_LAYOUT_FULL_WIN_4992), af_pd_window_y0(AF_PD_LAYOUT_WIDE),
           af_pd_window_y0(AF_PD_LAYOUT_LEGACY));
    return 0;
}""", include_dirs=[CAM / "windows_af", CAM / "sensors/imx230_long_exposure"])
    return dict(zip(("FULL", "FULL_WIN_5344", "FULL_WIN_4992", "WIDE", "LEGACY"), map(int, out.split())))


def main():
    w = {m: clark_pd_window(m) for m in range(7)}
    for m, v in w.items():
        print(f"Clark mode {m}: {v}")
    host = host_y0()
    print("host af_pd_window_y0:", host)
    # full-frame modes 0/1: y0 = 88, no crop
    for m in (0, 1):
        assert w[m]["y0"] == 88 and w[m]["x0"] == 112 and w[m]["dx"] == w[m]["dy"] == 320
        assert host["FULL"] == w[m]["y0"] and host["FULL_WIN_5344"] == w[m]["y0"] and host["FULL_WIN_4992"] == w[m]["y0"]
    # 16:9 WIDE modes 2/5: y0 = 224 relative to the cropped output (reg 0x0346 = 504)
    for m in (2, 5):
        assert w[m]["y0"] == 224 and w[m]["crop_y"] == 504 and w[m]["dx"] == w[m]["dy"] == 320
        assert host["WIDE"] == w[m]["y0"]
        assert w[m]["crop_y"] + w[m]["y0"] == 88 + 2 * 320       # same lattice as the full frame
    # LEGACY (non-RDI ISP stats) is accepted by the bridge only for WIDE frames -> WIDE origin
    assert host["LEGACY"] == w[2]["y0"]
    # 0.875-scaled modes 3/6 (pitch 280, y0 192) are only served by the native DCC layouts
    for m in (3, 6):
        assert w[m]["y0"] == 192 and w[m]["dx"] == w[m]["dy"] == 280
    # NVM knots 408 + 640 r sit on every second cell boundary of the 88-lattice
    assert all((88 + 320 * (2 * r + 1)) == 408 + 640 * r for r in range(5))
    print("PASS [P0-5] af_pdaf.h window origins == Clark PD ROI registers: FULL*=88 (modes 0/1), WIDE=LEGACY=224 (modes 2/5)")


if __name__ == "__main__":
    main()
