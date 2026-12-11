import os, re, sys, unittest
from pathlib import Path
import xml.etree.ElementTree as ET
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'camera-parity-20261113', 'full-plan', 'android-return-20261121'))
import system_font

TREE = os.path.join(HERE, '..', '..', 'android-19', 'frameworks', 'base', 'data', 'fonts', 'fonts.xml')


class SystemFont(unittest.TestCase):
    def setUp(self):
        tree = Path(TREE)
        if not tree.is_file():
            self.skipTest('Brak źródłowego fonts.xml LineageOS 19.1 w android-19')
        self.src = tree.read_text(encoding='utf-8')
        self.out = system_font.patch_fonts_xml(self.src)

    def family(self, xml, name):
        return re.search(r'<family name="%s">(.*?)</family>' % name, xml, re.S).group(1)

    def test_sans_serif_uses_segoe(self):
        fam = self.family(self.out, 'sans-serif')
        self.assertIn('<font weight="400" style="normal">SegoeUI-Regular.ttf</font>', fam)
        self.assertIn('<font weight="700" style="normal">SegoeUI-Bold.ttf</font>', fam)
        self.assertIn('<font weight="300" style="normal">SegoeUI-Light.ttf</font>', fam)
        self.assertIn('<font weight="500" style="normal">SegoeUI-Semibold.ttf</font>', fam)
        self.assertIn('<font weight="900" style="normal">SegoeUI-Black.ttf</font>', fam)
        self.assertNotIn('Roboto', fam)

    def test_only_sans_serif_changed(self):
        a = self.src.replace(self.family(self.src, 'sans-serif'), '')
        b = self.out.replace(self.family(self.out, 'sans-serif'), '')
        self.assertEqual(a, b)

    def test_every_referenced_file_is_shipped(self):
        used = set(re.findall(r'>(SegoeUI-[A-Za-z]+\.ttf)<', self.out))
        self.assertTrue(used)
        self.assertTrue(used <= set(system_font.FILES))

    def test_idempotent(self):
        self.assertEqual(system_font.patch_fonts_xml(self.out), self.out)

    def test_preserves_all_weights_and_styles_without_variable_axes(self):
        fonts = lambda xml: ET.fromstring(xml).find("family[@name='sans-serif']").findall("font")
        self.assertEqual([f.attrib for f in fonts(self.src)], [f.attrib for f in fonts(self.out)])
        self.assertTrue(all(len(f) == 0 for f in fonts(self.out)))
