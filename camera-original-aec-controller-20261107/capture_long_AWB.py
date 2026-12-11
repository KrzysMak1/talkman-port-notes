"""Actual public rear manual long exposure; YUV buffers only, no saved photos."""
import pathlib,subprocess,time,json,re,struct
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];D=P/'private/long-AWB';D.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def state():return dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'))
before=state();rows=[];allpaths=set()
try:
 for camera,ns in [(0,800000000),(0,1000000000),(0,2000000000),(0,4000000000),(0,10000000),(1,800000000)]:
  sh('setprop persist.camera.talkman.aecprobe '+('5' if ns>=500000000 else '0'))
  sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
  path=D/f'camera{camera}-{ns}-ns.log'
  with path.open('w') as log:
   proc=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','TalkmanWindowsAEC:I','TalkmanWindowsAWB:I','TalkmanLongExp:I','TalkmanWindowsColor:I','TalkmanWindowsLSC:I','LumiaCamera2Control:I','AndroidRuntime:E','libc:F','*:S'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('am start -n org.lineageos.lumiacameracheck/.Camera2ControlCheckActivity --es camera '+str(camera)+' --el exposureNanos '+str(ns)+' --ei iso 100')
    for _ in range(420):
     text=path.read_text()
     if any(x in text for x in ['FATAL EXCEPTION','Fatal signal','FAIL ','OPEN_ERROR']):raise RuntimeError(str(ns)+': '+text[-4000:])
     if 'PASS_SINGLE_MANUAL_SENSOR' in text:break
     time.sleep(.25)
    else:raise RuntimeError('timeout '+str(ns)+': '+text[-4000:])
   finally:proc.terminate();proc.wait(timeout=5)
  assert state()==before,(before,state())
  assert 'exposure=manual-mode-clock-and-register-program' in text and 'ORIGINAL_AWB_APPLIED profile='+str(camera) in text
  programs=re.findall(r'ORIGINAL_AWB_REGISTER_INTEGRATION frame=(\d+) requestedLines=(\d+) coarseLines=(\d+) shift=(\d+) effectiveLines=(\d+) programFLL=(\d+)',text)
  assert programs,(ns,'missing register snapshot')
  assert any((int(v[3])>0 if camera==0 and ns>=800000000 else int(v[3])==0) for v in programs)
  paths=re.findall(r'ORIGINAL_AEC_PHYSICAL_REQUEST profile='+str(camera)+r' frame=\d+ complete=1 file=(\S+)',text);captured=[]
  for file in paths:
   if file in allpaths:continue
   allpaths.add(file);target=D/pathlib.Path(file).name;subprocess.run(A+['pull',file,str(target)],capture_output=True,check=True)
   raw=target.read_bytes();assert len(raw)==128732
   q=struct.unpack_from('<12I',raw);tv,profile,frame,lines,ll,vt,fl,tr,stamp=struct.unpack_from('<8IQ',raw,128596)
   start,queued=struct.unpack_from('<2Q',raw,128668);pv,coarse,shift,fll=struct.unpack_from('<4I',raw,128684)
   assert tv==4 and profile==camera and frame==0 and tr==1 and 0<stamp<=queued and pv==2
   assert raw[128700:128732]==raw[128636:128668]
   gv,requested,ag,dg,glines,gr,gstamp=struct.unpack_from('<6IQ',raw,128636)
   assert gv==1 and not gr and lines==glines and start<=gstamp<=queued and q[5]==ag and q[6]==dg
   assert 0<=shift<=(0 if camera else 7) and coarse==(lines+(1<<shift)-1)//(1<<shift) and 0<coarse<=(65526 if camera else 65515) and coarse+(9 if camera else 20)<=fll<=65535
   effective=coarse<<shift;expected=(effective*ll*1000000+vt//2)//vt;assert q[4]==expected
   captured.append(dict(file=target.name,exposure_us=q[4],requested_lines=lines,coarse_lines=coarse,shift=shift,effective_lines=effective,line_length=ll,vt_clock=vt,frame_length=fll,analog_q8=ag,digital_q8=dg))
  if ns>=500000000:assert any(abs(v['exposure_us']-ns//1000)<ns//50000 for v in captured),(ns,'no corresponding genuine request',captured)
  rows.append(dict(status='PASS',camera=camera,requested_ns=ns,public_readback=True,original_AWB_forwarded=True,register_programs=[dict(frame=int(v[0]),requested_lines=int(v[1]),coarse_lines=int(v[2]),shift=int(v[3]),effective_lines=int(v[4]),frame_length=int(v[5]))for v in programs],genuine_requests=captured,photographs_saved=False,sensor_applied_frame=False))
  print('PASS actual original AWB camera',camera,'at',ns//1000000,'ms; program rounding verified; captures',len(captured),flush=True)
  sh('am force-stop org.lineageos.lumiacameracheck')
finally:sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck')
(P/'actual-original-long-AWB.json').write_text(json.dumps(dict(status='PASS',phone=before,after=state(),cases=rows,original_AEC_actuation=False,full_camera_parity=False),indent=2)+'\n')
