from pathlib import Path
import subprocess,time,json,sys
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];camera=sys.argv[1] if len(sys.argv)>1 else '0';mode=sys.argv[2] if len(sys.argv)>2 else 'manual';label=sys.argv[3] if len(sys.argv)>3 else 'single'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id')
for attempt in range(45):
 state=sh('dumpsys media.camera')
 if 'Allowed user IDs: 0' in state and 'Number of camera devices: 2' in state:break
 time.sleep(.4)
else:raise RuntimeError('public camera service not ready')
pid=sh('pidof mm-qcamera-daemon').split()[0]
app=P/'private'/('one-'+label+'.log');native=P/'private'/('daemon-'+label+'.log')
files=[app.open('w'),native.open('w')];collectors=[]
collectors.append(subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','LumiaCamera2Control','TalkmanWindowsLSC','TalkmanWindowsLinear','TalkmanLongExp','AndroidRuntime','QCamera3HWI'],stdout=files[0],stderr=subprocess.STDOUT))
collectors.append(subprocess.Popen(A+['logcat','-T','1','-v','threadtime','--pid='+pid],stdout=files[1],stderr=subprocess.STDOUT))
try:
 sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
 sh('am start -n org.lineageos.lumiacameracheck/.Camera2ControlCheckActivity --es camera '+camera+' --es mode '+mode)
 for n in range(65):
  time.sleep(.5)
  data=app.read_text()
  if any(x in data for x in ['PASS_MANUAL_SENSOR','PASS_REAL_RAW','LumiaCamera2Control: FAIL']):break
 data=app.read_text();result=dict(camera=camera,mode=mode,label=label,boot_unchanged=sh('cat /proc/sys/kernel/random/boot_id')==boot,
                                 daemon_before=pid,daemon_after=sh('pidof mm-qcamera-daemon'),
                                 passed=('PASS_MANUAL_SENSOR' in data if mode=='manual' else 'PASS_REAL_RAW' in data),
                                 stock_LSC_consumed='CONSUMED_STOCK_LSC' in data,stock_linear_consumed='CONSUMED_STOCK_LINEAR' in data)
 (P/('result-'+label+'.json')).write_text(json.dumps(result,indent=2)+'\n');print(result,flush=True)
finally:
 sh('am force-stop org.lineageos.lumiacameracheck')
 for c in collectors:c.terminate();c.wait(timeout=5)
 for f in files:f.close()
