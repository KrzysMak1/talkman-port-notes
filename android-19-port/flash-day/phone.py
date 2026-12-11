"""Shared adb helpers for the 12L flash-day scripts. Only adb -s <SERIAL> (Lumia 950)."""
from pathlib import Path
import subprocess

SERIAL = '<SERIAL>'
WORK = Path(__file__).resolve().parents[2]
# TWRP 3.7.0_9-0 on this phone has no sha256sum; the 30.10 restore pushed this helper.
HASH64 = WORK.parent / 'checkpoints/before-windows-20261030/phone-restore-session/hash64'
HASHDIR = '/tmp/talkman-hash64'


def adb(*args, timeout=600, check=True, data=None):
    r = subprocess.run(['adb', '-s', SERIAL, *args], input=data, capture_output=True,
                       timeout=timeout, text=data is None)
    if check and r.returncode:
        err = r.stderr if isinstance(r.stderr, str) else r.stderr.decode(errors='replace')
        raise SystemExit('adb %s failed: %s' % (' '.join(args[:2]), err.strip()))
    out = r.stdout
    return out.replace('\r', '') if isinstance(out, str) else out


def sh(cmd, timeout=600, check=True):
    return adb('shell', cmd, timeout=timeout, check=check).strip()


def connected():
    out = subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout
    if SERIAL + '\t' not in out:
        raise SystemExit(SERIAL + ' not connected:\n' + out)


def require_twrp():
    connected()
    if 'uid=0(root)' not in sh('id') or sh('getprop ro.product.model') != 'Lumia 950':
        raise SystemExit('not the Lumia 950 TWRP with root')
    if not sh('getprop ro.twrp.version'):
        raise SystemExit('not in TWRP (ro.twrp.version empty)')


_hash = None


def sha_cmd():
    """Return a shell prefix that prints '<sha256>  <file>' for a path on the phone."""
    global _hash
    if _hash:
        return _hash
    if sh('command -v sha256sum >/dev/null 2>&1 && echo yes', check=False) == 'yes':
        _hash = 'sha256sum '
    else:
        if not (HASH64 / 'toybox').is_file():
            raise SystemExit('hash helper missing: ' + str(HASH64))
        adb('push', str(HASH64) + '/.', HASHDIR + '/', timeout=120)
        sh('chmod 755 %s/linker64 %s/toybox' % (HASHDIR, HASHDIR))
        _hash = 'LD_LIBRARY_PATH=%s %s/linker64 %s/toybox sha256sum ' % (HASHDIR, HASHDIR, HASHDIR)
    probe = sh(_hash + '/proc/version', check=False).split()
    if not probe or len(probe[0]) != 64:
        raise SystemExit('sha256 helper does not work on the phone')
    return _hash


def remote_sha(path, timeout=1800):
    return sh(sha_cmd() + path, timeout=timeout).split()[0]
