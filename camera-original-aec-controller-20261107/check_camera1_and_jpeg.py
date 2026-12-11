"""Actual Camera1 preset transitions and full-resolution JPEG in RAM only."""
import pathlib,subprocess,time,json,re
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/'private/camera1-final';D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def state():return dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'))

def wait_camera_idle():
 for _ in range(45):
  if 'Active Camera Clients:\n[]' in sh('dumpsys media.camera'):return
  time.sleep(.2)
 raise RuntimeError('previous camera client has not finished closing')
before=state();rows=[]
try:
 for camera in [0,1]:
  for kind in ['presets','jpeg']:
   label=f'{kind}-{camera}';path=D/(label+'.log');assert not path.exists()
   sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
   wait_camera_idle()
   steps='wbincandescent,read,wbfluorescent,read,wbdaylight,read,wbcloudy,read,wbauto,read'if kind=='presets'else'read,capture,read';picture='4992x3744'if camera==0 else'2592x1944'
   with path.open('w')as log:
    p=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','LumiaLensCheck:I','TalkmanWindowsAWB:I','TalkmanWindowsColor:I','TalkmanWindowsLSC:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
    try:
     sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera '+str(camera)+' --es steps '+steps+' --es preview 640x480 --es picture '+picture+' --ez buffers true')
     for _ in range(240):
      text=path.read_text()
      if any(x in text for x in ['OPEN_ERROR','COMMAND_ERROR','JPEG_ERROR','FATAL EXCEPTION','Fatal signal']):raise RuntimeError(text[-5000:])
      if 'DONE elapsed='in text:break
      time.sleep(.25)
     else:raise RuntimeError('timeout '+text[-5000:])
    finally:p.terminate();p.wait(timeout=4)
   text=path.read_text();assert 'FIRST_REAL_FRAME'in text
   if kind=='presets':
    modes=set(int(v)for v in re.findall(r'ORIGINAL_AWB_APPLIED .*windowsMode=(\d+)',text));assert modes.issuperset({0,1,2,3,4}),(camera,modes)
   else:assert f'PASS_MEMORY_JPEG camera={camera} dimensions={picture}'in text
   assert before==state(),(before,state());rows.append(dict(camera=camera,kind=kind,status='PASS',dimensions=picture if kind=='jpeg'else None,photographs_saved=False));print('PASS Camera1',camera,kind,flush=True)
finally:sh('am force-stop org.lineageos.lumiacameracheck')
(P/'camera1-and-jpeg.json').write_text(json.dumps(dict(status='PASS',phone=before,cases=rows,full_resolution_JPEG_decoded=True,photos_saved=False,scene_quality_compared=False),indent=2)+'\n')
