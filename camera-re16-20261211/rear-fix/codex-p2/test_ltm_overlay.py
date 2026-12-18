"""Verify that the checked-in overlay is the independently regenerated ELF."""
from pathlib import Path
import tempfile

import build_isp_hooks as build
import check_isp_hooks as check

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[2]
VENDOR = Path("android-19/vendor/msft/talkman/proprietary/vendor/lib")
build.VENDOR = HERE / "orig" / VENDOR
with tempfile.TemporaryDirectory() as tmp:
    check.OUT = Path(tmp)
    check.WORK = HERE / "orig"
    build.BUILD = check.OUT / "build/isp"
    build.BUILD.mkdir(parents=True)
    evidence = build.build("ltm44", *build.HOOKS["ltm44"])
    check.check(evidence)
    name = "libmmcamera_isp_ltm44.so"
    assert (build.BUILD / name).read_bytes() == (WORK / VENDOR / name).read_bytes()
    print("PASS applied LTM44 binary matches independently regenerated overlay byte for byte")
