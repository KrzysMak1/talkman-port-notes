"""Public Camera1/Camera2 preview buffers only; no saved photographs."""
from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];pkg='org.lineageos.lumiacameracheck'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');daemon=sh('pidof mm-qcamera-daemon');rows=[]
cases=[('camera1',0,'640x480'),('camera1',1,'640x480'),('camera1',0,'1920x1080'),('camera1',1,'1920x1080'),('camera2',0,'640x480'),('camera2',1,'640x480')]
for api,camera,size in cases:
 path=P/'private'/('preview-'+api+'-'+str(camera)+'-'+size+'.log')
 with path.open('w') as out:
  collector=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','LumiaLensCheck','LumiaCamera2Check','TalkmanWindowsColor','TalkmanWindowsLSC','TalkmanWindowsLinear','AndroidRuntime'],stdout=out,stderr=subprocess.STDOUT)
  try:
   sh('am force-stop '+pkg+'; input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   if api=='camera1':sh('am start -n '+pkg+'/.LensCheckActivity --ei camera '+str(camera)+' --es steps read,read --es preview '+size+' --ez buffers true')
   else:sh('am start -n '+pkg+'/.Camera2CheckActivity --es camera '+str(camera))
   for _ in range(55):
    time.sleep(.4);data=path.read_text()
    if any(x in data for x in ['DONE elapsed=','PASS_PUBLIC_CAMERA2','OPEN_ERROR','LumiaCamera2Check: FAIL','FATAL EXCEPTION']):break
   data=path.read_text();row=dict(api=api,camera=camera,size=size,passed=('FIRST_REAL_FRAME' in data and 'DONE elapsed=' in data) if api=='camera1' else 'PASS_PUBLIC_CAMERA2' in data,stock_lsc='CONSUMED_STOCK_LSC' in data,stock_color='Windows base CCM consumed' in data,daemon_unchanged=sh('pidof mm-qcamera-daemon')==daemon,boot_unchanged=sh('cat /proc/sys/kernel/random/boot_id')==boot)
   row['stock_linear']='CONSUMED_STOCK_LINEAR' in data
   rows.append(row);print(row,flush=True)
  finally:
   sh('am force-stop '+pkg);collector.terminate();collector.wait(timeout=5)
 for _ in range(40):
  if 'Active Camera Clients:\n[]' in sh('dumpsys media.camera'):break
  time.sleep(.2)
 (P/'global-preview-results.json').write_text(json.dumps(rows,indent=2)+'\n')
 if not all(row[k] for k in ['passed','stock_lsc','stock_color','stock_linear','daemon_unchanged','boot_unchanged']):raise RuntimeError('Public preview/calibration failed; inspect '+str(path))
assert len(rows)==6
