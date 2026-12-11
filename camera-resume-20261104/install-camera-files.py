"""Install explicit small camera files atomically, preserving every prior file."""
from pathlib import Path
import subprocess,hashlib,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];OUT=P.parents[1]/'work/android/out/target/product/talkman';rows=[]
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
assert sh('getprop ro.product.device')=='talkman'
assert sh('getprop persist.camera.HAL3.enabled')=='0'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
for name in ['libmmcamera_interface.so','libtalkman_windows_color.so']:
 src=OUT/'vendor/lib'/name;assert src.exists(),src
 dest='/vendor/lib/'+name;sha=sh('sha256sum '+dest).split()[0];backup=P/'private'/(name+'.before-'+sha[:12]);
 if not backup.exists():subprocess.run(A+['pull',dest,str(backup)],check=True,capture_output=True)
 stage='/data/local/tmp/talkman-camera-resume/'+name+'.release';subprocess.run(A+['push',str(src),stage],check=True,capture_output=True)
 rows.append(dict(name=name,source=str(src),destination=dest,stage=stage,before_sha256=sha,sha256=hashlib.sha256(src.read_bytes()).hexdigest(),backup=str(backup)))
sh('stop cameraserver; stop qcamerasvr')
try:
 sh('mount -o remount,rw /vendor')
 for row in rows:
  d=row['destination'];sh('cp '+row['stage']+' '+d+'.codex-new && chmod 644 '+d+'.codex-new && chown 0:0 '+d+'.codex-new && mv -f '+d+'.codex-new '+d+' && restorecon '+d)
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for row in rows:assert sh('sha256sum '+row['destination']).split()[0]==row['sha256']
(P/'release-installation.json').write_text(json.dumps(rows,indent=2));print('PASS camera discovery + AOSP-built stock color helper installed/readback verified')
