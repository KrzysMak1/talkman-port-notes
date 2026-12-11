"""Read-only preflight by default; --apply restores five previous camera files."""
from pathlib import Path
import hashlib,json,subprocess,sys,time
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
M=json.loads((P/'manifest.json').read_text())['files']
allowed={'/vendor/lib/libtalkman_windows_awb.so','/vendor/lib/libtalkman_windows_color.so','/vendor/lib/hw/camera.msm8992.so','/vendor/bin/talkman-stock-awbd','/vendor/bin/talkman-stock-lscd'}
assert len(M)==5 and{r['target']for r in M}==allowed
for r in M:
 assert r['name']==Path(r['target']).name
 assert hashlib.sha256((P/r['name']).read_bytes()).hexdigest()==r['restore_sha256']
 assert sh('sha256sum '+r['target']).split()[0]==r['installed_sha256']
assert sh('getprop ro.product.device')=='talkman'
if '--apply'not in sys.argv:
 print('PASS read-only rollback preflight: five current files and five backups match; nothing changed');sys.exit()
remote='/data/local/tmp/camera-Kelvin-rollback-20261113';sh('mkdir -p '+remote)
for r in M:
 subprocess.run(A+['push',str(P/r['name']),remote+'/'+r['name']+'.old'],check=True,capture_output=True)
 sh('cp '+r['target']+' '+remote+'/'+r['name']+'.current')
 assert sh('sha256sum '+remote+'/'+r['name']+'.old').split()[0]==r['restore_sha256']
 assert sh('sha256sum '+remote+'/'+r['name']+'.current').split()[0]==r['installed_sha256']
boot=sh('cat /proc/sys/kernel/random/boot_id')
services=['cameraserver','qcamerasvr','talkman-stock-awb-rear','talkman-stock-awb-front','talkman-stock-lsc','talkman-stock-front-lsc']
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera')
for s in services:sh('stop '+s)
time.sleep(.3)
def replace(r,suffix):
 t=r['target'];mode='0755'if'/bin/'in t else'0644'
 sh('cp '+remote+'/'+r['name']+suffix+' '+t+'.parity-new && chmod '+mode+' '+t+'.parity-new && chown 0:0 '+t+'.parity-new && chcon u:object_r:vendor_file:s0 '+t+'.parity-new && mv '+t+'.parity-new '+t)
try:
 sh('mount -o remount,rw /vendor')
 try:
  for r in M:
   replace(r,'.old');assert sh('sha256sum '+r['target']).split()[0]==r['restore_sha256']
 except BaseException:
  for r in M:replace(r,'.current')
  raise
 sh('sync')
finally:
 sh('mount -o remount,ro /vendor')
 for s in reversed(services):sh('start '+s)
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('PASS five preceding camera files restored; no phone reboot, partition flashing, NVM or user-data changes. App backup remains separate.')
