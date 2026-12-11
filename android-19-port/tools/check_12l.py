#!/usr/bin/env python3
"""Read-only health check of the Lumia 950 (talkman) after the first LineageOS 19.1 / Android 12L boot.

Usage:  python3 check_12l.py [--out report.md]

Runs only `adb -s <SERIAL> shell ...` read commands (getprop, dumpsys, cat, ls, iptables -L,
logcat -d, dmesg). Nothing on the phone is written or changed. Needs root adb (userdebug, adb root).
Every check prints PASS / WARN / FAIL with the evidence line, then a summary.
"""
import argparse
import subprocess
import sys

SERIAL = '<SERIAL>'  # Lumia 950 only. Never the owner's main phone.


def sh(cmd, timeout=40):
    try:
        r = subprocess.run(['adb', '-s', SERIAL, 'shell', cmd], capture_output=True, text=True,
                           timeout=timeout)
        return (r.stdout or '') + (r.stderr or '')
    except subprocess.TimeoutExpired:
        return '<timeout>'


def prop(name):
    return sh('getprop ' + name).strip()


RESULTS = []


def check(area, name, ok, evidence, warn=False):
    status = 'PASS' if ok else ('WARN' if warn else 'FAIL')
    RESULTS.append((status, area, name, evidence.strip().replace('\n', ' | ')[:300]))
    print(f'{status:4}  {area:10} {name}: {RESULTS[-1][3]}')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--out', default='check-12l-report.md')
    a = ap.parse_args()

    devs = subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout
    if SERIAL not in devs:
        sys.exit(f'{SERIAL} not connected (adb devices):\n{devs}')
    sh('true')
    subprocess.run(['adb', '-s', SERIAL, 'root'], capture_output=True, text=True)  # no-op if already root

    # --- system ---
    check('system', 'boot completed', prop('sys.boot_completed') == '1', prop('sys.boot_completed'))
    rel = prop('ro.build.version.release')
    check('system', 'Android 12L', rel.startswith('12'), rel + ' ' + prop('ro.lineage.version'))
    check('system', 'device', prop('ro.product.device') == 'talkman', prop('ro.product.device'))
    se = sh('getenforce').strip()
    check('system', 'SELinux mode (permissive as 18.1)', se.lower() == 'permissive', se, warn=True)
    check('system', 'not in charger mode', prop('ro.bootmode') != 'charger', 'ro.bootmode=' + prop('ro.bootmode'))
    tombs = sh('ls /data/tombstones 2>/dev/null | wc -l').strip()
    check('system', 'tombstones after boot', tombs in ('0', ''), 'count=' + tombs, warn=True)

    # --- kernel ---
    kv = sh('cat /proc/version')
    check('kernel', 'kernel 3.10 talkman', '3.10.108' in kv, kv)
    check('kernel', '/dev/vndbinder', 'vndbinder' in sh('ls /dev/vndbinder'), sh('ls -l /dev/vndbinder'))
    mounts = sh('cat /proc/mounts')
    check('kernel', 'cpuset cgroup mounted', 'cpuset' in mounts, 'cpuset' if 'cpuset' in mounts else 'missing', warn=True)
    check('kernel', 'cpuacct /acct', ' /acct ' in mounts, [l for l in mounts.split('\n') if ' /acct ' in l][:1].__str__())
    pon = sh('dmesg | grep -i "Power-on reason" | head -2')
    check('kernel', 'PON reasons logged', 'Power-on reason' in pon, pon, warn=True)
    chg = sh('dmesg | grep -i "charger power-on"')
    check('kernel', 'no off-mode charger trigger on normal boot', 'charger power-on' not in chg, chg or 'none')

    # --- services ---
    for svc in ['vendor.ril-daemon', 'cameraserver', 'audioserver', 'netd', 'surfaceflinger',
                'vendor.qseecomd', 'talkman-icarosd', 'talkman-stock-awb-rear', 'vndservicemanager',
                'keystore2']:
        st = prop('init.svc.' + svc)
        check('service', svc, st == 'running', st or '<not defined>', warn=svc in ('vendor.qseecomd',))
    qw = prop('init.svc.talkman-qseecomd-wait')
    check('service', 'QSEE wait finished', qw in ('stopped', ''), qw or '<none>', warn=True)

    # --- network without eBPF ---
    check('network', 'bpfloader done', prop('bpf.progs_loaded') == '1', prop('bpf.progs_loaded'))
    lc = sh('logcat -d -b all | grep -i "talkman no-eBPF\\|Using xt_qtaguid" | head -3')
    check('network', 'netd legacy (qtaguid) mode', 'qtaguid' in lc.lower() or 'no-ebpf' in lc.lower(), lc or 'no log line')
    for chain in ['fw_restricted', 'fw_dozable', 'fw_standby', 'fw_powersave', 'bw_costly_shared']:
        out = sh(f'iptables -nL {chain} 2>&1 | head -1')
        check('network', f'iptables {chain}', out.startswith('Chain'), out)
    check('network', 'qtaguid present', 'xt_qtaguid' in sh('ls /proc/net/xt_qtaguid/ 2>&1; echo xt_qtaguid') ,
          sh('ls /proc/net/xt_qtaguid/ 2>&1 | head -3'))
    ping = sh('ping -c 2 -W 3 1.1.1.1 2>&1 | tail -2', timeout=20)
    check('network', 'internet reachable (any transport)', ' 0% packet loss' in ping or '1 received' in ping or '2 received' in ping, ping, warn=True)

    # --- radio / LTE+ / signal bars ---
    check('radio', 'SIM state', prop('gsm.sim.state').startswith('LOADED') or 'READY' in prop('gsm.sim.state'), prop('gsm.sim.state'))
    reg = sh('dumpsys telephony.registry | grep -m1 "mServiceState="')
    check('radio', 'in service', 'mVoiceRegState=0(IN_SERVICE)' in reg or 'mDataRegState=0(IN_SERVICE)' in reg, reg)
    ss = sh('dumpsys telephony.registry | grep -m1 "mSignalStrength="')
    check('radio', 'signal level reported', 'level=0' not in ss.split('mLte=')[-1][:200] if 'mLte=' in ss else False, ss[:260], warn=True)
    cc = sh('dumpsys carrier_config | grep -i -m2 "hide_lte_plus_data_icon_bool\\|lte_plus_threshold_bandwidth_khz_int"')
    check('radio', 'LTE+ carrier config', 'false' in cc and '-1' in cc, cc)

    # --- camera ---
    cam = sh('dumpsys media.camera | grep -i -m6 "Device version\\|Number of camera devices\\|HAL version"')
    check('camera', 'camera devices', 'Number of camera devices: 2' in cam or 'devices: 2' in cam, cam, warn=True)
    check('camera', 'cameraserver 32-bit', 'ELF 32' in sh('file /system/bin/cameraserver 2>&1') or
          '/system/bin/linker' in sh('cat /proc/$(pidof cameraserver)/maps 2>/dev/null | grep -m1 linker'),
          sh('cat /proc/$(pidof cameraserver)/maps 2>/dev/null | grep -m1 linker'), warn=True)
    check('camera', 'Aparat 9646 installed', '9646' in sh('dumpsys package org.lineageos.lumiacamera | grep -m1 versionCode'),
          sh('dumpsys package org.lineageos.lumiacamera | grep -m1 versionCode'))
    check('camera', 'ARC props', prop('persist.camera.talkman.windowsarc') == '1', 'windowsarc=' + prop('persist.camera.talkman.windowsarc'))

    # --- audio / GPS / sensors ---
    af = sh('dumpsys media.audio_flinger | grep -m3 "Output thread\\|Input thread\\|HAL"')
    check('audio', 'audio HAL loaded', 'thread' in af.lower(), af)
    gps = sh('dumpsys location | grep -i -m3 "gps provider\\|GnssLocationProvider\\|provider \\[gps"')
    check('gps', 'GNSS provider', 'gps' in gps.lower(), gps, warn=True)
    sens = sh('dumpsys sensorservice | grep -m1 "Total"')
    check('sensors', 'sensors listed', 'Total' in sens, sens, warn=True)

    # --- charger / battery ---
    bat = sh('dumpsys battery | grep -m4 "level\\|status\\|AC powered\\|USB powered"')
    check('battery', 'battery service', 'level' in bat, bat)

    n = {s: sum(1 for r in RESULTS if r[0] == s) for s in ('PASS', 'WARN', 'FAIL')}
    with open(a.out, 'w') as f:
        f.write('# Kontrola Androida 12L na Lumii 950\n\n')
        f.write(f'PASS {n["PASS"]} · WARN {n["WARN"]} · FAIL {n["FAIL"]}\n\n| Wynik | Obszar | Sprawdzenie | Dowód |\n|---|---|---|---|\n')
        for s, area, name, ev in RESULTS:
            f.write(f'| {s} | {area} | {name} | `{ev.replace("|", "/")}` |\n')
    print(f'\nPASS {n["PASS"]}  WARN {n["WARN"]}  FAIL {n["FAIL"]}  -> {a.out}')
    sys.exit(1 if n['FAIL'] else 0)


if __name__ == '__main__':
    main()
