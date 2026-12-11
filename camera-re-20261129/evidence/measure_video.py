"""Mierzy zapisane lokalnie wideo. Pos oznacza położenie pakietu w MP4."""
import hashlib
import json
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
WINDOWS = WORK.parent / "outputs/windows-ref-session/raw"
ANDROID = WORK / "camera-parity-20261113/full-plan"


def probe(path):
    options = ["-v", "error", "-select_streams", "v:0", "-show_streams", "-show_packets",
               "-show_entries", "stream=codec_name,codec_tag_string,profile,level,has_b_frames,width,height,"
               "avg_frame_rate,duration,bit_rate:packet=pts_time,pos,flags", "-of", "json"]
    rows = json.loads(subprocess.check_output(["ffprobe", *options, str(path)]))
    stream = rows["streams"][0]
    keys = [dict(index=i, pts_s=float(p["pts_time"]), offset=int(p["pos"]))
            for i, p in enumerate(rows["packets"]) if "K" in p["flags"]]
    return dict(path=str(path.relative_to(WORK.parent)), sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                stream=stream, video_packets=len(rows["packets"]), sync=keys,
                gop=[b["index"] - a["index"] for a, b in zip(keys, keys[1:])])


def main():
    windows_samples = sorted(p for p in WINDOWS.glob("WP_*.mp4") if "Trim" not in p.stem)
    android_samples = [ANDROID / f"r18-bracket-20261118/video/{name}.mp4"
                       for name in ("rear1080-fixed", "front1080-fixed", "rear4k-a", "rear720hfr-c-noaudio")]
    result = {"windows": [probe(p) for p in windows_samples], "android_archive": [probe(p) for p in android_samples]}
    (HERE / "video.json").write_text(json.dumps(result, indent=2) + "\n")
    for group, files in result.items():
        for row in files:
            s = row["stream"]
            print(group, Path(row["path"]).name, s["width"], s["height"], s["avg_frame_rate"],
                  s["profile"], s["level"], s["bit_rate"], sorted(set(row["gop"])))


if __name__ == "__main__":
    main()
