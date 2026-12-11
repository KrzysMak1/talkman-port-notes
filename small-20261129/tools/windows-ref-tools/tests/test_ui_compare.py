import os, sys, tempfile, unittest
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from PIL import Image, ImageDraw
import ui_compare


def shot(path, circles, bar=192, h=2560):
    im = Image.new('RGB', (1440, h), (120, 90, 60))
    d = ImageDraw.Draw(im)
    for cx, cy, r in circles:
        d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=(255, 255, 255), width=8)
    d.rectangle((0, h - bar, 1440, h), fill=(0, 0, 0))
    im.save(path)


class UiCompare(unittest.TestCase):
    def test_same_layout_matches(self):
        with tempfile.TemporaryDirectory() as t:
            a, b = os.path.join(t, 'w.png'), os.path.join(t, 'a.png')
            shot(a, [(720, 2143, 144), (476, 2225, 64)])
            shot(b, [(720, 2143, 144), (476, 2225, 64)])
            r = ui_compare.compare(a, b, os.path.join(t, 'o.png'), android_bar=192)
            self.assertEqual(len(r['pairs']), 2)
            self.assertTrue(all(p['dx'] == 0 and p['dy'] == 0 for p in r['pairs']))
            self.assertEqual(r['over_tolerance'], 0)

    def test_offsets_are_measured_from_content_bottom(self):
        # Android nav bar 168 px instead of Windows 192 px: same distance above the bar = no offset
        with tempfile.TemporaryDirectory() as t:
            a, b = os.path.join(t, 'w.png'), os.path.join(t, 'a.png')
            shot(a, [(720, 2143, 144)], bar=192)
            shot(b, [(720, 2143 + 24, 144)], bar=168)
            r = ui_compare.compare(a, b, os.path.join(t, 'o.png'), android_bar=168)
            self.assertEqual(r['pairs'][0]['dy'], 0)

    def test_shift_reported(self):
        with tempfile.TemporaryDirectory() as t:
            a, b = os.path.join(t, 'w.png'), os.path.join(t, 'a.png')
            shot(a, [(720, 2143, 144)])
            shot(b, [(726, 2143, 144)])
            r = ui_compare.compare(a, b, os.path.join(t, 'o.png'), android_bar=192)
            self.assertEqual(r['pairs'][0]['dx'], 6)
            self.assertEqual(r['over_tolerance'], 1)
            self.assertTrue(os.path.exists(os.path.join(t, 'o.png')))


class UiCompareRings(unittest.TestCase):
    def test_concentric_rings_pair_by_size(self):
        with tempfile.TemporaryDirectory() as t:
            a = os.path.join(t, 'w.png')
            shot(a, [(720, 2143, 144), (720, 2143, 128)])
            r = ui_compare.compare(a, a, os.path.join(t, 'o.png'), android_bar=192)
            self.assertEqual(r['over_tolerance'], 0)

    def test_bar_with_icons(self):
        with tempfile.TemporaryDirectory() as t:
            a = os.path.join(t, 'w.png')
            shot(a, [(720, 2143, 144)])
            im = Image.open(a); ImageDraw.Draw(im).ellipse((700, 2440, 740, 2480), fill=(255, 255, 255)); im.save(a)
            r = ui_compare.compare(a, a, os.path.join(t, 'o.png'), android_bar=192)
            self.assertEqual(r['bar_windows'], 192)


class AndroidGestureBar(unittest.TestCase):
    def test_gesture_bar_below_dark_preview(self):
        im = Image.new('RGB', (1440, 2560), (5, 5, 6))
        draw = ImageDraw.Draw(im)
        draw.rectangle((0, 2504, 1439, 2559), fill='black')
        draw.rounded_rectangle((593, 2531, 846, 2538), radius=4, fill='white')
        self.assertEqual(ui_compare.bar_top(im, 'android'), 2504)

    def test_black_area_merging_with_gesture_bar_uses_nominal_inset(self):
        im = Image.new('RGB', (1440, 2560), (60, 80, 100))
        draw = ImageDraw.Draw(im)
        draw.rectangle((0, 2212, 1439, 2559), fill='black')
        draw.rounded_rectangle((593, 2531, 846, 2538), radius=4, fill='white')
        self.assertEqual(ui_compare.bar_top(im, 'android'), 2504)

    def test_dark_preview_without_pill_is_not_cropped(self):
        im = Image.new('RGB', (1440, 2560), 'black')
        self.assertEqual(ui_compare.bar_top(im, 'android'), 2560)
        self.assertEqual(ui_compare.bar_top(im, 'android', 56), 2504)
        self.assertEqual(ui_compare.bar_top(im, 'windows', 0), 2560)
        with self.assertRaises(ValueError):
            ui_compare.bar_top(im, 'windows', 2560)

    def test_pill_over_transparent_background_keeps_preview(self):
        im = Image.new('RGB', (1440, 2560), (15, 30, 40))
        ImageDraw.Draw(im).rounded_rectangle((593, 2531, 846, 2538), radius=4, fill='white')
        self.assertEqual(ui_compare.bar_top(im, 'android'), 2560)


if __name__ == '__main__':
    unittest.main()
