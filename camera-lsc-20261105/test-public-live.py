from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];rows=[]
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
prior=sh('getprop persist.camera.talkman.wincolor');boot=sh('cat /proc/sys/kernel/random/boot_id')
for _ in range(20):
 if 'Allowed user IDs: 0' in sh('dumpsys media.camera'):break
 time.sleep(.5)
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
try:
 for api,cam in [('camera1',0),('camera1',1),('camera2',0),('camera2',1)]:
  label=api+'-'+str(cam);path=P/'private'/('public-'+label+'.log');out=path.open('w')
  collector=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsColor','LumiaLensCheck','LumiaCamera2Check','TalkmanLongExp','TalkmanWindowsLSC','AndroidRuntime'],stdout=out,stderr=subprocess.STDOUT,text=True)
  try:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450; setprop persist.camera.talkman.wincolor 1; setprop persist.camera.talkman.windiag 1; am force-stop org.lineageos.lumiacameracheck')
   activity='LensCheckActivity' if api=='camera1' else 'Camera2CheckActivity'
   extras='--ei camera '+str(cam)+' --es steps read,read,read,read --ez buffers true' if api=='camera1' else '--es camera '+str(cam)
   sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+extras)
   for _ in range(50):
    time.sleep(.5);out.flush();data=path.read_text()
    if any(x in data for x in ['DONE elapsed','PASS_PUBLIC_CAMERA2','OPEN_ERROR','LumiaCamera2Check: FAIL']):break
   assert sh('cat /proc/sys/kernel/random/boot_id')==boot,'phone rebooted'
   data=path.read_text();pass_frame=('FIRST_REAL_FRAME' in data and 'DONE elapsed' in data) if api=='camera1' else 'PASS_PUBLIC_CAMERA2' in data
   row=dict(api=api,camera=cam,frames_pass=pass_frame,windows_base_ccm_logged=('Windows base CCM consumed sensor='+str(cam)) in data,boot_unchanged=True,log=str(path));rows.append(row);print(json.dumps(row),flush=True)
  finally:
   sh('am force-stop org.lineageos.lumiacameracheck');collector.terminate();collector.wait(timeout=5);out.close()
finally:
 sh('setprop persist.camera.talkman.wincolor '+(prior or '0')+'; setprop persist.camera.talkman.windiag 0')
 (P/'public-camera-results.json').write_text(json.dumps(rows,indent=2))
assert len(rows)==4 and all(r['frames_pass'] and r['windows_base_ccm_logged'] for r in rows),'Not every public API/CCM case passed'
print('PASS rear/front public Camera1+Camera2 real frames with system Windows base CCM')
