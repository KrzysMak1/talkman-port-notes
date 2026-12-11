#!/usr/bin/env python3
"""Emit a repository-relative, zero-fuzz unified patch from the source copies."""
from difflib import unified_diff
from pathlib import Path

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
SRC = OUT / "src"
for copy in sorted(path for path in SRC.rglob("*") if path.is_file()):
    path = copy.relative_to(SRC).as_posix()
    original = WORK / path
    old = original.read_text().splitlines(keepends=True) if original.exists() else []
    new = copy.read_text().splitlines(keepends=True)
    label = f"a/{path}" if original.exists() else "/dev/null"
    print("".join(unified_diff(old, new, label, f"b/{path}")), end="")
