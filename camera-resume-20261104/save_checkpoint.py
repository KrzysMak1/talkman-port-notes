"""Save a private, hash-verified camera checkpoint. No phone mutations or flashing."""
from pathlib import Path
import datetime, hashlib, json, os, shutil, subprocess, tarfile

P = Path(__file__).resolve().parent
ROOT = P.parents[1]
DEST = ROOT / '$PROJECT/archiwum/aparat/wyniki/camera-checkpoint-20261105'
A = ROOT / 'work/android'
OUT = A / 'out/target/product/talkman'
ADB = ['adb', '-s', '<SERIAL>']
DEST.mkdir(parents=True, exist_ok=True)
DEST.chmod(0o700)

def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''): h.update(chunk)
    return h.hexdigest()

def copy(source, relative):
    target = DEST / relative
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['cp', '--reflink=auto', '--', str(source), str(target)], check=True)
    assert digest(source) == digest(target), str(target)
    return target

def sh(command):
    return subprocess.run(ADB + ['shell', command], capture_output=True, text=True,
                          check=True, timeout=45).stdout.strip()

for name in ['system', 'vendor']:
    copy(OUT / (name + '.img'), 'images/' + name + '.img')
for path in ['image-validation/verification.json', 'image-validation/properties-verification.json']:
    assert json.loads((P / path).read_text())['status'] == 'PASS'

# Preserve all audited working camera payloads. The AF wrapper has equivalent
# tuning but its live ELF was built standalone, so retain that exact live copy.
for row in json.loads((P / 'camera-payload-audit.json').read_text()):
    source = OUT / row['phone'].lstrip('/')
    if row['phone'] == '/vendor/lib/libactuator_talkman_bu24210_camera.so':
        source = P / 'private/current-camera-af.so'
    if digest(source) != row['phone_sha256']:
        # The audit uses a different key in older revisions; never guess bytes.
        raise RuntimeError('Unmatched working camera payload: ' + row['phone'])
    copy(source, 'installed/' + row['phone'].lstrip('/'))

copy(OUT / 'system/lib/libcameraservice.so', 'installed/system/lib/libcameraservice.so')
copy(A / 'device/msft/talkman/apps/lumiacamera/AparatLumia.apk', 'installed/AparatLumia-9607.apk')
copy(P / 'color/windows-owner-rear-color.lcm', 'owner-only/data/vendor/camera/windows-owner-rear-color.lcm')
copy(P / 'nvm/original-parsed-nvm.bin', 'owner-only/original-parsed-nvm.bin')
copy(ROOT / '$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/proven/eaca-nvm-768bytes.bin', 'owner-only/eaca-nvm-768bytes.bin')

boot = DEST / 'images/boot-live-known-good.img'
with boot.open('wb') as f:
    subprocess.run(ADB + ['exec-out', 'cat /dev/block/mmcblk0p37'], stdout=f,
                   stderr=subprocess.PIPE, check=True, timeout=60)
assert digest(boot) == '568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'

state = dict(host=datetime.datetime.now(datetime.timezone.utc).isoformat(),
             boot_id=sh('cat /proc/sys/kernel/random/boot_id'),
             uptime=sh('cat /proc/uptime'),
             public_cameras=sh('dumpsys media.camera'),
             properties={k: sh('getprop ' + k) for k in [
                 'persist.camera.HAL3.enabled', 'persist.camera.talkman.wincolor',
                 'persist.camera.talkman.ownercolor', 'persist.camera.talkman.nativehal1',
                 'persist.camera.talkman.windiag']},
             mounts=sh('mount'),
             images_newly_built_not_flashed=True,
             full_Windows_parity=False,
             live_vendor_backup=str(P / 'private/vendor-camera-current.img'),
             live_vendor_sha256='42290fa59128da9b81caf3b48a74073b0039060af433b181264363033c9cd8ca')
assert state['properties']['persist.camera.talkman.windiag'] == '0'
for key in state['properties']:
    if not key.endswith('windiag'): assert state['properties'][key] == '1'
assert 'Number of camera devices: 2' in state['public_cameras']
(DEST / 'phone-state.json').write_text(json.dumps(state, indent=2) + '\n')

# Evidence contains tests and hashes, not photographs, audio, signing keys or
# private Android app data. Original Windows binaries remain in local resources.
for source in P.rglob('*'):
    if not source.is_file(): continue
    rel = source.relative_to(P)
    if any(part in ['private', '__pycache__', 'reference'] for part in rel.parts): continue
    if source.suffix in ['.py', '.c', '.S', '.h', '.md', '.json', '.log', '.txt', '.asm']:
        copy(source, 'evidence/' + str(rel))
for source in (P / 'private').glob('final-native-*.log'):
    copy(source, 'evidence/final-tests/' + source.name)
for source in (P / 'private').glob('public-camera*.log'):
    copy(source, 'evidence/final-tests/' + source.name)
for source in (ROOT / 'work/camera-lsc-20261105').rglob('*'):
    if source.is_file() and '__pycache__' not in source.parts:
        copy(source, 'LSC-research/' + str(source.relative_to(ROOT / 'work/camera-lsc-20261105')))
for source in [P / 'compat/original-daemon', P / 'color/original/libmmcamera_isp_color_correct40.so',
               P / 'private/libcameraservice-before.so']:
    copy(source, 'rollback/' + source.name)

source_dir = DEST / 'sources'
source_dir.mkdir(exist_ok=True)
excluded = {'.git', '.gradle', 'build', '.idea', '__pycache__', 'local.properties',
            '.DS_Store', '.cxx', '.externalNativeBuild'}
def archive(source, target):
    def clean(info):
        parts = Path(info.name).parts
        if any(part in excluded for part in parts): return None
        if Path(info.name).suffix in ['.jks', '.keystore', '.p12', '.pem', '.key']: return None
        return info
    with tarfile.open(source_dir / target, 'w:gz') as tar:
        tar.add(source, arcname=source.name, filter=clean)
archive(A / 'device/msft/talkman', 'device-talkman-working-source.tar.gz')
archive(ROOT / 'work/lumia-camera-app/opencamera', 'AparatLumia-9607-GPL-corresponding-source.tar.gz')
av = A / 'frameworks/av'
patch = subprocess.run(['git', '-C', str(av), 'diff', '--binary', '--',
                        'services/camera/libcameraservice/CameraService.cpp'],
                       capture_output=True, check=True).stdout
(source_dir / 'frameworks-av-camera-service.patch').write_bytes(patch)
copy(av / 'services/camera/libcameraservice/CameraService.cpp', 'sources/CameraService.cpp')
revisions = {}
for label, repo in [('device', A / 'device/msft/talkman'), ('frameworks-av', av),
                    ('vendor', A / 'vendor/msft/talkman'),
                    ('kernel', A / 'kernel/mmo/msm8994'),
                    ('camera-app', ROOT / 'work/lumia-camera-app/opencamera')]:
    proc = subprocess.run(['git', '-C', str(repo), 'rev-parse', 'HEAD'],
                          capture_output=True, text=True)
    revisions[label] = proc.stdout.strip() if proc.returncode == 0 else 'local extracted/generated tree; no Git HEAD'
(source_dir / 'base-revisions.json').write_text(json.dumps(revisions, indent=2) + '\n')
files = []
for path in sorted(DEST.rglob('*')):
    if path.is_file() and path.name not in ['SHA256SUMS', 'manifest.json']:
        files.append(dict(path=str(path.relative_to(DEST)), bytes=path.stat().st_size, sha256=digest(path)))
(DEST / 'manifest.json').write_text(json.dumps(dict(files=files, calibration_scope='base CCM only',
                                                   Windows_parity_100_percent=False), indent=2) + '\n')
(DEST / 'SHA256SUMS').write_text(''.join(digest(p) + '  ' + str(p.relative_to(DEST)) + '\n'
                                       for p in sorted(DEST.rglob('*')) if p.is_file() and p.name != 'SHA256SUMS'))
print('Saved and hashed', len(files), 'checkpoint files:', DEST)
