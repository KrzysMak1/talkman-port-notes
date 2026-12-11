#!/usr/bin/env python3
"""One explicit diagnostic app request; collect only its newly created media."""
import hashlib, json, pathlib, shlex, subprocess, sys, time
from PIL import Image, ImageStat, ExifTags

tag = sys.argv[1]
request = json.loads(sys.argv[2])
if 'picture_size' in request:
    raise ValueError('Use explicit picture_width and picture_height; picture_size is not an app parameter')
assert tag.replace('-', '').replace('_', '').isalnum()
out = pathlib.Path(__file__).resolve().parent / 'tests' / tag
out.mkdir(parents=True, exist_ok=True)
adb = ['adb', '-s', '<SERIAL>']
phone_dir = '/sdcard/Android/data/org.lineageos.talkmancameraprobe/files'
def a(*args):
    r = subprocess.run(adb + list(args), capture_output=True, timeout=35)
    if r.returncode:
        raise RuntimeError((r.stdout + r.stderr).decode(errors='replace'))
    return r.stdout
def files():
    return set(a('shell', f'find {phone_dir} -type f 2>/dev/null; true').decode().splitlines())
def save_report():
    (out / 'result.json').write_text(json.dumps(report, indent=2))

report = {'request': request, 'new_media': [], 'boot_id_before': a('shell', 'cat /proc/sys/kernel/random/boot_id').decode().strip()}
a('shell', 'am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; input keyevent WAKEUP')
# Doze wakeup is asynchronous; dismissing in the same shell transaction can
# leave the next activity behind keyguard with no surface or camera session.
time.sleep(1)
a('shell', 'wm dismiss-keyguard')
for attempt in range(10):
    state = a('shell', 'dumpsys window policy; dumpsys power').decode()
    awake = 'mWakefulness=Awake' in state
    unlocked = 'isKeyguardShowing=false' in state or 'showing=false' in state
    if awake and unlocked:
        break
    a('shell', 'input keyevent WAKEUP; wm dismiss-keyguard')
    time.sleep(1)
else:
    (out / 'wake-state.txt').write_text(state)
    raise RuntimeError('Phone did not reach an awake, unlocked state; no capture attempted')
time.sleep(2)
before = files()
f = (out / 'live-logcat.txt').open('wb')
proc = subprocess.Popen(adb + ['logcat', '-b', 'all', '-v', 'threadtime', '-T', '1'], stdout=f, stderr=subprocess.STDOUT)
try:
    args = ['am', 'start', '-n', 'org.lineageos.talkmancameraprobe/.ProbeActivity']
    for key, value in request.items():
        assert key.replace('_', '').isalnum()
        if isinstance(value, bool): kind, value = '--ez', str(value).lower()
        elif isinstance(value, int): kind, value = '--ei', str(value)
        else: kind, value = '--es', str(value)
        args.extend([kind, key, value])
    start = time.monotonic()
    (out / 'launch.txt').write_bytes(a('shell', shlex.join(args)))
    success = False
    for _ in range(65):
        time.sleep(.5)
        text = (out / 'live-logcat.txt').read_text(errors='replace')
        success = 'JPEG_SAVED ' in text or 'VIDEO_SAVED ' in text or 'RAW_SAVED ' in text
        if success or any(v in text for v in ['CAPTURE_TIMEOUT ', 'JPEG_TIMEOUT ', 'OPEN/PREVIEW failed', 'RECORD_START failed', 'VIDEO_INCOMPLETE ', 'CAMERA_ERROR code=100', 'JPEG_SAVE failed']):
            break
    # Allow final fsync and preview restore before collecting.
    time.sleep(2)
    report.update({'elapsed_seconds': round(time.monotonic() - start, 3), 'app_reported_saved': success})
    (out / 'camera-after.txt').write_bytes(a('shell', 'dumpsys media.camera'))
    (out / 'health-after.txt').write_bytes(a('shell', 'cat /proc/uptime; getprop init.svc.qcamerasvr; getprop init.svc.cameraserver; cat /sys/class/power_supply/battery/temp'))
    report['boot_id_after'] = a('shell', 'cat /proc/sys/kernel/random/boot_id').decode().strip()
    for remote in sorted(files() - before):
        local = out / pathlib.Path(remote).name
        a('pull', remote, str(local))
        raw = local.read_bytes()
        info = {'phone': remote, 'local': str(local), 'bytes': len(raw), 'sha256': hashlib.sha256(raw).hexdigest()}
        if local.suffix.lower() == '.jpg':
            try:
                im = Image.open(local); im.load()
                exif = dict(im.getexif())
                try: exif.update(im.getexif().get_ifd(34665))
                except (KeyError, AttributeError): pass
                info.update({'decode': 'PASS', 'dimensions': list(im.size), 'ends_at_eoi': raw.endswith(b'\xff\xd9'),
                             'rgb_mean': ImageStat.Stat(im.convert('RGB')).mean, 'rgb_stddev': ImageStat.Stat(im.convert('RGB')).stddev,
                             'exif': {ExifTags.TAGS.get(k, str(k)): str(v) for k, v in exif.items() if k in [33434, 33437, 34855, 37377, 37378, 37380, 37385, 37386, 41986, 41987, 41988]}})
            except Exception as e: info['decode_error'] = str(e)
        elif local.suffix.lower() == '.mp4':
            probe = subprocess.run(['ffprobe', '-v', 'error', '-show_format', '-show_streams', '-count_frames', '-of', 'json', str(local)], capture_output=True, timeout=60)
            (out / (local.name + '.ffprobe.json')).write_bytes(probe.stdout)
            info['ffprobe_rc'] = probe.returncode
            decode = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(local), '-f', 'null', '-'], capture_output=True, timeout=90)
            (out / (local.name + '.decode.txt')).write_bytes(decode.stderr)
            info['full_decode_rc'] = decode.returncode
        report['new_media'].append(info)
        save_report()
    (out / 'screen-after.png').write_bytes(a('exec-out', 'screencap', '-p'))
finally:
    proc.terminate(); proc.wait(); f.close()
    save_report()
print(json.dumps(report, indent=2))
# A zero process status must represent saved, decodable media, not just a
# successfully completed collection after the camera rejected the request.
media = [item for item in report['new_media'] if pathlib.Path(item['local']).suffix.lower() in ('.jpg', '.mp4', '.raw')]
valid = report.get('app_reported_saved') and media and report['boot_id_before'] == report.get('boot_id_after')
for item in media:
    suffix = pathlib.Path(item['local']).suffix.lower()
    if suffix == '.jpg':
        valid = valid and item.get('decode') == 'PASS' and item.get('ends_at_eoi')
        if 'picture_width' in request:
            valid = valid and item.get('dimensions') == [request['picture_width'], request['picture_height']]
    elif suffix == '.mp4':
        valid = valid and item.get('ffprobe_rc') == 0 and item.get('full_decode_rc') == 0
sys.exit(0 if valid else 1)
