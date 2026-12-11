"""Generate unified patches, apply in both orders, and compile isolated files."""
from pathlib import Path
import difflib
import os
import re
import shlex
import shutil
import subprocess

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
build = out / 'build'
android = work / 'android-19'
env = {**os.environ, 'TMPDIR': str(build)}
sensor = Path('android-19/device/msft/talkman/camera/sensors/imx230_long_exposure')
kernel = Path('android-19/kernel/mmo/msm8994')
kernel_file = Path('drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c')
user_files = [sensor / name for name in ('Android.mk', 'imx230_longexp_wrapper.c',
                                          'winmodes.c', 'winmodes_policy.h')]
kernel_files = [kernel / kernel_file]

def diff_file(path):
    before, after = work / path, out / 'src' / path
    fromfile = f'a/{path}' if before.is_file() else '/dev/null'
    baseline = before.read_text().splitlines(keepends=True) if before.is_file() else []
    return ''.join(difflib.unified_diff(baseline, after.read_text().splitlines(keepends=True),
                                         fromfile, f'b/{path}'))

def run(*args, cwd=work, **kwargs):
    subprocess.run(args, cwd=cwd, env=env, check=True, **kwargs)

def apply(patch, root, *options):
    with patch.open('rb') as source:
        run('patch','-p1','--dry-run','--fuzz=0','--batch','--forward', cwd=root, stdin=source)
        if '--verify-only' in options:
            return
        source.seek(0)
        run('patch','-p1','--fuzz=0','--batch','--forward', cwd=root, stdin=source)

def changed(patches):
    return {Path(path) for patch in patches for path in
            re.findall(r'^\+\+\+ b/([^\t\n ]+)', patch.read_text(), re.M)}

def seed(label, paths):
    root = build / label
    root.mkdir(exist_ok=True)
    for path in paths:
        f = root / path
        if (work / path).is_file():
            f.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(work / path, f)
        else:
            f.unlink(missing_ok=True)
    return root

def compile_userspace(root, label):
    clang = android / 'prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang'
    flags = ['--target=armv7a-linux-androideabi29', f'--sysroot={android/"out/soong/ndk/sysroot"}',
             '-Os', '-fPIC', '-fvisibility=hidden','-Wall','-Wextra','-Werror',
             f'-I{work/sensor}', f'-I{android/"system/core/libcutils/include"}']
    for name in ('imx230_longexp_wrapper.c', 'winmodes.c', 'windows_geometry.c'):
        source = root / sensor / name
        if not source.is_file():
            source = work / sensor / name
        run(clang,*flags,'-c',source,'-o',build/f'{label}-{name}.o')
    print(f'PASS ARM32 {label}: wrapper, winmodes, windows_geometry', flush=True)

ours = [out / 'patches/01-winmodes-clark.patch', out / 'patches/02-kernel-winmodes-readback.patch']
for patch, files in zip(ours, (user_files, kernel_files)):
    patch.write_text(''.join(diff_file(path) for path in files))
    apply(patch, work, '--verify-only')
standalone = seed('standalone', changed(ours))
for patch in ours:
    apply(patch, standalone)
for path in changed(ours):
    assert (standalone/path).read_bytes() == (out/'src'/path).read_bytes(), path
compile_userspace(standalone, 'standalone')

re8 = work / 'camera-re8-20261203'
re9 = work / 'camera-re9-20261204'
re10 = work / 'camera-re10-20261204'
stack = [re8/'gainstats/patches/01-wingainstats.patch',
         *sorted((re9/'pdaf2/patches').glob('*.patch')),
         *sorted((re10/'pdafall/patches').glob('*.patch')),
         re9/'temp2/patches/02-temp-kernel-guard.patch']
paths = changed(ours+stack)
before = seed('winmodes-first', paths)
after = seed('winmodes-last', paths)
for root, series in ((before, ours+stack), (after, stack+ours)):
    for patch in series:
        apply(patch,root)
    compile_userspace(root,root.name)
for path in paths:
    assert (before/path).read_bytes() == (after/path).read_bytes(), path
print('PASS identical files after winmodes first and last', flush=True)

kobj = android/'out/target/product/talkman/obj/KERNEL_OBJ'
cmd_file = kobj / kernel_file.parent / '.msm_sensor.o.cmd'
args = [arg for arg in shlex.split(cmd_file.read_text().splitlines()[0].split(' := ',1)[1])
        if not arg.startswith('-Wp,-MD,')]
assert args[-3] == '-o' and Path(args[-1]).name == kernel_file.name
for root in (standalone, after):
    args[-2:] = [str(build/f'{root.name}-msm_sensor.o'),str(root/kernel/kernel_file)]
    run(*args,cwd=kobj)
    print(f'PASS AArch64 GCC {root.name}: msm_sensor.c', flush=True)

for patch in sorted(re8.glob('*/patches/*.patch')) + sorted(re9.glob('*/patches/*.patch')) + sorted((re10/'pdafall').glob('patches/*.patch')):
    overlap = changed([patch]) & changed(ours)
    print(f'{patch.relative_to(work)}: '+(', '.join(path.name for path in sorted(overlap)) or '-'))
