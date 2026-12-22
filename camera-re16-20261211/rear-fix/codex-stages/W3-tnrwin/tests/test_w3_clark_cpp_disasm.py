#!/usr/bin/env python3
"""Verify the exact binary root-cause instructions in Clark libmmcamera2_cpp_module.so
and phone evidence in X6h-tnrwin.logcat.txt."""
import subprocess
from pathlib import Path

WORK = Path(__file__).resolve().parents[5]
OBJDUMP = WORK / "android-19/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-objdump"
CPP_SO = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_cpp_module.so"
LOGCAT = WORK / "camera-re16-20261211/phone/X6h-tnrwin.logcat.txt"


def disasm(start, stop):
    return subprocess.check_output(
        [str(OBJDUMP), "-d", f"--start-address={hex(start)}", f"--stop-address={hex(stop)}", str(CPP_SO)],
        text=True,
    )


def main():
    # 1. cpp_module_notify_add_stream: CAM_QCOM_FEATURE_CPP_TNR (0x20000) -> [r6+0x1100]=1 and [r6+0x31f8]=0
    d1 = disasm(0x7d5c, 0x7d98)
    assert "tst.w\tr1, #131072" in d1 and "0x20000" in d1, d1
    assert "movw\tr0, #12792" in d1 and "0x31f8" in d1, d1

    # 2. cpp_params_create_frame_info: checks [sl+0x1108] (uv_upsample_enable) AND [sl+0x31f8] (0 when TNR=1)
    #    and skips 0x18c0a..0x18c4e (UV 2x2 upsampling) via cbz r1, 18c50!
    d2 = disasm(0x18bfe, 0x18c52)
    assert "18c02:\tb329      \tcbz\tr1, 18c50" in d2, d2
    assert "18c08:\tb311      \tcbz\tr1, 18c50" in d2, d2
    assert "18c18:\t0849      \tlsrs\tr1, r1, #1" in d2, d2

    # 3. cpp_hw_params_update_cds_info: switches 4CC from NV12/NV21 to NV14/NV41 when [r0+0x31f8]==0 & CDS=1
    d3 = disasm(0x197da, 0x19824)
    assert "0x31f8" in d3 and "0x3431" in d3 and "0x3134" in d3, d3

    # 4. Phone evidence from X6h-tnrwin.logcat.txt
    txt = LOGCAT.read_text(errors="replace")
    assert "RE16_TNRWIN_HAL3 cam=0 stream=0 type=1 mask=0x2068e" in txt
    assert "iface_util_set_cds_mode: set HAL CDS mode = 2" in txt
    assert "EXECUTE AXI updating!! curr enb = 0, request enb = 1" in txt
    assert "plane[1]: width = 720, height = 270" in txt
    assert "chromatix_lib_name[4] = libchromatix_mot_imx230_cpp_snapshot.so" in txt
    assert "RE16_TNRWIN sensor=0AEACA05" not in txt

    print("PASS [W3-ROOTCAUSE] Clark CPP 1.8 CDS+TNR skip (0x7d62/0x18c08/0x197f8) and X6h-tnrwin phone log verified")


if __name__ == "__main__":
    main()
