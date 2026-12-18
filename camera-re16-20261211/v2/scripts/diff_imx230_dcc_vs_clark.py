#!/usr/bin/env python3
"""Reproducible register-by-register diff: Windows 0AEACA05.dcc vs Clark libmmcamera_mot_imx230.so."""
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
sys.path[:0] = [str(WORK / "camera-re-20261129/r01")]
from decode import DCC, parse_dcc

blocks = parse_dcc((DCC / "0AEACA05.dcc").read_bytes())
raw = (WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_mot_imx230.so").read_bytes()


def win_rows(blk):
    _, data = blk
    return [struct.unpack_from(">HB", data, i) for i in range(0, len(data) - 3, 3)]


def clark_rows(desc):
    ptr, cnt, at, dt, dly = struct.unpack_from("<IH2xIIH", raw, desc)
    st = ptr - 0x1000
    return [struct.unpack_from("<HH", raw, st + 8 * i) for i in range(cnt)]


def main():
    w_init = dict(win_rows(blocks[0]))
    c_init = {}
    for i in range(2):
        for a, v in clark_rows(0x5AC0 + i * 20):
            c_init[a] = v
    c_modes = [dict(clark_rows(0x5B8C + i * 20)) for i in range(7)]

    only_win = sorted(k for k in w_init if k not in c_init)
    only_clk = sorted(k for k in c_init if k not in w_init)
    diff_val = sorted(k for k in (w_init.keys() & c_init.keys()) if w_init[k] != c_init[k])

    print(f"Windows DCC block 0x0000: {len(w_init)} unique regs; Clark init[0..1]: {len(c_init)} unique regs")
    print(f"Only in Windows block 0x0000 ({len(only_win)}):")
    for k in only_win:
        m0 = f"0x{c_modes[0][k]:02x}" if k in c_modes[0] else "-"
        m2 = f"0x{c_modes[2][k]:02x}" if k in c_modes[2] else "-"
        print(f"  0x{k:04x}: win=0x{w_init[k]:02x}  clark_m0={m0}  clark_m2={m2}")
    print(f"Only in Clark init[0..1] ({len(only_clk)}):")
    for k in only_clk:
        print(f"  0x{k:04x}: clark=0x{c_init[k]:02x}")
    print(f"Different values ({len(diff_val)}):")
    for k in diff_val:
        print(f"  0x{k:04x}: win=0x{w_init[k]:02x} vs clark=0x{c_init[k]:02x}")


if __name__ == "__main__":
    main()
