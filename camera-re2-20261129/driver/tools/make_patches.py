"""Łatki ze ścieżkami względem work i sprawdzenie na prywatnej kopii roboczej."""
from difflib import unified_diff
from pathlib import Path
import shutil
import subprocess
import tempfile

DRIVER = Path(__file__).resolve().parents[1]
WORK = DRIVER.parents[1]
SRC = DRIVER / "src"
GROUPS = {
    "01-autofokus": ("windows_af/",),
    "02-aparat-af-i-lampa": ("cameracontroller/",),
    "03-detal": ("QCamera3HWI.cpp", "LumiaArcDetail.java", "LumiaWindowsArc.java"),
    "04-gamma": ("windows_gamma/",),
    "05-ltm": ("android-19/vendor/msft/talkman/",),
    "06-wideo": ("media_profiles", "StagefrightRecorder.cpp"),
}


def main():
    build = DRIVER / "build"
    build.mkdir(exist_ok=True)
    local = sorted(p.relative_to(SRC) for p in SRC.rglob("*") if p.is_file())
    matched = set()
    with tempfile.TemporaryDirectory(prefix="patchcheck-", dir=build) as root:
        root = Path(root)
        for name, patterns in GROUPS.items():
            entries = [rel for rel in local if any(pattern in rel.as_posix() for pattern in patterns)]
            assert entries and not matched.intersection(entries)
            matched.update(entries)
            patch = DRIVER / "patches" / (name + ".patch")
            with patch.open("w") as out:
                for rel in entries:
                    source = WORK / rel
                    target = root / rel
                    new = (SRC / rel).read_text().splitlines(keepends=True)
                    old = []
                    if source.exists():
                        target.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copyfile(source, target)
                        old = source.read_text().splitlines(keepends=True)
                    out.writelines(unified_diff(old, new, f"a/{rel}" if old else "/dev/null", f"b/{rel}"))
            subprocess.run(["patch", "--batch", "-p1", "--dry-run", "-i", patch], cwd=WORK, check=True)
            subprocess.run(["patch", "--batch", "-p1", "-i", patch], cwd=root, check=True)
            for rel in entries:
                assert (root / rel).read_bytes() == (SRC / rel).read_bytes(), rel
            print(name, len(entries), "plików, zgodność bajtowa")
    assert set(local) == matched


if __name__ == "__main__":
    main()
