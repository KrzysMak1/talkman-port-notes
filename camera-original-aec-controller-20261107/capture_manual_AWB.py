"""Actual public AUTO/manual10ms/manual20ms/AUTO transitions on both sensors.
Only genuine live BG/BHIST requests are recorded; no photographs are saved.
PROGRAM construction is explicitly distinguished from sensor applied-frame ACK.
"""
import pathlib,subprocess,time,json,re,struct
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
D=P/'private/manual-AWB';D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def state():return dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'))
before=state();rows=[];allpaths=set()
try:
 sh('setprop persist.camera.talkman.aecprobe 4')
 for camera in [0,1]:
  sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
  file=D/f'camera{camera}-AUTO-manual-AUTO.log'
  with file.open('w') as log:
   proc=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','TalkmanWindowsLSC:I','TalkmanWindowsColor:I','LumiaCamera2Control:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('am start -n org.lineageos.lumiacameracheck/.Camera2ControlCheckActivity --es camera '+str(camera)+' --ez autoCycle true')
    for _ in range(180):
     text=file.read_text()
     if any(x in text for x in ['FATAL EXCEPTION','Fatal signal','FAIL ','OPEN_ERROR']):raise RuntimeError(text[-4000:])
     if 'PASS_AE_SWITCH_SENSOR' in text:break
     time.sleep(.2)
    else:raise RuntimeError('timeout '+str(camera)+': '+text[-4000:])
   finally:proc.terminate();proc.wait(timeout=5)
  assert state()==before,(before,state())
  assert 'manual=1' in text and 'manual=0' in text
  stages=re.split(r'LumiaCamera2Control: REQUEST stage=(\d+)[^\n]*\n',text)
  checks=[]
  for i in range(1,len(stages),2):
   stage=int(stages[i]);section=stages[i+1]
   assert f'PASS_MANUAL_STAGE camera={camera} stage={stage}' in section,(camera,stage,'readback')
   measured=re.findall(r'MEASURED stage='+str(stage)+r' frame=(\d+) exposure=(\d+) iso=(\d+) ae=(\d+)',section)
   assert measured and 'ORIGINAL_AWB_APPLIED profile='+str(camera) in section,(camera,stage,'not applied',section[-3000:])
   manual=stage in [1,2]
   if manual:assert 'exposure=manual-mode-clock-and-register-program' in section,(camera,stage,'no manual original solver',section[-3000:])
   checks.append(dict(stage=stage,manual=manual,public_readback=True,original_AWB_actually_forwarded=True))
  assert [c['stage'] for c in checks]==[0,1,2,3]
  paths=re.findall(r'ORIGINAL_AEC_PHYSICAL_REQUEST profile='+str(camera)+r' frame=\d+ complete=1 file=(\S+)',text);assert paths
  captured=[]
  for path in paths:
   if path in allpaths:continue
   allpaths.add(path);target=D/pathlib.Path(path).name
   subprocess.run(A+['pull',path,str(target)],capture_output=True,check=True)
   raw=target.read_bytes();assert len(raw) in [128684,128732]
   q=struct.unpack_from('<12I',raw);tv,profile,frame,lines,ll,vt,fl,reserved,stamp=struct.unpack_from('<8IQ',raw,128596)
   gv,requested,ag,dg,glines,gr,gstamp=struct.unpack_from('<6IQ',raw,128636)
   start,queued=struct.unpack_from('<2Q',raw,128668)
   assert tv in [2,4] and profile==camera and frame==0 and reserved==1 and 0<stamp<=queued
   assert gv==1 and gr==0 and glines==lines and gstamp>=start and gstamp<=queued and q[5]==ag and q[6]==dg
   effective=lines;coarse=lines;shift=0
   if tv==4:
    assert len(raw)==128732
    pv,coarse,shift,pfl=struct.unpack_from('<4I',raw,128684);assert pv==2 and shift<=7 and coarse<=(65526 if camera else 65515) and pfl>=coarse+(9 if camera else 20) and pfl<=65535
    assert raw[128700:128732]==raw[128636:128668]
    assert coarse==(lines+(1<<shift)-1)//(1<<shift);effective=coarse<<shift
   assert q[4]==(effective*ll*1000000+vt//2)//vt
   assert (camera==0 and ll==6024) or (camera==1 and ll==2750)
   captured.append(dict(file=target.name,exposure_us=q[4],analog_q8=ag,digital_q8=dg,lines=lines,line_length=ll,vt_clock=vt,frame_length=fl,coarse_lines=coarse,integration_shift=shift,effective_lines=effective,program_current_session=True,native_mode_lifetime_valid=True,configuration_predates_AWB_stream=stamp<start,native_AEC_frame=False,sensor_applied_frame_proven=False))
  assert any(9000<=x['exposure_us']<=11000 for x in captured) and any(18000<=x['exposure_us']<=22000 for x in captured),(camera,captured)
  rows.append(dict(camera=camera,status='PASS',stages=checks,genuine_manual_requests=captured));print('PASS original global manual AWB camera',camera,'stages',len(checks),'captured',len(captured),flush=True)
  sh('am force-stop org.lineageos.lumiacameracheck')
finally:sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck')
(P/'actual-original-manual-AWB.json').write_text(json.dumps(dict(status='PASS',phone=before,after=state(),cameras=rows,photos_saved=False,original_AEC_actuation=False,full_camera_parity=False),indent=2)+'\n')
