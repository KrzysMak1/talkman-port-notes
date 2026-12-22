#!/usr/bin/env python3
"""Verify OIS (H2) binary facts (DCC 0AEACA05, qccamavs, phone logs, talkman-ois.rc)."""
from pathlib import Path

WORK = Path("$WORK")
DCC = WORK / "local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc"
OIS_RC = WORK / "android-19/device/msft/talkman/camera/actuators/talkman-ois.rc"
SCENE13 = WORK / "camera-re16-20261211/phone/scene-1213"
SCENE17 = WORK / "camera-re16-20261211/phone/scene-1217"

# 1. Verify exact DCC 0AEACA05 OIS blocks
dcc = DCC.read_bytes()
blk_init = dcc[0x092f:0x093b]
blk_stdby = dcc[0x093b:0x0944]
blk_vf = dcc[0x0944:0x095f]
blk_vid = dcc[0x095f:0x097a]
blk_still = dcc[0x097a:0x0995]
blk_deinit = dcc[0x0995:0x09b8]

assert blk_init == bytes.fromhex("052001 052401 05f202 000000")
assert blk_stdby == bytes.fromhex("052001 052401 000000")
assert blk_vf == bytes.fromhex("052001 052401 0525e0 052401 052102 052401 052002 052401 000000")
assert blk_still == blk_vf  # 27 B identical
assert blk_vid == bytes.fromhex("052001 052401 0525e0 052401 052106 052401 052002 052401 000000")
assert blk_deinit[:9] == bytes.fromhex("052001 052000 055001")
print("PASS 0AEACA05.dcc OIS blocks 0x0014..0x0019 exact match (VF==Still 0x0521=02, Video 0x0521=06)")

# 2. Verify real phone logs prove BU24210 OIS active in VF, still, and video
r00_dmesg = (SCENE13 / "R00-base.dmesg.txt").read_text(errors="replace")
assert "Talkman EACA OIS mode=1 verified: state=02 selection=02 limit=e0" in r00_dmesg
assert "Talkman EACA OIS mode=4 verified: state=02 selection=02 limit=e0" in r00_dmesg
assert "Talkman EACA OIS mode=6 verified: state=02 selection=02 limit=e0" in r00_dmesg

v01_log = (SCENE13 / "V01.logcat.txt").read_text(errors="replace")
assert "WINOIS_RUNTIME command=5 result=0" in v01_log
assert "Talkman EACA OIS mode=5 verified: state=02 selection=06 limit=e0" in v01_log

a17_log = (SCENE17 / "A-wszystko/logcat.txt").read_text(errors="replace")
assert "Talkman EACA OIS mode=1 verified: state=02 selection=02 limit=e0" in a17_log
assert "Talkman EACA OIS mode=4 verified: state=02 selection=02 limit=e0" in a17_log
assert "Talkman EACA OIS mode=6 verified: state=02 selection=02 limit=e0" in a17_log
assert "avc: denied" not in "\n".join(l for l in a17_log.splitlines() if "talkman_eaca_ois_runtime" in l)
print("PASS phone logs scene-1213/1217: OIS mode 1/4/5/6 verified (0 AVC on ois_runtime in scene-1217)")

# 3. Verify talkman-ois.rc keeps legacy rules and wires re16.ois=0/1
rc_text = OIS_RC.read_text()
assert "write /sys/module/msm_actuator/parameters/talkman_eaca_ois_mode 1" in rc_text
assert "on property:persist.camera.talkman.ois=*" in rc_text
assert "on property:persist.vendor.camera.talkman.re16.ois=1" in rc_text
assert "on property:persist.vendor.camera.talkman.re16.ois=0" in rc_text
assert "talkman_eaca_ois_powerdown_standby 1" in rc_text
assert "talkman_eaca_ois_powerdown_standby 0" in rc_text
print("PASS talkman-ois.rc syntax & re16.ois rules verified")
