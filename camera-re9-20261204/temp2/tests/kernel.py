#!/usr/bin/env python3
"""Compile only msm_sensor.c with the flags from the local talkman kernel build."""
import os
from pathlib import Path
import shlex
import subprocess

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
build = out / "build"
build.mkdir(exist_ok=True)
obj = root / "android-19/out/target/product/talkman/obj/KERNEL_OBJ"
rel = Path("drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c")
original = root / "android-19/kernel/mmo/msm8994" / rel
cmdfile = obj / rel.parent / ".msm_sensor.o.cmd"
cmd = shlex.split(cmdfile.read_text().splitlines()[0].split(" := ", 1)[1])
assert cmd[-1] == str(original) and cmd[-3] == "-o"
cmd = [arg for arg in cmd if not arg.startswith("-Wp,-MD,")]
for source, dest in [(original, "baseline"), (out / "src" / original.relative_to(root), "temp2")]:
    save = build / f"msm_sensor-{dest}.o"
    cmd[-2:] = [str(save), str(source)]
    subprocess.run(cmd, cwd=obj, env={**os.environ, "TMPDIR": str(build)}, check=True)
    subprocess.run(["file", str(save)], check=True)
