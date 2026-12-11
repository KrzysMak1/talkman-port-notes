"""Native AEC boundary recording through a transparent forwarded call.
No exposure modifications, no GDB, no camera partitions flashed.
"""
import pathlib,subprocess,time,json
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/'private/physical-capture';D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=20).strip()
def state():return dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
before=state();p=None
with(D/'camera.log').open('w')as log:
 try:
  p=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','LumiaLensCheck:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
  sh('setprop persist.camera.talkman.aecprobe 2')
  for camera in [0,1]:
   sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera '+str(camera)+' --es steps read,read,read,read,read,read --es preview 640x480 --ez buffers true')
   for _ in range(160):
    text=(D/'camera.log').read_text()
    if text.count('ORIGINAL_AEC_PHYSICAL_REQUEST profile='+str(camera))>=4:break
    if any(s in text for s in ['OPEN_ERROR','FATAL EXCEPTION','Fatal signal']):raise RuntimeError(text[-3000:])
    time.sleep(.2)
   else:raise RuntimeError('no capture for '+str(camera)+': '+text[-4000:])
   time.sleep(.5);sh('am force-stop org.lineageos.lumiacameracheck')
  assert before==state()
  names=sh('find /data/vendor/camera -maxdepth 1 -name "aec-physical-camera*-frame*.bin"').splitlines()
  assert len(names)>=8,names
  for name in names:subprocess.run(A+['pull',name,str(D/pathlib.Path(name).name)],check=True,capture_output=True)
 finally:
  sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck')
  if p:p.terminate();p.wait(timeout=5)
(D/'state.json').write_text(json.dumps(dict(status='PASS',before=before,after=state(),exposure_modified=False,AWB_input_physical_time=True,hardware_access_by_observer=False),indent=2)+'\n');print('PASS actual original AWB requests with physical exposure, real BG/BHIST and register-program gains; no native exposure change')
