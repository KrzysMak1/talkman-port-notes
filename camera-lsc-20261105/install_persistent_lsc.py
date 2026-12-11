"""Install tested camera userspace files; preserve exact previous files and data."""
from pathlib import Path
import subprocess, hashlib, json, shlex, time
P=Path(__file__).resolve().parent; R=P.parents[1]; A=['adb','-s','<SERIAL>']
OUT=R/'work/android/out/target/product/talkman'; PRIV=P/'private/persistent-install'
PRIV.mkdir(parents=True,exist_ok=True); PRIV.chmod(0o700)
def run(*args,**kw):return subprocess.run(A+list(args),check=True,capture_output=True,timeout=45,**kw)
def sh(cmd):return run('shell',cmd,text=True).stdout.strip()
def sha(b):return hashlib.sha256(b).hexdigest()
entries=[
 (OUT/'vendor/lib/libtalkman_windows_lsc.so','/vendor/lib/libtalkman_windows_lsc.so',0o644,'u:object_r:vendor_file:s0'),
 (OUT/'vendor/bin/talkman-stock-lscd','/vendor/bin/talkman-stock-lscd',0o755,'u:object_r:camera_exec:s0'),
 (OUT/'vendor/etc/init/talkman-stock-lsc.rc','/vendor/etc/init/talkman-stock-lsc.rc',0o644,'u:object_r:vendor_configs_file:s0'),
 (R/'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-iq-mapped.bin','/vendor/etc/camera/windows-iq-mapped.bin',0o644,'u:object_r:camera_config_file:s0'),
 (R/'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-rear.dcc','/vendor/etc/camera/windows-rear.dcc',0o644,'u:object_r:camera_config_file:s0'),
 (R/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin','/data/vendor/camera/windows-owner-parsed-nvm.bin',0o640,'u:object_r:vendor_camera_data_file:s0'),
 (R/'work/android/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-front.dcc','/vendor/etc/camera/windows-front.dcc',0o644,'u:object_r:camera_config_file:s0'),
 (P/'private/front-owner-parsed-nvm.bin','/data/vendor/camera/windows-owner-front-parsed-nvm.bin',0o640,'u:object_r:vendor_camera_data_file:s0'),
 (R/'work/camera-resume-20261104/color/windows-owner-front-color.lcm','/data/vendor/camera/windows-owner-front-color.lcm',0o640,'u:object_r:vendor_camera_data_file:s0')]
assert sh('getprop sys.boot_completed')=='1'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id'); rows=[]
managed=bool(sh('getprop init.svc.talkman-stock-lsc'))
assert int(sh('df -k /vendor').splitlines()[-1].split()[3])>8000
for index,(source,target,mode,label) in enumerate(entries):
 data=source.read_bytes(); row=dict(source=str(source),target=target,sha256=sha(data),mode=oct(mode),label=label)
 if sh('if [ -f '+shlex.quote(target)+' ]; then echo yes; fi')=='yes':
  old=run('exec-out','cat '+shlex.quote(target)).stdout; backup=PRIV/(Path(target).name+'.'+sha(old)[:16]+'.before')
  if not backup.exists():backup.write_bytes(old)
  row.update(backup=str(backup),before_sha256=sha(old))
 stage='/data/local/tmp/talkman-stock-lsc-nov05/persistent-'+str(index)
 run('push',str(source),stage)
 assert sh('sha256sum '+stage).split()[0]==row['sha256']
 row['stage']=stage; rows.append(row)
manifest=PRIV/('installation-'+str(time.time_ns())+'.json')
manifest.write_text(json.dumps(dict(boot=boot,files=rows),indent=2)+'\n')
sh('am force-stop org.lineageos.lumiacamera; am force-stop org.lineageos.lumiacameracheck; stop cameraserver; stop qcamerasvr')
if managed:
 sh('stop talkman-stock-front-lsc; stop talkman-stock-lsc')
 for i in range(40):
  if sh('getprop init.svc.talkman-stock-lsc')=='stopped' and sh('getprop init.svc.talkman-stock-front-lsc')=='stopped':break
  time.sleep(.1)
 else:raise RuntimeError('Calibration services did not stop; no files replaced')
try:
 sh('mount -o remount,rw /vendor')
 for row in rows:
  t=row['target']; tmp=t+'.lsc-install'; owner='1006:1006' if t.startswith('/data/') else '0:0'
  sh('cp '+row['stage']+' '+tmp+' && chown '+owner+' '+tmp+' && chmod '+row['mode'][2:]+' '+tmp+' && chcon '+row['label']+' '+tmp+' && mv -f '+tmp+' '+t)
  assert sh('sha256sum '+t).split()[0]==row['sha256']
 for pid in sh('pidof worker || true').split():
  if sh('readlink /proc/'+pid+'/exe')=='/data/local/tmp/talkman-stock-lsc-nov05/worker':sh('kill '+pid)
 for pid in sh('pidof worker-front-candidate || true').split():
  if sh('readlink /proc/'+pid+'/exe')=='/data/local/tmp/talkman-stock-lsc-nov05/worker-front-candidate':sh('kill '+pid)
 for pid in sh('pidof talkman-stock-lscd || true').split():
  if sh('readlink /proc/'+pid+'/exe') in ['/vendor/bin/talkman-stock-lscd','/vendor/bin/talkman-stock-lscd (deleted)']:sh('kill '+pid)
 sh('setprop persist.camera.talkman.winlsc 1; setprop persist.camera.talkman.winfrontlsc 1; sync')
 # init reads the new service after a normal reboot; detached canonical worker
 # supplies the exact same service in the current boot.
 if managed:sh('start talkman-stock-lsc; start talkman-stock-front-lsc')
 else:
  sh('setsid /vendor/bin/talkman-stock-lscd > /data/vendor/camera/stock-lsc-worker.log 2>&1 < /dev/null &')
  sh('setsid /vendor/bin/talkman-stock-lscd front > /data/vendor/camera/stock-front-lsc-worker.log 2>&1 < /dev/null &')
 time.sleep(1)
 if not managed:
  assert 'STOCK_LSC_READY' in sh('cat /data/vendor/camera/stock-lsc-worker.log')
  assert 'STOCK_LSC_READY' in sh('cat /data/vendor/camera/stock-front-lsc-worker.log')
 else:
  assert sh('getprop init.svc.talkman-stock-lsc')=='running'
  assert sh('getprop init.svc.talkman-stock-front-lsc')=='running'
 assert sh('pidof talkman-stock-lscd')
finally:
 sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('Installed canonical stock LSC worker, original math/DCC, private owner calibration and startup service; exact previous files retained.')
