from pathlib import Path
import subprocess,hashlib,json,sys
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D='/vendor/lib/libtalkman_windows_color.so';stage='/data/local/tmp/talkman-camera-resume/helper-stage.so'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
assert sh('getprop ro.product.device')=='talkman'
assert sh('getprop persist.camera.talkman.wincolor')=='0'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
src=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else P/'color/libtalkman_windows_color.so';old=sh('sha256sum '+D).split()[0]
backup=P/'private'/('helper-before-'+old[:12]+'.so')
if not backup.exists():subprocess.run(A+['pull',D,str(backup)],check=True,capture_output=True)
subprocess.run(A+['push',str(src),stage],check=True,capture_output=True)
sh('stop cameraserver; stop qcamerasvr')
try:
 sh('mount -o remount,rw /vendor')
 sh('cp '+stage+' '+D+'.codex-new && chmod 644 '+D+'.codex-new && chown 0:0 '+D+'.codex-new && mv -f '+D+'.codex-new '+D+' && restorecon '+D+' && sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
actual=sh('sha256sum '+D).split()[0];assert actual==hashlib.sha256(src.read_bytes()).hexdigest()
(P/'helper-installation.json').write_text(json.dumps(dict(sha256=actual,before_sha256=old,backup=str(backup)),indent=2));print('PASS helper installed atomically, readback SHA verified')
