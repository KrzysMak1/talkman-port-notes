"""Build one edited HAL source with the local ROM's existing compiler flags."""
import os
from pathlib import Path
import shlex
import subprocess

OUT = Path(__file__).resolve().parents[1]
TREE = OUT.parents[1] / "android-19"
SOURCE = "device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp"
BUILD = OUT / "build"
BUILD.mkdir(exist_ok=True)
with (TREE / "out/build-lineage_talkman.ninja").open() as handle:
    for line in handle:
        if "description = target thumb C++: camera.msm8992_32 <= " + SOURCE in line:
            command = next(line.strip().removeprefix("command = ") for line in handle
                           if line.lstrip().startswith("command = "))
            break
    else:
        raise RuntimeError("ARM32 Camera HAL compile rule not found")
shell = shlex.split(command)
assert len(shell) == 3 and shell[:2] == ["/bin/bash", "-c"]
cmd = shlex.split(shell[2])
assert cmd.pop(0) == "PWD=/proc/self/cwd"
assert cmd[0].endswith("/clang++") and "-c" in cmd
assert cmd[-1] == SOURCE
cmd[1:1] = ["-iquote", str(Path(SOURCE).parent), "-fno-color-diagnostics"]
cmd[-1] = str(Path(os.environ.get("FLASH2_SRC", OUT / "src")) / "android-19" / SOURCE)
cmd[1:1] = ["-iquote", str(Path(SOURCE).parent), "-fno-color-diagnostics"]
cmd[cmd.index("-o") + 1] = str(BUILD / "QCamera3HWI.o")
cmd[cmd.index("-MF") + 1] = str(BUILD / "QCamera3HWI.d")
env = {**os.environ, "TMPDIR": str(BUILD)}
if subprocess.run(cmd, cwd=TREE, env=env).returncode:
    raise SystemExit("Camera HAL ARM32 compilation failed")
print("PASS QCamera3HWI.o ARM32")
