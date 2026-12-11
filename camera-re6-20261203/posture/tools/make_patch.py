"""Generate the unified patch against this workspace's v17 sources."""
from difflib import unified_diff
from pathlib import Path

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[1]
SRC = HERE / "src"
output = HERE / "patches/01-nips-af-posture.patch"


def main():
    chunks = []
    for copy in sorted(path for path in SRC.rglob("*") if path.is_file()):
        name = copy.relative_to(SRC).as_posix()
        current = ROOT / name
        old = current.read_text().splitlines(keepends=True) if current.exists() else []
        new = copy.read_text().splitlines(keepends=True)
        chunks.extend(unified_diff(old, new, f"a/{name}" if current.exists() else "/dev/null",
                                   f"b/{name}"))
    output.write_text("".join(chunks))


if __name__ == "__main__":
    main()
