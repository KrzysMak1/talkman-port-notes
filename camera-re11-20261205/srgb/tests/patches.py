#!/usr/bin/env python3
"""Generate v21 patches and test overlapping v22 proposals in a local copy."""
import difflib
import re
import shutil
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
WORK = HERE.parents[1]
SRC = HERE / "src"
BUILD = HERE / "build"
PATCHES = HERE / "patches"
GROUPS = {"01-winsrgb-protocol-shadow.patch": ("windows_lsc", "windows_color"),
          "02-winsrgb-clark-observe.patch": ("windows_gamma",),
          "03-boot-winsrgb-vfe-trace.patch": ("isp",)}

def generate():
    for name, dirs in GROUPS.items():
        changes = []
        for source in sorted(SRC.rglob("*")):
            if not source.is_file() or source.parent.name not in dirs:
                continue
            path = source.relative_to(SRC).as_posix()
            baseline = WORK / path
            old = baseline.read_text().splitlines(keepends=True) if baseline.exists() else []
            changes.extend(difflib.unified_diff(
                old, source.read_text().splitlines(keepends=True),
                "a/" + path if baseline.exists() else "/dev/null", "b/" + path, n=1))
        assert changes
        (PATCHES / name).write_text("".join(changes))

def files(patch):
    return set(re.findall(r"^(?:--- a/|\+\+\+ b/)([^\s]+)", patch.read_text(), re.M))

def run(root, patch, *options):
    command = ["patch", "-p1", "--batch", "--forward", "--fuzz=0",
               "--no-backup-if-mismatch", *options]
    with patch.open("rb") as stream:
        subprocess.run(command, cwd=root, stdin=stream, check=True)

def stage(name, paths):
    folder = BUILD / name
    # Fresh scratch overlay within this task's output only.
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    for path in sorted(paths):
        source = WORK / path
        if source.is_file():
            dest = folder / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, dest)
    return folder

generate()
our_patches = [PATCHES / name for name in GROUPS]
paths = set().union(*(files(p) for p in our_patches))
base = stage("v21-stage", paths)
for patch in our_patches:
    run(WORK, patch, "--dry-run")
    run(base, patch)
for path in paths:
    assert (base / path).read_bytes() == (SRC / path).read_bytes(), path
print("PASS v21: dry-run bez fuzz, kopia po patchu identyczna z src", flush=True)

upcoming = sorted(p for round_id in (8, 9, 10)
                  for p in WORK.glob(f"camera-re{round_id}-*/**/patches/*.patch"))
overlap = [(p, files(p)) for p in upcoming if paths & files(p)]
for p, targets in overlap:
    for path in sorted(paths & targets):
        print(f"OVERLAP {p.relative_to(WORK)} {path}", flush=True)

# Apply the documented integration order. Compile this overlay separately.
priorities = {"colour3": 0, "blacklevel": 1, "frontcol": 2}
incoming = [p for p, _ in sorted(overlap, key=lambda x: priorities[x[0].parents[1].name])]
union = paths | set().union(*(f for _, f in overlap))
base = stage("v22-stage", union)
for patch in incoming + our_patches:
    run(base, patch)
print(f"PASS v22: {len(upcoming)} istniejących łat sprawdzonych pod kątem wspólnych plików", flush=True)
