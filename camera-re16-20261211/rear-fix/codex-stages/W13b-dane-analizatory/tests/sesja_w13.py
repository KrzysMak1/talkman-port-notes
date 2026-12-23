#!/usr/bin/env python3
"""phone/w13-sesja.sh against a mock adb (no device): properties restored (also on
quit/SIGINT), diag pulled then cleared only when complete, new photos pulled."""
import os, subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
script = w.parents[2] / 'phone/w13-sesja.sh'

ADB = r'''#!/usr/bin/env bash
shift 2  # -s SERIAL
R=$MOCK_ROOT
case "$1" in
get-state) echo device;;
logcat) echo "12-22 10:00:00.000  1  1 I X: mock RE16_CAF_WAIT"; exec sleep 30;;
pull)
  echo "pull $2" >> $R/calls
  [ -n "${PARTIAL:-}" ] && case "$2" in */diag/.) echo x > "$3/hal-0.tkdg"; exit 0;; esac
  cp -r "$R$2" "$3";;
shell)
  c=$3; echo "$c" >> $R/calls
  c=${c//\/data\//$R\/data\/}; c=${c//\/sdcard\//$R\/sdcard\/}; c=${c//\/vendor\/lib/$R\/vendor\/lib}; c=${c//\/vendor\/bin/$R\/vendor\/bin}
  PATH=$R/bin:$PATH bash -c "$c" </dev/null;;
esac
'''
STUBS = {
    'getprop': 'if [ $# = 0 ]; then for f in $MOCK_ROOT/props/*; do echo "[$(basename $f)]: [$(cat $f)]"; done; else cat "$MOCK_ROOT/props/$1" 2>/dev/null; echo; fi',
    'setprop': 'printf %s "$2" > "$MOCK_ROOT/props/$1"',
    'id': 'echo 0', 'pidof': 'echo 1',  # W13b: S11 requires talkman-icarosd
     'stop': ':', 'start': ':', 'logcat': ':', 'input': ':', 'wm': ':', 'chown': ':', 'restorecon': ':',
    'dmesg': ':', 'sleep': ':',
    'dumpsys': 'echo "    versionCode=9669 minSdk=29"',
    # launching the app produces one photo and one diag record file, as a scene would
    'am': 'case "$1" in start) n=$(ls $MOCK_ROOT/sdcard/DCIM/LumiaCamera | wc -l); echo jpg > $MOCK_ROOT/sdcard/DCIM/LumiaCamera/IMG_$n.jpg; printf 0123456789 > $MOCK_ROOT/data/vendor/camera/diag/hal-0.tkdg;; esac',
}

def run(answers, args=(), partial=False):
    td = tempfile.mkdtemp()
    r = Path(td)
    for d in ('bin', 'props', 'data/vendor/camera', 'sdcard/DCIM/LumiaCamera', 'host'):
        (r / d).mkdir(parents=True)
    (r / 'sdcard/DCIM/LumiaCamera/old.jpg').write_text('old')
    (r / 'props/persist.camera.talkman.afdiag').write_text('7')
    (r / 'props/persist.vendor.camera.talkman.re16.cafwait').write_text('0')
    for name, body in STUBS.items():
        (r / 'bin' / name).write_text('#!/bin/bash\n' + body + '\n')
    (r / 'host/adb').write_text(ADB)
    for f in [*(r / 'bin').iterdir(), r / 'host/adb']:
        f.chmod(0o755)
    env = dict(os.environ, PATH=f'{r}/host:' + os.environ['PATH'], MOCK_ROOT=str(r), W13_OUT=str(r / 'out'))
    if partial:
        env['PARTIAL'] = '1'
    p = subprocess.run(['bash', script, *args], input=answers, env=env, capture_output=True, text=True, timeout=60)
    return r, p

def prop(r, name):
    f = r / 'props' / name
    return f.read_text() if f.exists() else ''

r, p = run('\n\n', ['S1'])
assert p.returncode == 0, (p.returncode, p.stdout, p.stderr)
d = r / 'out/S1-dobre-swiatlo'
assert (d / 'diag/hal-0.tkdg').read_text() == '0123456789'
assert (d / 'IMG_1.jpg').exists() and not (d / 'old.jpg').exists()
assert not list((r / 'data/vendor/camera/diag').iterdir()), 'diag cleared after verified pull'
assert prop(r, 'persist.camera.talkman.afdiag') == '7' and prop(r, 'persist.vendor.camera.talkman.re16.diagpack') == ''
assert prop(r, 'persist.vendor.camera.talkman.re16.cafwait') == '0'
calls = (r / 'calls').read_text()
assert 'setprop persist.vendor.camera.talkman.re16.diagpack 1' in calls and 'setprop persist.camera.talkman.arcdump 1' in calls
assert 'S2-' not in p.stdout

r, p = run('\n\n', ['S11'])
assert p.returncode == 0 and 'setprop persist.vendor.camera.talkman.re16.cafwait 1;' in (r / 'calls').read_text(), p.stdout
assert prop(r, 'persist.vendor.camera.talkman.re16.cafwait') == '0'

r, p = run('\n\n', ['S1'], partial=True)
assert 'pobrane częściowo' in p.stdout and (r / 'data/vendor/camera/diag/hal-0.tkdg').exists(), p.stdout

r, p = run('q\n')
assert p.returncode == 0 and 'Przywracam' in p.stdout and not list((r / 'out').glob('S*')), (p.stdout, p.stderr)

r, p = run('s\n' * 11 + 'n\n')
assert p.returncode == 0 and 'Scena z lampą pominięta' in p.stdout and not list((r / 'out').glob('S*')), p.stdout
print('PASS sesja: restore, verified collect, partial pull kept, scene selection')
