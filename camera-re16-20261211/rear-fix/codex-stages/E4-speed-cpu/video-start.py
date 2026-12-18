#!/usr/bin/env python3
"""Stage breakdown of the video start from a preserved threadtime log (no phone access).

Usage: video-start.py V01.logcat.txt   (relative to phone/scene-1213, or an absolute path)
With the E4 app patch + persist.vendor.camera.talkman.re16.videostart=1 the
RE16_VIDEO_STAGE / RE16SHUTTER markers are printed as well.
"""
import re
import sys
from pathlib import Path

scene = Path(__file__).resolve().parents[3] / "phone/scene-1213"
arg = Path(sys.argv[1] if len(sys.argv) > 1 else "V01.logcat.txt")
path = arg if arg.is_absolute() else scene / arg
stamp = re.compile(r"^\d\d-\d\d (\d\d):(\d\d):(\d\d\.\d+) ")
events = [
    ("file_open", r"MediaProvider: Open with lower FS .*\.pending-.*VID_"),
    ("prepare_begin", r"StagefrightRecorder: TALKMAN_AVC"),
    ("aac_encoder", r"OMXStore: makeComponentInstance\(OMX\.google\.aac\.encoder\)"),
    ("session_begin", r"STREAM-OFF on stream 0x10002"),
    ("hal_configured", r"QCamera3HWI: WINMODES_HAL video=1"),
    ("recorder_start", r"MPEG4Writer: MP4WtrCtrlHlpLooper Started"),
    ("camif_configured", r"iface_util_dump_camif_cfg: camif first_pix"),
]
lines = path.open(errors="replace").read().splitlines()


def seconds(line):
    m = stamp.match(line)
    return int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3)) if m else None


found = {}
start_idx = 0
for name, pattern in events:
    for i in range(start_idx, len(lines)):
        if re.search(pattern, lines[i]):
            found[name] = (i + 1, seconds(lines[i]))
            start_idx = i if name != "file_open" else i
            break
# the video track is the later of the first two setStartTimestampUs after the recorder started
after = found.get("recorder_start", (0, 0))[0]
firsts = [(i + 1, seconds(l)) for i, l in enumerate(lines) if i + 1 > after and "MPEG4Writer: setStartTimestampUs" in l][:2]
if len(firsts) == 2:
    found["first_audio_sample"] = firsts[0]
    found["first_sample"] = firsts[1]
print(f"{path.name}")
base = found.get("file_open")
if not base:
    sys.exit("no file_open marker (log without a video start)")
prev = base
print("stage\tline\tt_abs\t+ms from file_open\t+ms from previous")
for name in [e[0] for e in events] + ["first_audio_sample", "first_sample"]:
    if name not in found:
        continue
    line, t = found[name]
    print(f"{name}\t{line}\t{t:.3f}\t{(t-base[1])*1000:.0f}\t{(t-prev[1])*1000:.0f}")
    prev = (line, t)
if "first_sample" in found:
    print(f"file->first-sample {1000*(found['first_sample'][1]-base[1]):.0f} ms")
for i, l in enumerate(lines):
    if "RE16_VIDEO_STAGE" in l or "RE16SHUTTER: press" in l:
        print(f"{i+1}: {l[l.find('I '):][:160]}")
