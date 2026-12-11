"""Porównuje wyniki funkcji C z utrwalonymi wyjściami oryginalnego ARM."""
import hashlib
import json
import os
from pathlib import Path
import struct
import subprocess
import unittest

DRIVER = Path(__file__).resolve().parents[1]
WORK = DRIVER.parents[1]


class NativeData(unittest.TestCase):
    def test_gamma_both_sensors(self):
        base = WORK / "camera-parity-20261113/gamma"
        oracle = json.loads((base / "stock-gamma-original-oracle.json").read_text())
        for profile, row in enumerate(oracle["sensors"]):
            for case in row["fixture_exposure_indices"]:
                with self.subTest(sensor=profile, index=case["index"]):
                    output = subprocess.check_output([DRIVER / "build/test_gamma_base", str(profile), str(case["index"])])
                    self.assertEqual(len(output), 1536)
                    self.assertEqual(hashlib.sha256(output).hexdigest(), case["curves_sha256"])

    def test_ltm_profiles(self):
        base = WORK / "camera-parity-20261113/full-plan/r01-ltm-tuning-20261123/ltm-tuning.json"
        refs = json.loads(base.read_text())["windows_sensors"]["rear"]
        lib = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
        for name in ("snapshot", "default_video"):
            original = (lib / f"libchromatix_mot_imx230_{name}.so").read_bytes()[0x3004:0x11858]
            self.assertEqual(len(original), 0xe854)
            expected = bytearray(original)
            struct.pack_into("<I", expected, 0x114a0 - 0x3004, refs["flag_B"]["value"])
            struct.pack_into("<f", expected, 0x114cc - 0x3004, refs["weight_A"]["value"])
            for key, off in (("A", 0x117b0), ("B", 0x114d4)):
                begin = off - 0x3004
                expected[begin:begin + 0x34] = bytes.fromhex(refs["sets"][key]["raw_0x94_hex"])[:0x34]
            for mode, reference in (("0", original), ("1", expected), ("bad", original)):
                with self.subTest(name=name, mode=mode):
                    output = subprocess.check_output([DRIVER / f"build/test_ltm_{name}"],
                                                     env={**os.environ, "TALKMAN_LTM_TEST": mode})
                    self.assertEqual(output, reference)


if __name__ == "__main__":
    unittest.main(verbosity=2)
