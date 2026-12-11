"""Rebuild and verify unified patches against v19 and against isolated copies."""
from difflib import unified_diff
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
import xml.etree.ElementTree as ET

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
tree = out / "src"
with TemporaryDirectory(dir=out / "build", prefix="verify-") as directory:
    isolated = Path(directory)
    for i, edited in enumerate(sorted(p for p in tree.rglob("*") if p.is_file()), 1):
        rel = edited.relative_to(tree)
        source = work / rel
        patch = out / "patches" / f"{i:02d}-{edited.stem}.patch"
        diff = "".join(unified_diff(source.read_text().splitlines(True),
                                    edited.read_text().splitlines(True),
                                    fromfile=f"a/{rel}", tofile=f"b/{rel}"))
        assert diff, rel
        patch.write_text(diff)
        flags = ["patch", "-p1", "--fuzz=0", "--batch"]
        subprocess.run(flags + ["--dry-run", "-i", patch], cwd=work, check=True)
        other = isolated / rel
        other.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, other)
        subprocess.run(flags + ["-i", patch], cwd=isolated, check=True)
        assert other.read_bytes() == edited.read_bytes(), rel
        print(f"PASS byte comparison {rel}", flush=True)

configs = work / "android-19/device/msft/talkman/configs"
for path in sorted(configs.glob("media_profiles*.xml")):
    profiles = ET.parse(path).findall("./CamcorderProfiles[@cameraId='0']/EncoderProfile")
    for p in profiles:
        if p.get("quality") in ("720p", "1080p", "2160p", "highspeed720p"):
            print(path.name, p.get("quality"), p.find("Video").attrib, p.find("Audio").attrib)
