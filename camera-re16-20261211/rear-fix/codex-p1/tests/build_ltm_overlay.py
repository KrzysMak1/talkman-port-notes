#!/usr/bin/env python3
"""Build and verify only LTM44 using the existing RE4 detour generator."""
import json
from pathlib import Path
import sys

WORK = Path(__file__).resolve().parents[4]
TOOLS = WORK / "camera-re4-20261130/tone/tools"
sys.path.insert(0, str(TOOLS))
import build_isp_hooks as build
import check_isp_hooks as check

assert len(sys.argv) == 2, "usage: build_ltm_overlay.py OUTPUT_DIR"
output = Path(sys.argv[1]).resolve()
build.BUILD = output / "build/isp"
build.BUILD.mkdir(parents=True, exist_ok=True)
check.OUT = output
evidence = build.build("ltm44", *build.HOOKS["ltm44"])
check.check(evidence)
print(json.dumps(evidence, indent=2))
