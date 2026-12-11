"""Real public-camera preview/AF and frame-matched original analysis.
No saved photos. Success here means valid measured input/real motor ACK/public
state completion, never an assertion that an unpositioned scene is in focus.
"""
import json,pathlib,re,subprocess,time,sys
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=25).stdout.strip()

def wait_camera_idle():
 for _ in range(45):
  if 'Active Camera Clients:\n[]' in sh('dumpsys media.camera'):return
  time.sleep(.2)
 raise RuntimeError('previous camera client has not finished closing')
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
 ('rear-public-calibration','Camera2CheckActivity','--es camera 0','PASS_PUBLIC_CAMERA2',False),
 ('rear-manual-exposure','Camera2ControlCheckActivity','--es camera 0','PASS_MANUAL_SENSOR',False),
 ('front-manual-exposure','Camera2ControlCheckActivity','--es camera 1','PASS_MANUAL_SENSOR',False),
 ('rear-camera1-wb','LensCheckActivity','--ei camera 0 --es steps wbdaylight,read,wbauto,read,wblock,read,wbunlock,read --es preview 640x480 --ez buffers true','DONE',False),
 ('front-camera1-wb','LensCheckActivity','--ei camera 1 --es steps wbdaylight,read,wbauto,read,wblock,read,wbunlock,read --es preview 640x480 --ez buffers true','DONE',False)]
if '--wb-only'in sys.argv:cases=[c for c in cases if 'camera1-wb'in c[0]]
rows=[]
try:
 for name,activity,extras,end,measured in cases:
  sh('am force-stop org.lineageos.lumiacameracheck');path=P/'private'/('live-'+name+'.log')
  wait_camera_idle()
  with path.open('w')as log:
   reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','TalkmanWindowsAWB:I','LumiaCamera2Control:I','TalkmanWindowsLSC:I','TalkmanWindowsColor:I','LumiaLensCheck:I','LumiaCamera2AF:I','LumiaCamera2Check:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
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
  lux=re.findall(r'ORIGINAL_AF_LUX frame=(\d+) lux=(\d+) exposureGainUs=(\d+) histogram=exact-BF-frame',text)
  assert all(0<=int(v)<=2147483000 and 0<int(e)<=2147483647 for _,v,e in lux)
  if measured:
   if name=='rear-camera1':
    # Each callback must follow a real NEW original terminal decision. A
    # previous lock must not complete the second request before it starts.
    pending=False;terminal=False;completed=0;begins=0
    for line in text.splitlines():
     if 'ORIGINAL_AF_BEGIN'in line:
      assert not pending,(name,'previous request still pending');pending=True;terminal=False;begins+=1
     if re.search(r'ORIGINAL_AF_STATE .*state=[45] ',line):terminal=True
     if 'AF_RESULT success='in line:
      assert pending and terminal,(name,'stale or premature AF callback',line)
      completed+=1;pending=False
    assert begins==completed==2 and not pending,(name,begins,completed,pending)
   assert 'ORIGINAL_AF_BEGIN' in text and'ORIGINAL_LENS_ACK'in text,(name,text[-5000:])
   # A valid short focus search may finish in fewer than eight input frames.
   # Eight is the logging cap, not a minimum length of the original search.
   assert metrics,(name,'no measured original analysis',text[-5000:])
   assert all(a==b and 32<=int(r)<=512 and 32<=int(bl)<=512 and int(h,16)for a,b,r,bl,h in metrics)
   assert 'ORIGINAL_AF_BRIGHTNESS_UNAVAILABLE'not in text,(name,'missing histogram')
   aec=re.findall(r'ORIGINAL_AF_AEC frame=(\d+) fields=(\d+) exposureUs=(\d+) analogQ8=(\d+) converged=(\d+)',text)
   assert aec,(name,'no real AEC input')
   assert all(int(m)in(3,7)and int(e)>0 and int(c)in(0,1)and((int(m)==7 and 256<=int(g)<=2048)or(int(m)==3 and int(g)==0))for _,m,e,g,c in aec)
  else:assert not metrics and not lux and 'ORIGINAL_AF_BEGIN'not in text
  awb=re.findall(r'ORIGINAL_AWB_APPLIED profile=(\d+) source_frame=(\d+) CCT=(\d+) gainsQ8=(\d+)/(\d+)/(\d+)',text)
  assert awb,(name,'original AWB did not reach real pipeline')
  after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
  assert before==after,(before,after)
  rows.append(dict(case=name,status='PASS',original_AWB_applied=awb,measured_same_frame_analyses=len(metrics),AEC_samples=aec if measured else [],original_global_AWB_lux=lux,WB_source='latest actual AWB session update'if measured else None,analysis_fnv=[x[4]for x in metrics],focus_results=re.findall(r'(?:AF_RESULT success=|focused=)(true|false)',text)))
  print(name,'PASS','frame-matched brightness',len(metrics),flush=True)
finally:sh('am force-stop org.lineageos.lumiacameracheck')
(P/('Camera1-WB-only.json'if'--wb-only'in sys.argv else('live-smoke.json'if'--smoke'in sys.argv else('extended-validation.json'if'--extended'in sys.argv else'live-validation.json')))).write_text(json.dumps(dict(status='PASS',phone=before,cases=rows,photos_saved=False,debugger=False,optical_parity=False),indent=2)+'\n')
