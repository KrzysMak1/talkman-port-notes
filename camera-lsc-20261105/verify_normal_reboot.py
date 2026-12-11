"""A normal Android restart only; verify persistent calibrated camera services."""
from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=20).stdout.strip()
assert sh('getprop sys.boot_completed')=='1'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot_hash='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]==boot_hash
before=sh('cat /proc/sys/kernel/random/boot_id');p=P/'private/normal-reboot-verification.json'
journal=dict(before=before,command='adb reboot (normal Android)',boot_partition_sha256_before=boot_hash)
p.write_text(json.dumps(journal,indent=2)+'\n');subprocess.run(A+['reboot'],check=True,capture_output=True,timeout=15)
for i in range(100):
 time.sleep(1)
 try:
  if sh('getprop sys.boot_completed')=='1':break
 except (subprocess.SubprocessError,ValueError):pass
else:raise RuntimeError('Android has not completed normal boot; no flashing attempted')
if sh('id -u')!='0':
 subprocess.run(A+['root'],check=True,capture_output=True,timeout=15)
 subprocess.run(A+['wait-for-device'],check=True,capture_output=True,timeout=20)
after=sh('cat /proc/sys/kernel/random/boot_id');assert after!=before
for i in range(40):
 state=sh('dumpsys media.camera')
 services={n:sh('getprop init.svc.'+n) for n in ['qcamerasvr','cameraserver','talkman-stock-lsc','talkman-stock-front-lsc']}
 if 'Number of camera devices: 2' in state and all(s=='running' for s in services.values()):break
 time.sleep(.5)
journal.update(after=after,services=services,worker_pids=sh('pidof talkman-stock-lscd || true'),boot_partition_sha256_after=sh('sha256sum /dev/block/mmcblk0p37').split()[0],public_cameras=2 if 'Number of camera devices: 2' in state else 0)
p.write_text(json.dumps(journal,indent=2)+'\n');print(json.dumps(journal,indent=2),flush=True)
assert all(s=='running' for s in services.values()) and len(journal['worker_pids'].split())==2
assert journal['public_cameras']==2 and journal['boot_partition_sha256_after']==boot_hash
