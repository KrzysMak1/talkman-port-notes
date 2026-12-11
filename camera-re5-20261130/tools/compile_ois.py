#!/usr/bin/env python3
"""Compile only the round-5 AF bridge and actuator translation unit offline."""
import os
from pathlib import Path
import shlex
import shutil
import subprocess

OUT = Path(__file__).resolve().parents[1]
TREE = OUT.parent / 'android-19'
BUILD = OUT / 'build'
BUILD.mkdir(exist_ok=True)
ENV = {**os.environ, 'TMPDIR': str(BUILD)}
AF = Path('device/msft/talkman/camera/windows_af')
KERNEL = Path('kernel/mmo/msm8994')
ACT = Path('drivers/media/platform/msm/camera_v2/sensor/actuator')


def bridge():
    compiler = TREE / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang'
    sysroot = TREE / 'out/soong/ndk/sysroot'
    subprocess.run([compiler, '--target=armv7a-linux-androideabi29', f'--sysroot={sysroot}',
                    '-fPIC', '-Os', '-Wall', '-Wextra', '-Werror', '-ffp-contract=off',
                    '-I', TREE / AF, '-c', OUT / 'src/android-19' / AF / 'af_live_bridge.c',
                    '-o', BUILD / 'af_live_bridge.o'], env=ENV, check=True)
    print('PASS af_live_bridge.o ARM32')


def actuator():
    kobj = TREE / 'out/target/product/talkman/obj/KERNEL_OBJ'
    recorded = (kobj / ACT / '.msm_actuator.o.cmd').read_text().splitlines()[0]
    cmd = shlex.split(recorded.split(' := ', 1)[1])
    cmd = [part for part in cmd if not part.startswith('-Wp,-MD,')]
    assert cmd[-1].endswith('/msm_actuator.c')
    folder = BUILD / 'ois-kernel'
    folder.mkdir(exist_ok=True)
    shutil.copyfile(TREE / KERNEL / ACT / 'msm_actuator.c', folder / 'msm_actuator.c')
    shutil.copyfile(OUT / 'src/android-19' / KERNEL / ACT / 'talkman_eaca_actuator.inc',
                    folder / 'talkman_eaca_actuator.inc')
    cmd[-1] = str(folder / 'msm_actuator.c')
    cmd[cmd.index('-o') + 1] = str(folder / 'msm_actuator.o')
    subprocess.run(cmd, cwd=kobj, env=ENV, check=True)
    print('PASS msm_actuator.o ARM64 (propozycja OIS)')


if __name__ == '__main__':
    bridge()
    actuator()
