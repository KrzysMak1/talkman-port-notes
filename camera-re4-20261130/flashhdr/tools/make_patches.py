from difflib import unified_diff
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
groups = ("lumia-camera-app", "android-19")
src = out / "src"
for index, group in enumerate(groups, 1):
    files = sorted((src / group).rglob("*"))
    files = [p for p in files if p.is_file()]
    lines = []
    patch = out / "patches" / f"0{index}-{group}.patch"
    for copy in files:
        rel = copy.relative_to(src)
        original = work / rel
        lines.extend(unified_diff(original.read_text().splitlines(keepends=True) if original.is_file() else [],
                                  copy.read_text().splitlines(keepends=True),
                                  f"a/{rel}" if original.is_file() else "/dev/null", f"b/{rel}"))
    patch.write_text("".join(lines))
    cmd = ["patch", "-p1", "--fuzz=0", "--batch", "--forward", "-i", str(patch)]
    subprocess.run([*cmd, "--dry-run"], cwd=work, check=True)
    with TemporaryDirectory(dir=out / "build") as temp:
        staged = Path(temp)
        for copy in files:
            rel = copy.relative_to(src)
            original = work / rel
            if original.is_file():
                target = staged / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(original.read_bytes())
        subprocess.run(cmd, cwd=staged, check=True)
        for copy in files:
            assert copy.read_bytes() == (staged / copy.relative_to(src)).read_bytes()
    print(f"PASS {patch.name}: dry-run na work i zgodność bajtowa z src", flush=True)
