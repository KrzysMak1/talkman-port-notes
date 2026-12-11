#!/usr/bin/env python3
"""Build a unified patch against the current tree and verify its exact result."""
from difflib import unified_diff
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
CAM = Path("android-19/device/msft/talkman/camera")
PATHS = [CAM / path for path in ("windows_color/colour_registers.h",
                                "windows_gamma/contrast_ioctl_observer.h",
                                "windows_gamma/isp_ioctl_observer.c")]
PATCH = OUT / "patches/01-wincolourdiag-v21.patch"
PATCH.write_text("".join(
    line for path in PATHS for line in unified_diff(
        (WORK / path).read_text().splitlines(keepends=True),
        (OUT / "src" / path).read_text().splitlines(keepends=True),
        f"a/{path}", f"b/{path}")
))
assert PATCH.stat().st_size


def apply(root, *args):
    with PATCH.open("rb") as patch:
        subprocess.run(["patch", "-p1", "--fuzz=0", *args], cwd=root,
                       stdin=patch, check=True)


apply(WORK, "--dry-run")
(OUT / "build").mkdir(exist_ok=True)
with TemporaryDirectory(dir=OUT / "build") as directory:
    scratch = Path(directory)
    for path in PATHS:
        (scratch / path).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(WORK / path, scratch / path)
    apply(scratch)
    for path in PATHS:
        assert (scratch / path).read_bytes() == (OUT / "src" / path).read_bytes()
print("PASS patch -p1 --dry-run --fuzz=0 and patched copies match src byte-for-byte")
