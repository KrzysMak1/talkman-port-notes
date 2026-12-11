"""Freeze verified camera source, five live files, images, evidence and rollback."""
from pathlib import Path
import hashlib,json,shutil,subprocess
P=Path(__file__).resolve().parent;R=P.parents[1]
D=R/'outputs/camera-Kelvin-parity-20261113'
A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=30).strip()
def sha(p):
 h=hashlib.sha256()
 with p.open('rb') as f:
  for b in iter(lambda:f.read(1048576),b''):h.update(b)
 return h.hexdigest()
assert not D.exists()
for name in ['final-awb-lock-rear','final-awb-lock-front']:
 assert json.loads((P/'sessions'/f'{name}.json').read_text())['status']=='PASS'
for name in ['kelvin-native-vs-original','kelvin-color-native-vs-original','kelvin-consumer-verification','public-kelvin-calibration-verification','original-AWB-regression']:
 assert json.loads((P/f'{name}.json').read_text())['status']=='PASS'
image=json.loads((P/'image-validation/verification.json').read_text());assert image['status']=='PASS'
assert sh('cat /proc/sys/kernel/random/boot_id')==image['phone_boot_id']
D.mkdir(mode=0o700)
for d in ['live','rollback','images','sources','evidence']:(D/d).mkdir()
before={
 'lib/libtalkman_windows_awb.so':P/'before/libtalkman_windows_awb.so',
 'lib/libtalkman_windows_color.so':P/'before-camera2-kelvin/libtalkman_windows_color.so',
 'lib/hw/camera.msm8992.so':P/'before/camera.msm8992.so',
 'bin/talkman-stock-awbd':P/'before/talkman-stock-awbd',
 'bin/talkman-stock-lscd':P/'before-camera2-kelvin/talkman-stock-lscd',
}
manifest=[]
for rel,old in before.items():
 live=D/'live'/rel;live.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(A+['pull','/vendor/'+rel,str(live)],check=True,capture_output=True)
 row=next(x for x in image['camera_payloads']if x['file']==rel)
 assert sha(live)==row['live_sha256']==row['image_sha256']
 shutil.copy2(old,D/'rollback'/old.name)
 manifest.append(dict(name=old.name,target='/vendor/'+rel,restore_sha256=sha(old),installed_sha256=sha(live)))
shutil.copy2(R/'work/lumia-camera-app/Aparat-Lumia.apk',D/'live/Aparat-Lumia.apk')
shutil.copy2(P/'before-app/Aparat-Lumia-installed-9607.apk',D/'rollback/Aparat-Lumia-9607.apk')
(D/'rollback/manifest.json').write_text(json.dumps(dict(files=manifest,baseline='camera-original-AEC-20261108',app_rollback='Aparat-Lumia-9607.apk; retained separately, no data reset'),indent=2)+'\n')
shutil.copy2(P/'rollback_five.py',D/'rollback/rollback_five.py')
vendor=R/'work/android/out/target/product/talkman/vendor.img';assert sha(vendor)==image['vendor_image_sha256']
shutil.copy2(vendor,D/'images/vendor.img')
device=R/'work/android/device/msft/talkman'
shutil.copytree(device/'camera',D/'sources/device/camera')
for name in ['device.mk','BoardConfig.mk','talkman-camera-xml.mk','talkman-dsp.mk','talkman-ois.mk','README.md','changes.md','AGENTS.md']:
 if(device/name).exists():shutil.copy2(device/name,D/'sources/device'/name)
app=R/'work/lumia-camera-app/opencamera/app/src/main'
for rel in ['AndroidManifest.xml','assets/lumia_features.json','java/net/sourceforge/opencamera/LumiaControls.java','java/net/sourceforge/opencamera/cameracontroller/CameraController2.java','java/net/sourceforge/opencamera/cameracontroller/Camera2Settings.java']:
 t=D/'sources/app'/rel;t.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(app/rel,t)
shutil.copytree(P,D/'evidence/parity',ignore=shutil.ignore_patterns('vendor.raw.img','__pycache__','hardware-heap.bin'))
for name in ['2026-11-13-camera-parity-design.md','2026-11-13-camera-parity.md']:
 src=R/'docs/superpowers'/('specs'if'design'in name else'plans')/name;shutil.copy2(src,D/'evidence'/name)
state=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AWB_workers=sh('pidof talkman-stock-awbd'),LSC_workers=sh('pidof talkman-stock-lscd'),windowsae=sh('getprop persist.camera.talkman.windowsae'),windowsawb=sh('getprop persist.camera.talkman.windowsawb'),windiag=sh('getprop persist.camera.talkman.windiag'),lscdiag=sh('getprop persist.camera.talkman.lscdiag'),boot_sha256=image['boot_sha256'],owner_NVM_changed=False,photos_saved=False,phone_partitions_flashed=False)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
shutil.copy2(P/'checkpoint-CURRENT.md',D/'CURRENT.md')
shutil.copy2(P/'parity-ledger.json',D/'parity-ledger.json')
files=sorted(p for p in D.rglob('*')if p.is_file())
(D/'SHA256SUMS').write_text(''.join(sha(p)+'  '+str(p.relative_to(D))+'\n'for p in files))
print('CHECKPOINT_SAVED',D,'files',len(files))
