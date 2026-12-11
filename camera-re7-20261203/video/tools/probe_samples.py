"""Measure MP4 streams, packet sync spacing and consecutive B pictures."""
from collections import Counter
import hashlib
from itertools import groupby
import json
from pathlib import Path
import subprocess
import sys

def probe(path, selector, *args):
    return json.loads(subprocess.check_output(
        ["ffprobe", "-v", "error", "-select_streams", selector,
         *args, "-of", "json", str(path)]))

results = []
for item in sys.argv[1:]:
    path = Path(item)
    streams = probe(path, "v:0", "-show_streams")["streams"]
    if not streams:
        continue
    video = streams[0]
    audio = probe(path, "a", "-show_streams").get("streams", [])
    packets = probe(path, "v:0", "-show_packets",
                    "-show_entries", "packet=pos,flags")["packets"]
    frames = probe(path, "v:0", "-show_frames", "-show_entries", "frame=pict_type")["frames"]
    sync = [(index, int(p["pos"])) for index, p in enumerate(packets) if "K" in p["flags"]]
    gop = Counter(b[0] - a[0] for a, b in zip(sync, sync[1:]))
    b_runs = Counter(sum(1 for _ in group) for typ, group in
                     groupby(f["pict_type"] for f in frames) if typ == "B")
    with path.open("rb") as file:
        sha256 = hashlib.file_digest(file, "sha256").hexdigest()
    results.append(dict(file=path.name, sha256=sha256,
                        video={key: video[key] for key in ("codec_name", "profile", "level", "width",
                              "height", "avg_frame_rate", "duration", "bit_rate", "nb_frames")},
                        audio=[{key: a.get(key) for key in ("codec_name", "profile", "sample_rate",
                                                           "channels", "bit_rate")} for a in audio],
                        sync=sync, gop=gop, b_runs=b_runs))
print(json.dumps(results, indent=2))
