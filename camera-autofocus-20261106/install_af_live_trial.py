"""Reversible userspace trial, property off. No boot or partition flashing."""
import hashlib,json,pathlib,shlex,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
remote='/data/local/tmp/talkman-calibration-20261106/af-live-test'
old='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
target='/vendor/lib/libmmcamera2_q3a_core.so';helper='/vendor/lib/libtalkman_windows_af.so'
def run(*a):return subprocess.run(A+list(a),check=True,capture_output=True,text=True,timeout=35).stdout
def sh(s):return run('shell',s).strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert json.loads((P/'af-live-consumer-validation.json').read_text())['status']=='PASS'
boot=sh('cat /proc/sys/kernel/random/boot_id');pid=sh('pidof mm-qcamera-daemon')
current=sh('sha256sum '+target).split()[0]
assert current in (old,digest(P/'libmmcamera2_q3a_core-original-af.so'))
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera')
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
backup=P/'private/q3a-before-live-trial.so'
if current==old:run('pull',target,str(backup))
assert digest(backup)==old
run('push',str(backup),remote+'/q3a-before-live-trial.so')
sources=[(P/'libmmcamera2_q3a_core-original-af.so',target),(P/'libtalkman_windows_af.so',helper)]
for source,path in sources:
 run('push',str(source),remote+'/'+source.name)
 assert sh('sha256sum '+remote+'/'+source.name).split()[0]==digest(source)
def stop():
 sh('stop cameraserver; stop qcamerasvr')
 for _ in range(40):
  if sh('getprop init.svc.qcamerasvr; getprop init.svc.cameraserver').splitlines()==['stopped','stopped']:return
  time.sleep(.1)
 raise RuntimeError('camera services did not stop')
def copy(stage,path):
 temp=path+'.af-new'
 sh(' && '.join(['cp '+shlex.quote(stage)+' '+shlex.quote(temp),'chmod 0644 '+temp,'chown 0:0 '+temp,'chcon u:object_r:vendor_file:s0 '+temp,'mv '+temp+' '+path]))
try:
 sh('setprop persist.camera.talkman.windowsaf 0');stop();sh('mount -o remount,rw /vendor')
 for source,path in sources:copy(remote+'/'+source.name,path);assert sh('sha256sum '+path).split()[0]==digest(source)
 sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
 for _ in range(40):
  if sh('getprop init.svc.qcamerasvr; getprop init.svc.cameraserver').splitlines()==['running','running']:break
  time.sleep(.1)
 else:raise RuntimeError('camera services did not start')
 assert sh('cat /proc/sys/kernel/random/boot_id')==boot
 report=dict(installed=True,enabled=False,boot_id=boot,daemon_before=pid,daemon_after=sh('pidof mm-qcamera-daemon'),rollback=str(backup),phone_rollback=remote+'/q3a-before-live-trial.so',payloads={path:digest(source) for source,path in sources},scope='Guarded original Windows single AF, full unzoomed center viewport, original auxiliary constructor defaults; not complete Windows parity')
 (P/'af-live-trial-installation.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
except Exception:
 stop();sh('mount -o remount,rw /vendor');copy(remote+'/q3a-before-live-trial.so',target)
 sh('setprop persist.camera.talkman.windowsaf 0; mount -o remount,ro /vendor; start qcamerasvr; start cameraserver');raise
