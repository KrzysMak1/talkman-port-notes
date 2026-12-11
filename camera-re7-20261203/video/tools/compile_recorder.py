"""Compile one Recorder translation unit with the recorded Android ARM64 flags."""
from pathlib import Path
import os
import shlex
import subprocess

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
build = out / "build"
build.mkdir(exist_ok=True)
command = work / "camera-re2-20261129/driver/build/stagefright-command.txt"
args = shlex.split(command.read_text())
assert args[0] == "PWD=/proc/self/cwd"
args = args[1:]
obj = build / "StagefrightRecorder.o"
args[args.index("-o") + 1] = str(obj)
args[args.index("-MF") + 1] = str(obj.with_suffix(".d"))
source = Path("frameworks/av/media/libmediaplayerservice/StagefrightRecorder.cpp")
args[args.index(str(source))] = str(out / "src/android-19" / source)
subprocess.run(args, cwd=work / "android-19", env={**os.environ, "TMPDIR": str(build)},
               check=True)
subprocess.run(["file", obj], check=True)
