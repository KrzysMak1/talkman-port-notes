#!/usr/bin/env python3
"""Read the talkman_klog black box from the metadata partition (phone in TWRP, adb <SERIAL>).
Usage: read_klog.py OUTDIR"""
import pathlib, struct, subprocess, sys
out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
a = ['adb', '-s', '<SERIAL>']
dev = subprocess.check_output(a + ['shell', 'readlink -f /dev/block/bootdevice/by-name/metadata']).decode().strip()
assert dev == '/dev/block/mmcblk0p48', dev
raw = subprocess.check_output(a + ['exec-out', 'dd if=/dev/block/mmcblk0p48 bs=4096 2>/dev/null'])
assert len(raw) == 2 * 1024 * 1024, len(raw)
(out / 'metadata-raw.bin').write_bytes(raw)
magic, ver, seq, length, up, off, _ = struct.unpack_from('<8s6I', raw, 0)
print('magic', magic, 'version', ver, 'copies', seq, 'log bytes', length, 'uptime at last copy', up / 1000, 's')
assert magic == b'TKLOG001', 'no black box header: kernel thread did not write'
text = raw[off:off + length].decode('utf-8', 'replace')
(out / 'kernel-log.txt').write_text(text)
print('saved', out / 'kernel-log.txt', len(text.splitlines()), 'lines')
