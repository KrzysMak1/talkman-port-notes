#!/usr/bin/env python3
"""Read-only gzip partition snapshots of the Lumia 950 from TWRP, before and after the 12L flash.

Based on work/backup_before_flash.py (25.10, proven). Differences: output directory and partition
set are arguments, the secondary GPT position is computed from the disk size, and the persistent
properties of the running Android can be saved first (`props` mode, from Android).

  python3 backup_12l.py props --out DIR             # from Android 18.1: getprop + persistent props
  python3 backup_12l.py backup --out DIR            # from TWRP: all partitions in PARTS + both GPTs
  python3 backup_12l.py backup --out DIR --parts boot,system,vendor   # readback after the flash

Writes nothing to the phone. Only adb -s <SERIAL>. Refuses if data/system/vendor are mounted,
if a partition's number or size differs from the 30.10 map, or if the host has < 50 GiB free.
Every image gets raw and gzip SHA-256 in DIR/manifest.json.
"""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import threading
import time
import zlib

SERIAL = '<SERIAL>'
BYNAME = '/dev/block/platform/soc.0/f9824900.sdhci/by-name/'
# name: (mmcblk0 partition number, bytes) from work/android-return-20261030/android-partitions.json
MAP = {'boot': (37, 35651584), 'recovery': (38, 35651584), 'misc': (41, 16777216),
       'cache': (43, 157286400), 'persist': (44, 71303168), 'metadata': (48, 2097152),
       'vendor': (52, 272629760), 'system': (53, 3221225472), 'userdata': (54, 27136098304)}
DEFAULT_PARTS = 'boot,recovery,system,vendor,cache,persist,misc,metadata,userdata'


class Watchdog:
    """Kill a transfer child when no progress tick arrives for `limit` seconds."""

    def __init__(self, child, limit):
        self.child, self.limit, self.fired = child, limit, False
        self.last = time.monotonic()
        self.done = threading.Event()
        threading.Thread(target=self._run, daemon=True).start()

    def tick(self):
        self.last = time.monotonic()

    def stop(self):
        self.done.set()

    def _run(self):
        while not self.done.wait(5):
            if time.monotonic() - self.last > self.limit:
                self.fired = True
                self.child.kill()
                return


def shell(command, timeout=30):
    return subprocess.check_output(['adb', '-s', SERIAL, 'shell', command],
                                   timeout=timeout).decode().replace('\r', '').strip()


def connected():
    out = subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout
    if SERIAL + '\t' not in out:
        sys.exit(f'{SERIAL} not connected:\n{out}')


def props(out):
    connected()
    subprocess.run(['adb', '-s', SERIAL, 'root'], capture_output=True)
    time.sleep(1)
    out.mkdir(parents=True, exist_ok=True)
    (out / 'getprop.txt').write_text(shell('getprop', 60) + '\n')
    (out / 'persist-props.txt').write_text(
        shell("getprop | grep '^\\[persist\\.'", 60) + '\n')
    (out / 'packages.txt').write_text(shell('pm list packages -f -U --show-versioncode', 120) + '\n')
    (out / 'df.txt').write_text(shell('df -h', 60) + '\n')
    print('saved props to', out)


def backup(out, parts):
    manifest_path = out / 'manifest.json'
    if manifest_path.exists() or any(out.glob('*.img.gz*')):
        # Never overwrite or "fail" an existing backup; use a new folder instead.
        sys.exit('folder already holds a backup, use a new --out: ' + str(out))
    connected()
    os.umask(0o077)
    out.mkdir(mode=0o700, parents=True, exist_ok=True)
    manifest = dict(created_utc=datetime.now(timezone.utc).isoformat(), serial=SERIAL,
                    phone_writes=False, files=[], state='running', parts=parts)

    def save():
        tmp = out / 'manifest.json.tmp'
        tmp.write_text(json.dumps(manifest, indent=2) + '\n')
        tmp.replace(manifest_path)

    def mounted(name):
        mounts = shell('cat /proc/mounts')
        return any(src in mounts for src in ('mmcblk0p%d ' % MAP[name][0], BYNAME + name + ' ',
                                             '/dev/block/bootdevice/by-name/%s ' % name))

    def preflight(current=None):
        if 'uid=0(root)' not in shell('id') or shell('getprop ro.product.model') != 'Lumia 950':
            raise RuntimeError('Not the Lumia 950 recovery with root')
        # No filesystem may change while it is imaged (TWRP keeps /cache mounted for its log).
        for name in set(('userdata', 'system', 'vendor')) | ({current} if current else set()):
            if mounted(name) and name in ('cache', 'persist'):
                shell('umount /' + name + ' 2>/dev/null; umount ' + BYNAME + name + ' 2>/dev/null; true')
            if mounted(name):
                raise RuntimeError(name + ' is mounted; unmount it in TWRP first')
        if shutil.disk_usage(out).free < 50 * 2**30:
            raise RuntimeError('Host free space below 50 GiB')

    try:
        for name in parts:
            number, expected = MAP[name]
            preflight(name)
            block = '/dev/block/mmcblk0p%d' % number
            if shell('readlink -f ' + BYNAME + name) != block or \
                    int(shell('blockdev --getsize64 ' + block)) != expected:
                raise RuntimeError('Partition identity/size changed: ' + name)
            dest = out / (name + '.img.gz')
            partial = dest.with_suffix('.gz.partial')
            if dest.exists() or partial.exists():
                raise RuntimeError('Snapshot already exists, keeping it: ' + str(dest))
            print('START', name, expected, flush=True)
            started = time.monotonic()
            decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
            raw_hash, packed_hash = hashlib.sha256(), hashlib.sha256()
            raw_bytes = packed_bytes = 0
            last = time.monotonic()
            with (out / (name + '.stderr.log')).open('wb') as err, partial.open('xb') as f:
                child = subprocess.Popen(['adb', '-s', SERIAL, 'exec-out',
                                          'gzip -1 -p 2 -c < ' + block],
                                         stdout=subprocess.PIPE, stderr=err, bufsize=0)
                stall = Watchdog(child, 120)
                try:
                    while True:
                        data = child.stdout.read(1024 * 1024)
                        stall.tick()
                        if not data:
                            break
                        f.write(data)
                        packed_hash.update(data)
                        packed_bytes += len(data)
                        while data:
                            raw = decoder.decompress(data, 8 * 1024 * 1024)
                            raw_bytes += len(raw)
                            raw_hash.update(raw)
                            if raw_bytes > expected:
                                raise RuntimeError('Snapshot exceeds partition size')
                            data = decoder.unconsumed_tail
                        if time.monotonic() - last >= 10:
                            print(name, '%.1f%%' % (raw_bytes / expected * 100), flush=True)
                            last = time.monotonic()
                    code = child.wait(timeout=30)
                    stall.stop()
                    if stall.fired:
                        raise RuntimeError('Transfer stalled for 120 s: ' + name)
                    if code or not decoder.eof or decoder.unused_data or raw_bytes != expected:
                        raise RuntimeError('Incomplete/corrupt snapshot: ' + name)
                    f.flush()
                    os.fsync(f.fileno())
                except BaseException:
                    stall.stop()
                    child.kill()
                    child.wait()
                    raise
            partial.replace(dest)
            manifest['files'].append(dict(partition=name, block=block, raw_bytes=raw_bytes,
                                          raw_sha256=raw_hash.hexdigest(),
                                          compressed_bytes=packed_bytes,
                                          compressed_sha256=packed_hash.hexdigest(),
                                          file=dest.name,
                                          seconds=round(time.monotonic() - started, 1)))
            save()
            print('SAVED', name, flush=True)
        preflight()
        sectors = int(shell('blockdev --getsz /dev/block/mmcblk0'))
        for label, skip, count in [('gpt-primary', 0, 34), ('gpt-secondary', sectors - 33, 33)]:
            data = subprocess.check_output(
                ['adb', '-s', SERIAL, 'exec-out',
                 'dd if=/dev/block/mmcblk0 bs=512 skip=%d count=%d 2>/dev/null' % (skip, count)],
                stderr=subprocess.DEVNULL, timeout=30)
            if len(data) != count * 512:
                raise RuntimeError('Incomplete GPT snapshot')
            (out / (label + '.bin')).write_bytes(data)
            manifest['files'].append(dict(partition=label, file=label + '.bin', raw_bytes=len(data),
                                          raw_sha256=hashlib.sha256(data).hexdigest()))
        manifest['state'] = 'complete'
        manifest['completed_utc'] = datetime.now(timezone.utc).isoformat()
        save()
        print('BACKUP COMPLETE', out, flush=True)
    except BaseException as exc:
        manifest['state'] = 'failed'
        manifest['error'] = str(exc)
        save()
        raise


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mode', choices=['props', 'backup'])
    ap.add_argument('--out', type=Path, required=True)
    ap.add_argument('--parts', default=DEFAULT_PARTS)
    a = ap.parse_args()
    if a.mode == 'props':
        props(a.out)
    else:
        parts = [p for p in a.parts.split(',') if p]
        unknown = [p for p in parts if p not in MAP]
        if unknown:
            sys.exit('unknown partitions: ' + ', '.join(unknown))
        backup(a.out, parts)


if __name__ == '__main__':
    main()
