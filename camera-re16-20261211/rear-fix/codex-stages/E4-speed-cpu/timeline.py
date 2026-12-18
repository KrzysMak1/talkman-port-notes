#!/usr/bin/env python3
"""Read the preserved scene-1213 threadtime logs. No operations on the phone."""
import re
import sys
from pathlib import Path

scene = Path(__file__).resolve().parents[3] / "phone/scene-1213"
columns = {
    "press": r"RE16SHUTTER: press",
    "session": r"WINMODES_SESSION role=still",
    "fnf": r"FNF_AMBIENT_REQUEST",
    "reference": r"FNF_NOFLASH_QUEUED",
    "pre": r"WINFLASH_PRECAPTURE_START",
    "pre_ready": r"LUMIA_FLASH_PRECAPTURE_READY",
    "still": r"LUMIA_FLASH_STILL frame=",
    "packet": r"ARC_RAW_QUEUED .*flash=",
    "app": r"ARC_APP_STAGE .* stage=bounds ",
    "worker": r"ARC_STAGE worker=.* worker_ms=",
    "reply": r"ARC_REQUEST .*pipe=Analyzer",
    "pread": r"ARC_APP_STAGE .* stage=pread ",
    "uv": r"ARC_APP_STAGE .* stage=uv_swap ",
    "jpeg": r"ARC_APP_STAGE .* stage=yuv_jpeg ",
    "exif": r"ARC_APP_STAGE .* stage=exif_memory ",
    "arc_done": r"ARC_APPLIED ",
    "file_open": r"MediaProvider: Open with lower FS .*\.pending-.*IMG_",
    "published": r"MediaProvider: Moving .*\.pending-.*IMG_",
    "observed": r"RE16SHUTTER: saved=",
}
clock = re.compile(r"^\d\d-\d\d (\d\d):(\d\d):(\d\d)\.(\d{3}) ")
for path in sorted(scene.glob("R??-*.logcat.txt")):
    found = {}
    for number, line in enumerate(path.open(errors="replace"), 1):
        m = clock.match(line)
        if not m:
            continue
        h, minute, seconds, ms = map(int, m.groups())
        time = ((h * 60 + minute) * 60 + seconds) * 1000 + ms
        for key, pattern in columns.items():
            if key not in found and re.search(pattern, line):
                if key == "packet" and "pre_ready" not in found:
                    continue
                found[key] = (time, number, line.rstrip())
        if "packet" in found and "preview" not in found and "WINMODES_SESSION role=preview" in line:
            found["preview"] = (time, number, line.rstrip())

    required = set(columns) | {"preview"}
    if missing := required - found.keys():
        raise ValueError(f"{path.name}: missing {missing}")
    times = {key: event[0] for key, event in found.items()}
    for key in ("worker", "pread", "uv", "jpeg", "exif"):
        field = "worker_ms" if key == "worker" else "wall_us"
        times[key + "_span"] = int(re.search(field + r"=(\d+)", found[key][2])[1])
    spans = [
        times["session"] - times["press"] - 2000,
        times["fnf"] - times["session"],
        times["reference"] - times["fnf"],
        times["pre"] - times["reference"],
        times["pre_ready"] - times["pre"],
        times["still"] - times["pre_ready"],
        times["packet"] - times["still"],
        times["preview"] - times["press"],
        times["app"] - times["packet"],
        times["worker_span"],
        times["reply"] - times["app"],
        *(round(times[key + "_span"] / 1000) for key in ("pread", "uv", "jpeg", "exif")),
        times["arc_done"] - times["reply"],
        times["file_open"] - times["arc_done"],
        times["published"] - times["file_open"],
        times["published"] - times["press"],
        times["observed"] - times["published"],
        times["observed"] - times["press"],
    ]
    if "--lines" in sys.argv:
        for key, (_, number, line) in sorted(found.items(), key=lambda item: item[1][1]):
            print(f"{path.name}:{number}\t{key}\t{line}")
    else:
        print("| " + " | ".join([path.name[:3], *map(str, spans)]) + " |")
