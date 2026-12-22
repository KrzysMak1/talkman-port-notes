#!/usr/bin/env python3
"""W3 ARM32 ELF verification for libchromatix_mot_imx230_cpp_snapshot.so and all 16 CPP profiles.

Verifies:
1. Stock Clark libchromatix_mot_imx230_cpp_snapshot.so has frozen chroma blend cB=[0,0,0,0]
   (weight_hw=16/16) and strong luma yB=[0.2]*4 (weight_hw=13/16) in all 6 rows.
2. Built W3 libchromatix_mot_imx230_cpp_snapshot.so:
   - re16.tnrwin=0: 0 bytes diff vs stock donor, 0 log lines (strict zero-impact).
   - re16.tnrwin=1: tnr_control=1, 6 rows == Windows 0AEACA05 TNR_s6 (identical to N1 gen_cpp_n1_data),
     logs RE16_TNRWIN sensor=0AEACA05 role=snapshot, bytes outside +0x7e7c..+0x83c0 unchanged.
   - re16.cppdyn=1 + re16.tnrwin=1: both ASF/WNR and TNR active together cleanly.
3. All other 15 built CPP ELFs keep exact N1 behavior (8 VF/video apply TNR, 7 other still/front-snapshot no-op).
"""
import importlib.util
import struct
import sys
from pathlib import Path

WORK = Path(__file__).resolve().parents[5]
N1_TESTS = WORK / "camera-re16-20261211/rear-fix/neon-tuning/N1/tests"
OUT = WORK / "android-19/out/target/product/talkman/vendor/lib"
PROP = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"

sys.path.insert(0, str(WORK / "camera-re16-20261211/.pylib"))
sys.path.insert(0, str(N1_TESTS))

import gen_cpp_n1_data as gencpp
import test_n1_partb as n1b

P_DYN = "persist.vendor.camera.talkman.re16.cppdyn"
P_TNR = "persist.vendor.camera.talkman.re16.tnrwin"


def main():
    # 1. Prove stock Clark cpp_snapshot has frozen chroma blend (cB == 0.0 -> weight=16/16)
    snap_donor = (PROP / "libchromatix_mot_imx230_cpp_snapshot.so").read_bytes()[0x3004:0x3004 + 0x884c]
    for r in range(6):
        row = struct.unpack_from("<56f", snap_donor, 0x7e80 + r * 0xe0)
        yb = row[44:48]
        cb = row[48:52]
        assert all(abs(x - 0.2) < 1e-6 for x in yb), (r, yb)
        assert all(abs(x - 0.0) < 1e-6 for x in cb), (r, cb)
    # Row 1 cbN[3] outlier in Clark snapshot
    row1 = struct.unpack_from("<56f", snap_donor, 0x7e80 + 1 * 0xe0)
    assert row1[19] > 20.0, row1[16:20]
    print("PASS [W3-STOCK-PROOF] Clark cpp_snapshot stock TNR has cB=0.0 (weight=16/16 frozen chroma), yB=0.2 (13/16), row1.cbN[3]=%.2f" % row1[19])

    # 2. Collect Windows Unicorn Path A reference tables
    r_asf, r_wnr, r_tnr, *_ = gencpp.collect_sensor(is_rear=True)
    f_asf, f_wnr, f_tnr, *_ = gencpp.collect_sensor(is_rear=False)
    r_asf_b, r_wnr_b, r_tnr_b = b"".join(r_asf), b"".join(r_wnr), b"".join(r_tnr)
    f_asf_b, f_wnr_b, f_tnr_b = b"".join(f_asf), b"".join(f_wnr), b"".join(f_tnr)

    # Confirm Windows 0AEACA05 TNR_s6 chroma/luma blends are well-behaved (not frozen)
    for r in range(6):
        wrow = struct.unpack_from("<56f", r_tnr_b, r * 0xe0)
        assert all(0.35 <= x <= 0.70 for x in wrow[44:48]), (r, wrow[44:48])
        assert all(0.35 <= x <= 0.80 for x in wrow[48:52]), (r, wrow[48:52])

    # 3. Execute all 16 built ARM32 CPP ELFs in Unicorn
    tnr_active_count = 0
    tnr_noop_count = 0
    for sensor, role, donor_role, is_video, is_front in n1b.CPP_PROFILES:
        name = f"libchromatix_{sensor}_cpp_{role}.so"
        so = OUT / name
        donor = (PROP / f"libchromatix_{sensor}_cpp_{donor_role}.so").read_bytes()[0x3004:0x3004 + 0x884c]
        exp_asf = f_asf_b if is_front else r_asf_b
        exp_wnr = f_wnr_b if is_front else r_wnr_b
        exp_tnr = f_tnr_b if is_front else r_tnr_b

        # Default off: zero-impact
        b0, l0 = n1b.load_arm32_elf(so, {}, 0x884c)
        assert b0 == donor and not l0, (name, "default off mismatch")

        # Invalid prop values: zero-impact
        b2, l2 = n1b.load_arm32_elf(so, {P_TNR: "2"}, 0x884c)
        assert b2 == donor and not l2, (name, "tnrwin=2 must be no-op")

        # tnrwin=1
        bt, lt = n1b.load_arm32_elf(so, {P_TNR: "1"}, 0x884c)
        expect_tnr = is_video or (not is_front and role == "snapshot")
        if expect_tnr:
            assert bt[0x7e7c] == 1, (name, "tnr_control != 1")
            assert bt[0x7e80:0x7e80 + 6 * 0xe0] == exp_tnr, (name, "TNR rows mismatch")
            assert bt[:0x7e7c] == donor[:0x7e7c] and bt[0x83c0:] == donor[0x83c0:], (name, "bytes outside TNR changed")
            assert any("RE16_TNRWIN" in fmt for _, fmt, _ in lt), (name, lt)
            tnr_active_count += 1
        else:
            assert bt == donor and not lt, (name, "unexpected TNR change on non-VF still/front-snapshot profile")
            tnr_noop_count += 1

        # Combined cppdyn=1 + tnrwin=1
        bb, lb = n1b.load_arm32_elf(so, {P_DYN: "1", P_TNR: "1"}, 0x884c)
        assert bb[0x13f4:0x13f4 + 6 * 0x9b0] == exp_asf, (name, "combined ASF mismatch")
        assert bb[0x6fc0:0x6fc0 + 6 * 0xe0] == exp_wnr, (name, "combined WNR mismatch")
        if expect_tnr:
            assert bb[0x7e7c] == 1 and bb[0x7e80:0x7e80 + 6 * 0xe0] == exp_tnr, (name, "combined TNR mismatch")
        else:
            assert bb[0x7e7c:0x83c0] == donor[0x7e7c:0x83c0], (name, "combined non-TNR mismatch")

    assert tnr_active_count == 9 and tnr_noop_count == 7, (tnr_active_count, tnr_noop_count)
    print(f"PASS [W3-ARM32-CPP] all 16 built CPP ELFs verified (tnr_active={tnr_active_count} incl. rear snapshot, noop={tnr_noop_count}, zero-impact=100%)")


if __name__ == "__main__":
    main()
