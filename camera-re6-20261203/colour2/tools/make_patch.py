#!/usr/bin/env python3
"""Build a unified patch and verify exact application against the current tree."""
from pathlib import Path
import shutil
import subprocess

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
src = out / "src"
patch = out / "patches/01-obserwacja-koloru-i-la.patch"
stage = out / "build/patch-check"
chunks = []
files = sorted(p.relative_to(src) for p in src.rglob("*") if p.is_file())
assert files
for path in files:
    assert path.parent.name in ("windows_color", "windows_gamma")
    target = work/path
    source = target if target.exists() else Path("/dev/null")
    diff = subprocess.run(
        ["diff", "-u", "--label", f"a/{path}" if target.exists() else "/dev/null",
         "--label", f"b/{path}", str(source), str(src/path)], capture_output=True)
    assert diff.returncode == 1, diff.stderr
    chunks.append(diff.stdout)
    if target.exists():
        (stage/path).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(target, stage/path)
    else:
        (stage/path).unlink(missing_ok=True)
patch.write_bytes(b"".join(chunks))
with (out / "evidence/patch-check.txt").open("w") as log:
    base = ["patch", "-p1", "--batch", "--fuzz=0", "-i", str(patch)]
    subprocess.run(base + ["--dry-run"], cwd=work, stdout=log, stderr=subprocess.STDOUT, check=True)
    subprocess.run(base, cwd=stage, stdout=log, stderr=subprocess.STDOUT, check=True)
    for path in files:
        assert (stage/path).read_bytes() == (src/path).read_bytes()
    print(f"PASS {len(files)} source files byte-identical after applying to a copy", file=log)
