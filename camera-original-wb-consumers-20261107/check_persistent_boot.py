"""Announced ordinary Android reboot; never bootloader or flash."""
import pathlib,json,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=12).strip()
assert not(P/'persistent-boot.json').exists()
assert json.loads((P/'camera1-and-jpeg.json').read_text())['status']=='PASS'
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'))
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
sh('setprop persist.camera.talkman.windiag 0; setprop persist.camera.talkman.lscdiag 0')
(P/'persistent-boot-prepared.json').write_text(json.dumps(dict(status='PREPARED',planned=True,before=before,method='adb reboot',images_flashed=False),indent=2)+'\n')
subprocess.run(A+['reboot'],check=True,timeout=15);start=time.monotonic();ready=False
while time.monotonic()-start<110:
 try:
  if sh('getprop sys.boot_completed')=='1'and sh('cat /proc/sys/kernel/random/boot_id')!=before['boot']:ready=True;break
 except(subprocess.CalledProcessError,subprocess.TimeoutExpired):pass
 time.sleep(1)
assert ready,'Normal reboot did not become ready in110s'
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'))
assert after['daemon']and after['AF']and len(after['AWB'].split())==2 and len(after['LSC'].split())==2
for name in ['talkman-stock-af','talkman-stock-awb-rear','talkman-stock-awb-front','talkman-stock-lsc','talkman-stock-front-lsc']:assert sh('getprop init.svc.'+name)=='running'
assert sh('getprop persist.camera.talkman.windowsawb')=='1'and sh('getprop persist.camera.talkman.winlsc')=='1'and sh('getprop persist.camera.talkman.wincolor')=='1'
assert '(ro,'in sh('mount | toybox grep " /vendor "')
sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
(P/'persistent-boot.json').write_text(json.dumps(dict(status='PASS',planned=True,before=before,after=after,elapsed_seconds=round(time.monotonic()-start,2),init_managed_workers_auto_started=True,images_flashed=False),indent=2)+'\n')
print('PASS normal Android reboot; all original math workers start automatically; no images flashed')
