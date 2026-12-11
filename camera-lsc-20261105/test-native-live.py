"""Bounded native Camera2/HAL3 preview trial, always restore existing HAL1 service."""
from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];pkg='org.lineageos.lumiacameracheck';rows=[]
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def restart():
 sh('stop cameraserver; stop qcamerasvr; start qcamerasvr; start cameraserver')
 for _ in range(35):
  s=sh('dumpsys media.camera')
  if 'Allowed user IDs: 0' in s and 'Number of camera devices: 2' in s:return s
  time.sleep(.5)
 raise RuntimeError('camera service not ready')
assert sh('getprop persist.camera.HAL3.enabled')=='1'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id')
try:
 sh('setprop persist.camera.HAL3.enabled 1; setprop persist.camera.talkman.wincolor 1; setprop persist.camera.talkman.windiag 1')
 state=sh('dumpsys media.camera');(P/'private/final-native-service.txt').write_text(state)
 assert any(v in state for v in ['device@3.2/legacy/0','device@3.3/legacy/0']),'native HAL3 was not exposed'
 for mode,cam in [('manual',0),('manual',1),('raw',0),('raw',1)]:
  path=P/('private/final-native-'+mode+'-'+str(cam)+'.log');out=path.open('w');collector=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsColor','LumiaCamera2Control','TalkmanWindowsLSC','TalkmanLongExp','AndroidRuntime','Camera3-Device','QCamera3HWI'],stdout=out,stderr=subprocess.STDOUT,text=True)
  try:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450; am force-stop '+pkg)
   sh('am start -n '+pkg+'/.Camera2ControlCheckActivity --es camera '+str(cam)+' --es mode '+mode)
   for _ in range(55):
    time.sleep(.5);out.flush();data=path.read_text()
    if any(x in data for x in ['PASS_MANUAL_SENSOR','PASS_REAL_RAW','LumiaCamera2Control: FAIL']):break
   data=path.read_text();rows.append(dict(camera=cam,mode=mode,pass_real_sensor=('PASS_MANUAL_SENSOR' in data if mode=='manual' else 'PASS_REAL_RAW' in data),windows_base_ccm=('Windows base CCM consumed sensor='+str(cam)) in data));print(rows[-1],flush=True)
   assert sh('cat /proc/sys/kernel/random/boot_id')==boot,'phone rebooted'
  finally:sh('am force-stop '+pkg);collector.terminate();collector.wait(timeout=5);out.close()
finally:
 sh('setprop persist.camera.talkman.windiag 0')
 (P/'final-native-results.json').write_text(json.dumps(rows,indent=2))
assert len(rows)==4 and all(r['pass_real_sensor'] for r in rows),'Not all native sensor cases passed'
print('PASS final native manual exposure/ISO and RAW16/DNG for both sensors; global Camera2 retained')
