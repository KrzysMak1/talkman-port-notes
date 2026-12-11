"""Finish verification of the already requested reboot. Does NOT reboot."""
import pathlib,json,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=15).strip()
prepared=json.loads((P/'persistent-boot-prepared.json').read_text());before=prepared['before'];assert sh('getprop sys.boot_completed')=='1'
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'));assert after['boot']!=before['boot']and after['daemon']and after['AF']and len(after['AWB'].split())==2 and len(after['LSC'].split())==2
for name in ['talkman-stock-af','talkman-stock-awb-rear','talkman-stock-awb-front','talkman-stock-lsc','talkman-stock-front-lsc']:assert sh('getprop init.svc.'+name)=='running'
for name in ['windowsawb','winlsc','wincolor']:assert sh('getprop persist.camera.talkman.'+name)=='1'
assert '(ro,'in sh('mount | toybox grep " /vendor "')
sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
(P/'persistent-boot.json').write_text(json.dumps(dict(status='PASS',planned=True,planned_reboots=1,rebooted_again=False,before=before,after=after,init_managed_workers_auto_started=True,images_flashed=False,verification_note='All initial boot/service checks passed; an early input-injection attempt was temporarily denied. Root ADB was already enabled, retry after service readiness succeeded. This completion did not request another reboot.'),indent=2)+'\n');print('PASS ordinary planned reboot; original math services automatically running; swipe retry succeeded; no second reboot')
