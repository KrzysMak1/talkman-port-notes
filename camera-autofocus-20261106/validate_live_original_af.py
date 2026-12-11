"""Real globally installed AF and both public camera paths; no photos."""
import json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=25).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');pid=sh('pidof mm-qcamera-daemon')
assert sh('getprop persist.camera.talkman.windowsaf')=='1'
cases=[('rear-single','LensCheckActivity','--ei camera 0 --es steps read,af,read --es preview 640x480 --ez buffers true','DONE',['ORIGINAL_AF_BEGIN','ORIGINAL_LENS_ACK','state=4','AF_RESULT success=true']),
 ('rear-manual-auto','LensCheckActivity','--ei camera 0 --es steps ratio50,auto,af,read --es preview 640x480 --ez buffers true','DONE',['ORIGINAL_AF_BEGIN','ORIGINAL_LENS_ACK','state=4','AF_RESULT success=true']),
 ('rear-repeat','LensCheckActivity','--ei camera 0 --es steps af,af,read --es preview 640x480 --ez buffers true','DONE',['ORIGINAL_AF_BEGIN','state=4','AF_RESULT success=true']),
 ('front-camera1','LensCheckActivity','--ei camera 1 --es steps read,read --ez buffers true','DONE',['FIRST_REAL_FRAME']),
 ('rear-camera2-af','Camera2AFCheckActivity','--es camera 0','PASS_PUBLIC_CAMERA2_AF',['ORIGINAL_AF_BEGIN','ORIGINAL_LENS_ACK','PASS_PUBLIC_AF']),
 ('rear-camera2','Camera2CheckActivity','--es camera 0','PASS_PUBLIC_CAMERA2',['PUBLIC_CALIBRATION']),
 ('front-camera2','Camera2CheckActivity','--es camera 1','PASS_PUBLIC_CAMERA2',['PUBLIC_CALIBRATION'])]
rows=[]
for name,activity,extras,end,required in cases:
 sh('am force-stop org.lineageos.lumiacameracheck')
 path=P/'private'/('live-original-'+name+'.log')
 with path.open('w') as log:
  reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','LumiaLensCheck:I','LumiaCamera2Check:I','LumiaCamera2AF:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
  try:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+extras)
   for _ in range(100):
    current=path.read_text()
    if end in current:break
    if 'FAIL ' in current or 'FATAL EXCEPTION' in current:raise RuntimeError(name+': '+current[-4000:])
    time.sleep(.25)
   else:raise RuntimeError(name+': no completion')
  finally:reader.terminate();reader.wait(timeout=3)
 text=path.read_text()
 assert all(marker in text for marker in required),(name,text[-4000:])
 assert not any(marker in text for marker in ['AF_TIMEOUT','OPEN_ERROR','COMMAND_ERROR','FATAL EXCEPTION','RESTORE_NATIVE'])
 if name=='rear-repeat':assert text.count('ORIGINAL_AF_BEGIN')>=2 and text.count('AF_RESULT success=true')>=2
 if name.startswith('front'):assert 'ORIGINAL_AF_BEGIN' not in text
 rows.append(dict(case=name,status='PASS',log=str(path),original_AF='ORIGINAL_AF_BEGIN' in required))
 print(name,'PASS',flush=True)
sh('am force-stop org.lineageos.lumiacameracheck')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot and sh('pidof mm-qcamera-daemon')==pid
(P/'original-af-live-validation.json').write_text(json.dumps(dict(status='PASS',boot_id=boot,daemon_pid=pid,cases=rows,photos_saved=False,scope='Original single AF full unzoomed center viewport; native remaining focus modes, original constructor defaults for auxiliary3A/motion, not optical or full Windows parity'),indent=2)+'\n')
