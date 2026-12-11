"""Tests for the read-only Phase 1 audit under Python isolated mode."""
import hashlib
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest


HERE = Path(__file__).resolve().parent
BACKUPS = HERE.parents[1] / "flash-12l-20261126"
LATEST = BACKUPS / "modem-efs-20261207"
OLDER = BACKUPS / "modem-efs-20261206"
NAMES = ("modemst1.img", "modemst2.img", "fsg.img", "fsc.img")


def run_audit(backup, *args):
    return subprocess.run(
        [sys.executable, "-I", str(HERE / "audit.py"), str(backup), *map(str, args)],
        capture_output=True, text=True, check=False,
    )


def rmts_image(image_id, marker, payload=b""):
    data = bytearray(0x200000)
    # Documented MBN v3 field layout with a one-sector IMGEFS header.
    struct.pack_into("<10I", data, 0, image_id, 3, 472, 0x1000,
                     0x17FE00, 0x17FE00, 0x180E00, 0, 0x180E00, 0)
    data[0x28:0x2F] = marker
    data[0x200:0x200 + len(payload)] = payload
    return bytes(data)


def fixture(root, images):
    hashes = []
    for name, image in zip(NAMES, images, strict=True):
        (root / name).write_bytes(image)
        hashes.append(hashlib.sha256(image).hexdigest())
    (root / "SHA256SUMS").write_text(
        "".join(f"{digest}  {name}\n" for name, digest in zip(NAMES, hashes)),
        encoding="ascii",
    )
    (root / "phone-sha.txt").write_text("\n".join(hashes) + "\n", encoding="ascii")


class AuditTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.images = [rmts_image(16, b"IMGEFS1"), rmts_image(17, b"IMGEFS2"),
                       rmts_image(20, b"IMGEFSG"), bytes(0x100000)]

    def test_synthetic_superblock_and_item_strings_cannot_open_gate(self):
        # A synthetic plaintext EFS2 header prefix per dumpefs2 super.py.
        # It deliberately does not serve as a mountable filesystem fixture.
        superblock = struct.pack("<IHH8sIII", 0x53000000, 0x24, 1, b"EFSSuper",
                                 16, 512, 16)
        # Even every approved item name plus the expected bytes is insufficient.
        payload = superblock + (
            b"IMS_enable\x00voice_domain_pref\x00sms_domain_pref\x00"
            b"ims_operation_mode\x02 PRIVATE_SYNTHETIC_IDENTIFIER"
        )
        self.images[0] = rmts_image(16, b"IMGEFS1", payload)
        fixture(self.root, self.images)
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("raw_efs2_magic_count=1", result.stdout)
        self.assertIn("approved_item_names_found=4/4", result.stdout)
        self.assertIn("phase1=BLOCKED", result.stdout)
        self.assertNotIn("PRIVATE_SYNTHETIC_IDENTIFIER", result.stdout)
        self.assertFalse(list(self.root.rglob("*.new")))

    def test_wrong_mirror_slot_marker(self):
        self.images[0] = rmts_image(17, b"IMGEFS2")
        fixture(self.root, self.images)
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("IMGEFS slot", result.stderr)

    def test_synthetic_crypto_trailer_is_reported_without_bytes(self):
        private_tag = b"PRIVATE_SYNTHETIC_TAG".ljust(32, b"!")
        trailer = private_tag + b"\x01" + b"V" * 16 + bytes(15)
        self.images[0] = rmts_image(16, b"IMGEFS1", b"C" * 448 + trailer)
        fixture(self.root, self.images)
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("rmts_superblock_crypto_trailer=matches_layout", result.stdout)
        self.assertNotIn(private_tag.decode("ascii"), result.stdout)

    def test_payload_range_outside_image(self):
        header = bytearray(self.images[0])
        struct.pack_into("<II", header, 0x10, len(header), len(header))
        self.images[0] = bytes(header)
        fixture(self.root, self.images)
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("payload range", result.stderr)

    def test_truncated_partition_even_with_updated_manifest(self):
        self.images[0] = self.images[0][:-512]
        fixture(self.root, self.images)
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("unexpected file size", result.stderr)

    def test_hash_mismatch(self):
        fixture(self.root, self.images)
        (self.root / NAMES[0]).write_bytes(self.images[1])
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("SHA-256 mismatch", result.stderr)

    def test_recorded_phone_hash_mismatch(self):
        fixture(self.root, self.images)
        recorded = self.root / "phone-sha.txt"
        recorded.write_text("0" * 64 + "\n" + recorded.read_text().split("\n", 1)[1])
        result = run_audit(self.root)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("recorded readback mismatch", result.stderr)

    def test_backup_from_7_december_against_6_december(self):
        result = run_audit(LATEST, "--older", OLDER)
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertEqual(result.stdout.count("recorded_phone_readback=4/4"), 2)
        self.assertEqual(result.stdout.count("raw_efs2_magic_count=0"), 3)
        self.assertEqual(result.stdout.count("approved_item_names_found=0/4"), 3)
        self.assertEqual(
            result.stdout.count("rmts_superblock_crypto_trailer=matches_layout"), 3
        )
        self.assertIn("modemst1.img changed_sectors=3072 ranges=[0x0,0x180000)", result.stdout)
        self.assertIn("modemst2.img changed_sectors=3072 ranges=[0x0,0x180000)", result.stdout)
        self.assertIn("mirror_current=unknown", result.stdout)
        self.assertIn("diag_cross_check=unavailable", result.stdout)
        self.assertIn("phase2=NOT_RUN", result.stdout)


if __name__ == "__main__":
    unittest.main()
