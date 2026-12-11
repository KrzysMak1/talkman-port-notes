import json,pathlib,subprocess,sys,time
P=pathlib.Path(__file__).resolve().parent;camera=int(sys.argv[1]);label=sys.argv[2];assert camera in(0,1)and label.replace('-','').isalnum()
A=['adb','-s','<SERIAL>'];D=P/'private'/label;D.mkdir(mode=0o700,exist_ok=True)
def sh(c):return subprocess.check_output(A+['shell',c],text=True,timeout=15).strip()

def wait_camera_idle():
 for _ in range(45):
  if 'Active Camera Clients:\n[]' in sh('dumpsys media.camera'):return
  time.sleep(.2)
 raise RuntimeError('previous camera client has not finished closing')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-awbd'))
path=D/('camera'+str(camera)+'.log');assert not path.exists()
with path.open('w')as log:
 proc=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','LumiaCamera2Check:I','TalkmanWindowsLSC:I','TalkmanWindowsColor:I','TalkmanWindowsAWB:I','libc:F','DEBUG:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
 try:
  sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
  wait_camera_idle()
  sh('am start -n org.lineageos.lumiacameracheck/.Camera2CheckActivity --ez saveCalibration true --es camera '+str(camera))
  for _ in range(180):
   text=path.read_text()
   if 'PASS_PUBLIC_CAMERA2 camera='+str(camera)in text:break
   if 'LumiaCamera2Check'in text and'FAIL 'in text:raise RuntimeError(text[-4000:])
   time.sleep(.3)
  else:raise RuntimeError('camera timeout: '+path.read_text()[-4000:])
 finally:
  proc.terminate();proc.wait(timeout=5);sh('am force-stop org.lineageos.lumiacameracheck')
  wait_camera_idle()
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-awbd'))
assert before==after,(before,after)
(D/('camera'+str(camera)+'-state.json')).write_text(json.dumps(dict(status='PASS',before=before,after=after,photos_saved=False),indent=2)+'\n')
print('PASS actual public CCM/LSC metadata capture camera',camera,'boot/daemon/workers unchanged')
