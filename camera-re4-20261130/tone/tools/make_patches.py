#!/usr/bin/env python3
"""Make text patches, dry-run on ROM v17, and verify staged application."""
from difflib import unified_diff
from pathlib import Path
import os
import shutil
import subprocess

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
STAGE = OUT / "build/patch-check"
ROOT = Path("android-19/device/msft/talkman/camera")
GROUPS = {
    "01-gamma-aec.patch": ("windows_gamma", ("tone_aec.h", "windows_gamma_bridge.c")),
    "02-ltm.patch": ("windows_gamma", ("Android.mk", "windows_ltm_algo.h",
                                     "windows_ltm_hook.c", "windows_ltm_luts.h")),
    "03-yboost-saturation.patch": ("windows_color", ("windows_color_bridge.c", "windows_saturation.h")),
}

for name, (folder, files) in GROUPS.items():
    changes = []
    paths = [ROOT / folder / item for item in files]
    for path in paths:
        old = WORK / path
        new = OUT / "src" / path
        copy = STAGE / path
        copy.parent.mkdir(parents=True, exist_ok=True)
        if old.exists():
            shutil.copyfile(old, copy)
        elif copy.exists():
            copy.unlink()
        original = old.read_text().splitlines(keepends=True) if old.exists() else []
        changes.extend(unified_diff(original, new.read_text().splitlines(keepends=True),
                                    f"a/{path}", f"b/{path}"))
    patch = OUT / "patches" / name
    patch.write_text("".join(changes))
    cmd = ["patch", "-p1", "--batch", "--forward", "--fuzz=0", "-i", str(patch)]
    env = dict(os.environ, TMPDIR=str(OUT / "build"))
    subprocess.run([*cmd, "--dry-run"], cwd=WORK, env=env, check=True)
    subprocess.run([*cmd, "--dry-run"], cwd=STAGE, env=env, check=True)
    subprocess.run(cmd, cwd=STAGE, env=env, check=True)
    for path in paths:
        assert (STAGE / path).read_bytes() == (OUT / "src" / path).read_bytes()
    print(f"PASS {name} dry-run + byte comparison", flush=True)
