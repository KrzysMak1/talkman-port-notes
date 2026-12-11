"""Bounded actual manual session reopens to diagnose configuration lifetime.
Records a missing-original-WB case as OBSERVED, never falsely marks it PASS.
"""
import pathlib,subprocess,time,json,re,sys
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/('private/config-order-fixed' if '--fixed' in sys.argv else 'private/config-order-reopens');D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
rows=[]
try:
 sh('setprop persist.camera.talkman.aecprobe 0')
 for number in range(14 if '--fixed' in sys.argv else 30):
  camera=number%2;sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
  for _ in range(45):
   if 'Active Camera Clients:\n[]' in sh('dumpsys media.camera'):break
   time.sleep(.2)
  else:raise RuntimeError('client did not close')
  path=D/f'{number}-camera{camera}.log'
  with path.open('w')as log:
   proc=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','LumiaCamera2Control:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('am start -n org.lineageos.lumiacameracheck/.Camera2ControlCheckActivity --es camera '+str(camera)+' --el exposureNanos 10000000 --ei iso 200')
    for _ in range(150):
     text=path.read_text()
     if any(v in text for v in ['FAIL ','FATAL EXCEPTION','Fatal signal']):raise RuntimeError(text[-3000:])
     if 'PASS_SINGLE_MANUAL_SENSOR' in text:break
     time.sleep(.2)
    else:raise RuntimeError('timeout')
   finally:proc.terminate();proc.wait(timeout=5)
  forwarded='ORIGINAL_AWB_APPLIED profile='+str(camera)in text
  failures=[line for line in text.splitlines()if'AEC_MANUAL_MODE_UNAVAILABLE'in line]
  rows.append(dict(number=number,camera=camera,public_manual_readback=True,original_forwarded=forwarded,mode_failures=failures));print(number,camera,'original_forwarded',forwarded,*failures,flush=True)
  if not forwarded:break
finally:sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck')
(P/('configuration-order-fixed.json' if '--fixed' in sys.argv else 'configuration-order-observations.json')).write_text(json.dumps(dict(status=('PASS' if len(rows)==14 and all(r['original_forwarded'] for r in rows) else 'FAIL') if '--fixed' in sys.argv else 'OBSERVED',cases=rows),indent=2)+'\n')
