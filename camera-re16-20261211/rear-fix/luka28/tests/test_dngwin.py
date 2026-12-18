"""Compare the HAL model with the original DCC parser and Windows ARM writers."""
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

TASK = Path(__file__).resolve().parents[1]
WORK = TASK.parents[2]
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/parser-port"))
from emulate_dcc import Decoder


def load_dcc(front):
    firmware = Decoder()
    name = "0A214000" if front else "0AEACA05"
    dcc = (WORK / f"local-resources/extracted/windows-camera-dsp/dcc/{name}.dcc").read_bytes()
    full_dcc = firmware.call(0x456C88)
    parser = firmware.r32(full_dcc + 4)
    source = firmware.alloc(len(dcc))
    firmware.u.mem_write(source, dcc)
    assert firmware.call(0x49B348, parser, source, len(dcc), 0, budget=80_000_000) == 0

    # CMCD vtable 0x5e9660 at IQ+0x478. The parser materializes two IQ blocks
    # per file. Both have the same tables, verified below.
    heap = bytes(firmware.u.mem_read(0x10000000, firmware.heap - 0x10000000))
    vtable = struct.pack("<I", 0x5E9660)
    blocks = [
        0x10000000 + i - 0x478
        for i in range(0, len(heap) - 4, 4)
        if heap[i:i + 4] == vtable
    ]
    assert len(blocks) == 2

    def tables(iq):
        assert bytes(firmware.u.mem_read(iq + 0x4E4, 1)) == b"\x03"
        assert bytes(firmware.u.mem_read(firmware.r32(iq + 0x4E8), 3)) == bytes((20, 40, 60))
        result = []
        for off in (0x4EC, 0x4F0):
            models = bytes(firmware.u.mem_read(firmware.r32(iq + off), 60))
            assert models == models[:20] * 3
            result.append(models)
        for count_off, off in ((0x241, 0x254), (0x24D, 0x260)):
            counts = bytes(firmware.u.mem_read(iq + count_off, 4))
            assert len(set(counts)) == 1 and counts[0] > 0
            values = bytes(firmware.u.mem_read(firmware.r32(iq + off), 4 * sum(counts)))
            assert values == values[:4 * counts[0]] * 4
            result.append(values)
        return result

    assert tables(blocks[0]) == tables(blocks[1])
    return firmware, blocks[0]


def noise_writer(firmware):
    # Minimal TIFF object so the real 0x4db9fc writes into a buffer. The
    # virtual lookup returns our entry; the TIFF size helper stays original.
    lookup = firmware.alloc(8)
    firmware.u.mem_write(lookup, bytes.fromhex("436813607047"))  # ldr/str/bx
    vtable, directory, wrapper, obj, entry, output, context = (
        firmware.alloc(32) for _ in range(7)
    )
    for base, offset, value in ((vtable, 12, lookup | 1), (directory, 8, 1),
                                (directory, 32, wrapper), (wrapper, 12, obj),
                                (obj, 20, vtable), (obj, 24, entry),
                                (entry, 16, output), (context, 4, directory)):
        firmware.w32(base + offset, value)
    firmware.u.mem_write(entry + 8, struct.pack("<HHI", 0xC761, 12, 2))

    def write(p1, p2):
        assert firmware.call(0x4DB9FC, p1 & 0xFFFFFFFF, p2 & 0xFFFFFFFF, context) == 0
        return struct.unpack("<dd", firmware.u.mem_read(output, 16))

    return write


def verify_sensor(front, rows):
    firmware, iq = load_dcc(front)
    wrapper = firmware.alloc(16)
    firmware.w32(wrapper + 4, iq)
    p1, p2 = firmware.alloc(8), firmware.alloc(8)
    blacks = [firmware.alloc(4) for _ in range(4)]
    writer = noise_writer(firmware)
    for args, expected in (((0, 100), (0., 0.)),
                           ((0x80000000, 25), (0., 0.)),
                           ((1, 0x80000000), (2**-35, 2**-4)),
                           ((0x100000001, 0xFFFFFFFE), (2**-35, 2**-34))):
        assert writer(*args) == expected

    for _, split, iso, ag, dg, slope, offset, black in rows:
        ag, dg = int(ag), int(dg)
        for temperature in (-128, 20, 31, 40, 58, 60, 90):
            assert firmware.call(0x449CDC, wrapper, (ag * dg) >> 8,
                                 temperature & 0xFFFFFFFF, 0, p1, p2) == 0
            p = [struct.unpack("<q", firmware.u.mem_read(a, 8))[0] for a in (p1, p2)]
            assert writer(*p) == (float(slope), float(offset)), (front, iso, split, temperature, p)
        assert firmware.call(0x44A4FC, 0, ag, dg, iq, *blacks) == 0
        assert [struct.unpack("<H", firmware.u.mem_read(a, 2))[0] for a in blacks] == [int(black)] * 4
    for ag in (256, 1024, 1535, 1536, 1537, 2048, 4096):
        assert firmware.call(0x44A4FC, 0, ag, 256, iq, *blacks) == 0
        black = 66 - (ag > 1536) if front else 64 + (ag >= 1536)
        assert [struct.unpack("<H", firmware.u.mem_read(a, 2))[0] for a in blacks] == [black] * 4
    print(f"PASS {'Ducati' if front else 'Clark'}: {len(rows)} vectors, 7 temperatures, bit-exact S/O and BLC")


def verify_clark_gain(rows):
    # Clark ELF .text has VA == file offset. The calculator has no imports
    # except logging on clamp; return from that diagnostic stub.
    clark = (WORK / "hotspot-20261103/private/vendor-reference-tree/lib"
             "/libmmcamera_mot_imx230_clark.so").read_bytes()
    firmware = Decoder()
    load = 0x10000
    firmware.u.mem_map(load, 0x4000)
    firmware.u.mem_write(load, clark[:0x4000])
    firmware.u.mem_write(load + 0xC7C, bytes.fromhex("1eff2fe1"))  # ARM bx lr
    exposure = firmware.alloc(24)
    for _, _, iso, ag, dg, *_ in rows:
        requested = struct.unpack("<I", struct.pack("<f", int(iso) / 50.0))[0]
        assert firmware.call(load + 0x10E8, requested, 1000, exposure) == 0
        actual_analog, actual_digital = struct.unpack("<ff", firmware.u.mem_read(exposure + 12, 8))
        assert (int(actual_analog * 256 + 0.5), int(actual_digital * 256 + 0.5)) == (int(ag), int(dg))
    print(f"PASS stock Clark gain calculator: {len(rows)} ISO values")


def main():
    hal = WORK / "android-19/device/msft/talkman/camera/QCamera2/HAL3"
    with tempfile.TemporaryDirectory() as tmp:
        binary = Path(tmp) / "dngwin_host"
        subprocess.run(["c++", "-std=c++14", "-Wall", "-Wextra", "-Werror",
                        "-I", str(hal), str(TASK / "tests/dngwin_host.cpp"), "-o", str(binary)],
                       check=True)
        rows = [line.split() for line in subprocess.check_output([binary], text=True).splitlines()]
    verify_clark_gain([row for row in rows if row[:2] == ["0", "0"]])
    for front in (False, True):
        verify_sensor(front, [row for row in rows if int(row[0]) == front])
    print("PASS AsShotNeutral: RGGB conversion, green average, missing/nonfinite data")


if __name__ == "__main__":
    main()
