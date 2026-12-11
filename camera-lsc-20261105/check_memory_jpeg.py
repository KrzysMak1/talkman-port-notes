from pathlib import Path
import subprocess,time,json,sys
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];size=sys.argv[1];cam=sys.argv[2] if len(sys.argv)>2 else '0'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');pid=sh('pidof mm-qcamera-daemon');path=P/'private'/('jpeg-'+cam+'-'+size+'.log')
with path.open('w') as out:
 collector=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','LumiaLensCheck','TalkmanWindowsLSC','TalkmanWindowsColor','TalkmanWindowsLinear','AndroidRuntime'],stdout=out,stderr=subprocess.STDOUT)
 try:
  sh('am force-stop org.lineageos.lumiacameracheck; input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
  print(sh('am start -n org.lineageos.lumiacameracheck/.LensCheckActivity --ei camera '+cam+' --es steps read,capture,read --es picture '+size),flush=True)
  for n in range(70):
   time.sleep(.4);data=path.read_text()
   if any(t in data for t in ['DONE elapsed','OPEN_ERROR','COMMAND_ERROR','JPEG_ERROR','overall timeout','FATAL EXCEPTION']):break
  data=path.read_text();row=dict(camera=cam,size=size,passed='PASS_MEMORY_JPEG' in data and 'DONE elapsed' in data,stock_lsc='CONSUMED_STOCK_LSC' in data,daemon_unchanged=sh('pidof mm-qcamera-daemon')==pid,boot_unchanged=sh('cat /proc/sys/kernel/random/boot_id')==boot)
  row['stock_linear']='CONSUMED_STOCK_LINEAR' in data
  row['stock_color']='Windows base CCM consumed' in data
  (P/('jpeg-'+cam+'-'+size+'.json')).write_text(json.dumps(row,indent=2)+'\n');print(row,flush=True)
 finally:
  sh('am force-stop org.lineageos.lumiacameracheck');collector.terminate();collector.wait(timeout=5)
assert all(row[k] for k in ['passed','stock_lsc','stock_color','stock_linear','daemon_unchanged','boot_unchanged'])
