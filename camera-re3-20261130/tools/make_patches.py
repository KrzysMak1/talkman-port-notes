"""Generate work-relative patches and verify their application on copies."""
from difflib import unified_diff
import os
from pathlib import Path
import shutil
import subprocess

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parent
SRC = OUT / "src"
DEST = OUT / "build/patch-check"
CAMERA = Path("android-19/device/msft/talkman/camera")
GROUPS = {
    "01-pdaf-i-af.patch": CAMERA / "windows_af",
    "02-proba-sensora.patch": CAMERA / "sensors/imx230_long_exposure",
    "03-wyostrzanie-iso.patch": CAMERA / "QCamera2/HAL3",
}

for patch, path in GROUPS.items():
    parts = []
    files = sorted((SRC / path).iterdir())
    for new in files:
        relative = new.relative_to(SRC)
        original = WORK / relative
        staged = DEST / relative
        staged.parent.mkdir(parents=True, exist_ok=True)
        if original.exists():
            shutil.copyfile(original, staged)
        elif staged.exists():
            staged.unlink()
        old_lines = original.read_text().splitlines(keepends=True) if original.exists() else []
        change = unified_diff(old_lines, new.read_text().splitlines(keepends=True),
                              f"a/{relative}" if original.exists() else "/dev/null",
                              f"b/{relative}")
        parts.extend(change)

    output = OUT / "patches" / patch
    output.write_text("".join(parts))
    env = {**os.environ, "TMPDIR": str(OUT / "build")}
    command = ["patch", "-p1", "--batch", "--forward", "--fuzz=0", "-i", str(output)]
    subprocess.run([*command, "--dry-run"], cwd=WORK, env=env, check=True)
    subprocess.run([*command, "--dry-run"], cwd=DEST, env=env, check=True)
    subprocess.run(command, cwd=DEST, env=env, check=True)
    for new in files:
        assert new.read_bytes() == (DEST / new.relative_to(SRC)).read_bytes(), new
    print(f"PASS {patch} dry-run + byte comparison", flush=True)
