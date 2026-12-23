#!/usr/bin/env python3
"""phone/w13b-sesja.sh (and the fixed w13-sesja.sh) against a mock adb, no device:
completeness check per scene, repeat, resume, flash forced off and restored,
S11 without talkman-icarosd, double Ctrl-C during the restore."""
import os, signal, struct, subprocess, sys, tempfile, time
from pathlib import Path
w = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(w / 'tests/analiza'))
import tkdg
phone = w.parents[2] / 'phone'

ADB = r'''#!/usr/bin/env bash
[ "$1" = connect ] && { echo connected; exit 0; }
[ "$1" = -s ] || exit 9
[ "$2" = TEST0000 ] || [ "$2" = 10.0.0.2:5555 ] || exit 9
shift 2
R=$MOCK_ROOT
case "$1" in
get-state) echo device;;
wait-for-device) :;;
tcpip|usb) echo "$1" >> $R/calls;;
logcat) for i in $(seq 40); do echo "12-22 10:00:00.000  1  1 I X: mock ${MOCK_LOG:-}"; done; exec sleep 30;;
pull) cp -r "$R$2" "$3";;
shell)
  c=$3; echo "$c" >> $R/calls
  case "$c" in 'while :;'*) exec sleep 30;; esac
  c=${c//\/data\//$R\/data\/}; c=${c//\/sdcard\//$R\/sdcard\/}; c=${c//\/sys\/class/$R\/sys\/class}
  PATH=$R/bin:$PATH bash -c "$c" </dev/null;;
esac
'''
STUBS = {
    'getprop': 'cat "$MOCK_ROOT/props/$1" 2>/dev/null; echo',
    'setprop': 'printf %s "$2" > "$MOCK_ROOT/props/$1"',
    'id': 'echo 0', 'start': ':', 'logcat': ':', 'input': ':', 'wm': ':', 'chown': ':', 'restorecon': ':',
    'dmesg': ':', 'sleep': ':', 'ip': 'echo "3: wlan0    inet 10.0.0.2/24"',
    'df': 'echo "h"; echo "fs 9000000 1 8000000 1% /data"',
    'stop': '/bin/sleep ${STOP_DELAY:-0}',
    'pidof': '[ -n "${NO_ICAROSD:-}" ] || echo 123',
    'dumpsys': 'echo "    versionCode=9669 minSdk=29"',
    'sha256sum': 'echo mock',
    # opening the app produces the photos and diag records a scene would
    'am': 'case "$1" in start) cp $MOCK_ROOT/flash-now $MOCK_ROOT/data/scene-prefs 2>/dev/null; '
          'cat $PREFS_FILE > $MOCK_ROOT/flash-during; '
          'n=$(ls $MOCK_ROOT/sdcard/DCIM/LumiaCamera | wc -l); for i in $(seq ${PHOTOS_PER:-4}); do '
          'echo jpg > $MOCK_ROOT/sdcard/DCIM/LumiaCamera/IMG_$((n+i)).jpg; done; '
          'cp $MOCK_ROOT/records $MOCK_ROOT/data/vendor/camera/diag/hal-0.tkdg;; esac',
}
PREFS = ('<map>\n    <string name="flash_value_0">flash_on</string>\n'
         '    <string name="flash_value_1">flash_auto</string>\n'
         '    <string name="other">flash_on</string>\n</map>\n')


def record(kind, data, frame=0):
    return tkdg.RECORD.pack(tkdg.MAGIC, kind, 1, len(data), frame, 1000) + data


def complete(photos=4, flash=0):
    out = tkdg.FILE.pack(b'TKDG', 1, tkdg.FILE.size, 1, 0, 0, 0)
    hal = [0] * 97
    values = [0, 0, 0, 0, 0] + [0.0] * 14 + [0] * 4 + [0, 0, 0, 0, 0, flash, 0, 0] + [0] * 66
    out += record(tkdg.HAL_RESULT, tkdg.HAL.pack(*values)) * 30
    out += record(tkdg.HAL_STAGE, struct.pack('<Ii', 7, 0)) * photos
    out += record(tkdg.ISP_LIST, tkdg.ISP_HEAD.pack(1, 5, 0, 1, 0, 9, 1, 0) + bytes(16))
    out += record(tkdg.ISP_EVENT, tkdg.ISP_EV.pack(3, 1, 0, 1, 5)) * 30
    out += record(tkdg.CPP, tkdg.CPP_HEAD.pack(1, 2, 3, 4, 0, 0, 0, 1, 7, 1) + bytes(4)) * 10
    out += record(tkdg.AF_STATS, tkdg.AF.pack(*([0] * 12))) * 30
    out += record(tkdg.AE_SUBMIT, bytes(tkdg.AE.size)) * 30
    out += record(tkdg.AEC_REQUEST, tkdg.AEC_HEAD.pack(0, 0, 0, 0) + bytes(16))
    out += record(tkdg.AEC_REPLY, tkdg.AEC_HEAD.pack(0, 0, 0, 0) + bytes(280)) * 30
    out += record(tkdg.GYRO, tkdg.GYRO_REC.pack(1, 2, 0.0, 0.0, 0.0, 0)) * 100
    out += record(tkdg.SENSOR_ACK, bytes(tkdg.ACK.size))
    out += record(tkdg.AE_FULL, tkdg.AE_FULL_HEAD.pack(0, 1, 1, 1, 1, 0) + bytes(32))
    return out


def setup(records):
    r = Path(tempfile.mkdtemp())
    for d in ('bin', 'props', 'data/vendor/camera', 'data/local/tmp', 'sdcard/DCIM/LumiaCamera', 'host',
              'sys/class/leds/flash-torch', 'data/data/org.lineageos.lumiacamera/shared_prefs'):
        (r / d).mkdir(parents=True)
    (r / 'sys/class/leds/flash-torch/brightness').write_text('0\n')
    prefs = r / 'data/data/org.lineageos.lumiacamera/shared_prefs/org.lineageos.lumiacamera_preferences.xml'
    prefs.write_text(PREFS)
    (r / 'records').write_bytes(records)
    (r / 'props/persist.camera.talkman.afdiag').write_text('7')
    for name, body in STUBS.items():
        (r / 'bin' / name).write_text('#!/bin/bash\n' + body + '\n')
    (r / 'host/adb').write_text(ADB)
    for f in [*(r / 'bin').iterdir(), r / 'host/adb']:
        f.chmod(0o755)
    env = dict(os.environ, PATH=f'{r}/host:' + os.environ['PATH'], MOCK_ROOT=str(r), W13_OUT=str(r / 'out'),
               LUMIA='TEST0000', PREFS_FILE=str(prefs), ANDROID_SERIAL='TEST0000',
               ADB_SERVER_SOCKET='tcp:127.0.0.1:1')
    return r, env, prefs


def run(r, env, answers, args=(), script='w13b-sesja.sh'):
    return subprocess.run(['bash', phone / script, *args], input=answers, env=env, capture_output=True,
                          text=True, timeout=120)


def prop(r, name):
    f = r / 'props' / name
    return f.read_text() if f.exists() else ''


# complete scene: OK marker, flash off during the scene, everything restored
r, env, prefs = setup(complete())
p = run(r, env, '\n\n', ['S1'])
assert p.returncode == 0, (p.stdout, p.stderr)
d = r / 'out/S1-dobre-swiatlo'
assert (d / 'OK').exists() and 'KOMPLET' in p.stdout, p.stdout
during = (r / 'flash-during').read_text()
assert '"flash_value_0">flash_off' in during and '"flash_value_1">flash_off' in during, during
assert '"other">flash_on' in during and prefs.read_text() == PREFS, prefs.read_text()
assert prop(r, 'persist.camera.talkman.afdiag') == '7' and prop(r, 'persist.vendor.camera.talkman.re16.diagpack') == ''
assert len(list(d.glob('*.jpg'))) == 4 and not list((r / 'data/vendor/camera/diag').glob('*.tkdg'))
assert not (r / 'out/nieprzywrocone').exists() and (d / 'system.txt').exists()
# both analysis tools accept what the session stored
for tool, extra in (('analiza.py', ['-o', r / 'analiza.txt']), ('werdykty.py', ['--bez-unicorn'])):
    a = subprocess.run([sys.executable, '-B', w / 'tests/analiza' / tool, r / 'out', *extra],
                       capture_output=True, text=True, timeout=60)
    assert a.returncode == 0, (tool, a.stderr)
# resume: a finished scene is skipped, naming it repeats it and keeps the old data
p = run(r, env, 'q\n')
assert p.returncode == 0 and 'S1-dobre-swiatlo: już zrobiona' in p.stdout and '=== S2-ruch-reki' in p.stdout, p.stdout
p = run(r, env, '\n\n', ['S1'])
assert (r / 'out/S1-dobre-swiatlo.poprzednia-1/OK').exists() and (d / 'OK').exists(), p.stdout

# incomplete scene: no marker, the missing items are listed, repeat offered
r, env, prefs = setup(complete(photos=1))
env['PHOTOS_PER'] = '1'
p = run(r, env, '\n\n\n\n\nn\n', ['S1'])
assert p.stdout.count('NIEKOMPLETNE') == 2 and 'BRAK: zdjęcia: jest 1' in p.stdout, p.stdout
assert not (r / 'out/S1-dobre-swiatlo/OK').exists() and (r / 'out/S1-dobre-swiatlo.poprzednia-1').exists()

# a flash that fired outside the lamp scene is an error
r, env, prefs = setup(complete(flash=3))
p = run(r, env, '\n\nn\n', ['S1'])
assert 'LAMPA BŁYSNĘŁA' in p.stdout and not (r / 'out/S1-dobre-swiatlo/OK').exists(), p.stdout

# S11 without talkman-icarosd is an error; with it, RE16_CAF_WAIT must be in the log
r, env, prefs = setup(complete())
p = run(r, dict(env, NO_ICAROSD='1'), '\n', ['S11'])
assert 'talkman-icarosd nie działa' in p.stdout and not (r / 'out/S11-spust-caf-nowy/OK').exists(), p.stdout
p = run(r, env, '\n\nn\n', ['S11'])
assert 'RE16_CAF_WAIT' in p.stdout and not (r / 'out/S11-spust-caf-nowy/OK').exists(), p.stdout
p = run(r, dict(env, MOCK_LOG='RE16_CAF_WAIT'), '\n\n', ['S11'])
assert (r / 'out/S11-spust-caf-nowy/OK').exists(), p.stdout

# torch on: the scene is refused and the settings still come back
r, env, prefs = setup(complete())
(r / 'sys/class/leds/flash-torch/brightness').write_text('100\n')
p = run(r, env, '\n', ['S1'])
assert p.returncode != 0 and 'latarka' in p.stderr and prefs.read_text() == PREFS, (p.stdout, p.stderr)

# Ctrl-C twice: the second one arrives during the restore and must not cut it short
for script, extra in (('w13b-sesja.sh', 'S1'), ('w13-sesja.sh', 'S1')):
    r, env, prefs = setup(complete())
    env['STOP_DELAY'] = '0.3'
    proc = subprocess.Popen(['bash', phone / script, extra], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True, env=env, start_new_session=True)
    proc.stdin.write('\n')
    proc.stdin.flush()
    for _ in range(300):
        if (r / 'flash-during').exists():
            break
        time.sleep(0.1)
    assert (r / 'flash-during').exists(), 'scene never started'
    time.sleep(0.5)
    os.killpg(proc.pid, signal.SIGINT)
    time.sleep(0.8)
    os.killpg(proc.pid, signal.SIGINT)
    proc.communicate(timeout=60)
    assert prefs.read_text() == PREFS, (script, prefs.read_text())
    assert prop(r, 'persist.camera.talkman.afdiag') == '7', script
    assert prop(r, 'persist.vendor.camera.talkman.re16.diagpack') == '', script

# Wi-Fi: switches adbd to TCP and back to USB
r, env, prefs = setup(complete())
p = run(r, env, '\n\n', ['--wifi', 'S1'])
assert (r / 'out/S1-dobre-swiatlo/OK').exists(), (p.stdout, p.stderr)
calls = (r / 'calls').read_text().split('\n')
assert 'tcpip' in calls and 'usb' in calls[calls.index('tcpip'):], 'no return to USB'
print('PASS sesja: complete, repeat, resume, flash off/restore, S11, double Ctrl-C (w13b+w13), Wi-Fi')
