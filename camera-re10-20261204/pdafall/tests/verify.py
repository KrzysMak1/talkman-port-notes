#!/usr/bin/env python3
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
build = out / 'build'
android = work / 'android-19'
env = {**os.environ, 'TMPDIR': str(build)}
device = Path('android-19/device/msft/talkman/camera')
sensor = device / 'sensors/imx230_long_exposure'
af = device / 'windows_af'
kernel = Path('android-19/kernel/mmo/msm8994')
csid = Path('drivers/media/platform/msm/camera_v2/sensor/csid/msm_csid.c')
vfe = Path('drivers/media/platform/msm/camera_v2/isp/msm_isp_axi_util.c')

def run(*args, cwd=work, **kwargs):
    return subprocess.run(args, cwd=cwd, env=env, check=True, **kwargs)

def apply(patch, root, *options):
    with patch.open('rb') as input_file:
        run('patch', '-p1', '--fuzz=0', '--batch', '--forward', *options, cwd=root, stdin=input_file)

def seed(root, paths):
    for path in paths:
        if (work / path).is_file() and not (root / path).exists():
            (root / path).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(work / path, root / path)

def changed(patches):
    return {Path(p) for patch in patches for p in re.findall(r'^\+\+\+ b/([^\t\n ]+)', patch.read_text(), re.M)}

def compile_android(root, label):
    clang = android / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang'
    flags = ('--target=armv7a-linux-androideabi29', f'--sysroot={android / "out/soong/ndk/sysroot"}',
             '-fPIC', '-Os', '-Wall', '-Wextra', '-Werror', '-ffp-contract=off')
    for folder, source in ((sensor, 'imx230_longexp_wrapper.c'), (af, 'af_live_bridge.c')):
        actual = root / folder / source
        if not actual.is_file():
            actual = work / folder / source
        run(clang, *flags, f'-I{root / folder}', f'-I{work / folder}',
            f'-I{android / "system/core/libcutils/include"}', '-c', actual,
            '-o', build / f'{label}-{source}.o')
    print(f'PASS ARM32 {label}: wrapper and AF bridge', flush=True)

ours = sorted((out / 'patches').glob('*.patch'))
for patch in ours:
    apply(patch, work, '--dry-run')

re8 = work / 'camera-re8-20261203'
re9 = work / 'camera-re9-20261204'
pending = [re8 / 'gainstats/patches/01-wingainstats.patch',
           *sorted((re9 / 'pdaf2/patches').glob('*.patch'))]
sets = (pending + ours, ours + list(reversed(pending)))
roots = [build / 'before', build / 'after']
for root, series in zip(roots, sets):
    if root.exists():
        shutil.rmtree(root)
    root.mkdir()
    seed(root, changed(series) | {af / 'af_live_bridge.c'})
    for patch in series:
        apply(patch, root)
    compile_android(root, root.name)
for path in changed(ours + pending):
    assert (roots[0] / path).read_bytes() == (roots[1] / path).read_bytes(), path
print('PASS pdaf2 + gainstats + pdafall: both patch orders give identical files', flush=True)
compile_android(out / 'src', 'standalone')

kobj = android / 'out/target/product/talkman/obj/KERNEL_OBJ'
for rel in (csid, vfe):
    cmd_file = kobj / rel.parent / f'.{rel.stem}.o.cmd'
    args = [p for p in shlex.split(cmd_file.read_text().splitlines()[0].split(' := ', 1)[1])
            if not p.startswith('-Wp,-MD,')]
    assert args[-3] == '-o' and Path(args[-1]).name == rel.name
    args[-2:] = [str(build / f'{rel.stem}.o'), str(out / 'src' / kernel / rel)]
    run(*args, cwd=kobj)
    print(f'PASS AArch64 GCC {rel.name}', flush=True)

# Check the currently pending patches for files touched by this work.
pending_releases = sorted(re8.glob('*/patches/*.patch')) + sorted(re9.glob('*/patches/*.patch'))
for patch in pending_releases:
    overlap = changed([patch]) & changed(ours)
    print(f'Overlap with {patch.parent.parent.name}/{patch.name}: ' +
          (', '.join(path.name for path in sorted(overlap)) or 'none'))
