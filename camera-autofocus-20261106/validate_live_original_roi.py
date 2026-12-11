"""Real sensor/motor/Camera1+2 ROI checks; no saved photographs."""
import json,pathlib,re,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=25).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');pid=sh('pidof mm-qcamera-daemon');worker=sh('pidof talkman-stock-afd')
cases=[('camera1-left-right-reset','LensCheckActivity','--ei camera 0 --es steps areaLeft,af,areaRight,af,areaReset,af,read --es preview 640x480 --ez buffers true','DONE')]
for region in ['left','right','top','bottom']:
 cases.append(('camera2-'+region,'Camera2AFCheckActivity','--es camera 0 --es roi '+region,'PASS_PUBLIC_CAMERA2_AF'))
rows=[]
try:
 for name,activity,extras,end in cases:
  sh('am force-stop org.lineageos.lumiacameracheck')
  path=P/'private'/('live-roi-'+name+'.log')
  with path.open('w') as log:
   reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','LumiaLensCheck:I','LumiaCamera2AF:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
    sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+extras)
    for _ in range(130):
     current=path.read_text()
     if end in current:break
     if 'FAIL ' in current or 'FATAL EXCEPTION' in current:raise RuntimeError(name+': '+current[-5000:])
     time.sleep(.25)
    else:raise RuntimeError(name+': no completion: '+path.read_text()[-5000:])
   finally:reader.terminate();reader.wait(timeout=3)
  text=path.read_text()
  for marker in ['AF_TIMEOUT','OPEN_ERROR','COMMAND_ERROR','FATAL EXCEPTION','SOF-watchdog','original-worker-input','configuration-or-statistics-timeout']:
   assert marker not in text,(name,marker,text[-5000:])
  assert 'ORIGINAL_AF_BEGIN' in text and 'ORIGINAL_LENS_ACK' in text and 'ORIGINAL_AF_WINDOW' in text,(name,text[-5000:])
  if name.startswith('camera1'):
   assert text.count('ORIGINAL_AF_BEGIN')==3 and text.count('AF_RESULT success=')==3
   assert text.count('touch=1')==2 and text.count('touch=0')==1
  else:
   assert 'PUBLIC_AF_REGION' in text and 'locked_preview_frames=' in text and 'touch=1' in text
   assert 'RESTORE_NATIVE' not in text
  windows=re.findall(r'ORIGINAL_AF_WINDOW frame=(\d+) ROI=(\d+)/(\d+)/(\d+)/(\d+) grid=(\d+)x(\d+)',text)
  rows.append(dict(case=name,status='PASS',log=str(path),windows=[list(map(int,x)) for x in windows],focused_results=re.findall(r'(?:AF_RESULT success=|focused=)(true|false)',text)))
  assert sh('cat /proc/sys/kernel/random/boot_id')==boot and sh('pidof mm-qcamera-daemon')==pid and sh('pidof talkman-stock-afd')==worker
  print(name,'PASS',flush=True)
finally:sh('am force-stop org.lineageos.lumiacameracheck')
(P/'original-af-roi-live-validation.json').write_text(json.dumps(dict(status='PASS',boot_id=boot,daemon_pid=pid,worker_pid=worker,cases=rows,photos_saved=False,optical_parity=False,scope='Original requested single region, unzoomed viewport; both public APIs, real BF and real motor ACKs'),indent=2)+'\n')
