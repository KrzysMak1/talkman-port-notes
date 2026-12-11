#!/usr/bin/env python3
"""android_ab_series: repeat the Windows reference series on Android (Aparat Lumia) for A/B pairs.

Runs on the computer, drives the phone over adb (serial <SERIAL> only). For every test it sets the
app preferences (ISO, exposure compensation, white balance, photo mode), restarts the app, waits,
presses the real camera key (gpio-keys 528 half / 766 full press, like camkey.sh) and pulls the new
photo(s) into SESSION/raw and SESSION/by-test with the SAME test names as the Windows session, so
wincam_collect.py --pairs matches them.

Safety (project rules): photos go only to DCIM/LumiaCameraTest (save-location preference); the
original shared_prefs file is backed up first and restored at the end; the test folder and its
MediaStore rows are removed afterwards; DCIM/LumiaCamera is never touched.

  android_ab_series.py SESSION --series S1    # A,B,C-F,G,H of the S1 chart series
  android_ab_series.py SESSION --series zoom  # 1.0/1.4/2.0/4.0x zoom (R17)
  android_ab_series.py SESSION --series motion  # M0..M10 with the 'Cel ruchu Lumia' app on the 2nd phone (R16)
  android_ab_series.py SESSION --series final   # photo shots of windows-sesja-koncowa-20261123.md (B, C, D, E, F, I, K)
                                                # films (J, V) and sound checks (S) are recorded by hand
  android_ab_series.py SESSION --dry-run      # print the plan only
"""
import argparse, json, os, subprocess, sys, time, xml.etree.ElementTree as ET
from pathlib import Path

SERIAL = '<SERIAL>'
PKG = 'org.lineageos.lumiacamera'
PREFS = '/data/data/%s/shared_prefs/%s_preferences.xml' % (PKG, PKG)
TEST_DIR = 'LumiaCameraTest'
PHONE_DIR = '/sdcard/DCIM/' + TEST_DIR

# (test name, preferences) — names identical to the Windows by-test names
S1 = ([('R01_S1_auto16mp_try%d' % i, {'lumia_0_aspect': '16:9', 'lumia_0_resolution': 'full', 'lumia_0_format': 'jpeg'})
       for i in (1, 2, 3)]
      + [('R19_S1_auto8mp-dng_try%d' % i, {'lumia_0_aspect': '16:9', 'lumia_0_resolution': '8', 'lumia_0_format': 'jpeg-dng'})
         for i in (1, 2, 3)]
      + [('R08_S1_iso%d_try%d' % (iso, i), {'preference_iso': str(iso)}) for iso in (100, 400, 1600, 3200) for i in (1, 2)]
      + [('R09_S1_ev%+d_try1' % ev, {'preference_exposure': str(ev * 6)}) for ev in (-2, -1, 0, 1, 2)]
      + [('R10_S1_wb-%s_try%d' % (n, i), {'preference_white_balance': v})
         for n, v in (('auto', 'auto'), ('daylight', 'daylight'), ('cloudy', 'cloudy-daylight'),
                      ('fluorescent', 'fluorescent'), ('incandescent', 'incandescent')) for i in (1, 2)])
ZOOM = [('R17_S5_zoom%.2fx_try1' % z, {'zoom': z}) for z in (1.0, 1.4, 2.0, 4.0)]
MOTION = [('R16_S7_motion2-m%d_try%d' % (m, i), {'living': True, 'note': 'set the 2nd phone to M%d' % m})
          for m in range(11) for i in (1, 2)]

# Final Windows session (windows-sesja-koncowa-20261123.md): same names; 'note' pauses for the scene / manual step.
F0 = 'flash_value_0'
RICH = 'lumia_0_rich_capture'
FINAL = ([('R08_S1_iso800_try%d' % i, {'preference_iso': '800'}) for i in (1, 2)]
         + [('R08_S1_front-iso%d_try1' % iso, {'preference_iso': str(iso), 'note': 'switch to the FRONT camera in the app'})
            for iso in (100, 400, 800)]
         + [('R01_S1_front-auto_try%d' % i, {'note': 'FRONT camera, Auto'}) for i in (1, 2, 3)]
         + [('R14_S9_auto-hdr-zoom%.2fx_try%d' % (z, i), {RICH: 'auto', 'zoom': z, 'note': 'scene S9 (window + dark interior), REAR camera'})
            for z in (1.0, 1.5, 1.75, 2.0) for i in (1, 2)]
         + [('R14_S5_auto-hdr-zoom%.2fx_try%d' % (z, i), {RICH: 'auto', 'zoom': z, 'note': 'scene S5 (flat desk)'})
            for z in (1.0, 2.0) for i in (1, 2)]
         + [('R14_S8_dark-noflash_try%d' % i, {RICH: 'auto', F0: 'flash_off', 'note': 'scene S8 (dark room)'}) for i in (1, 2)]
         + [('R14_S9_hdr-on_try%d' % i, {RICH: 'on', 'note': 'scene S9'}) for i in (1, 2)]
         + [('R04_S5_touch-%s_try%d' % (t, i), {'note': 'TAP the %s object on the screen' % t}) for t in ('bright', 'dark') for i in (1, 2)]
         + [('R03_S8_af-assist-%s_try%d' % (n, i), {'lumia_0_focus_light': v, F0: f, 'note': 'scene S8, record the LED with the 2nd phone'})
            for n, v, f in (('auto', 'auto', 'flash_off'), ('off', 'off', 'flash_off'), ('flash', 'flash', 'flash_auto')) for i in (1, 2)]
         + [('R03_S1_macro-10cm_try%d' % i, {'note': 'chart at 10 cm, TAP it'}) for i in (1, 2)]
         + [('R15_S8_flash-on-1m_try%d' % i, {F0: 'flash_on', 'note': 'scene S8, object at 1 m'}) for i in (1, 2)]
         + [('R15_S8_flash-on-30cm_try%d' % i, {F0: 'flash_on', 'note': 'object at 30 cm'}) for i in (1, 2)]
         + [('R15_S8_flash-auto_try%d' % i, {F0: 'flash_auto', 'note': 'scene S8'}) for i in (1, 2)]
         + [('R15_S8_dynamic-flash_try%d' % i, {F0: 'flash_on', 'lumia_0_dynamic_flash': 'on', 'note': 'scene S8, Dynamic Flash'}) for i in (1, 2)]
         + [('R15_S8_flash-white-card_try%d' % i, {F0: 'flash_on', 'note': 'white card 10 cm in front of the lens'}) for i in (1, 2)]
         + [('R09_S8_flash-ev%+d_try1' % ev, {F0: 'flash_on', 'preference_exposure': str(ev * 6)}) for ev in (-1, 1)]
         + [('R10_S8_flash-wb-%s_try1' % n, {F0: 'flash_on', 'preference_white_balance': n}) for n in ('incandescent', 'fluorescent')]
         + [('R07_S10_%s_try%d' % (n, i), {'note': 'scene S10: %s' % d}) for n, d in (
             ('face-centre-backlit', 'face in the centre, bright window behind'),
             ('face-side-backlit', 'face at the side of the frame, bright background'),
             ('two-faces', 'two faces (person + face on the 2nd phone)')) for i in (1, 2)]
         + [('R05_S1_handheld-1-%ds_try%d' % (d, i), {'preference_iso': '100', 'note': 'Pro: ISO 100, shutter 1/%d s, HANDHELD' % d})
            for d in (8, 4) for i in (1, 2, 3)]
         + [('R05_S1_tripod-1-4s_try1', {'preference_iso': '100', 'note': 'Pro: ISO 100, 1/4 s, on the TRIPOD'})]
         + [('R02_S8_auto-noflash_try%d' % i, {RICH: 'off', F0: 'flash_off', 'note': 'scene S8'}) for i in (1, 2)]
         + [('R02_S8_front-auto-noflash_try%d' % i, {'lumia_1_rich_capture': 'off', 'note': 'scene S8, FRONT camera'}) for i in (1, 2)])


def adb(*a, check=True, timeout=60, capture=True):
    r = subprocess.run(['adb', '-s', SERIAL] + list(a), capture_output=capture, text=True, timeout=timeout)
    if check and r.returncode != 0:
        raise RuntimeError('adb %s: %s' % (' '.join(a), r.stderr.strip()))
    return r.stdout


def sh(cmd, **k):
    return adb('shell', cmd, **k)


# JPEG sizes from the saved talkman picture-size-values, used when the XML has
# no cached capabilities (e.g. a fresh Camera2 install).
TALKMAN_JPEG_SIZES = {
    0: '4992x3744,5344x3008,4160x3120,4320x2432,4160x2340,3840x2160,'
       '3264x2448,3264x1836,2592x1944,2592x1458,1920x1080,1440x1080,1280x960,1280x720,640x480,352x288,320x240',
    1: '2592x1944,2592x1458,1920x1080,1440x1080,1280x960,1280x720,640x480,352x288,320x240',
}
RAW_FORMATS = {
    'jpeg': 'preference_raw_no',
    'jpeg-dng': 'preference_raw_yes',
    'dng': 'preference_raw_only',
}


def picture_size(camera, aspect, resolution, cached_caps, hdr=False):
    if aspect not in ('4:3', '16:9'):
        raise ValueError(f'Unsupported aspect ratio: {aspect}')
    ratio = 16 / 9 if aspect == '16:9' else 4 / 3
    cap = float('inf') if resolution == 'full' else int(resolution) * 1_100_000
    if hdr:
        cap = min(cap, 18_000_000)  # MyApplicationInterface.getCameraResolutionPref
    try:
        sizes = json.loads(cached_caps).get('picture-size-values')
    except (ValueError, AttributeError):
        sizes = None
    if not isinstance(sizes, str) or not sizes:
        sizes = TALKMAN_JPEG_SIZES[camera]
    best = None
    for size in sizes.split(','):
        try:
            w, h = map(int, size.split('x'))
        except ValueError:
            continue
        if w > 0 and h > 0 and w * h <= cap and abs(w / h - ratio) < 0.03:
            if best is None or w * h > best[0] * best[1]:
                best = (w, h)
    if best is None:
        raise ValueError(f'No camera {camera} JPEG size for {aspect} / {resolution}')
    return f'{best[0]} {best[1]}'


def lumia_catalog(values, saved=None):
    """Mirror WinSettingsActivity, CameraPageOverlay and LumiaControls."""
    saved = {} if saved is None else saved
    v = dict(values)
    if 'preference_iso' in v:
        iso = v['preference_iso']
        v.setdefault('lumia_0_iso', iso if iso == 'auto' or iso.startswith('ISO') else 'ISO' + iso)
    if 'preference_white_balance' in v:
        v.setdefault('lumia_0_wb', v['preference_white_balance'])
    if 'preference_exposure' in v:
        v.setdefault('lumia_0_ev', v['preference_exposure'])
    hdr_cameras = set()
    for camera in TALKMAN_JPEG_SIZES:
        prefix = f'lumia_{camera}_'
        flash = f'flash_value_{camera}'
        if prefix + 'flash' in v or flash in v:
            v[flash] = v[prefix + 'flash'] = v.get(prefix + 'flash', v.get(flash))
        # hdr is an alias for the Windows dashboard control, not a native key.
        hdr = v.pop(prefix + 'hdr', None)
        if prefix + 'rich_capture' in v or hdr is not None:
            rich = v.setdefault(prefix + 'rich_capture', hdr)
            if rich not in ('off', 'auto', 'on'):
                raise ValueError(f'Unsupported Rich Capture mode: {rich}')
            v['preference_photo_mode'] = ('preference_photo_mode_hdr' if rich == 'on'
                                          else 'preference_photo_mode_std')
            v['lumia_rich_capture'] = rich != 'off'
            if rich == 'on':
                hdr_cameras.add(camera)
            if rich != 'off':
                v['lumia_windows_arc'] = True
                v['preference_camera_api'] = 'preference_camera_api_camera2'
        if prefix + 'dynamic_flash' in v:
            v['lumia_dynamic_flash'] = v[prefix + 'dynamic_flash'] != 'off'

    for camera in TALKMAN_JPEG_SIZES:
        prefix = f'lumia_{camera}_'
        aspect_key = prefix + 'aspect'
        resolution_key = prefix + 'resolution'
        format_key = prefix + 'format'
        if format_key in v:
            fmt = v[format_key]
            v['preference_raw'] = RAW_FORMATS[fmt]
            arc = v.get('lumia_windows_arc', saved.get('lumia_windows_arc', 'true'))
            v['preference_camera_api'] = ('preference_camera_api_old' if fmt == 'jpeg' and arc in (False, 'false')
                                          else 'preference_camera_api_camera2')
        if camera in hdr_cameras or any(key in v for key in (aspect_key, resolution_key, format_key)):
            native_key = f'camera_resolution_{camera}'
            aspect = saved.get(aspect_key)
            if aspect is None:
                old_size = saved.get(native_key, '').split()
                aspect = ('16:9' if len(old_size) == 2 and all(n.isdigit() and int(n) > 0 for n in old_size)
                          and abs(int(old_size[0]) / int(old_size[1]) - 16 / 9) < 0.03 else '4:3')
            aspect = v.setdefault(aspect_key, aspect)
            resolution = v.get(resolution_key, saved.get(resolution_key, 'full'))
            if native_key not in v:
                hdr = v.get('preference_photo_mode', saved.get('preference_photo_mode')) == 'preference_photo_mode_hdr'
                v[native_key] = picture_size(camera, aspect, resolution, saved.get(f'lumia_caps_{camera}', '{}'), hdr)
    return v


def set_prefs(xml_text, values):
    root = ET.fromstring(xml_text)
    elements = {e.get('name'): e for e in root}
    saved = {key: (e.text or '') if e.tag == 'string' else e.get('value')
             for key, e in elements.items()}
    for key, value in lumia_catalog(values, saved).items():
        if key in ('zoom', 'living', 'note'):
            continue
        el = elements.get(key)
        if isinstance(value, bool):
            tag, value = 'boolean', str(value).lower()
        else:
            tag = el.tag if el is not None else 'string'
        if el is None or el.tag != tag:
            if el is not None:
                root.remove(el)
            el = ET.SubElement(root, tag, {'name': key})
        if tag == 'string':
            el.text = value
        else:
            el.set('value', value)
    return "<?xml version='1.0' encoding='utf-8' standalone='yes' ?>\n" + ET.tostring(root, encoding='unicode')


def press_shutter(hold=0.4):
    sh('sendevent /dev/input/event2 1 528 1; sendevent /dev/input/event2 0 0 0; sleep 0.05; '
       'sendevent /dev/input/event2 1 766 1; sendevent /dev/input/event2 0 0 0; sleep %.2f; '
       'sendevent /dev/input/event2 1 766 0; sendevent /dev/input/event2 0 0 0; '
       'sendevent /dev/input/event2 1 528 0; sendevent /dev/input/event2 0 0 0' % hold)


def list_test_files():
    out = sh('ls %s 2>/dev/null' % PHONE_DIR, check=False)
    return set(x.strip() for x in out.split() if x.strip())


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('session')
    ap.add_argument('--series', choices=['S1', 'zoom', 'motion', 'final'], default='S1')
    ap.add_argument('--settle', type=float, default=6.0, help='seconds after app start before the shot')
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()
    plan = {'S1': S1, 'zoom': ZOOM, 'motion': MOTION, 'final': FINAL}[a.series]
    if a.dry_run:
        for name, prefs in plan:
            print(name, prefs)
        return
    tool_dir = Path(__file__).resolve().parent
    collector = tool_dir / 'wincam_collect.py'
    if not collector.is_file():
        collector = tool_dir / '../../../windows-ref-tools/wincam_collect.py'
    if not collector.is_file():
        ap.error('wincam_collect.py is required next to this tool')
    os.makedirs(os.path.join(a.session, 'raw'), exist_ok=True)
    if adb('get-state').strip() != 'device':
        sys.exit('phone not in Android (adb device state)')
    adb('root', check=False)
    time.sleep(2)
    orig = sh('cat ' + PREFS)
    if '<map' not in orig:
        sys.exit('cannot read app preferences')
    backup = os.path.join(a.session, 'prefs-before-%d.xml' % int(time.time()))
    open(backup, 'w').write(orig)
    print('preferences backed up to', backup)
    base = set_prefs(orig, {'preference_save_location': TEST_DIR})
    log = open(os.path.join(a.session, 'android-series.log'), 'a')
    try:
        for name, prefs in plan:
            if 'note' in prefs:
                input('%s: %s, then press Enter ' % (name, prefs['note']))
            xml = set_prefs(base, prefs)
            tmp = os.path.join(a.session, '.prefs.xml')
            open(tmp, 'w').write(xml)
            sh('am force-stop ' + PKG)
            adb('push', tmp, '/data/local/tmp/lumia-prefs.xml')
            sh('cp /data/local/tmp/lumia-prefs.xml %s && chown $(stat -c %%u:%%g %s) %s && chmod 660 %s'
               % (PREFS, os.path.dirname(PREFS), PREFS, PREFS))
            sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; am start -n %s/net.sourceforge.opencamera.MainActivity' % PKG)
            time.sleep(a.settle)
            if 'zoom' in prefs and prefs['zoom'] > 1.0:
                print('  set zoom %.1fx on the phone now (pinch), then press Enter' % prefs['zoom'])
                input()
            before = list_test_files()
            press_shutter()
            new = set()
            for _ in range(30):
                time.sleep(1)
                new = list_test_files() - before
                if new and all(not n.endswith('.tmp') for n in new):
                    time.sleep(2)
                    new = list_test_files() - before
                    break
            for fn in sorted(new):
                dst = os.path.join(a.session, 'raw', fn)
                adb('pull', '%s/%s' % (PHONE_DIR, fn), dst, timeout=120)
                ext = os.path.splitext(fn)[1]
                subprocess.run([sys.executable, str(collector),
                                a.session, '--assign', fn, name], capture_output=True)
            print('%-34s -> %s' % (name, ', '.join(sorted(new)) or 'NO FILE'))
            log.write('%s\t%s\t%s\n' % (time.strftime('%Y-%m-%d %H:%M:%S'), name, ','.join(sorted(new))))
            log.flush()
    finally:
        sh('am force-stop ' + PKG, check=False)
        open(os.path.join(a.session, '.prefs.xml'), 'w').write(orig)
        adb('push', os.path.join(a.session, '.prefs.xml'), '/data/local/tmp/lumia-prefs.xml', check=False)
        sh('cp /data/local/tmp/lumia-prefs.xml %s && chown $(stat -c %%u:%%g %s) %s && chmod 660 %s; rm /data/local/tmp/lumia-prefs.xml'
           % (PREFS, os.path.dirname(PREFS), PREFS, PREFS), check=False)
        restored = sh('cat ' + PREFS, check=False)
        print('preferences restored:', restored == orig)
        # remove the test folder and its MediaStore rows (photos are already on the computer)
        sh('rm -rf %s; content delete --uri content://media/external/images/media --where "relative_path LIKE \'DCIM/%s/%%\'"; '
           'content delete --uri content://media/external/video/media --where "relative_path LIKE \'DCIM/%s/%%\'"' % (PHONE_DIR, TEST_DIR, TEST_DIR), check=False)
        print('test folder removed; DCIM/LumiaCamera untouched')


if __name__ == '__main__':
    main()
