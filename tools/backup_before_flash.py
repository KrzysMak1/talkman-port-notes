#!/usr/bin/env python3
"""Read-only, compressed partition snapshots from the identified recovery."""
from pathlib import Path
from datetime import datetime, timezone
import hashlib
import json
import os
import shutil
import subprocess
import time
import zlib

ROOT = Path(__file__).resolve().parent.parent
SESSION = Path((ROOT / '$PROJECT/archiwum/rom-18.1/flash-current.txt').read_text().strip())
SERIAL = '<SERIAL>'
os.umask(0o077)
SESSION.chmod(0o700)
BACKUP = SESSION / 'backup'
BACKUP.mkdir(mode=0o700, exist_ok=True)
ROWS = [('userdata', 54, 27136098304), ('boot', 37, 35651584),
        ('recovery', 38, 35651584), ('system', 53, 3221225472),
        ('vendor', 52, 272629760)]
manifest = dict(created_utc=datetime.now(timezone.utc).isoformat(), serial=SERIAL,
                phone_writes=False, files=[], state='running')

def shell(command):
    return subprocess.check_output(['adb', '-s', SERIAL, 'shell', command],
                                   timeout=30).decode().replace('\r', '').strip()

def save():
    temp = BACKUP / 'manifest.json.tmp'
    temp.write_text(json.dumps(manifest, indent=2) + '\n')
    temp.replace(BACKUP / 'manifest.json')

def preflight():
    if 'uid=0(root)' not in shell('id') or shell('getprop ro.product.model') != 'Lumia 950':
        raise RuntimeError('Wrong recovery identity or no root')
    mounts = shell('cat /proc/mounts')
    if any(s in mounts for s in ['mmcblk0p54', '/by-name/userdata', 'mmcblk0p53',
                                '/by-name/system', 'mmcblk0p52', '/by-name/vendor']):
        raise RuntimeError('Data, system and vendor must be unmounted for snapshots')
    if shutil.disk_usage(ROOT).free < 50 * 2**30:
        raise RuntimeError('Disk free-space reserve below 50 GiB')

try:
    for name, number, expected in ROWS:
        preflight()
        block = '/dev/block/mmcblk0p' + str(number)
        byname = '/dev/block/platform/soc.0/f9824900.sdhci/by-name/' + name
        if shell('readlink -f ' + byname) != block or int(shell('blockdev --getsize64 ' + block)) != expected:
            raise RuntimeError('Partition identity/size changed: ' + name)
        dest = BACKUP / (name + '.img.gz')
        partial = dest.with_suffix(dest.suffix + '.partial')
        if dest.exists() or partial.exists():
            raise RuntimeError('Existing snapshot preserved: ' + str(dest))
        print('START', name, expected, flush=True)
        started = time.monotonic()
        manifest['active'] = dict(partition=name, raw_bytes=0, expected_bytes=expected)
        save()
        decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
        raw_hash, packed_hash = hashlib.sha256(), hashlib.sha256()
        raw_bytes, packed_bytes, last = 0, 0, time.monotonic()
        with (BACKUP / (name + '.stderr.log')).open('wb') as err, partial.open('xb') as out:
            child = subprocess.Popen(['adb', '-s', SERIAL, 'exec-out',
                                      'gzip -1 -p 2 -c < ' + block],
                                     stdout=subprocess.PIPE, stderr=err, bufsize=0)
            try:
                while True:
                    data = child.stdout.read(1024 * 1024)
                    if not data:
                        break
                    out.write(data)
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
                        preflight()
                        manifest['active'].update(raw_bytes=raw_bytes, compressed_bytes=packed_bytes)
                        save()
                        print(name, str(round(raw_bytes / expected * 100, 1)) + '%',
                              round(raw_bytes / 2**30, 2), 'GiB read', flush=True)
                        last = time.monotonic()
                code = child.wait(timeout=30)
                if code or not decoder.eof or decoder.unused_data or raw_bytes != expected:
                    raise RuntimeError('Incomplete/corrupt snapshot: ' + name)
                out.flush()
                os.fsync(out.fileno())
            except BaseException:
                child.kill()
                child.wait()
                raise
        partial.replace(dest)
        manifest['files'].append(dict(partition=name, block=block, expected_bytes=expected,
            raw_bytes=raw_bytes, raw_sha256=raw_hash.hexdigest(), compressed_bytes=packed_bytes,
            compressed_sha256=packed_hash.hexdigest(), file=str(dest), gzip_crc_ok=True,
            seconds=round(time.monotonic() - started, 2)))
        manifest.pop('active', None)
        save()
        print('SAVED', name, packed_bytes, 'bytes', flush=True)
    preflight()
    for label, skip, count in [('gpt-primary', 0, 34), ('gpt-secondary', 61071327, 33)]:
        data = subprocess.check_output(['adb', '-s', SERIAL, 'exec-out',
            'dd if=/dev/block/mmcblk0 bs=512 skip=' + str(skip) + ' count=' + str(count) + ' 2>/dev/null'],
            stderr=subprocess.DEVNULL, timeout=30)
        if len(data) != count * 512:
            raise RuntimeError('Incomplete GPT snapshot')
        file = BACKUP / (label + '.bin')
        file.write_bytes(data)
        manifest['files'].append(dict(partition=label, file=str(file), raw_bytes=len(data),
                                     raw_sha256=hashlib.sha256(data).hexdigest()))
    manifest['state'] = 'complete'
    manifest['completed_utc'] = datetime.now(timezone.utc).isoformat()
    save()
    print('BACKUP COMPLETE', BACKUP, flush=True)
except BaseException as exc:
    manifest['state'] = 'failed'
    manifest['error'] = str(exc)
    save()
    raise
