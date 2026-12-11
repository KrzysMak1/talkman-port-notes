#!/usr/bin/env python3
"""Copy the boot black box (/cache/talkman-bootlog) from the Lumia 950 to this computer.

Works from Android (adb root) and from TWRP (adb shell is root there).
Only adb -s <SERIAL>. Read-only: nothing on the phone is changed.

  python3 fetch_bootlog.py [--out DIR]

Then a short summary: per boot, whether it finished, the last uptime and the services that
were not running at the last snapshot.
"""
import argparse
import os
import re
import subprocess
import sys
import time

SERIAL = '<SERIAL>'
REMOTE = '/cache/talkman-bootlog'


def adb(*args):
    return subprocess.run(['adb', '-s', SERIAL, *args], capture_output=True, text=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=time.strftime('bootlog-%Y%m%d-%H%M%S'))
    a = ap.parse_args()
    if SERIAL not in subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout:
        sys.exit(f'{SERIAL} not connected')
    adb('root')  # Android userdebug; harmless in TWRP
    time.sleep(1)
    if 'mounted' not in adb('shell', f'grep -q " /cache " /proc/mounts && echo mounted').stdout:
        adb('shell', 'mount /cache')  # TWRP may not have /cache mounted yet
    r = adb('pull', REMOTE, a.out)
    if r.returncode:
        sys.exit('pull failed: ' + (r.stderr or r.stdout))
    root = os.path.join(a.out, 'talkman-bootlog') if os.path.isdir(os.path.join(a.out, 'talkman-bootlog')) else a.out
    for boot in sorted(os.listdir(root)):
        d = os.path.join(root, boot)
        if not os.path.isdir(d):
            continue
        done = os.path.exists(os.path.join(d, 'complete'))
        state = os.path.join(d, 'state.txt')
        last_up, stopped = '?', []
        if os.path.exists(state):
            blocks = open(state, errors='replace').read().split('== uptime ')
            if len(blocks) > 1:
                last = blocks[-1]
                last_up = last.split('\n', 1)[0].split()[0]
                stopped = re.findall(r'\[init\.svc\.([^\]]+)\]: \[(restarting|stopped)\]', last)
        crash = [f for f in os.listdir(d) if f.startswith('prev-') and os.path.getsize(os.path.join(d, f))]
        print(f'{boot}: complete={done} last_uptime={last_up}s prev-boot traces={crash or "none"}')
        restarting = [s for s, st in stopped if st == 'restarting']
        if restarting:
            print('   restarting:', ', '.join(restarting))
    print('saved to', a.out)


if __name__ == '__main__':
    main()
