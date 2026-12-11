"""Check the original task descriptor ABI and read the local capture evidence."""
import json
from pathlib import Path
import struct
import sys

root = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(root / "camera-parity-20261113/gamma"), str(root / "windows-ref-tools")]
from icaros_decoder import Icaros
import lumia_makernote as mn
from r14_auto_hdr import walk

d = Icaros()
d.bind_math_runtime()


def cstring(s):
    data = s.encode("ascii") + b"\0"
    p = d.alloc(len(data))
    d.u.mem_write(p, data)
    return p


def task(mode, count):
    bracket = d.alloc(52)
    priorities = d.alloc(4 * count)
    d.u.mem_write(priorities, struct.pack(f"<{count}I", *range(count)))
    d.w32(bracket + 12, count)
    d.w32(bracket + 16, priorities)
    value = d.alloc(4)
    frames = []
    for index in range(count):
        pool = d.call(0x100bb7e0)
        assert d.call(0x100bba90, pool, cstring("Arc.Task"), value) == 0
        stash = d.r32(value)
        status = d.call(0x101e13bc, stash, mode, count, index, bracket)
        assert status == 0, (mode, count, index, hex(status))
        assert d.call(0x100c10d0, stash, cstring("PipeName"), value)
        pipe = d.string(d.r32(value)).decode("ascii")
        assert d.call(0x100c04b0, stash, cstring("FrameCount"), value)
        assert d.r32(value) == count
        frames.append(pipe)
    return frames


def photo_summary(files):
    tables = mn.tables(mn.DEFAULT_ICAROS)
    summaries = {}
    for path in sorted(files):
        _, data = mn.decode(mn.makernote_bytes(path), *tables)
        select = ("FlashState", "FlashPower", "FlashCtrlPulseUs", "UseHighPowerMode", "ExposureTimeUs",
                  "AnalogGain", "DigitalGainSensor", "DigitalGainISPPreStats", "ISOValue", "TotalTargetExposureUs")
        summaries[path.name] = {k: e.get("value") for k, e in walk(mn.parse_container(data, *tables))
                                if k.startswith("Arc.Task/") or (
                                    "AEC.Results/" in k and e.get("name") in select)}
    return summaries


examples = {}
for mode, count, name in ((2, 2, "MultiFrame_FnF"), (3, 3, "MultiFrame_HDR"), (9, 2, "LowLightFusion")):
    examples[str(mode)] = task(mode, count)
    assert examples[str(mode)] == [name] * count

photos = root.parent / "outputs/windows-ref-session/by-test"
old = root / "android-return-20261030/windows-tree/00010001/Pictures/Camera Roll"
print(json.dumps(dict(task=examples, photos=photo_summary(
    list(photos.glob("R16_S7_auto-nohdr*.jpg")) + list(old.glob("WP_20260915_22_00_*Rich_LI.jpg"))
)), indent=2))
