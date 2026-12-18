#!/usr/bin/env python3
"""Windows qccamcore 0x4e6348 emulation fed by our C conversion, before/after.

Lens up == phone lying screen down == Android accelerometer Z = -g.
Windows NIPS must end at upward macro 1300 (ref 1190 + span 110)."""
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
RE16 = HERE.parents[1]
sys.path.insert(0, str(RE16 / ".pylib"))
sys.path.insert(0, str(RE16 / "tests"))
from pe_unicorn import ArmPeEmulator, BIN_CORE  # noqa: E402

WORK = RE16.parent
CAMERA = WORK / "android-19/device/msft/talkman/camera"


def build(include, out):
    subprocess.run(["cc", "-std=c11", "-O2", "-Wall", "-Wextra", "-Werror", f"-I{include}",
                    str(HERE / "posture_cli.c"), "-o", str(out), "-lm"], check=True)


def convert(binary, accel):
    out = subprocess.run([str(binary), *map(str, accel)], capture_output=True, text=True, check=True)
    return [float(v) for v in out.stdout.split()]


def nips_dac(emu, z, ref=1190, span=110, max_dac=1481):
    posture = emu.alloc(0x40)
    sample = emu.alloc(0x20)  # *sample == 0: use +0x14 meanZ directly
    emu.write(posture, struct.pack("<5ifii", 0, max_dac, span, ref, ref, z, 0, 0))
    emu.call(0x004E6348, args=(posture, sample))
    adj, _, delta = struct.unpack_from("<iIi", emu.read(posture + 0x10, 12))
    return adj, delta


def main():
    tmp = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp")
    new, old = tmp / "posture-new", tmp / "posture-old"
    build(CAMERA / "windows_af", new)
    build(HERE.parent / "orig/windows_af", old)
    emu = ArmPeEmulator(BIN_CORE)
    g = 9.80665
    cases = {"lens up (screen down)": (0, 0, -g), "level, portrait": (0, g, 0),
             "lens down (screen up)": (0, 0, g)}
    want = {"lens up (screen down)": 1300, "level, portrait": 1190, "lens down (screen up)": 1080}
    print(f"{'pose':24} | {'old Z':>7} {'old DAC':>8} | {'new Z':>7} {'new DAC':>8} | Windows expectation")
    for name, accel in cases.items():
        zo, zn = convert(old, accel)[2], convert(new, accel)[2]
        dac_old, dac_new = nips_dac(emu, zo)[0], nips_dac(emu, zn)[0]
        print(f"{name:24} | {zo:7.3f} {dac_old:8d} | {zn:7.3f} {dac_new:8d} | {want[name]}")
        assert dac_new == want[name], (name, dac_new)
    old_up = nips_dac(emu, convert(old, cases["lens up (screen down)"])[2])[0]
    assert old_up == 1080, old_up  # pre-fix: -110 instead of +110 (220 DAC apart)
    print("PASS Windows 0x4e6348 emulation: fixed conversion gives 1300 for lens up (was 1080)")


if __name__ == "__main__":
    main()
