"""Re-use v19 offline per-source compiler commands. Never invoke Ninja."""
import os
from pathlib import Path
import shlex
import shutil
import subprocess

from replay import OUT, WORK

TREE = WORK / 'android-19'
BUILD = OUT / 'build'
HAL = 'device/msft/talkman/camera/QCamera2/HAL3'
EIS = 'device/msft/talkman/camera/eis'
AF = 'device/msft/talkman/camera/windows_af'
rules = {
    f'camera.msm8992_32 <= {HAL}/{name}.cpp': (f'{HAL}/{name}.cpp', False)
    for name in ('QCamera3HWI', 'QCamera3Stream', 'QCamera3Channel')
}
rules[f'talkman-stock-afd <= {AF}/af_posture_sensor.cpp'] = (
    f'{EIS}/talkman_wineis_observer.cpp', True)
commands = {}
with (TREE / 'out/build-lineage_talkman.ninja').open() as handle:
    for line in handle:
        prefix = 'description = target thumb C++: '
        stripped = line.strip()
        if stripped.startswith(prefix) and (key := stripped[len(prefix):]) in rules:
            commands[key] = next(line.strip().removeprefix('command = ') for line in handle
                                 if line.lstrip().startswith('command = '))
            if commands.keys() == rules.keys():
                break

assert commands.keys() == rules.keys(), rules.keys() - commands.keys()
include = BUILD / 'include'
include.mkdir(exist_ok=True)
shutil.copyfile(TREE / HAL / 'QCamera3Channel.h', include / 'QCamera3Channel.h')
env = {**os.environ, 'TMPDIR': str(BUILD)}
for key, (source, helper) in rules.items():
    shell = shlex.split(commands[key])
    assert len(shell) == 3 and shell[:2] == ['/bin/bash', '-c']
    cmd = shlex.split(shell[2])
    if cmd[0] == 'PWD=/proc/self/cwd':
        cmd.pop(0)
    assert cmd[0].endswith('/clang++') and '-c' in cmd
    output = Path(source).stem
    cmd[1:1] = ['-iquote', str(OUT / 'src/android-19' / Path(source).parent),
                '-iquote', str(include), '-iquote', str(Path(source).parent)]
    if helper:
        cmd[1:1] = ['-fPIC', '-ffp-contract=off', '-fvisibility=hidden']
    cmd[-1] = str(OUT / 'src/android-19' / source)
    cmd[cmd.index('-o') + 1] = str(BUILD / f'{output}.o')
    cmd[cmd.index('-MF') + 1] = str(BUILD / f'{output}.d')
    if subprocess.run(cmd, cwd=TREE, env=env).returncode:
        raise SystemExit(f"ARM32 compilation failed for {source}")
    print(f'PASS {output}.o ARM32', flush=True)
