import sys
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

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
