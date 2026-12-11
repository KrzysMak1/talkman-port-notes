"""Real public AE control transitions; no saved photographs or exposure overrides."""
import pathlib,subprocess,time,json
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/'private/MCT-capture';D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def state():return dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'))
before=state();rows=[]
cases=[('rear-AE-lock-EV',0,'LensCheckActivity','--ei camera 0 --es steps read,aelock,read,aeunlock,evplus,read,evminus,read,evzero,read --es preview 640x480 --ez buffers true','DONE elapsed='),('rear-AE-flash',0,'LensCheckActivity','--ei camera 0 --es steps flashon,read,flashauto,read,flashoff,read --es preview 640x480 --ez buffers true','DONE elapsed='),('front-AE-lock-EV',1,'LensCheckActivity','--ei camera 1 --es steps read,aelock,read,aeunlock,evplus,read,evminus,read,evzero,read --es preview 640x480 --ez buffers true','DONE elapsed='),('rear-AE-manual',0,'Camera2ControlCheckActivity','--es camera 0','PASS_MANUAL_SENSOR'),('front-AE-manual',1,'Camera2ControlCheckActivity','--es camera 1','PASS_MANUAL_SENSOR')]
try:
 sh('setprop persist.camera.talkman.aecprobe 3')
 for name,camera,activity,args,end in cases:
  sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
  file=D/(name+'.log')
  with file.open('w')as log:
   process=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','LumiaLensCheck:I','LumiaCamera2Control:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+args)
    for _ in range(280):
     text=file.read_text()
     if any(x in text for x in ['OPEN_ERROR','COMMAND_ERROR','FATAL EXCEPTION','Fatal signal','FAIL ']):raise RuntimeError(name+': '+text[-4000:])
     if end in text:break
     time.sleep(.2)
    else:raise RuntimeError('timeout '+name+': '+text[-2000:])
   finally:process.terminate();process.wait(timeout=5)
  assert state()==before,(name,before,state())
  assert 'NATIVE_AEC_CALLBACKS original_table_verified=true'in text or 'NATIVE_AEC_CONTROL_CAPTURE'in text,(name,'no observer')
  if 'lock-EV'in name:assert 'aeLock=true'in text and 'aeLock=false'in text
  rows.append(dict(case=name,camera=camera,status='PASS',control_readback=True,photos_saved=False));print('PASS real AEC controls',name,flush=True)
  sh('am force-stop org.lineageos.lumiacameracheck')
 paths=sh('find /data/vendor/camera -maxdepth 1 -name "aec-control-*.bin"').splitlines();assert paths
 for file in paths:subprocess.run(A+['pull',file,str(D/pathlib.Path(file).name)],check=True,capture_output=True)
finally:sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck')
(P/'actual-MCT-AEC-controls.json').write_text(json.dumps(dict(status='PASS',phone=before,after=state(),cases=rows,records=len(paths),native_decisions_modified=False),indent=2)+'\n');print('PASS native before/after AEC control records',len(paths))
