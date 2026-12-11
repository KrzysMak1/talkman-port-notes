"""Atomic vendor userspace camera install with exact backups; no boot/partition changes."""
from pathlib import Path
import subprocess,json,hashlib,datetime
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=['adb','-s','<SERIAL>']
private=P/'private';private.mkdir(exist_ok=True);private.chmod(0o700)
def sh(cmd):return subprocess.run(A+['shell',cmd],capture_output=True,text=True,check=True,timeout=45).stdout.strip()
def sha(data):return hashlib.sha256(data).hexdigest()
files=[(P/'libtalkman_windows_lsc.so','/vendor/lib/libtalkman_windows_lsc.so'),
       (P/'libmmcamera_isp_mesh_rolloff44.so','/vendor/lib/libmmcamera_isp_mesh_rolloff44.so'),
       (ROOT/'work/android/out/target/product/talkman/vendor/lib/libmmcamera_mot_imx230_longexp.so','/vendor/lib/libmmcamera_mot_imx230_longexp.so'),
       (ROOT/'work/android/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so','/vendor/lib/hw/camera.msm8992.so')]
files.append((ROOT/'work/android/out/target/product/talkman/vendor/lib/libmmcamera_ducati.so','/vendor/lib/libmmcamera_ducati.so'))
files.append((ROOT/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_color.so','/vendor/lib/libtalkman_windows_color.so'))
files.append((P/'libmmcamera_isp_linearization40.so','/vendor/lib/libmmcamera_isp_linearization40.so'))
assert sh('getprop sys.boot_completed')=='1'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id');journal=[]
old={k:sh('getprop '+k) for k in ['persist.camera.talkman.windowsgeometry','persist.camera.talkman.winlsc','persist.camera.talkman.lscdiag']}
if not (private/'properties-before-live.json').exists():
 (private/'properties-before-live.json').write_text(json.dumps(old,indent=2))
for source,target in files:
 exists=sh('if [ -f '+target+' ]; then echo yes; fi')=='yes'
 row=dict(source=str(source),target=target,sha256=sha(source.read_bytes()),existed=exists)
 if exists:
  backup=private/(Path(target).name+'.before')
  raw=subprocess.run(A+['exec-out','cat '+target],capture_output=True,check=True,timeout=30).stdout
  if backup.exists() and sha(backup.read_bytes())!=sha(raw):
   backup=private/(Path(target).name+'.before-'+sha(raw)[:12])
  backup.write_bytes(raw);row.update(backup=str(backup),before_sha256=sha(raw))
 stage='/data/local/tmp/talkman-stock-lsc-nov05/'+Path(target).name+'.install'
 subprocess.run(A+['push',str(source),stage],capture_output=True,check=True,timeout=30)
 assert sh('sha256sum '+stage).split()[0]==row['sha256']
 row['stage']=stage;journal.append(row)
manifest=P/'live-installation.json'
if manifest.exists():
 old_manifest=manifest.read_bytes();(P/('live-installation-'+sha(old_manifest)[:12]+'.json')).write_bytes(old_manifest)
manifest.write_text(json.dumps(dict(boot_before=boot,files=journal,host=datetime.datetime.now().isoformat()),indent=2))
sh('am force-stop org.lineageos.lumiacamera; am force-stop org.lineageos.lumiacameracheck; stop cameraserver; stop qcamerasvr')
try:
 sh('mount -o remount,rw /vendor')
 for row in journal:
  target=row['target'];temp=target+'.stock-lsc-new'
  sh('cp '+row['stage']+' '+temp+'; chown 0:0 '+temp+'; chmod 644 '+temp+'; restorecon '+temp+'; mv -f '+temp+' '+target+'; restorecon '+target)
  assert sh('sha256sum '+target).split()[0]==row['sha256']
 sh('setprop persist.camera.talkman.windowsgeometry 1; setprop persist.camera.talkman.winlsc 0; setprop persist.camera.talkman.lscdiag 1; sync')
finally:
 sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('Installed real geometry and ISP bridge atomically. Windows LSC override initially disabled; calibration diagnostics enabled.')
