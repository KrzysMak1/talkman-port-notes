"""Check changed translation units using the ROM's existing ARM32 Ninja flags."""
from pathlib import Path
import posixpath
import shlex
import subprocess

root = Path(__file__).resolve().parents[2] / "android-19"
camera = Path("device/msft/talkman/camera")
sources = {str(camera / name) for name in (
    "QCamera2/HAL3/QCamera3HWI.cpp",
    "QCamera2/HAL3/QCamera3CropRegionMapper.cpp",
    "sensors/imx230_long_exposure/imx230_longexp_wrapper.c",
    "sensors/imx230_long_exposure/winmodes.c",
    "windows_af/af_live_bridge.c",
    "windows_af/original_af_worker.c",
    "windows_aec/aec_live.c",
)}
pending = set(sources)
with (root / "out/build-lineage_talkman.ninja").open() as manifest:
    for line in manifest:
        if not pending:
            break
        if not line.startswith(" description = target thumb "):
            continue
        source = line.strip().rsplit(" <= ", 1)[-1]
        normalized = posixpath.normpath(source)
        if normalized not in pending:
            continue
        command = next(line.strip().removeprefix("command = ") for line in manifest
                       if line.lstrip().startswith("command = "))
        shell = shlex.split(command)
        assert shell[:2] == ["/bin/bash", "-c"] and len(shell) == 3, shell[:2]
        args = shlex.split(shell[2])
        assert args.pop(0) == "PWD=/proc/self/cwd"
        assert args[-1] == source and "clang" in args[0]
        for flag in ("-o", "-MF", "-MT"):
            if flag in args:
                i = args.index(flag)
                del args[i:i+2]
        args = [arg for arg in args if arg not in ("-c", "-MMD", "-MD")]
        subprocess.run(args + ["-fsyntax-only", "-fno-color-diagnostics"], cwd=root, check=True)
        print(f"PASS clang ARM32 -fsyntax-only {source}", flush=True)
        pending.remove(normalized)
assert not pending, sorted(pending)
