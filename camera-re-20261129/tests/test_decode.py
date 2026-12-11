import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "r01"))
from decode import (DCC, downsample_android, downsample_windows, hardware_subblocks, load_ltm,
                    pack_vfe12, parse_dcc, stock_fixtures, temporal_fixtures, windows_profiles)


def dcc(entries):
    directory = b"".join(struct.pack(">HI", key, len(row)) for key, row in entries)
    payload = b"".join(row for _, row in entries)
    return (struct.pack(">II", 31, 60 + len(directory) + len(payload)) + bytes(44)
            + struct.pack("<I", len(entries)) + directory + payload + bytes(4))


class DccTests(unittest.TestCase):
    def test_block_catalog_and_mixed_byte_order(self):
        self.assertEqual(parse_dcc(dcc([(6, b"abc"), (0xfe9c, b"de")])),
                         {6: (68, b"abc"), 0xfe9c: (71, b"de")})

    def test_reject_duplicate_and_truncated_blocks(self):
        with self.assertRaises(ValueError):
            parse_dcc(dcc([(6, b"x"), (6, b"y")]))
        with self.assertRaises(ValueError):
            parse_dcc(dcc([(6, b"x")])[:-1])

    def test_subblock_boundaries_and_version(self):
        rows = hardware_subblocks(bytes(4) + struct.pack("<BHB", 15, 6, 2) + b"\x45\x42", 100)
        self.assertEqual([(r["type"], r["size"], r["version"], r["file_offset"]) for r in rows],
                         [(15, 6, 2, 104)])

    def test_reject_short_and_empty_subblock_length(self):
        for payload in (bytes(3), bytes(4) + b"a", bytes(4) + struct.pack("<BHB", 15, 0, 2)):
            with self.subTest(payload=payload), self.assertRaises(ValueError):
                hardware_subblocks(payload, 0)

    def test_two_stock_catalogs(self):
        for file, offset in (("0AEACA05.dcc", 0x2a1ad), ("0A214000.dcc", 0x11b0)):
            origin, payload = parse_dcc((DCC / file).read_bytes())[6]
            self.assertEqual(origin, offset)
            self.assertEqual(len(hardware_subblocks(payload, origin)), 18)


class GammaTests(unittest.TestCase):
    def test_windows_uses_odd_final_sample_android_even(self):
        ramp = [i * 32 for i in range(512)]
        self.assertEqual(downsample_windows(ramp)[-1], 4088)
        self.assertEqual(downsample_android(ramp)[-1], 4080)

    def test_smoothing_is_different_even_for_common_table(self):
        step = [0] * 256 + [16383] * 256
        self.assertNotEqual(downsample_windows(step)[124:132], downsample_android(step)[124:132])

    def test_signed_delta_and_terminal_endpoint(self):
        samples = [4095, 0, 4095] + [4095] * 252 + [4000]
        packed = pack_vfe12(samples)
        self.assertEqual(packed[:3], [0xff800fff, 0x7ff000, 0xfff])
        self.assertEqual(packed[-1], (96 << 12) | 4000)

    def test_invalid_lut_dimensions_and_value(self):
        with self.assertRaises(ValueError):
            downsample_windows([0] * 511)
        with self.assertRaises(ValueError):
            pack_vfe12([4096] * 256)

    def test_original_windows_selector_and_packer(self):
        results = stock_fixtures(windows_profiles(load_ltm()))
        self.assertEqual(sum(map(len, results.values())), 34)
        for rows in results.values():
            self.assertTrue(all(r["selector_diff_samples"] == 0 for r in rows))

    def test_original_windows_temporal_rgb(self):
        result = temporal_fixtures()
        self.assertEqual(sum(map(len, result.values())), 432)
        self.assertTrue(any(n == 65535 for r in result["rear"] for n in r["wb16"]))


if __name__ == "__main__":
    unittest.main()
