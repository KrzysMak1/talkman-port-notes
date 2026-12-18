#!/usr/bin/env python3
"""Compare Windows LTM packing and Clark DMI bank ownership in ARM32."""
import re
import struct
from test_cpp_abi import ArmPeEmulator, BIN_CORE, Clark, LIB, WORK, callback, word

GAMMA = WORK / "android-19/device/msft/talkman/camera/windows_gamma"


def run():
    windows = ArmPeEmulator(BIN_CORE)
    clark = Clark(LIB / "libmmcamera_isp_ltm44.so")
    state, shared, settings, config, strength = (
        windows.alloc(size) for size in (0x2200, 0x8004, 0x21105, 0x600, 4))
    windows.write(state + 0xb74, word(shared))
    windows.write(shared + 0x20, word(settings))
    callback(windows, 0x55ae54, lambda dst, cap, src, count:
             windows.write(dst, windows.read(src, count)) or 0 if count <= cap else 1)

    ctx, donor = clark.alloc(4), clark.alloc(0x3300)
    queued = []
    limit = 6

    def write_dmi(context, bank, data, size):
        assert context == ctx
        queued.append((bank, data - donor, clark.read(data, size)))
        return int(len(queued) <= limit)

    callback(clark, 0x19e4, write_dmi)
    callback(clark, 0x17c8, lambda *_: 0)

    header = (GAMMA / "windows_ltm_luts.h").read_text()
    table = {}
    for name, count, values in re.findall(r"windows_ltm_(\w+)\[(\d+)\] = \{([^}]+)\}", header):
        table[name] = tuple(int(v, 16) for v in re.findall(r"0x([\da-f]+)u", values))
        assert len(table[name]) == int(count)

    def packed(name, s):
        values = [int(value * s + .5) for value in table[name]]
        return struct.pack("<64I", *((base & 0xfff) | ((end - base) << 12 & 0x7fffff)
                                    for base, end in zip(values, values[1:])))

    cases = 0
    for stripes in (0, 1):
        windows.write(settings + 0x21104, bytes([stripes]))
        for s in (0, .5, 1, 1.25):
            windows.write(strength, struct.pack("<f", s))
            windows.call(0x5265c0, (state, config, strength))
            names = ("mc", "ms", "sc", "ss", "mask", "weight_1x1" if stripes else "weight_3x3")
            offsets = (0x50, 0x150, 0x350, 0x250, 0x450, 0x550)
            banks = {}
            for i, (name, offset) in enumerate(zip(names, offsets)):
                count = 18 if i == 5 else 64
                data = windows.read(config + 0x6c + i * 0x100, count * 4)
                expected = packed(name, s) if name in ("mc", "ss") else struct.pack(
                    f"<{count}I", *table[name])
                assert data == expected
                clark.write(donor + offset, data)
                banks[0x20 + 2 * i] = (offset, data)
            for ping in (0, 1):
                clark.write(donor + 0x2a10, bytes([ping]))
                queued.clear()
                assert clark.call(0x3594, (ctx, donor)) == 0
                assert len(queued) == len(banks)
                assert {bank - ping: (offset, data) for bank, offset, data in queued} == banks
                cases += 1
    clark.write(donor + 0x48, word(6))
    queued.clear()
    assert clark.call(0x3594, (ctx, donor)) == 0 and len(queued) == 2
    clark.write(donor + 0x48, word(0))
    queued.clear()
    limit = 2
    assert clark.call(0x3594, (ctx, donor)) == 0 and len(queued) == 3
    print(f"PASS LTM: {cases} full six-bank writes, two native banks after frame 5, "
          "writer returns 0 on success and partial failure")


if __name__ == "__main__":
    run()
