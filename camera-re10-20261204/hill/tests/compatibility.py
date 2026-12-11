#!/usr/bin/env python3
"""Check v22 patches that touch a file modified by Hill and flash2 01–03."""
from pathlib import Path
import shutil
import subprocess
import tempfile

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
hill = sorted((out / "patches").glob("*.patch"))
groups = {
    "camera-re9-20261204": ("flash2", "pdaf2", "temp2", "toneidx2"),
    "camera-re8-20261203": ("detail2", "eiswarp", "toneidx", "colour3", "gainstats"),
}


def paths(patch, header):
    return {
        Path(line.removeprefix(header))
        for line in patch.read_text().splitlines() if line.startswith(header)
    }


hill_files = set().union(*(paths(patch, "+++ b/") for patch in hill))
related = []
for round_dir, names in groups.items():
    for name in names:
        for patch in sorted((root / round_dir / name / "patches").glob("*.patch")):
            overlap = paths(patch, "+++ b/") & hill_files
            print(f"{patch.relative_to(root)}: {', '.join(map(str, sorted(overlap))) or 'disjoint'}")
            if overlap or name == "flash2" or (name == "eiswarp" and patch.name.startswith("90")):
                related.append(patch)
assert len(hill) == 2 and len(related) == 6

snapshots = []
for ordered in (related + hill, hill + related):
    with tempfile.TemporaryDirectory(dir=out / "build", prefix="stack-") as dirname:
        tree = Path(dirname)
        for patch in ordered:
            for rel in paths(patch, "--- a/"):
                target = tree / rel
                if not target.exists():
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(root / rel, target)
            command = ["patch", "-p1", "--fuzz=0", "--forward", "--batch",
                       "-i", str(patch)]
            result = subprocess.run(command, cwd=tree, capture_output=True, text=True)
            print(patch.relative_to(root))
            if result.returncode:
                raise RuntimeError(result.stdout + result.stderr)
        print("PASS stack with no fuzz")
        snapshots.append({path.relative_to(tree): path.read_bytes()
                          for path in tree.rglob("*") if path.is_file()})
assert snapshots[0] == snapshots[1]
print("PASS identical resulting files in both orders")
