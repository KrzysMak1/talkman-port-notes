#!/usr/bin/env python3
"""Pomiary v22 bez udziału właściciela (Claude, 6.12.2026).

Uruchamia serię smoke z narzędzia android_ab_series, rozszerzoną o zdjęcie z lampą ON,
dla podanej konfiguracji właściwości i parametrów jądra. Zbiera logcat i dmesg osobno
dla każdego przebiegu. Telefon: tylko <SERIAL>. Zdjęcia tylko w DCIM/LumiaCameraTest.

Użycie: measure_v22.py SESSION_DIR [prop=value ...] [sys:module/param=value ...]
"""
import os
import subprocess
import sys
import time

W = '$WORK'
sys.path.insert(0, os.path.join(W, 'windows-ref-tools'))
import android_ab_series as ab  # noqa: E402

SERIAL = '<SERIAL>'
TRACE = ['msm_cpp/parameters/talkman_cpp_tnr_trace', 'msm_csid/parameters/talkman_pdaf_csid_trace',
         'msm_isp_axi_util/parameters/talkman_pdaf_rdi_trace', 'msm_isp_util/parameters/talkman_srgb_trace',
         'msm_sensor/parameters/talkman_pdaf_trace', 'msm_sensor/parameters/talkman_winmodes_trace',
         'msm_sensor/parameters/talkman_sensor_trace']


def adb_shell(cmd):
    return subprocess.run(['adb', '-s', SERIAL, 'shell', cmd], capture_output=True, text=True).stdout


def main():
    session = sys.argv[1]
    os.makedirs(session, exist_ok=True)
    props = [a for a in sys.argv[2:] if not a.startswith('sys:')]
    params = [a[4:] for a in sys.argv[2:] if a.startswith('sys:')]
    before = {}
    for p in props:
        k, v = p.split('=', 1)
        before[k] = adb_shell('getprop ' + k).strip()
    cmds = [f'setprop {p.split("=", 1)[0]} {p.split("=", 1)[1]}' for p in props]
    cmds += [f'echo Y > /sys/module/{t}' for t in TRACE]
    cmds += [f'echo {p.split("=", 1)[1]} > /sys/module/{p.split("=", 1)[0]}' for p in params]
    cmds += ['stop cameraserver', 'stop qcamerasvr', 'sleep 1', 'dmesg -c >/dev/null',
             'start qcamerasvr', 'sleep 2', 'start cameraserver', 'sleep 2']
    adb_shell('; '.join(cmds))
    with open(os.path.join(session, 'config.txt'), 'w') as f:
        f.write('\n'.join(props + ['sys:' + p for p in params]) + '\n')
        f.write(adb_shell('getprop | grep -E "persist\\.(camera|debug\\.lumia)"'))
    subprocess.run(['adb', '-s', SERIAL, 'logcat', '-c'])
    log = open(os.path.join(session, 'logcat.txt'), 'w')
    cap = subprocess.Popen(['adb', '-s', SERIAL, 'logcat', '-v', 'threadtime'], stdout=log, stderr=log)
    try:
        ab.SMOKE.insert(6, ('smoke_rear_flash_on', {**ab.SMOKE_BASE, ab.F0: 'flash_on'}))
        sys.argv = ['android_ab_series.py', session, '--series', 'smoke']
        ab.main()
    finally:
        time.sleep(2)
        cap.terminate()
        log.close()
        with open(os.path.join(session, 'dmesg.txt'), 'w') as f:
            f.write(adb_shell('dmesg'))
        restore = [f'echo N > /sys/module/{t}' for t in TRACE]
        restore += [f'echo {"N" if p.split("=", 1)[1] in ("Y", "1") else "N"} > /sys/module/{p.split("=", 1)[0]}' for p in params]
        empty = '""'
        restore += [f'setprop {k} {v or empty}' for k, v in before.items()]
        adb_shell('; '.join(restore))


if __name__ == '__main__':
    main()
