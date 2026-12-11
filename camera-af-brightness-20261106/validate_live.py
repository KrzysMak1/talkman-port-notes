"""Real public-camera preview/AF and frame-matched original analysis.
No saved photos. Success here means valid measured input/real motor ACK/public
state completion, never an assertion that an unpositioned scene is in focus.
"""
import json,pathlib,re,subprocess,time,sys
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=25).stdout.strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
def measured_text(path):
 # Isolated software tests deliberately use the same library log tag. Their
 # expected failures must never be reported as real camera/HAL failures.
 lines=[]
 for line in path.read_text().splitlines():
  m=re.match(r'^\S+\s+\S+\s+(\d+)\s+\d+\s+\S\s+TalkmanWindowsAF:',line)
  if not m or m[1]==before['daemon']:lines.append(line)
 return '\n'.join(lines)
cases=[('rear-camera1','LensCheckActivity','--ei camera 0 --es steps af,read,af,read --es preview 640x480 --ez buffers true','DONE',True),
 ('rear-camera2-left','Camera2AFCheckActivity','--es camera 0 --es roi left','PASS_PUBLIC_CAMERA2_AF',True),
 ('rear-camera2-right','Camera2AFCheckActivity','--es camera 0 --es roi right','PASS_PUBLIC_CAMERA2_AF',True),
 ('front-camera1','LensCheckActivity','--ei camera 1 --es steps read,read --es preview 640x480 --ez buffers true','DONE',False),
 ('front-camera2','Camera2CheckActivity','--es camera 1','PASS_PUBLIC_CAMERA2',False)]
if '--smoke' in sys.argv:cases=cases[:1]
if '--extended' in sys.argv:cases=[
 ('rear-manual-auto','LensCheckActivity','--ei camera 0 --es steps ratio50,auto,af,read --es preview 640x480 --ez buffers true','DONE',True),
 ('rear-public-calibration','Camera2CheckActivity','--es camera 0','PASS_PUBLIC_CAMERA2',False)]
rows=[]
try:
 for name,activity,extras,end,measured in cases:
  sh('am force-stop org.lineageos.lumiacameracheck');path=P/'private'/('live-'+name+'.log')
  with path.open('w')as log:
   reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','TalkmanWindowsLSC:I','TalkmanWindowsColor:I','LumiaLensCheck:I','LumiaCamera2AF:I','LumiaCamera2Check:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
    sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+extras)
    for _ in range(250):
     current=measured_text(path)
     if end in current:break
     if any(m in current for m in ['FATAL EXCEPTION','OPEN_ERROR','COMMAND_ERROR','FAIL ']):raise RuntimeError(name+': '+current[-3000:])
     time.sleep(.25)
    else:raise RuntimeError(name+': no completion: '+path.read_text()[-3000:])
   finally:reader.terminate();reader.wait(timeout=3)
  text=measured_text(path)
  assert not any(m in text for m in ['AF_TIMEOUT','RESTORE_NATIVE','FATAL EXCEPTION']),(name,text[-5000:])
  metrics=re.findall(r'ORIGINAL_AF_BRIGHTNESS frame=(\d+) bfFrame=(\d+) WBQ8=(\d+)/(\d+) analysisFnv=([0-9a-f]+)',text)
  if measured:
   assert 'ORIGINAL_AF_BEGIN' in text and'ORIGINAL_LENS_ACK'in text,(name,text[-5000:])
   # A valid short focus search may finish in fewer than eight input frames.
   # Eight is the logging cap, not a minimum length of the original search.
   assert metrics,(name,'no measured original analysis',text[-5000:])
   assert all(a==b and 32<=int(r)<=512 and 32<=int(bl)<=512 and int(h,16)for a,b,r,bl,h in metrics)
   assert 'ORIGINAL_AF_BRIGHTNESS_UNAVAILABLE'not in text,(name,'missing histogram')
  else:assert not metrics and 'ORIGINAL_AF_BEGIN'not in text
  after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
  assert before==after,(before,after)
  rows.append(dict(case=name,status='PASS',measured_same_frame_analyses=len(metrics),WB_source='latest actual AWB session update'if measured else None,analysis_fnv=[x[4]for x in metrics],focus_results=re.findall(r'(?:AF_RESULT success=|focused=)(true|false)',text)))
  print(name,'PASS','frame-matched brightness',len(metrics),flush=True)
finally:sh('am force-stop org.lineageos.lumiacameracheck')
(P/('live-smoke.json'if'--smoke'in sys.argv else('extended-validation.json'if'--extended'in sys.argv else'live-validation.json'))).write_text(json.dumps(dict(status='PASS',phone=before,cases=rows,photos_saved=False,debugger=False,optical_parity=False),indent=2)+'\n')
