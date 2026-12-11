from pathlib import Path
import subprocess,shlex,hashlib,json,time
p=Path(__file__).resolve().parent;a=['adb','-s','<SERIAL>'];dest='/vendor/lib/libmmcamera_isp_color_correct40.so';src=p/'color/libmmcamera_isp_color_correct40.so';stage='/data/local/tmp/talkman-camera-resume/installed-color.so'
def sh(s):
 r=subprocess.run(a+['shell',s],check=True,capture_output=True,text=True,timeout=30);return r.stdout.strip()
assert sh('getprop ro.product.device')=='talkman'
assert sh('getprop persist.camera.talkman.wincolor')=='0'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
backup=p/'private/color-correct-before.so';subprocess.run(a+['pull',dest,str(backup)],check=True,capture_output=True)
assert hashlib.sha256(backup.read_bytes()).hexdigest()=='80e4b5d6d4570e526c1624f1ff9c7faf075b315d8931599cb9a03d122eace676'
subprocess.run(a+['push',str(src),stage],check=True,capture_output=True)
sh('stop cameraserver; stop qcamerasvr')
try:
 sh('mount -o remount,rw /vendor')
 sh(shlex.join(['cp',stage,dest+'.codex-new']))
 sh('chmod 644 '+dest+'.codex-new; chown 0:0 '+dest+'.codex-new; mv -f '+dest+'.codex-new '+dest+'; restorecon '+dest)
 sh('sync')
finally:
 sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
actual=sh('sha256sum '+dest).split()[0];assert actual==hashlib.sha256(src.read_bytes()).hexdigest()
(p/'color-installation.json').write_text(json.dumps(dict(destination=dest,sha256=actual,before_sha256=hashlib.sha256(backup.read_bytes()).hexdigest(),backup=str(backup),wincolor_enabled=False),indent=2));print('System ISP correction installed/readback verified, Windows color still disabled pending preview')
