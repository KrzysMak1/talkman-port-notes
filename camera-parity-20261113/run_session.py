from pathlib import Path
import subprocess,sys,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];label=sys.argv[1];camera=sys.argv[2];activity=sys.argv[3]if len(sys.argv)>3 else'LensCheckActivity';extras=' '.join(sys.argv[4:])if len(sys.argv)>4 else'--es steps read,read,read,read,read,read --es preview 640x480 --ez buffers true'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=20).strip()
def idle():
 for _ in range(60):
  if 'Active Camera Clients:\n[]'in sh('dumpsys media.camera'):return
  time.sleep(.2)
 raise RuntimeError('camera still closing')
D=P/'sessions';D.mkdir(mode=0o700,exist_ok=True);path=D/(label+'.log');assert not path.exists()
sh('am force-stop org.lineageos.lumiacameracheck');idle();before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),workers=sh('pidof talkman-stock-awbd'))
with path.open('w')as log:
 process=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','TalkmanWindowsAF:I','TalkmanWindowsLSC:I','TalkmanWindowsColor:I','TalkmanWindowsGamma:I','TalkmanSensorACK:I','LumiaCamera2Gamma:I','LumiaLensCheck:I','LumiaCamera2Control:I','LumiaCamera2Check:I','LumiaCamera2AF:I','LumiaCamera2WB:I','LumiaCamera2ManualWB:I','LumiaCamera2Kelvin:I','AndroidRuntime:E','libc:F','DEBUG:F'],stdout=log,stderr=subprocess.STDOUT)
 try:
  sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard');sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' --e'+('s'if activity!='LensCheckActivity'else'i')+' camera '+camera+' '+extras)
  for _ in range(360):
   text=path.read_text()
   if any(x in text for x in ['DONE elapsed','PASS_PUBLIC_CAMERA2 camera=','PASS_MANUAL_SENSOR camera=','PASS_SINGLE_MANUAL_SENSOR camera=','PASS_AE_SWITCH_SENSOR camera=','PASS_PUBLIC_CAMERA2_AF','PASS_PUBLIC_CAMERA2_WB','PASS_PUBLIC_CAMERA2_MANUAL_WB','PASS_PUBLIC_CAMERA2_KELVIN','PASS_PUBLIC_CAMERA2_GAMMA']):break
   if any(x in text for x in ['FAIL ','FATAL EXCEPTION','OPEN_ERROR','COMMAND_ERROR','JPEG_ERROR','AF_TIMEOUT']):raise RuntimeError(text[-4000:])
   time.sleep(.25)
  else:raise RuntimeError('camera session timeout '+text[-4000:])
 finally:process.terminate();process.wait(timeout=5);sh('am force-stop org.lineageos.lumiacameracheck');idle()
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),workers=sh('pidof talkman-stock-awbd'));assert before==after,(before,after)
(D/(label+'.json')).write_text(json.dumps(dict(status='PASS',camera=camera,activity=activity,extras=extras,before=before,after=after,photos_saved=False),indent=2)+'\n');print('PASS_REAL_CAMERA_SESSION',label,flush=True)
