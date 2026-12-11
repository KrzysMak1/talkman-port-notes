#!/usr/bin/env python3
"""Install the 12L v6 TWRP package on the Lumia 950 without wiping data (owner approval required).

  python3 flash_12l.py --backup DIR [--zip PATH]

Refuses unless:
  * DIR/manifest.json from backup_12l.py is complete and has boot, system, vendor, userdata, cache;
  * the local package has the audited SHA-256 (ROM-12L-v25, twrp-final);
  * the phone is the Lumia 950 TWRP (root, model "Lumia 950") with the partition sizes the
    package guard expects (system 3 GiB, vendor 260 MiB, boot 34 MiB).
Then: push to /tmp, compare SHA-256 on the phone, apply the same TWRP settings as the 25.10 flash
(signature check on, no wipes, no reboot) and install. The package writes only system, vendor and
boot; recovery (TWRP), data, persist and the modem are not written. No automatic reboot.
Only adb -s <SERIAL>. Log: DIR/flash-12l.log.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import time

import phone
import rollback_12l
from backup_12l import BYNAME

SERIAL = '<SERIAL>'
WORK = Path(__file__).resolve().parents[2]
ZIP = WORK / 'rom-current-20261124/ROM-12L-v27/twrp-final/lineage-19.1-20261210-UNOFFICIAL-talkman-lumia-twrp.zip'
ZIP_SHA = '495afb7be1fad7eba216304a53454bfee3be0716a1f927e920744bd09f230f7e'
REMOTE = '/tmp/lineage-19.1-talkman-12l-v6.zip'
ORS = '''set tw_install_reboot 0
set tw_inject_after_zip 0
set tw_wipe_cache 0
set tw_wipe_dalvik 0
set tw_signed_zip_verify 1
unmount data
print PREINSTALL_SETTINGS_DONE
'''
SIZES = {'mmcblk0p53': '6291456', 'mmcblk0p52': '532480', 'mmcblk0p37': '69632'}


def adb(*args, timeout=600, check=True):
    r = subprocess.run(['adb', '-s', SERIAL, *args], capture_output=True, text=True, timeout=timeout)
    if check and r.returncode:
        raise SystemExit('adb %s failed: %s' % (' '.join(args), (r.stderr or r.stdout).strip()))
    return r.stdout.replace('\r', '')


def sha(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--backup', type=Path, required=True)
    ap.add_argument('--zip', type=Path, default=ZIP)
    a = ap.parse_args()
    log = (a.backup / 'flash-12l.log').open('a')

    def note(*msg):
        line = time.strftime('%H:%M:%S ') + ' '.join(str(m) for m in msg)
        print(line, flush=True)
        log.write(line + '\n')
        log.flush()

    m = json.loads((a.backup / 'manifest.json').read_text())
    have = {f['partition'] for f in m.get('files', [])}
    need = {'boot', 'system', 'vendor', 'userdata', 'cache'}
    if m.get('state') != 'complete' or not need <= have:
        sys.exit('backup is not complete or lacks %s' % sorted(need - have))
    # Full rollback check before touching the phone: every image decompresses to the
    # partition size and matches its manifest hash (rollback_12l.verify_files).
    note('checking rollback images (several minutes, userdata is 27 GB)')
    rollback_12l.verify_files(a.backup, m)
    note('backup ok:', a.backup)

    local = sha(a.zip)
    if local != ZIP_SHA:
        sys.exit('package SHA-256 %s differs from the audited %s' % (local, ZIP_SHA))
    note('package ok:', a.zip.name, local)

    if SERIAL + '\t' not in subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout:
        sys.exit(SERIAL + ' not connected')
    phone.require_twrp()
    for part, size in SIZES.items():
        got = adb('shell', 'cat /sys/class/block/%s/size' % part).strip()
        if got != size:
            sys.exit('%s size %s, expected %s: refusing' % (part, got, size))
    # The updater writes through by-name links: they must point at exactly these nodes.
    for name, number in (('boot', 37), ('vendor', 52), ('system', 53)):
        target = adb('shell', 'readlink -f ' + BYNAME + name).strip()
        if target != '/dev/block/mmcblk0p%d' % number:
            sys.exit('%s by-name link points to %s, expected mmcblk0p%d: refusing'
                     % (name, target, number))
    note('phone ok: TWRP, Lumia 950, partition sizes and by-name links match the package guard')

    note('push', REMOTE)
    adb('push', str(a.zip), REMOTE, timeout=1800)
    remote = phone.remote_sha(REMOTE)
    if remote != ZIP_SHA:
        adb('shell', 'rm -f ' + REMOTE, check=False)
        sys.exit('SHA-256 on the phone differs after push: ' + remote)
    note('sha on phone ok')

    ors = a.backup / 'prepare-install-12l.ors'
    ors.write_text(ORS)
    adb('push', str(ors), '/tmp/prepare-install-12l.ors')
    before_setup = len(adb('shell', 'cat /tmp/recovery.log', check=False))
    setup = adb('shell', 'twrp runscript /tmp/prepare-install-12l.ors', timeout=120)
    note(setup.strip())
    for key, value in (('tw_signed_zip_verify', '1'), ('tw_install_reboot', '0'),
                       ('tw_wipe_cache', '0'), ('tw_wipe_dalvik', '0')):
        if "Setting '%s' to '%s'" % (key, value) not in setup:
            sys.exit('TWRP did not confirm %s=%s: refusing to install' % (key, value))
    # TWRP ends the runscript action asynchronously; an `install` sent before operation_end is
    # rejected ("Another threaded action is already running") and the CLI then hangs (26.11).
    for _ in range(60):
        if 'operation_end' in adb('shell', 'cat /tmp/recovery.log', check=False)[before_setup:]:
            break
        time.sleep(1)
    else:
        sys.exit('TWRP did not finish the settings script within 60 s: refusing to install')
    time.sleep(3)
    before = len(adb('shell', 'cat /tmp/recovery.log', check=False))
    note('install start (about 5-10 min)')
    r = subprocess.run(['adb', '-s', SERIAL, 'shell', 'twrp install ' + REMOTE + '; echo TWRP_RC=$?'],
                       capture_output=True, text=True, timeout=3600)
    out = (r.stdout + r.stderr).replace('\r', '')
    (a.backup / 'install-12l-console.log').write_text(out)
    rlog = adb('shell', 'cat /tmp/recovery.log', check=False)
    (a.backup / 'recovery-after-12l.log').write_text(rlog)
    new = rlog[before:]  # only what this install wrote
    started = "Installing zip file '%s'" % REMOTE
    ok = (r.returncode == 0 and 'TWRP_RC=0' in out and started in new
          and 'Zip signature verified successfully' in (new + out)
          and 'script succeeded' in new.split(started, 1)[-1])
    note('install', 'FINISHED' if ok else 'FAILED',
         '(details: install-12l-console.log, recovery-after-12l.log)')
    adb('shell', 'rm -f ' + REMOTE, check=False)
    if not ok:
        sys.exit('install failed: keep the phone in TWRP; rollback_12l.py restores the backup')
    # The AOSP updater does not check the boot.img write; only the readback proves it.
    note('NOT VERIFIED YET. Next, still in TWRP: backup_12l.py backup --out READBACK '
         '--parts boot,system,vendor, then verify_12l.py verify --readback READBACK (must be PASS)')


if __name__ == '__main__':
    main()
