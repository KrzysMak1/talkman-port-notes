"""Validate Windows glyph evidence and its use by the Android UI."""
import json
import re
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
WORK = next(parent for parent in TOOLS.parents if (parent / "lumia-camera-app").is_dir())
UI = WORK / "lumia-camera-app/opencamera/app/src/main/java/net/sourceforge/opencamera/lumiaui"
MAP = TOOLS.parent / "camera-parity-20261113/full-plan/ui-windows-20261122/glyph-map.json"
MIN_SCORE = 0.82
FALLBACKS = {"GALLERY", "TIMER_OTHER"}
REQUIRED = {
    "PHOTO", "VIDEO", "PANORAMA", "SETTINGS", "PAUSE", "RESUME",
    "FLASH_OFF", "FLASH_AUTO", "FLASH_ON", "VIDEO_LIGHT_OFF",
    "HDR_OFF", "HDR_AUTO", "HDR_ON", "TIMER_OFF", "TIMER_2", "TIMER_5",
    "TIMER_10", "SLOW_MOTION_ON", "SLOW_MOTION_OFF", "FRONT_CAMERA", "CHEVRON_DOWN", "CHEVRON_UP",
} | FALLBACKS
JAVA_FONTS = {"CAM": "CamMDL2.ttf", "MDL2": "segmdl2.ttf"}


class GlyphMapTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.glyph_map = json.loads(MAP.read_text(encoding="utf-8"))

    def test_covers_and_matches_the_java_glyphs(self):
        constants = dict(
            (name, (JAVA_FONTS[font], code))
            for name, font, code in re.findall(
                r'\b([A-Z0-9_]+)\(WinFonts\.(CAM|MDL2), "\\u([0-9A-F]{4})"\)',
                (UI / "WinGlyphs.java").read_text(encoding="utf-8"),
            )
        )
        referenced = set()
        for path in UI.glob("*.java"):
            referenced.update(re.findall(r"\bWinGlyphs\.([A-Z0-9_]+)\b",
                                         path.read_text(encoding="utf-8")))
        self.assertEqual(REQUIRED, referenced)
        self.assertEqual(set(constants), set(self.glyph_map))
        self.assertEqual(set(constants), referenced)
        for name, entry in self.glyph_map.items():
            with self.subTest(name=name):
                self.assertEqual(constants[name], (entry["font"], entry["code"]))

    def test_observed_glyphs_have_high_correlation_and_a_reference_crop(self):
        for name, entry in self.glyph_map.items():
            with self.subTest(name=name):
                self.assertEqual(set(entry), {"font", "code", "score", "source_image", "box"})
                if name in FALLBACKS | {"SLOW_MOTION_ON", "SLOW_MOTION_OFF"}:
                    self.assertIsNone(entry["score"])
                    self.assertIsNone(entry["source_image"])
                    self.assertIsNone(entry["box"])
                    continue
                self.assertGreater(entry["score"], MIN_SCORE)
                self.assertLessEqual(entry["score"], 1)
                source = entry["source_image"]
                self.assertRegex(source, r"^(wp_ss_\d+_\d+\.png|blok\d+\.mp4@\d+s)$")
                width, height = (450, 800) if "@" in source else (1440, 2560)
                left, top, right, bottom = entry["box"]
                self.assertTrue(0 <= left < right <= width and 0 <= top < bottom <= height)
