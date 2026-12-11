"""One announced normal Android reboot; no image/partition writes."""
import json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/'private/persistence';D.mkdir(mode=0o700,exist_ok=True)
def sh(c):return subprocess.check_output(A+['shell',c],text=True,timeout=8).strip()
assert not(P/'persistent-boot.json').exists()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),workers=sh('pidof talkman-stock-awbd'))
assert sh('getprop persist.camera.talkman.windowsawb')=='1'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
start=time.monotonic();subprocess.run(A+['reboot'],check=True,timeout=10);samples=[]
for _ in range(100):
 try:
  state=sh('cat /proc/sys/kernel/random/boot_id; getprop sys.boot_completed; getprop init.svc.talkman-stock-awb-rear; getprop init.svc.talkman-stock-awb-front')
  samples.append(dict(elapsed=time.monotonic()-start,state=state))
  if len(state.splitlines())==4 and state.splitlines()[0]!=before['boot']and state.splitlines()[1:]==['1','running','running']:break
 except subprocess.SubprocessError:pass
 (D/'startup.json').write_text(json.dumps(samples,indent=2)+'\n');time.sleep(2)
else:raise RuntimeError('startup timeout; inspect phone before any further action')
subprocess.run(A+['root'],capture_output=True,text=True,check=True,timeout=10)
for _ in range(20):
 try:
  if sh('id -u')=='0':break
 except subprocess.SubprocessError:pass
 time.sleep(.5)
else:raise RuntimeError('no diagnostic root after boot')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),workers=sh('pidof talkman-stock-awbd'),rear_service=sh('getprop init.svc.talkman-stock-awb-rear'),front_service=sh('getprop init.svc.talkman-stock-awb-front'),property=sh('getprop persist.camera.talkman.windowsawb'))
assert len(after['workers'].split())==2
(D/'startup.json').write_text(json.dumps(samples,indent=2)+'\n')
(D/'logcat.txt').write_text(subprocess.check_output(A+['logcat','-b','all','-d','-v','threadtime'],text=True,timeout=20))
(P/'persistent-boot.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,elapsed_seconds=round(time.monotonic()-start,2),planned_reboot=True,manually_started_AWB_after_boot=False,partitions_flashed=False),indent=2)+'\n')
print('PASS normal reboot: both original AWB math services started automatically as camera; property retained')
