#!/usr/bin/env python3
"""Verify the two local donor tables and emit their decoded C rows."""
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / "camera-re-20261129/r01"))
from decode import load_ltm  # reuse the local donor validation


def donors():
    mod = load_ltm()
    return [mod.sensor_data(label, name)[0] for label, name in mod.SENSORS.items()]


def main():
    rear, front = donors()
    count = struct.unpack_from("<H", rear, 0x7e2e)[0]
    assert count == 394 and rear[0x7e2e:0x7e30] == front[0x7e2e:0x7e30]
    start, end = 0x7e38, 0x7e38 + count * 8
    assert rear[start:end] == front[start:end] and rear[0xc07c] == front[0xc07c] == 50
    rows = list(struct.iter_unpack("<H2xI", rear[start:end]))
    print("/* Generated locally by toneidx2/tools/extract_axis.py. */")
    print("#ifndef TALKMAN_WINDOWS_TONE_AXIS_H\n#define TALKMAN_WINDOWS_TONE_AXIS_H")
    print("static const struct tone_row tone_axis[] = {")
    for pos in range(0, count, 4):
        print("    " + " ".join(f"{{{gain}, {lines}}}," for gain, lines in rows[pos:pos + 4]))
    print("};\n#endif")


if __name__ == "__main__":
    main()
