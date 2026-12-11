"""Bounded camera-query logging; no photographs, no binary or boot changes."""
import json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
props={name:sh('getprop '+name) for name in ['persist.camera.global.debug','persist.camera.mct.debug','persist.camera.sensor.debug']}
def restart():
 sh('stop cameraserver; stop qcamerasvr; start qcamerasvr; start cameraserver')
 for _ in range(60):
  state=sh('dumpsys media.camera')
  if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:return
  time.sleep(.2)
 raise RuntimeError('camera enumeration')
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
path=P/'private/query-route.log'
with path.open('w') as log:
 reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','mm-camera:V','QCamera3HWI:I','QCamera3CropRegionMapper:I','LumiaCamera2AF:I','LumiaCamera2Check:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
 try:
  for name in props:sh('setprop '+name+' 2')
  restart()
  for camera,activity in [('0','Camera2AFCheckActivity'),('1','Camera2CheckActivity')]:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' --es camera '+camera)
   end='PASS_PUBLIC_CAMERA2_AF' if camera=='0' else 'PASS_PUBLIC_CAMERA2 camera=1'
   for _ in range(100):
    text=path.read_text()
    if end in text:break
    if 'FAIL ' in text or 'FATAL EXCEPTION' in text:raise RuntimeError(text[-3000:])
    time.sleep(.25)
   else:raise RuntimeError('camera did not complete')
   sh('am force-stop org.lineageos.lumiacameracheck')
 finally:
  sh('am force-stop org.lineageos.lumiacameracheck')
  for name,value in props.items():sh('setprop '+name+' '+("'" + value + "'"))
  restart();reader.terminate();reader.wait(timeout=3)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
assert before['boot']==after['boot'] and before['worker']==after['worker']
(P/'query-route-capture.json').write_text(json.dumps(dict(before=before,after=after,properties_restored=props,photos_saved=False),indent=2)+'\n')
print('Captured',path.stat().st_size,'bytes; debug settings restored; phone boot/AF worker unchanged.')
