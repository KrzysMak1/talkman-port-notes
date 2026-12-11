from contextlib import redirect_stdout
import hashlib
import io
from pathlib import Path
import tempfile
import unittest

from offline import backup_images, candidate, compare, efs_report, generated_profile, pdc_labels, SAFE_VALUES, WFC_PATHS


class OfflineTests(unittest.TestCase):
    def test_profile(self):
        plan = generated_profile()
        self.assertFalse(plan["write_ready"])
        rows = {row["path"]: row for row in plan["files"]}
        self.assertEqual(len(rows), len(plan["files"]))
        for path, value in SAFE_VALUES.items():
            self.assertEqual(rows[path]["candidate_hex"], value.hex())
        self.assertTrue(WFC_PATHS <= rows.keys())
        for row in rows.values():
            payload = bytes.fromhex(row["candidate_hex"])
            for prohibited in (b"one.att.net", b"155.165.125.199", b"nxtgenphone",
                               b"23433,23430", b"simservs.ngn.etsi.org"):
                self.assertNotIn(prohibited, payload)
            self.assertEqual(row["candidate_sha256"], hashlib.sha256(payload).hexdigest())
            self.assertEqual(row["old_state"], "unknown")
        self.assertGreaterEqual(plan["catalogue"]["matching_prefix_pairs"], 30)

    def test_unverified_source_and_unknown_old_fail_closed(self):
        with self.assertRaises(ValueError):
            candidate("/nv/item_files/ims/IMS_enable", b"\x00\x01")
        with self.assertRaises(ValueError):
            candidate("/nv/item_files/ims/qp_ims_reg_config", b"\x07" + bytes(405))
        self.assertTrue(all("old=unknown" in line for line in compare(generated_profile())))

    def test_redact_and_reject_unexpected_old_paths(self):
        plan = generated_profile()
        path = "/nv/item_files/ims/IMS_enable"
        rows = {path: {"state": "present", "hex": "01"}}
        self.assertTrue(any("old=01 " in line for line in compare(plan, rows)))
        long_path = "/nv/item_files/ims/qp_ims_sms_config"
        rows = {long_path: {"state": "present", "hex": "0123456789abcdef"}}
        self.assertFalse(any("0123456789abcdef" in line for line in compare(plan, rows)))
        self.assertTrue(any("old=present:8B:sha256=" in line for line in compare(plan, rows)))
        with self.assertRaises(ValueError):
            list(compare(plan, {"../../IMEI": {"state": "absent"}}))

    def test_efs_transcript(self):
        plan = generated_profile()
        path = "/nv/item_files/ims/IMS_enable"
        digest = hashlib.sha256(bytes([1])).hexdigest()
        report = (f"EFS path={path}\n"
                  f"  state=present bytes=1 leading_07=0 sha256={digest} value=01\n")
        rows = efs_report(plan, report)
        self.assertIn(f"{path} old=01 new=01 comparison=equal", compare(plan, rows))
        with self.assertRaises(ValueError):
            efs_report(plan, report + report)
        with self.assertRaises(ValueError):
            efs_report(plan, report.replace("value=01", "value=02"))

    def test_pdc_catalogue_lookup(self):
        label = "mcfg_sw/generic/common/row/gen_3gpp/mcfg_sw.mbn"
        value = label.encode() + b"\0"
        report = f"  active len={len(value)} sha256={hashlib.sha256(value).hexdigest()}\n"
        with redirect_stdout(io.StringIO()) as output:
            pdc_labels(report)
        self.assertIn(f"catalogue={label}", output.getvalue())

    def test_backup_manifest(self):
        # The fixture contains no private data and needs no device.
        with tempfile.TemporaryDirectory(dir=Path(__file__).parent) as directory:
            base = Path(directory)
            lines = []
            for name in ("modemst1", "modemst2", "fsg", "fsc"):
                data = name.encode()
                filename = name + ".img"
                (base / filename).write_bytes(data)
                lines.append(f"{hashlib.sha256(data).hexdigest()}  {filename}\n")
            manifest = base / "SHA256SUMS"
            manifest.write_text("".join(lines))
            self.assertEqual(len(backup_images(base)), 4)
            (base / "modemst1.img").write_bytes(b"corrupt")
            with self.assertRaises(ValueError):
                backup_images(base)
            manifest.write_text(lines[0] * 4)
            with self.assertRaises(ValueError):
                backup_images(base)


if __name__ == "__main__":
    unittest.main()
