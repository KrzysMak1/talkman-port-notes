"""Read-only by default. --apply restores the five preceding vendor files."""
from pathlib import Path
import json,hashlib,subprocess,sys,time
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
M=json.loads((P/'manifest.json').read_text());allowed={'/vendor/lib/libtalkman_windows_af.so','/vendor/lib/libtalkman_windows_awb.so','/vendor/bin/talkman-stock-awbd','/vendor/etc/init/talkman-stock-awb.rc','/vendor/build.prop'}
assert len(M['files'])==5 and{r['target']for r in M['files']}==allowed
for r in M['files']:
 assert r['name']==Path(r['target']).name
 assert hashlib.sha256((P/r['name']).read_bytes()).hexdigest()==r['restore_sha256']
 assert sh('sha256sum '+r['target']).split()[0]==r['installed_sha256']
if '--apply'not in sys.argv:print('PASS read-only rollback preflight: five installed files and five backups match; nothing changed');sys.exit()
remote='/data/local/tmp/talkman-original-AEC-rollback';sh('mkdir -p '+remote)
for r in M['files']:
 subprocess.run(A+['push',str(P/r['name']),remote+'/'+r['name']],check=True,capture_output=True)
 assert sh('sha256sum '+remote+'/'+r['name']).split()[0]==r['restore_sha256']
boot=sh('cat /proc/sys/kernel/random/boot_id');sh('setprop persist.camera.talkman.windowsae 0; setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr; stop talkman-stock-awb-rear; stop talkman-stock-awb-front');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for r in M['files']:
  t=r['target'];mode='0755'if'/bin/'in t else'0644';sh('cp '+remote+'/'+r['name']+' '+t+'.new && chmod '+mode+' '+t+'.new && chown 0:0 '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t)
  assert sh('sha256sum '+t).split()[0]==r['restore_sha256']
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start talkman-stock-awb-rear; start talkman-stock-awb-front; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('PASS five previous vendor files restored; no phone reboot or partition flashing')
