import contextlib
import io
import json
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from android_ab_series import S1, set_prefs


XML = """<map>
    <string name="preference_photo_mode">preference_photo_mode_hdr</string>
    <string name="camera_resolution_0">4992 3744</string>
    <string name="lumia_0_resolution">full</string>
    <string name="lumia_0_flash">flash_on</string>
    <int name="lumia_last_camera" value="0"/>
    <boolean name="lumia_windows_arc" value="false"/>
    <boolean name="lumia_rich_capture" value="false"/>
</map>"""


def mapped(values, xml=XML):
    return {e.attrib['name']: (e.tag, e.text if e.tag == 'string' else e.get('value'))
            for e in ET.fromstring(set_prefs(xml, values))}


class SetPrefsTest(unittest.TestCase):
    def test_hdr_alias_writes_native_photo_mode_and_catalog(self):
        result = mapped({'lumia_0_hdr': 'on'}, '<map/>')
        self.assertEqual(result['preference_photo_mode'], ('string', 'preference_photo_mode_hdr'))
        self.assertEqual(result['lumia_0_rich_capture'], ('string', 'on'))
        self.assertEqual(result['lumia_windows_arc'], ('boolean', 'true'))
        self.assertEqual(result['preference_camera_api'], ('string', 'preference_camera_api_camera2'))
        self.assertNotIn('lumia_0_hdr', result)
        self.assertEqual(result['camera_resolution_0'], ('string', '4160 3120'))
        wide = mapped({'lumia_0_hdr': 'on', 'lumia_0_aspect': '16:9'}, '<map/>')
        self.assertEqual(wide['camera_resolution_0'], ('string', '5344 3008'))

    def test_rich_auto_and_off_restore_standard(self):
        for mode, enabled in [('auto', 'true'), ('off', 'false')]:
            with self.subTest(mode=mode):
                result = mapped({'lumia_0_rich_capture': mode})
                self.assertEqual(result['preference_photo_mode'], ('string', 'preference_photo_mode_std'))
                self.assertEqual(result['lumia_rich_capture'], ('boolean', enabled))

    def test_aspect_updates_camera2_native_key(self):
        result = mapped({'lumia_0_aspect': '16:9', 'lumia_1_aspect': '16:9'})
        self.assertEqual(result['camera_resolution_0'], ('string', '5344 3008'))
        self.assertEqual(result['camera_resolution_1'], ('string', '2592 1458'))

    def test_windows_size_and_format_choices(self):
        full = mapped(S1[0][1], '<map/>')
        self.assertEqual(full['camera_resolution_0'], ('string', '5344 3008'))
        self.assertEqual(full['preference_raw'], ('string', 'preference_raw_no'))
        pair = mapped(S1[3][1], '<map/>')
        self.assertEqual(pair['camera_resolution_0'], ('string', '3840 2160'))
        self.assertEqual(pair['lumia_0_format'], ('string', 'jpeg-dng'))
        self.assertEqual(pair['preference_raw'], ('string', 'preference_raw_yes'))
        self.assertEqual(pair['preference_camera_api'], ('string', 'preference_camera_api_camera2'))
        dng = mapped({'lumia_0_format': 'dng'})
        self.assertEqual(dng['preference_raw'], ('string', 'preference_raw_only'))
        jpeg = mapped({'lumia_0_format': 'jpeg'})
        self.assertEqual(jpeg['preference_camera_api'], ('string', 'preference_camera_api_old'))

    def test_capability_cache_and_existing_ratio(self):
        xml = """<map>
          <string name="camera_resolution_0">4320 2432</string>
          <string name="lumia_caps_0">{"picture-size-values":"4992x3744,3264x1836,1920x1080"}</string>
        </map>"""
        result = mapped({'lumia_0_resolution': '8'}, xml)
        self.assertEqual(result['lumia_0_aspect'], ('string', '16:9'))
        self.assertEqual(result['camera_resolution_0'], ('string', '3264 1836'))

    def test_stale_flash_catalog_and_typed_preferences(self):
        result = mapped({'flash_value_0': 'flash_auto', 'lumia_0_dynamic_flash': 'off',
                         'preference_iso': '100', 'preference_white_balance': 'daylight',
                         'note': 'scene', 'zoom': 1.5, 'living': True})
        self.assertEqual(result['lumia_0_flash'], ('string', 'flash_auto'))
        self.assertEqual(result['flash_value_0'], ('string', 'flash_auto'))
        self.assertEqual(result['lumia_dynamic_flash'], ('boolean', 'false'))
        self.assertEqual(result['lumia_0_iso'], ('string', 'ISO100'))
        self.assertEqual(result['lumia_0_wb'], ('string', 'daylight'))
        self.assertEqual(result['lumia_last_camera'], ('int', '0'))
        self.assertTrue({'note', 'zoom', 'living'}.isdisjoint(result))
        self.assertEqual(mapped({'lumia_0_flash': 'flash_off'})['flash_value_0'],
                         ('string', 'flash_off'))


class SmokeTest(unittest.TestCase):
    def test_plan_and_launch_modes(self):
        import android_ab_series as s
        self.assertEqual(len(s.SMOKE), 8)
        for name, prefs in s.SMOKE:
            with self.subTest(name=name):
                values = mapped(prefs)
                self.assertEqual(values['is_video'], ('boolean', str(name.endswith('video')).lower()))
                self.assertEqual(values['preference_raw'][1],
                                 'preference_raw_yes' if name.endswith('dng') else 'preference_raw_no')
        self.assertEqual(s.smoke_camera('smoke_front_jpeg'), 1)
        self.assertEqual(s.smoke_camera('smoke_rear_video'), 0)

    def test_two_camera_key_presses_in_video_mode(self):
        import android_ab_series as s
        with patch.object(s, 'adb') as adb, patch.object(s.time, 'sleep') as sleep:
            s.smoke_shutter('smoke_rear_video')
        self.assertEqual(adb.call_count, 2)
        for call in adb.call_args_list:
            self.assertEqual(call.args[0], 'shell')
            self.assertIn('1 766 1', call.args[1])
        sleep.assert_called_once_with(5)

    def test_capture_evidence_and_classification(self):
        import android_ab_series as s
        good = {'plik': 'IMG.jpg', 'rozmiar': [5344, 3008],
                'iso': 100, 'ekspozycja_s': 0.01, 'lampa': 0}
        for shot, files, crash, expected in [
            ('smoke_rear_wide', [good], '', 'PASS'),
            ('smoke_rear_jpeg_dng', [good], '', 'WARN'),
            ('smoke_rear_wide', [good], 'F/AndroidRuntime: FATAL EXCEPTION', 'FAIL'),
            ('smoke_rear_wide', [], '', 'FAIL'),
        ]:
            with self.subTest(expected=expected), patch.object(
                s, 'adb', side_effect=['--------- beginning of crash\n' + crash,
                                      'I/Test: ARC_APPLIED yes\nI/Test: ignored']
            ) as adb:
                row = s.smoke_result(shot, '1700000000.123456789', files)
                self.assertEqual(row['status'], expected)
                self.assertEqual(row['znaczniki']['ARC_APPLIED'], ['I/Test: ARC_APPLIED yes'])
                adb.assert_any_call('logcat', '-d', '-b', 'crash', '-v', 'brief',
                                    '-T', '1700000000.123456789')

    def test_reads_exif_from_jpeg(self):
        import android_ab_series as s
        from PIL import Image
        exif = Image.Exif()
        exif[0x8769] = {0x8827: 400, 0x829A: 0.025, 0x9209: 0}
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'capture.jpg'
            Image.new('RGB', (160, 90)).save(path, exif=exif)
            result = s.smoke_metadata(path)
        self.assertEqual(result['rozmiar'], [160, 90])
        self.assertEqual(result['iso'], 400)
        self.assertAlmostEqual(result['ekspozycja_s'], 0.025)
        self.assertEqual(result['lampa'], 0)

    def test_smoke_cli_restores_preferences_and_scopes_cleanup_even_on_crash(self):
        import android_ab_series as s
        installed = XML
        pushed = []
        shutters = []
        cleanup = []
        output = 'VID_20261130_123456.mp4'

        def fake_adb(command, **kwargs):
            nonlocal installed
            self.assertEqual(command[:3], ['adb', '-s', '<SERIAL>'])
            args = command[3:]
            result = ''
            if args == ['get-state']:
                result = 'device\n'
            elif args == ['root']:
                pass
            elif args[0] == 'push':
                self.assertEqual(args[2], s.REMOTE_PREFS)
                pushed.append(Path(args[1]).read_text(encoding='utf-8'))
            elif args[0] == 'pull':
                self.assertEqual(args[1], f'/sdcard/DCIM/LumiaCameraTest/{output}')
                Path(args[2]).write_bytes(b'mocked MP4')
            elif args[0] == 'logcat':
                if args[args.index('-b') + 1] == 'crash':
                    result = '--------- beginning of crash\nF/AndroidRuntime: FATAL EXCEPTION\n'
            else:
                self.assertEqual(args[0], 'shell')
                command = args[1]
                if command == f'cat {s.PREFS}':
                    result = installed
                elif command.startswith(f'cp {s.REMOTE_PREFS} '):
                    installed = pushed[-1]
                elif command.startswith('date '):
                    result = '1700000000.123456789\n'
                elif 'am start' in command:
                    self.assertIn('CAMERA_FACING 0', command)
                    self.assertEqual(mapped({}, installed)['is_video'], ('boolean', 'true'))
                elif command.startswith('sendevent '):
                    shutters.append(command)
                elif 'ls -1 ' in command and shutters:
                    result = output + '\n'
                elif 'stat -c %s' in command:
                    result = '10\n'
                elif 'rm -rf ' in command:
                    cleanup.append(command)
                self.assertNotRegex(command, r'DCIM/LumiaCamera(?:/|[\x27"\s;]|$)')
            return subprocess.CompletedProcess(args, 0, result, '')

        with tempfile.TemporaryDirectory() as directory, \
             patch.object(s, 'SMOKE', s.SMOKE[-1:]), \
             patch.object(s.sys, 'argv', ['android_ab_series.py', directory, '--series', 'smoke']), \
             patch.object(s.subprocess, 'run', side_effect=fake_adb), \
             patch.object(s.time, 'sleep'), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(s.main(), 1)
            session = Path(directory)
            row, = json.loads((session / 'smoke.json').read_text(encoding='utf-8'))['ujęcia']
            self.assertEqual(row['status'], 'FAIL')
            self.assertEqual(row['pliki'][0]['plik'], output)
            self.assertIn('FAIL', (session / 'smoke.md').read_text(encoding='utf-8'))
        self.assertEqual(installed, XML)
        self.assertEqual(len(shutters), 2)
        self.assertEqual(len(cleanup), 1)
        self.assertIn('DCIM/LumiaCameraTest/', cleanup[0])
