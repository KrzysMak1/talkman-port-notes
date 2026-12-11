#!/usr/bin/env python3
"""Generate and validate the two independent source patches."""
from pathlib import Path
import subprocess

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
source = out / "src"
patches = {
    "01-kernel-dt-hill-oddzielny-boot.patch": [],
    "02-vendor-hill-clark.patch": [],
}
for path in sorted(source.rglob("*")):
    if not path.is_file():
        continue
    rel = path.relative_to(source)
    boot = str(rel).startswith("android-19/kernel/") or rel.name == "BoardConfig.mk"
    patch = next(iter(patches)) if boot else list(patches)[1]
    original = root / rel
    old = original if original.is_file() else Path("/dev/null")
    command = ["diff", "-u", "--label", f"a/{rel}" if original.is_file() else "/dev/null",
               "--label", f"b/{rel}", str(old), str(path)]
    result = subprocess.run(command, capture_output=True, check=False)
    assert result.returncode in (0, 1), result.stderr.decode()
    patches[patch].append(result.stdout)
for name, hunks in patches.items():
    patch = out / "patches" / name
    patch.write_bytes(b"".join(hunks))
    subprocess.run(["patch", "-p1", "--dry-run", "--fuzz=0", "-i", str(patch)], cwd=root, check=True)
