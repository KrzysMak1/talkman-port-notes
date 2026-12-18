#!/usr/bin/env python3
"""Replay the Windows preview pending and stream-on counters on ARM32."""
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[4]
RE16 = WORK / "camera-re16-20261211"
sys.path[:0] = [str(RE16 / ".pylib"), str(RE16 / "v2/tests")]

from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_MFT, BIN_REAR


def replay_mft():
    mft = ArmPeEmulator(BIN_MFT)
    mft.write(0x10005d0c, b"\x70\x47")  # Trace-only function, return to LR.
    mft.write_u32(0x100f9400, 0)
    context, results, desc, packet = [mft.alloc(size) for size in (0x1000, 0x1000, 0x80, 0x80)]
    mft.write_u32(context + 0xe4, 17)
    mft.write_u32(packet + 8, 15000)
    mft.write_u32(packet + 0xc, 256 | (256 << 16))
    mft.write(results + 0xb55, b"\x01")

    def consume(result_id):
        mft.write_u32(packet + 0x3c, result_id)
        assert mft.call(0x1001eb48, (context, results, desc, packet)) == 0
        assert mft.read_u32(desc + 4) == 15000
        assert mft.read_u32(desc + 8) == 256
        return mft.read(desc + 0x29, 1)[0], mft.read_u32(context + 0xe8)

    assert consume(0) == (1, 1)
    assert consume(16) == (1, 2)
    assert consume(17) == (0, 0)
    assert mft.read(desc + 0x2a, 1)[0] == 1
    for wait in range(1, 10):
        assert consume(16) == (1, wait)
    assert consume(16) == (0, 0)
    mft.write_u32(context + 0xe4, 0)
    assert consume(0) == (1, 1)
    print("PASS LumiaDeviceMFT 0x1001eb48: nonzero ID match or tenth sample clears pending")


def replay_core():
    core = ArmPeEmulator(BIN_CORE)
    core.write_u32(0x6028bc, 0)  # Trace flags.
    aec = core.alloc(0x9000)
    core.write_u32(aec + 0x80f4, 1)
    assert core.call(0x63d080, (aec,)) == 1
    assert core.read_u32(aec + 0x80f4) == 0
    assert core.call(0x63d080, (aec,)) == 0
    print("PASS qccamcore 0x63d080: one positive stream-on count skips one AEC statistics input")


def replay_sensor_mode_query():
    drivers = WORK / "local-resources/extracted/windows-camera-dsp"
    for filename, trace, width, height in (
        ("qccamfrontsensor_secondarySMIApp8992.sys", 0x41f5c4, 2592, 1944),
        (BIN_REAR.name, 0x41f458, 5344, 3744),
    ):
        sensor = ArmPeEmulator(drivers / filename)
        sensor.write(trace, b"\x70\x47")  # Trace-only function.
        mode, query, result, length = [sensor.alloc(size) for size in (0x1000, 0x14, 0x38, 4)]
        sensor.write_u32(0x8390c0, mode)
        sensor.write_u32(mode + 0x8c8, 0x3f800000)
        for w, h in ((width, height), (width // 2, height // 2)):
            sensor.write(query, struct.pack("<5I", w, h, 2, 0, 33333))
            sensor.write_u32(result, 0xffffffff)
            assert sensor.call(0x4038a8, (query, 0x14, result, 0x38), (length,)) == 0
            assert sensor.read_u32(result) == 0
            assert sensor.read_u32(length) == 0x14
        print(f"PASS {filename} 0x4038a8: normal preview initial drop = 0")


if __name__ == "__main__":
    replay_mft()
    replay_core()
    replay_sensor_mode_query()
