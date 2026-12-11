#!/usr/bin/env python3
"""Back up, stage and hash-check an explicit set of vendor camera files."""
import hashlib
import json
import pathlib
import shlex
import subprocess
import sys

root = pathlib.Path(__file__).resolve().parent
tag = sys.argv[1]
assert tag.replace('-', '').replace('_', '').isalnum()
out = root / (tag + '-install')
out.mkdir()
(out / 'before').mkdir()
adb = ['adb', '-s', '<SERIAL>']

def a(*args):
    p = subprocess.run(adb + list(args), capture_output=True, timeout=45)
    if p.returncode:
        raise RuntimeError((p.stdout + p.stderr).decode(errors='replace'))
    return p.stdout

assert b'uid=0' in a('shell', 'id')
assert a('shell', 'getprop ro.product.device').strip() == b'talkman'
assert len(sys.argv[2:]) > 0 and len(sys.argv[2:]) % 2 == 0
items = []
for index in range(2, len(sys.argv), 2):
    src, dest = pathlib.Path(sys.argv[index]).resolve(), sys.argv[index + 1]
    assert dest.startswith(('/vendor/lib/', '/vendor/etc/'))
    assert '..' not in pathlib.PurePosixPath(dest).parts
    digest = hashlib.sha256(src.read_bytes()).hexdigest()
    backup = out / 'before' / (str(index) + '-' + pathlib.Path(dest).name)
    existed = a('shell', 'test -f ' + shlex.quote(dest) + ' && echo yes || true').strip() == b'yes'
    if existed:
        a('pull', dest, str(backup))
    stage = '/data/local/tmp/talkman-feature-' + str(index) + '-' + src.name
    a('push', str(src), stage)
    assert a('shell', 'sha256sum ' + shlex.quote(stage)).decode().split()[0] == digest
    items.append(dict(source=str(src), dest=dest, stage=stage, sha256=digest,
                      existed=existed, backup=str(backup) if existed else None,
                      before_sha256=hashlib.sha256(backup.read_bytes()).hexdigest() if existed else None))
(out / 'manifest.json').write_text(json.dumps(items, indent=2))
a('shell', 'am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
try:
    a('shell', 'mount -o remount,rw /vendor')
    for item in items:
        dst, stage = map(shlex.quote, (item['dest'], item['stage']))
        a('shell', f'cp {stage} {dst}.new && chown 0:0 {dst}.new && chmod 644 {dst}.new && chcon u:object_r:vendor_file:s0 {dst}.new && mv {dst}.new {dst} && restorecon {dst}')
        assert a('shell', 'sha256sum ' + dst).decode().split()[0] == item['sha256']
    a('shell', 'sync')
except Exception:
    for item in items:
        dst = shlex.quote(item['dest'])
        if item['existed']:
            a('push', item['backup'], item['stage'])
            a('shell', 'cp ' + shlex.quote(item['stage']) + ' ' + dst + ' && chmod 644 ' + dst + ' && restorecon ' + dst)
            assert a('shell', 'sha256sum ' + dst).decode().split()[0] == item['before_sha256']
        else:
            a('shell', 'rm -f ' + dst)
    raise
finally:
    a('shell', 'mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
print('PASS: explicit vendor files installed and readback hashes verified; camera services restarted')
