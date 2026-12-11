from pathlib import Path
import subprocess,time,json,datetime
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];prior=json.loads((P/'planned-reboot-before.json').read_text())
subprocess.run(A+['reboot'],check=True,timeout=10);start=time.monotonic();result=None
while time.monotonic()-start<110:
 try:
  r=subprocess.run(A+['shell','getprop sys.boot_completed; cat /proc/sys/kernel/random/boot_id; id -u'],capture_output=True,text=True,timeout=5)
  lines=r.stdout.strip().splitlines()
  if len(lines)>=3 and lines[0]=='1' and lines[1]!=prior['boot_id']:
   result=dict(host=datetime.datetime.now().astimezone().isoformat(),boot_completed=True,boot_id=lines[1],seconds=time.monotonic()-start,uid=lines[2]);break
 except subprocess.TimeoutExpired:pass
 time.sleep(1)
if result is None:raise RuntimeError('Android did not finish normal reboot in110seconds')
if result['uid']!='0':subprocess.run(A+['root'],check=True,timeout=10);time.sleep(2)
state=subprocess.run(A+['shell','dumpsys media.camera; getprop persist.camera.HAL3.enabled; getprop persist.camera.talkman.wincolor; getprop persist.camera.talkman.windiag'],capture_output=True,text=True,timeout=25).stdout
(P/'private/normal-reboot-camera-service.txt').write_text(state);result['both_real_cameras']='Number of camera devices: 2' in state;result['native_camera2']=('device@3.3/legacy/0' in state or 'device@3.2/legacy/0' in state)
(P/'normal-reboot-result.json').write_text(json.dumps(result,indent=2));print(json.dumps(result,indent=2));assert result['both_real_cameras'] and result['native_camera2']
