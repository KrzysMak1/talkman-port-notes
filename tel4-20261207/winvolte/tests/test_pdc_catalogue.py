import contextlib
import io
import unittest

from pdc_catalogue import ROOT, catalogue, digest, observations, replay


class CatalogueTest(unittest.TestCase):
    def setUp(self):
        self.profiles = catalogue(ROOT)
        self.row = "mcfg_sw/generic/common/row/gen_3gpp/mcfg_sw.mbn"

    def test_exact_path_id_matches_with_nul(self):
        raw = b"/modem_pr/mcfg/configs/" + self.row.encode("ascii") + b"\0"
        report = f"""PDC instance_arg=128 init_rc=0
PDC msg=0x22 type=1 sub=0
  ack=0
  active len={len(raw)} sha256={digest(raw)}
  pending absent_tlv
  indication=0
"""
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            replay(report, self.profiles)
        result = out.getvalue()
        self.assertIn("instance_arg=128 message=0x22 type=1 sub=0", result)
        self.assertIn(self.row, result)
        self.assertIn("items=4 ims=0 qp_ims=0", result)

    def test_incomplete_and_error_blocks(self):
        raw = self.row.encode("ascii")
        truncated = f"  active len={len(raw)} sha256={digest(raw)}"
        report = f"""PDC instance_arg=0 init_rc=0
PDC msg=0x22 type=1 sub=0
  ack=0
{truncated}
PDC msg=0x24 type=1 sub=-1
  ack=0
  list_count=1
  indication=-1
PDC release_rc=0"""
        self.assertEqual(list(observations(report)), [
            ((0, "22", "1", "0"), None), ((0, "24", "1", "-1"), None),
        ])

    def test_partial_name_is_not_a_pdc_id(self):
        raw = b"ROW_Gen_3GPP"
        report = f"""PDC instance_arg=128 init_rc=0
PDC msg=0x22 type=1 sub=0
  ack=0
  active len={len(raw)} sha256={digest(raw)}
  pending absent_tlv
  indication=0
"""
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            replay(report, self.profiles)
        self.assertIn("lokalna_sciezka=nieustalona", out.getvalue())

    def test_catalogue_count(self):
        self.assertEqual(sum(name.startswith("mcfg_sw/") for name in self.profiles), 20)


if __name__ == "__main__":
    unittest.main()
