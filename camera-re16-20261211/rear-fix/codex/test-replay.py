#!/usr/bin/env python3
"""Replay the three shutter traces and the local Windows ARM routines."""
import contextlib
import io
import re
import struct
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
RE16 = HERE.parents[1]
WORK = RE16.parent
sys.path[:0] = [str(RE16 / ".pylib"), str(RE16 / "v2/tests"),
                str(WORK / "camera-re7-20261203/front/tools")]

def shutter():
    def ms(line):
        h, m, s, millis = map(int, re.split("[:.]", line.split()[1]))
        return ((h * 60 + m) * 60 + s) * 1000 + millis

    markers = {
        "press": r"RE16SHUTTER: press",
        "slot0": r"SENSOR_SET_RESOLUTION 5344\*3744",
        "precapture": r"WINFLASH_PRECAPTURE_START",
        "ready": r" LUMIA_FLASH_PRECAPTURE_READY ",
        "still": r" LUMIA_FLASH_STILL ",
        "arc wait": r"encodeData: ARC snapshot",
        "arc fallback": r"ARC_FALLBACK frame=.*no same-frame RAW",
        "jpeg job": r"mm_jpeg_start_job:2122",
        "jpeg callback": r"send jpeg callback",
        "ARC child": r"ARC_STAGE worker=.*child_inputs_us=",
        "slot8": r"SENSOR_SET_RESOLUTION 1440\*1080 mask 802,",
        "ARC reply": r"ARC_STAGE seq=.*camera=0 frames=1 .*request_us=",
        "ARC applied": r"ARC_APPLIED capture=.*camera=0",
        "saved marker": r"RE16SHUTTER: saved",
    }
    for name in ("J1-caf", "J3-tap-box", "Q0-base"):
        log = (RE16 / "phone" / f"{name}.logcat.txt").read_text(errors="replace").splitlines()
        start = next(i for i, line in enumerate(log) if re.search(markers["press"], line))
        log = log[start:]
        found = [next((ms(line), line) for line in log if re.search(regex, line))
                 for regex in markers.values()]
        times = dict(zip(markers, (t for t, _ in found)))
        assert [t for t, _ in found] == sorted(t for t, _ in found)
        span = times["arc fallback"] - times["arc wait"]
        assert 1500 <= span <= 1550, (name, span)
        assert any("WINMODES_HAL video=0 jpeg=1 raw_explicit=1 raw_internal=0" in x for x in log)
        assert any("FNF_FALLBACK" in x and "usableFlashPair=false" in x for x in log)
        assert not any("WINFLASH_PRECAPTURE_TIMEOUT" in x for x in log)
        assert any("NATIVEMODES_PICK req=5344x3744 mask=0x90a" in x and "slot=0 " in x for x in log)
        assert any("NATIVEMODES_PICK req=1440x1080 mask=0x802" in x and "slot=8 " in x for x in log)
        print(f"B5 {name}: HAL RAW wait {span} ms")
        for marker, (when, line) in zip(markers, found):
            print(f"  {marker:14s} {line.split()[1]} +{(when-times['press'])/1000:6.3f}s")

def rear_face():
    from replay_front_face import AEC, synthetic_stats

    q = bytearray(synthetic_stats(((130,)*4, (24,)*4)))
    limits = struct.unpack_from("<12I", (WORK / "camera-original-aec-actuation-20261108"
                                         / "requests-0.bin").read_bytes(), 48)
    struct.pack_into("<12I", q, 48, *limits)
    stats = bytes(q)
    face = struct.pack("<I4fIf", 0, 8/64, 10/48, 20/64, 22/48, 1, 0)
    def replay(with_face):
        with contextlib.redirect_stdout(io.StringIO()):
            aec = AEC(0, limits)
        d, settings = aec.d, aec.settings
        roi = d.alloc(len(face))
        d.u.mem_write(roi, face)
        rows = []
        for i in range(10):
            if with_face and i in (2, 7):
                active = int(i == 2)
                assert d.call(0x48deb4, settings, active, roi, 1) == 0
                assert d.r32(settings+0xa4) == active
                if active:
                    assert bytes(d.u.mem_read(d.r32(settings+0x6c)+4, 20)) == face[4:24]
                else:
                    assert d.r32(settings+0x6c) == 0
                assert d.r32(settings+0xb8) == 0
            rows.append(aec.frame_aec(stats))
        d.u.mem_write(settings+0x1e0, b"\1")
        assert d.call(0x48deb4, settings, 1, roi, 1) == 0
        assert d.r32(settings+0xa4) == 0
        return rows

    base, masked = replay(False), replay(True)
    ae_diff = sum(a[:116] != b[:116] for a, b in zip(base, masked))
    assert base[:2] == masked[:2] and ae_diff
    assert all(a[116:228] == b[116:228] for a, b in zip(base, masked))
    print(f"P0-4 PASS: rear original NIPS AE differs in {ae_diff}/10 frames, "
          "WB identical, ROI reset and touch priority verified")

def reverse_engineering():
    from test_v2_aec_noise_gamma import test_cmcd_noise_model_0x449cdc
    from test_v2_color_ltm_eis_flash import test_color_5th_arg_0x48fef8_and_cc40_pack_vs_host_c

    test_cmcd_noise_model_0x449cdc()
    test_color_5th_arg_0x48fef8_and_cc40_pack_vs_host_c()

if __name__ == "__main__":
    shutter()
    reverse_engineering()
    rear_face()
