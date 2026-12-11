#!/usr/bin/env python3
"""Compile one VFE translation unit with the recorded local kernel command."""
import os
from pathlib import Path
import shlex
import subprocess

HERE = Path(__file__).resolve().parents[1]
WORK = HERE.parents[1]
BUILD = HERE / "build"
BUILD.mkdir(exist_ok=True)
OBJ = WORK / "android-19/out/target/product/talkman/obj/KERNEL_OBJ"
UNIT = Path("drivers/media/platform/msm/camera_v2/isp/msm_isp_util.c")
BASE = WORK / "android-19/kernel/mmo/msm8994" / UNIT
recorded = (OBJ / UNIT.parent / ".msm_isp_util.o.cmd").read_text().splitlines()[0]
command = shlex.split(recorded.split(" := ", 1)[1])
assert command[-1] == str(BASE) and command[-3] == "-o"
command = [arg for arg in command if not arg.startswith("-Wp,-MD,")]
for source, name in [(BASE, "v21"), (HERE / "src" / BASE.relative_to(WORK), "winsrgb")]:
    target = BUILD / f"msm_isp_util-{name}.o"
    command[-2:] = [str(target), str(source)]
    subprocess.run(command, cwd=OBJ, env={**os.environ, "TMPDIR": str(BUILD)}, check=True)
    subprocess.run(["file", str(target)], check=True)

object_file = BUILD / "msm_isp_util-winsrgb.o"
params = subprocess.check_output(["readelf", "-p", ".rodata", object_file])
assert b"msm_isp_util.talkman_srgb_trace" in params
symbols = subprocess.check_output(["nm", object_file], text=True)
assert "__param_talkman_srgb_trace" in symbols
assert any(line.endswith(" b talkman_srgb_trace") for line in symbols.splitlines())
print("PASS parameter msm_isp_util.talkman_srgb_trace default zero in BSS")
