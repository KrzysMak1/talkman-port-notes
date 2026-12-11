#!/usr/bin/env python3
"""Put the Lumia 950 back to the state saved by backup_12l.py (owner approval required).

  python3 rollback_12l.py --backup DIR --check                 # read-only: verify the backup files
  python3 rollback_12l.py --backup DIR --overwrite-phone       # write boot, system, vendor, cache, userdata

Restores exactly the partitions the 12L flash or its first boot can change: boot, system, vendor
(the package) and userdata, cache (12L data migration, black box). Recovery (TWRP), persist,
misc, metadata, modem and GPT are never written.

Before writing: every gzip in DIR is decompressed on the host and its raw SHA-256 must equal the
manifest; the phone must be the Lumia 950 TWRP with data, system and vendor unmounted and the
partition sizes of the backup. Writing uses the 30.10 method (adb exec-in -> busybox gzip -d |
dd conv=fsync, receiver status file). After each write the partition is hashed on the phone and
must equal the backup. Only adb -s <SERIAL>. Log: DIR/rollback.log.
"""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import time

import phone
from backup_12l import BYNAME, MAP, Watchdog

ORDER = ['boot', 'system', 'vendor', 'cache', 'userdata']


def verify_files(backup, manifest):
    rows = {f['partition']: f for f in manifest['files']}
    for name in ORDER:
        row = rows.get(name)
        if row is None:
            raise SystemExit('backup has no ' + name)
        h, n = hashlib.sha256(), 0
        with gzip.open(backup / row['file'], 'rb') as f:
            for chunk in iter(lambda: f.read(8 << 20), b''):
                h.update(chunk)
                n += len(chunk)
        if h.hexdigest() != row['raw_sha256'] or n != MAP[name][1]:
            raise SystemExit('backup file damaged: %s' % name)
        print('backup ok:', name, n, 'bytes', flush=True)
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--backup', type=Path, required=True)
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument('--check', action='store_true')
    g.add_argument('--overwrite-phone', action='store_true')
    a = ap.parse_args()
    manifest = json.loads((a.backup / 'manifest.json').read_text())
    if manifest.get('state') != 'complete':
        sys.exit('backup manifest is not complete')
    rows = verify_files(a.backup, manifest)
    if a.check:
        print('CHECK PASS: all rollback images match the manifest')
        return
    log = (a.backup / 'rollback.log').open('a')

    def note(*msg):
        line = time.strftime('%H:%M:%S ') + ' '.join(str(m) for m in msg)
        print(line, flush=True)
        log.write(line + '\n')
        log.flush()

    phone.require_twrp()
    mounts = phone.sh('cat /proc/mounts')
    for name in ('userdata', 'system', 'vendor', 'cache'):
        if 'mmcblk0p%d ' % MAP[name][0] in mounts or BYNAME + name + ' ' in mounts:
            phone.sh('umount ' + BYNAME + name, check=False)
    mounts = phone.sh('cat /proc/mounts')
    for name in ORDER:
        if 'mmcblk0p%d ' % MAP[name][0] in mounts or BYNAME + name + ' ' in mounts:
            sys.exit(name + ' is still mounted; unmount it in TWRP')
    for name in ORDER:
        number, size = MAP[name]
        block = '/dev/block/mmcblk0p%d' % number
        if phone.sh('readlink -f ' + BYNAME + name) != block or \
                int(phone.sh('blockdev --getsize64 ' + block)) != size:
            sys.exit('partition identity/size changed: ' + name)
    phone.sha_cmd()
    note('preflight ok, writing', ', '.join(ORDER))

    for name in ORDER:
        block = '/dev/block/mmcblk0p%d' % MAP[name][0]
        status = '/tmp/talkman-rollback-%s.status' % name
        rlog = '/tmp/talkman-rollback-%s.log' % name
        phone.sh('rm -f %s %s' % (status, rlog))
        cmd = ('set -o pipefail || exit 81; ( gzip -d -c -p 2 | dd of=%s bs=1048576 conv=fsync; '
               'rc=$?; echo "$rc" > %s ) > %s 2>&1' % (block, status, rlog))
        note('write', name)
        with (a.backup / rows[name]['file']).open('rb') as src, \
                (a.backup / ('rollback-%s.adb.log' % name)).open('ab') as adblog:
            p = subprocess.Popen(['adb', '-s', phone.SERIAL, 'exec-in', '/sbin/busybox', 'sh', '-c', cmd],
                                 stdin=subprocess.PIPE, stdout=adblog, stderr=subprocess.STDOUT)
            stall = Watchdog(p, 120)  # a write that makes no progress for 2 min is killed
            try:
                for chunk in iter(lambda: src.read(1 << 20), b''):
                    p.stdin.write(chunk)
                    stall.tick()
                p.stdin.close()
                p.wait(timeout=600)
            except (BrokenPipeError, subprocess.TimeoutExpired):
                p.kill()
                p.wait()
            finally:
                stall.stop()
            if stall.fired:
                note('WRITE STALLED', name)
                sys.exit('stop: keep the phone in TWRP and run this again')
        answer = 'pending'
        for _ in range(600):
            answer = phone.sh('[ -f %s ] && cat %s || echo pending' % (status, status))
            if answer.isdigit():
                break
            time.sleep(1)
        if answer != '0':
            note('WRITE FAILED', name, 'status', answer, phone.sh('cat ' + rlog, check=False))
            sys.exit('stop: keep the phone in TWRP and run this again')
        got = phone.remote_sha(block, timeout=3600)
        if got != rows[name]['raw_sha256']:
            note('READBACK MISMATCH', name, got)
            sys.exit('stop: keep the phone in TWRP and run this again')
        note('restored and verified', name)
    note('ROLLBACK COMPLETE: reboot to system from TWRP')


if __name__ == '__main__':
    main()
