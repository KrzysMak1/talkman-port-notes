"""One planned ordinary Android reboot; no image flash or partition change."""
import datetime,json,pathlib,subprocess,time
from zoneinfo import ZoneInfo
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=20).stdout.strip()
boot_hash='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]==boot_hash
paths=['/vendor/lib/liboemcamera.so','/vendor/lib/libmmcamera_interface.so','/vendor/lib/hw/camera.msm8992.so','/vendor/lib/libtalkman_windows_af.so','/vendor/bin/talkman-stock-afd']
before=dict(boot_id=sh('cat /proc/sys/kernel/random/boot_id'),boot_sha256=boot_hash,payloads={p:sh('sha256sum '+p).split()[0] for p in paths},planned=True,host_time=datetime.datetime.now(ZoneInfo('Europe/Warsaw')).isoformat(),no_images_flashed=True)
(P/'planned-reboot-before.json').write_text(json.dumps(before,indent=2)+'\n')
subprocess.run(A+['reboot'],check=True,capture_output=True,timeout=15)
start=time.monotonic();connected=False
while time.monotonic()-start<150:
 try:
  r=subprocess.run(A+['shell','getprop sys.boot_completed'],capture_output=True,text=True,timeout=3)
  if r.returncode==0 and r.stdout.strip()=='1':connected=True;break
 except subprocess.TimeoutExpired:pass
 time.sleep(1)
if not connected:raise RuntimeError('Boot did not complete within150s; preserve all recovery files and inspect USB.')
subprocess.run(A+['root'],check=True,capture_output=True,timeout=15)
for _ in range(50):
 try:
  if sh('id -u')=='0':break
 except subprocess.CalledProcessError:pass
 time.sleep(.3)
else:raise RuntimeError('ADB root did not return')
sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
after=dict(boot_id=sh('cat /proc/sys/kernel/random/boot_id'),boot_sha256=sh('sha256sum /dev/block/mmcblk0p37').split()[0],payloads={p:sh('sha256sum '+p).split()[0] for p in paths},boot_completed=True,original_AF_service=sh('getprop init.svc.talkman-stock-af'),worker_pid=sh('pidof talkman-stock-afd'),daemon_pid=sh('pidof mm-qcamera-daemon'),AF_property=sh('getprop persist.camera.talkman.windowsaf'),all_stock_workers=sh('ps -AZ | grep talkman-stock'),elapsed_seconds=round(time.monotonic()-start,1),planned=True)
assert before['boot_id']!=after['boot_id']
assert before['payloads']==after['payloads'] and after['boot_sha256']==boot_hash
after['init_AF_autostart_passed']=after['original_AF_service']=='running' and bool(after['worker_pid']) and after['AF_property']=='1'
(P/'planned-reboot-result.json').write_text(json.dumps(after,indent=2)+'\n')
print(json.dumps(after,indent=2))
