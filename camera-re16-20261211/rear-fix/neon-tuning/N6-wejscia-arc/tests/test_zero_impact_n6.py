#!/usr/bin/env python3
"""N6/N6b static zero-impact and pending-patch verification."""
import hashlib
import re
import subprocess
import sys
from pathlib import Path

N6 = Path(__file__).resolve().parents[1]
WORK = N6.parents[3]
DEV = WORK / 'android-19/device/msft/talkman'
OUT = WORK / 'android-19/out/target/product/talkman'

fails = []
def check(cond, msg):
    print(('  ok   ' if cond else '  FAIL ') + msg)
    if not cond:
        fails.append(msg)

# 1. Default props remain 0
for pf in (DEV / 'vendor.prop', DEV / 'system.prop'):
    txt = pf.read_text() if pf.exists() else ''
    check(not re.search(r'(?m)^persist\.vendor\.camera\.talkman\.re16\.arcwin1to1=[^0]', txt),
          f'{pf.name}: arcwin1to1 not enabled by default')

# 2. All new N6 paths are strictly gated by ARC_WIN1TO1_PROP
lsc = (DEV / 'camera/windows_lsc/lsc_isp_bridge.c').read_text()
check('if(prop(ARC_WIN1TO1_PROP)){' in lsc, 'lsc_isp_bridge.c: live LSC publisher gated by ARC_WIN1TO1_PROP')

ack = (DEV / 'camera/sensor_ack/sensor_ack.c').read_text()
check('win1to1_on=__system_property_get(ARC_WIN1TO1_PROP' in ack and 'if(win1to1_on&&' in ack,
      'sensor_ack.c: SOF-ACK ring gated by ARC_WIN1TO1_PROP')

obs = (DEV / 'camera/windows_gamma/isp_ioctl_observer.c').read_text()
check('win1to1=__system_property_get(ARC_WIN1TO1_PROP' in obs,
      'isp_ioctl_observer.c: PIX hook gated by ARC_WIN1TO1_PROP')

hal = (DEV / 'camera/QCamera2/HAL3/talkman_arc_hal.cpp').read_text()
check('if (!talkmanArcWin1to1Enabled())\n        return;' in hal,
      'talkman_arc_hal.cpp: PublishFrameV2 returns immediately when prop=0')

dsrc = (DEV / 'camera/windows_arc/talkman_icarosd.c').read_text()
check('!prop_on(ARC_WIN1TO1_PROP)' in dsrc,
      'talkman_icarosd.c: stock-exec preserved when all re16.* == 0')
check('((prop_on(ARC_FRAME_PROP)||prop_on(ARC_RAW_LSC_PROP))<<5)|(prop_on(ARC_WIN1TO1_PROP)<<6)' in dsrc,
      'talkman_icarosd.c: v6 bit 6 exclusively for ARC_WIN1TO1_PROP (bit 5 stays F8)')

wprot = (DEV / 'camera/windows_arc/talkman_arc_worker_protocol.h').read_text()
check('sizeof(struct arc_worker_job) == 168' in wprot and 'sizeof(struct arc_worker_job_v2) == 184' in wprot,
      'talkman_arc_worker_protocol.h: v1=168 B preserved, v2=184 B versioned')

# 3. Direct analyzer binary untouched (100803b4a73a0792)
da = OUT / 'vendor/bin/talkman-icaros-direct-analyzer'
da_sha = hashlib.sha256(da.read_bytes()).hexdigest()[:16]
check(da_sha == '100803b4a73a0792', f'talkman-icaros-direct-analyzer SHA preserved ({da_sha})')

# 4. Pending patches apply cleanly with zero fuzz + check N6b patch invariants
p_apk = (N6 / 'pending/opencamera-arcwin1to1.patch').read_text()
check('queryFrontStrictMatchAsync' in p_apk and 'if ((features & 128) != 0) strictRawMatch = true;' in p_apk and '& 127' in p_apk,
      'pending/opencamera-arcwin1to1.patch: own bit 128 and front strictRawMatch-only without clearing arcstill')
r1 = subprocess.run(['patch', '--dry-run', '-F0', '-p1', '-d', str(WORK / 'publish-prep/repos/talkman_camera_app')],
                    input=p_apk.encode(), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
check(r1.returncode == 0, 'pending/opencamera-arcwin1to1.patch dry-run -F0 PASS')

p_kern = (N6 / 'pending/kernel-cci-sof-ack.patch').read_text()
check('module_param_cb(talkman_cci_ack_last' in p_kern and 'ktime_to_ns(ktime_get())' in p_kern,
      'pending/kernel-cci-sof-ack.patch: exports talkman_cci_ack_last and uses Linux 3.10 ktime_to_ns(ktime_get())')
r2_fwd = subprocess.run(['patch', '--dry-run', '-F0', '-p1', '-d', str(WORK / 'android-19/kernel/mmo/msm8994')],
                        input=p_kern.encode(), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
r2_rev = subprocess.run(['patch', '-R', '--dry-run', '-F0', '-p1', '-d', str(WORK / 'android-19/kernel/mmo/msm8994')],
                        input=p_kern.encode(), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
check(r2_fwd.returncode == 0 or r2_rev.returncode == 0,
      'pending/kernel-cci-sof-ack.patch dry-run -F0 PASS (pending or already applied cleanly in W1)')

print('FAILED' if fails else 'PASS_N6_ZERO_IMPACT')
sys.exit(1 if fails else 0)
