#!/usr/bin/env python3
"""N5b #1 static zero-impact guarantee: with re16.arcworker=0 and re16.zsl=0 the
N5 additions must perform no sysfs write and no property write.

Checks (source/rc level; the dynamic counterpart is test_daemon_e2e.py [8]):
  * every `on property:` action in init.talkman.camera.rc that writes
    scaling_min_freq / min_pwrlevel is gated by arcworker=1 && arcboost=..., or by
    arcboost=1 (which is only ever set while arcworker=1), never by arcworker=* / arcboost=0 alone;
  * the 1->0 reset trigger needs arcboost=1 (cannot fire at boot or when arcboost=0/unset);
  * talkman-icarosd.rc has no arcboost / min_freq / pwrlevel action;
  * talkman_icarosd.c: the startup reset is gated; no bare set_arc_boost(0) / set_sys_prop(arcboost);
  * wmgr_set_boost_prop(0) and wmgr_startup_reset_boost() are gated by arcworker or arcboost;
  * HAL3: ZSL entry points return before touching state when re16.zsl=0.
"""
import re
import sys
from pathlib import Path

work = Path(__file__).resolve().parents[5]
dev = work / 'android-19/device/msft/talkman'
rc = (dev / 'rootdir/etc/init.talkman.camera.rc').read_text()
drc = (dev / 'camera/windows_arc/talkman-icarosd.rc').read_text()
mgr = (dev / 'camera/windows_arc/talkman_arc_worker_mgr.inc').read_text()
dsrc = (dev / 'camera/windows_arc/talkman_icarosd.c').read_text()
hal = (dev / 'camera/QCamera2/HAL3/talkman_arc_hal.cpp').read_text()

fails = []
def check(cond, msg):
    print(('  ok   ' if cond else '  FAIL ') + msg)
    if not cond:
        fails.append(msg)

# --- init.talkman.camera.rc ------------------------------------------------
blocks = re.split(r'(?m)^(?=on )', rc)
guarded = 0
for b in blocks:
    if not re.search(r'scaling_min_freq|min_pwrlevel', b):
        continue
    head = b.splitlines()[0]
    if 'arcworker' not in head and 'arcboost' not in head:
        continue  # pre-existing non-N5 trigger (e.g. re16.camcpu), unchanged
    ok = ('arcboost=1' in head) or ('re16.arcworker=1' in head and 'arcboost=0' in head)
    # a bare arcworker=* / arcboost=0 trigger must never write sysfs
    check(ok, f'rc trigger gated: {head}')
    guarded += 1
check(guarded >= 4, f'rc has {guarded} gated ARC sysfs triggers')
check(not re.search(r'(?m)^on property:persist\.vendor\.camera\.talkman\.re16\.arcworker=\*', rc),
      'rc: no ungated arcworker=* trigger')
check(not re.search(r'(?m)^on property:vendor\.camera\.talkman\.arcboost=0\s*$', rc),
      'rc: no bare arcboost=0 trigger')
check(not re.search(r'(?m)^on (boot|early-boot|post-fs-data|init|late-init|fs|post-fs)\b[^\n]*\n(?:[ \t]+[^\n]*\n)*?[ \t]+write [^\n]*(scaling_min_freq 1248000|min_pwrlevel 2)', rc),
      'rc: no boot-time boost write')
for m in re.finditer(r'(?m)^on property:persist\.vendor\.camera\.talkman\.re16\.arcworker=0[^\n]*', rc):
    check('arcboost=1' in m.group(0), f'rc 1->0 reset requires arcboost=1: {m.group(0)}')

# --- talkman-icarosd.rc ------------------------------------------------------
check('arcboost' not in drc and 'scaling_min_freq' not in drc and 'min_pwrlevel' not in drc,
      'talkman-icarosd.rc: no arcboost/sysfs actions (no unconditional onrestart setprop)')

# --- daemon ----------------------------------------------------------------
check('set_arc_boost(' not in dsrc, 'talkman_icarosd.c: no bare set_arc_boost() call')
check(not re.search(r'set_sys_prop\(\s*ARC_BOOST_STATE_PROP', dsrc), 'talkman_icarosd.c: no direct arcboost write')
m = re.search(r'static void wmgr_startup_reset_boost\(void\)\s*\{(.*?)\n\}', mgr, re.S)
check(bool(m) and 'prop_on(ARC_WORKER_PROP)' in m.group(1) and 'prop_on(ARC_BOOST_STATE_PROP)' in m.group(1),
      'wmgr_startup_reset_boost gated by arcworker/arcboost')
m = re.search(r'static void wmgr_set_boost_prop\(int enable.*?\n\}', mgr, re.S)
check(bool(m) and 'else if (prop_on(ARC_WORKER_PROP) || prop_on(ARC_BOOST_STATE_PROP))' in m.group(0),
      'wmgr_set_boost_prop(0) gated by arcworker/arcboost')
sets = [l for l in mgr.splitlines() if 'set_sys_prop(' in l and 'static int set_sys_prop' not in l]
check(all('ARC_BOOST_STATE_PROP' in l for l in sets) and len(sets) == 3, f'only 3 arcboost writes in mgr ({len(sets)})')
check('wmgr_startup_reset_boost();' in dsrc and 'prop_on(ARC_WORKER_PROP)' in dsrc,
      'daemon calls the gated startup reset; stock exec still taken when all re16.* = 0')

# --- HAL3 ZSL --------------------------------------------------------------
m = re.search(r'bool talkmanZslEnabled\(uint32_t camera\)\s*\{(.*?)\n\}', hal, re.S)
check(bool(m) and 'talkmanZslProp()' in m.group(1), 'talkmanZslEnabled depends on re16.zsl prop')
check('const bool zslEnabled = talkmanZslEnabled(reqCamera);' in hal and
      'if (zslEnabled) {' in hal.split('int talkmanArcApply(')[1],
      'talkmanArcApply: ZSL branch only for matching camera and re16.zsl>0')
check('wmgr_init_signals(supervise)' in dsrc and 'if (!enabled) return signal(SIGCHLD, SIG_IGN)' in mgr,
      'F11: disabled daemon retains automatic SIGCHLD reaping and default SIGTERM')

print('FAILED' if fails else 'PASS_N5B_ZERO_IMPACT_STATIC')
sys.exit(1 if fails else 0)
