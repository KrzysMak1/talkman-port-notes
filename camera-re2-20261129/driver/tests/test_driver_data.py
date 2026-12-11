import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from driver_data import cpp_thresholds, jpeg_header


def segment(code, payload):
    return bytes((255, code)) + struct.pack(">H", 2 + len(payload)) + payload


class DriverDecoder(unittest.TestCase):
    def test_jpeg_420_and_dqt_offsets(self):
        dqt = segment(0xdb, b"\x00" + bytes(range(1, 65)) + b"\x11" + struct.pack(">64H", *range(64)))
        sof = segment(0xc0, struct.pack(">BHHB", 8, 3008, 5344, 3) + bytes((1,34,0,2,17,1,3,17,1)))
        out = jpeg_header(b"\xff\xd8" + dqt + sof + b"\xff\xda")
        self.assertEqual(out["components"], [(1,2,2,0), (2,1,1,1), (3,1,1,1)])
        self.assertEqual(out["sof_offset"], 2 + len(dqt))
        self.assertEqual(out["quantization"][1]["offset"], 71)
        self.assertEqual(out["quantization"][1]["zigzag"][-1], 63)

    def test_truncation(self):
        for bad in (b"", b"\xff\xd8", b"\xff\xd8\xff\xdb\x00\x80",
                    b"\xff\xd8" + segment(0xdb, b"\x00\x01")):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                jpeg_header(bad)

    def test_cpp_trigger_domains(self):
        base = 0x3004
        data = bytearray(base + 0x7500)
        data[:4] = b"\x7fELF"
        data[base + 0x13f0] = 1
        struct.pack_into("<ff", data, base + 0x13f4 + 5 * 0x9b0, 16., 32.)
        struct.pack_into("<ii", data, base + 0x6fc8 + 5 * 0xe0, 100, 200)
        out = cpp_thresholds(data)
        self.assertEqual(out["ASF"]["points"][5]["values"], (16.,32.))
        self.assertEqual(out["WNR"]["points"][5]["values"], (100,200))
        data[base + 0x13f0] = 2
        with self.assertRaises(ValueError):
            cpp_thresholds(data)


if __name__ == "__main__":
    unittest.main(verbosity=2)
