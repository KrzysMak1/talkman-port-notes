#!/usr/bin/env python3
"""Compile single units, reusing local source/flags and the re10 ARM replay."""
from pathlib import Path
import os
import shlex
import shutil
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from patch_matrix import BY_NAME, OUT, ROOT, paths, build_order, stack

BUILD = OUT / "build"
ANDROID = ROOT / "android-19"
DEVICE = Path("device/msft/talkman/camera")
SENSOR = DEVICE / "sensors/imx230_long_exposure"
HAL = DEVICE / "QCamera2/HAL3/QCamera3HWI.cpp"
KERNEL = Path("drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c")
KERNEL_TREE = Path("android-19/kernel/mmo/msm8994")
OBJ = ANDROID / "out/target/product/talkman/obj/KERNEL_OBJ"
CLANG = ANDROID / "prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
RE10 = ROOT / "camera-re10-20261204/modes"
ENV = {**os.environ, "TMPDIR": str(BUILD), "PYTHONDONTWRITEBYTECODE": "1"}
ENV["PYTHONPATH"] = str(ROOT / "windows-rear-camera-20261030/pythonlib")


def run(args, cwd=ROOT):
    subprocess.run(args, cwd=cwd, env=ENV, check=True)


def overlay(name, patch_names):
    directory = BUILD / name
    # Fresh temporary trees are provided by offline.sh below this build directory.
    directory.mkdir()
    selected = build_order([BY_NAME[name] for name in patch_names])
    for path in set().union(*(paths(patch) for patch in selected)):
        if (ROOT / path).is_file():
            target = directory / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / path, target)
    for patch in selected:
        ok, detail = stack(directory, patch)
        if not ok:
            raise RuntimeError(f"{patch.name}\n{detail}")
    return directory


def hal_compile(tree):
    ninja = ANDROID / "out/build-lineage_talkman.ninja"
    rule = f"description = target thumb C++: camera.msm8992_32 <= {HAL}"
    with ninja.open() as stream:
        for line in stream:
            if rule in line:
                shell = shlex.split(next(line.strip().removeprefix("command = ") for line in stream
                                        if line.lstrip().startswith("command = ")))
                break
        else:
            raise RuntimeError(f"Brak reguły dla {HAL}")
    assert shell[:2] == ["/bin/bash", "-c"] and len(shell) == 3
    cmd = shlex.split(shell[2])
    assert cmd.pop(0) == "PWD=/proc/self/cwd"
    assert cmd[-1] == str(HAL)
    cmd[-1] = str(tree / "android-19" / HAL)
    cmd[1:1] = ["-iquote", str(HAL.parent)]
    cmd[cmd.index("-o") + 1] = str(BUILD / "quality-hal.o")
    cmd[cmd.index("-MF") + 1] = str(BUILD / "quality-hal.d")
    run(cmd, ANDROID)


def kernel_compile(tree):
    cmdfile = OBJ / KERNEL.parent / ".msm_sensor.o.cmd"
    cmd = shlex.split(cmdfile.read_text().splitlines()[0].split(" := ", 1)[1])
    assert cmd[-1] == str(ROOT / KERNEL_TREE / KERNEL) and cmd[-3] == "-o"
    cmd = [arg for arg in cmd if not arg.startswith("-Wp,-MD,")]
    cmd[-2:] = [str(BUILD / "quality-msm_sensor.o"), str(tree / KERNEL_TREE / KERNEL)]
    run(cmd, OBJ)


def arm_compile(source, extra_includes=()):
    run([CLANG, "--target=armv7a-linux-androideabi29",
         f"--sysroot={ANDROID / 'out/soong/ndk/sysroot'}",
         "-Os", "-fPIC", "-Wall", "-Wextra", "-Werror",
         *[f"-I{path}" for path in extra_includes],
         "-c", source, "-o", BUILD / f"{source.stem}.o"])


def picker():
    # Keep the existing Unicorn scenarios and ABI stubs. Redirect generated
    # artifacts and select our candidate, plus the original unchanged inputs.
    path = RE10 / "tests/replay_picker.py"
    source = path.read_text().replace("out = Path(__file__).resolve().parents[1]", f"out = Path({str(OUT)!r})")
    source = source.replace("work = out.parents[1]", f"work = Path({str(ROOT)!r})")
    source = source.replace("out/'tests/picker_probe.c'", f"Path({str(RE10 / 'tests/picker_probe.c')!r})")
    source = source.replace("f'-I{original}',", f"f'-I{{original}}', '-I{RE10 / 'src/android-19' / SENSOR}',")
    (BUILD / "replay_picker.py").write_text(source)
    run([sys.executable, "-B", BUILD / "replay_picker.py"])


def main():
    directory = Path(sys.argv[1])
    hal = overlay(directory / "hal", ["01-wineiswarp-clark.patch", "02-hal-flash-trace.patch",
                                      "13-detail2-hal-modes.patch", "16-hal-owner-noise-guard.patch"])
    hal_compile(hal)
    kernel = overlay(directory / "kernel", ["02-kernel-pdaf-i2c-trace.patch", "02-temp-kernel-guard.patch",
                                            "02-kernel-winmodes-readback.patch", "11-boot-modes-identity.patch"])
    kernel_compile(kernel)
    color = overlay(directory / "color", ["01-winfrontcolour-diag-v21.patch", "12-color-owner-file-guard.patch"])
    base = ANDROID / DEVICE
    copy = color / "android-19" / DEVICE
    arm_compile(copy / "windows_color/windows_color_bridge.c",
                [base / "windows_color", copy / "windows_lsc", base / "windows_lsc"])
    flash = overlay(directory / "aec", ["01-wingainstats.patch", "01-wintoneidx-shadow.patch",
                                        "14-flash2-aec-on-toneidx2.patch"])
    arm_compile(flash / "android-19" / DEVICE / "windows_aec/aec_live.c", [base / "windows_aec"])
    af = overlay(directory / "af", ["01-pdaf-v22-diag.patch", "01-pdafall-v22.patch",
                                    "15-pdaf-confirmed-lens.patch"])
    arm_compile(af / "android-19" / DEVICE / "windows_af/af_live_bridge.c", [base / "windows_af"])
    picker()
    print("PASS ARM32 HAL3, CCM, AEC i selektor Clark oraz AArch64 msm_sensor")


if __name__ == "__main__":
    main()
