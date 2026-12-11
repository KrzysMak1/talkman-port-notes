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
  android_ab_series.py SESSION --series smoke  # szybka kontrola zdjęć i wideo po flashowaniu
  android_ab_series.py SESSION --dry-run      # print the plan only
"""
import argparse, json, os, re, struct, subprocess, sys, time, xml.etree.ElementTree as ET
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


SMOKE_BASE = {
    'is_video': False,
    'lumia_windows_arc': True,
    'preference_timer': '0',
    'preference_burst_mode': '1',
    'preference_image_format': 'preference_image_format_jpeg',
    'preference_pause_preview': False,
    'preference_location': False,
    'preference_require_location': False,
    'preference_iso': 'auto',
    'preference_white_balance': 'auto',
    'preference_exposure': '0',
    'lumia_0_shutter': '0',
    'lumia_0_zoom': '1',
    'lumia_0_focus': 'auto',
    'lumia_0_focus_light': 'off',
    'lumia_0_camera_button_hold': 'off',
    'lumia_0_timer': '0',
    'lumia_0_location': 'false',
    'lumia_0_review': 'false',
    'lumia_0_aspect': '4:3',
    'lumia_0_resolution': 'full',
    'lumia_0_format': 'jpeg',
    'lumia_0_dynamic_flash': 'off',
    RICH: 'off',
    F0: 'flash_off',
}
SMOKE = [(name, {**SMOKE_BASE, **overrides}) for name, overrides in (
    ('smoke_rear_jpeg', {}),
    ('smoke_rear_jpeg_dng', {'lumia_0_format': 'jpeg-dng'}),
    ('smoke_rear_wide', {'lumia_0_aspect': '16:9'}),
    ('smoke_rear_hdr', {RICH: 'on'}),
    ('smoke_rear_flash_off', {F0: 'flash_off'}),
    ('smoke_rear_flash_auto', {F0: 'flash_auto'}),
    ('smoke_front_jpeg', {
        'lumia_1_aspect': '4:3', 'lumia_1_resolution': 'full', 'lumia_1_format': 'jpeg',
        'lumia_1_rich_capture': 'off', 'lumia_1_camera_button_hold': 'off',
        'lumia_1_timer': '0',
        'lumia_1_location': 'false', 'lumia_1_review': 'false',
        'lumia_1_iso': 'auto', 'lumia_1_ev': '0', 'lumia_1_wb': 'auto', 'lumia_1_zoom': '1',
        'lumia_1_dynamic_flash': 'off', 'flash_value_1': 'flash_off',
    }),
    ('smoke_rear_video', {
        'is_video': True, 'preference_capture_rate_0': 1.0, 'lumia_0_video_fps': 'default',
        'preference_video_fps': 'default', 'preference_video_max_duration': '0',
        'preference_video_max_filesize': '0', 'preference_video_restart': '0',
        'preference_video_restart_max_filesize': False,
        'preference_video_output_format': 'preference_video_output_format_default',
        'preference_video_subtitle': 'preference_video_subtitle_no',
    }),
)]
SMOKE_MARKERS = (
    'ARC_REQUEST', 'ARC_APPLIED', 'ARC_FALLBACK', 'FNF_APPLIED', 'HDR_APPLIED',
    'RICH_CAPTURE_DECISION', 'ORIGINAL_AEC_ROUTE', 'ORIGINAL_AF_STATE', 'LUMIA_FLASH_STILL',
)
TEST_STORAGE = {
    'preference_save_location': TEST_DIR,
    'preference_using_saf': False,
    # Otherwise LumiaControls.init can overwrite the test path on first launch.
    'lumia_initialised': True,
}
REMOTE_PREFS = '/data/local/tmp/lumia-prefs.xml'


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
        elif isinstance(value, float):
            tag, value = 'float', str(value)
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
    out = sh(f'test ! -L {PHONE_DIR} && if [ -d {PHONE_DIR} ]; then ls -1 {PHONE_DIR}; fi')
    return set(out.splitlines())


def smoke_camera(name):
    return int(name == 'smoke_front_jpeg')


def smoke_shutter(name):
    press_shutter()
    if name == 'smoke_rear_video':
        time.sleep(5)
        press_shutter()


def media_kind(filename):
    suffix = Path(filename).suffix.lower()
    return 'jpg' if suffix == '.jpeg' else suffix.lstrip('.')


def smoke_expected(name):
    if name == 'smoke_rear_video':
        return {'mp4'}
    if name == 'smoke_rear_jpeg_dng':
        return {'jpg', 'dng'}
    return {'jpg'}


def smoke_metadata(path):
    from wincam_meta import meta

    evidence = {'plik': path.name, 'bajty': path.stat().st_size}
    if media_kind(path.name) == 'mp4':
        return evidence
    evidence.update(rozmiar=None, iso=None, ekspozycja_s=None, lampa=None)
    try:
        metadata = meta(path)
        tags = metadata.get('exif') or metadata.get('tiff') or {}
        exif = tags.get('Exif', {})
        size = metadata.get('jpeg_size')
        if not size:
            sizes = [(entry.get('ImageWidth'), entry.get('ImageLength'))
                     for key, entry in tags.items() if key == 'IFD0' or key.startswith('SubIFD')]
            sizes.append((exif.get('PixelXDimension'), exif.get('PixelYDimension')))
            size = max(([w, h] for w, h in sizes
                        if type(w) is int and type(h) is int and w > 0 and h > 0),
                       key=lambda pair: pair[0] * pair[1], default=None)
        evidence['rozmiar'] = size
        for key, tag in (('iso', 'ISO'), ('ekspozycja_s', 'ExposureTime'), ('lampa', 'Flash')):
            value = exif.get(tag)
            if isinstance(value, (int, float)):
                evidence[key] = value
    except (OSError, ValueError, IndexError, TypeError, struct.error):
        evidence['błąd_exif'] = 'Błąd odczytu metadanych obrazu'
    return evidence


def smoke_result(name, since, files, issues=()):
    warnings = list(issues)
    markers = {marker: [] for marker in SMOKE_MARKERS}
    crashes = []
    if since:
        for buffer in ('crash', 'all'):
            try:
                log = adb('logcat', '-d', '-b', buffer, '-v', 'brief', '-T', since)
            except (RuntimeError, subprocess.TimeoutExpired):
                warnings.append(f'Błąd odczytu logcat -b {buffer}')
                continue
            if buffer == 'crash':
                crashes = [line for line in log.splitlines()
                           if line.strip() and not line.startswith('---------')]
            else:
                for line in log.splitlines():
                    for marker in re.findall(r'\b[A-Z][A-Z_]+\b', line):
                        if marker in markers and (not markers[marker] or markers[marker][-1] != line):
                            markers[marker].append(line)
    usable = [file for file in files if file.get('bajty', 1) > 0]
    if not usable:
        warnings.append('Brak zapisanego, niepustego pliku')
    if crashes:
        warnings.append('Nowe wpisy w buforze awarii')
    observed = {media_kind(file['plik']) for file in usable}
    expected = smoke_expected(name)
    if observed != expected:
        warnings.append(f'Formaty oczekiwane: {", ".join(sorted(expected))}. '
                        f'Uzyskane: {", ".join(sorted(observed)) or "brak"}')
    if any(media_kind(file['plik']) in {'jpg', 'dng'} and
           any(file.get(key) is None for key in ('rozmiar', 'iso', 'ekspozycja_s', 'lampa'))
           for file in usable):
        warnings.append('Niepełne metadane obrazu')
    if markers['ARC_FALLBACK']:
        warnings.append('Zarejestrowano ARC_FALLBACK')
    if name != 'smoke_rear_video' and not any(markers.values()):
        warnings.append('Brak znaczników aparatu w logcat')
    if name == 'smoke_rear_hdr' and not markers['HDR_APPLIED']:
        warnings.append('Brak znacznika HDR_APPLIED')
    if name == 'smoke_rear_flash_off' and any(
            isinstance(file.get('lampa'), int) and file['lampa'] & 1 for file in usable):
        warnings.append('EXIF zgłasza błysk mimo wyłączonej lampy')
    if name == 'smoke_rear_wide':
        sizes = [file.get('rozmiar') for file in usable if media_kind(file['plik']) == 'jpg']
        if not any(size and min(size) > 0 and abs(max(size) / min(size) - 16 / 9) < 0.03 for size in sizes):
            warnings.append('Brak potwierdzenia proporcji 16:9')
    return {'ujęcie': name, 'status': 'FAIL' if crashes or not usable else 'WARN' if warnings else 'PASS',
            'pliki': files, 'znaczniki': markers, 'awarie': crashes, 'uwagi': warnings}


def write_smoke_reports(session, rows):
    directory = Path(session)
    (directory / 'smoke.json').write_text(
        json.dumps({'ujęcia': rows}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    lines = ['# Próba aparatu po flashowaniu', '',
             '| Ujęcie | Wynik | Pliki i metadane | Znaczniki | Uwagi |',
             '| --- | --- | --- | --- | --- |']
    for row in rows:
        files = []
        for file in row['pliki']:
            name = file['plik']
            if media_kind(name) == 'mp4':
                files.append(name)
                continue
            size = '×'.join(map(str, file.get('rozmiar') or [])) or '—'
            files.append(f"{name} {size}, ISO {file.get('iso')}, "
                         f"{file.get('ekspozycja_s')} s, lampa {file.get('lampa')}")
        markers = ', '.join(f'{key} ×{len(value)}' for key, value in row['znaczniki'].items() if value)
        notes = '<br>'.join(' '.join(note.splitlines()).replace('|', '&#124;') for note in row['uwagi'])
        lines.append(f"| {row['ujęcie']} | {row['status']} | {'<br>'.join(files) or '—'} | "
                     f"{markers or '—'} | {notes or '—'} |")
    (directory / 'smoke.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')


def install_prefs(path, xml):
    adb('push', str(path), REMOTE_PREFS)
    sh(f'cp {REMOTE_PREFS} {PREFS} && '
       f'chown "$(stat -c %u:%g {os.path.dirname(PREFS)})" {PREFS} && chmod 660 {PREFS}')
    if sh('cat ' + PREFS) != xml:
        raise RuntimeError('Weryfikacja preferencji aparatu nie powiodła się')


def launch_camera(facing=None):
    options = '' if facing is None else f' --ei android.intent.extras.CAMERA_FACING {facing}'
    result = sh(f'input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; '
                f'am start -W{options} -n {PKG}/net.sourceforge.opencamera.MainActivity')
    if 'Error:' in result or 'Status: timeout' in result:
        raise RuntimeError(result.strip())


def run_smoke_shot(session, name, settle):
    # Use the device clock and a bounded logcat view. Never clear the buffers.
    since = None
    files, issues = [], []
    try:
        stamp = sh("date '+%s.%N'").strip()
        if not re.fullmatch(r'\d+\.\d{9}', stamp):
            raise RuntimeError('Zegar telefonu nie zwrócił znacznika czasu logcat')
        since = stamp
        before = list_test_files()
        launch_camera(smoke_camera(name))
        time.sleep(settle)
        smoke_shutter(name)
        expected = smoke_expected(name)
        new = {}
        for _ in range(45):
            time.sleep(1)
            current = {}
            for fn in sorted(list_test_files() - before):
                if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.+-]*', fn):
                    continue
                if media_kind(fn) in {'jpg', 'dng', 'mp4'}:
                    remote = f'{PHONE_DIR}/{fn}'
                    size = sh(f'if [ ! -L {remote} ] && [ -f {remote} ]; then stat -c %s {remote}; fi').strip()
                    if size.isdecimal() and int(size) > 0:
                        current[fn] = int(size)
            if current == new and expected <= {media_kind(fn) for fn in current}:
                break
            new = current
        shot_dir = Path(session) / 'raw' / name
        shot_dir.mkdir(parents=True, exist_ok=True)
        for fn in sorted(new):
            dst = shot_dir / fn
            try:
                adb('pull', f'{PHONE_DIR}/{fn}', str(dst), timeout=120)
                evidence = smoke_metadata(dst)
                if evidence['bajty'] != new[fn]:
                    issues.append(f'Rozmiar {fn} zmienił się podczas zapisu lub pobierania')
                files.append(evidence)
            except (OSError, RuntimeError, subprocess.TimeoutExpired):
                issues.append(f'Błąd pobierania {fn}')
    except (RuntimeError, subprocess.TimeoutExpired) as exc:
        issues.append(f'Błąd wykonania próby ({exc})')
    return smoke_result(name, since, files, issues)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('session')
    ap.add_argument('--series', choices=['S1', 'zoom', 'motion', 'final', 'smoke'], default='S1')
    ap.add_argument('--settle', type=float, default=6.0, help='seconds after app start before the shot')
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()
    plan = {'S1': S1, 'zoom': ZOOM, 'motion': MOTION, 'final': FINAL, 'smoke': SMOKE}[a.series]
    if a.dry_run:
        for name, prefs in plan:
            print(name, prefs)
        return
    tool_dir = Path(__file__).resolve().parent
    collector = tool_dir / 'wincam_collect.py'
    if not collector.is_file():
        collector = tool_dir / '../../../windows-ref-tools/wincam_collect.py'
    if a.series != 'smoke' and not collector.is_file():
        ap.error('wincam_collect.py is required next to this tool')
    os.makedirs(os.path.join(a.session, 'raw'), exist_ok=True)
    if adb('get-state').strip() != 'device':
        sys.exit('phone not in Android (adb device state)')
    adb('root', check=False)
    time.sleep(2)
    sh(f'test ! -L {PHONE_DIR}')
    sh('am force-stop ' + PKG)
    sh(f'test ! -e {PREFS}.bak')
    orig = sh('cat ' + PREFS)
    if '<map' not in orig:
        sys.exit('cannot read app preferences')
    backup = os.path.join(a.session, 'prefs-before-%d.xml' % int(time.time()))
    with open(backup, 'x', encoding='utf-8') as saved:
        saved.write(orig)
    print('preferences backed up to', backup)
    base = set_prefs(orig, TEST_STORAGE)
    smoke_rows = []
    log = open(os.path.join(a.session, 'android-series.log'), 'a')
    try:
        for name, prefs in plan:
            if 'note' in prefs:
                input('%s: %s, then press Enter ' % (name, prefs['note']))
            xml = set_prefs(base, prefs)
            tmp = Path(a.session) / '.prefs.xml'
            tmp.write_text(xml, encoding='utf-8')
            sh('am force-stop ' + PKG)
            sh(f'test ! -e {PREFS}.bak')
            install_prefs(tmp, xml)
            if a.series == 'smoke':
                row = run_smoke_shot(a.session, name, a.settle)
                smoke_rows.append(row)
                write_smoke_reports(a.session, smoke_rows)
                print(f"{name} {row['status']}")
                continue
            launch_camera()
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
        log.close()
        try:
            sh('am force-stop ' + PKG)
            install_prefs(backup, orig)
            sh(f'rm -f {PREFS}.bak')
            print('Przywrócono preferencje aparatu')
        finally:
            sh(f'rm -f {REMOTE_PREFS}; test ! -L {PHONE_DIR} && rm -rf {PHONE_DIR} && '
               f'content delete --uri content://media/external/images/media --where "relative_path LIKE \'DCIM/{TEST_DIR}/%\'"; '
               f'content delete --uri content://media/external/video/media --where "relative_path LIKE \'DCIM/{TEST_DIR}/%\'"',
               check=False)
    return int(any(row['status'] == 'FAIL' for row in smoke_rows))


if __name__ == '__main__':
    sys.exit(main())
