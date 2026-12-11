"""Real Camera1/2 preview and AF requests; no saved photographs or new APK."""
import json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent
ADB=['adb','-s','<SERIAL>']
def adb(*a):return subprocess.run(ADB+list(a),check=True,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=20).stdout
def shell(s):return adb('shell',s).strip()
boot=shell('cat /proc/sys/kernel/random/boot_id');pid=shell('pidof mm-qcamera-daemon')
cases=[('rear-camera1-af','LensCheckActivity','--ei camera 0 --es steps read,af,read --ez buffers true','DONE','AF_RESULT success=true'),
 ('rear-camera1-manual-auto','LensCheckActivity','--ei camera 0 --es steps ratio50,auto,af,read --ez buffers true','DONE','AF_RESULT success=true'),
 ('front-camera1','LensCheckActivity','--ei camera 1 --es steps read,read --ez buffers true','DONE','FIRST_REAL_FRAME'),
 ('rear-camera2','Camera2CheckActivity','--es camera 0','PASS','PUBLIC_CALIBRATION'),
 ('front-camera2','Camera2CheckActivity','--es camera 1','PASS','PUBLIC_CALIBRATION')]
rows=[]
for name,activity,extras,end,required in cases:
 shell('am force-stop org.lineageos.lumiacameracheck')
 path=P/'private'/('live-ack-'+name+'.log')
 with path.open('w') as log:
  reader=subprocess.Popen(ADB+['logcat','-T','1','-v','threadtime','-s','LumiaLensCheck:I','LumiaCamera2Check:I','LumiaCamera2Check:V','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
  try:
   shell('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   shell('am start -n org.lineageos.lumiacameracheck/.'+activity+' '+extras)
   for _ in range(50):
    if end in path.read_text():break
    time.sleep(.25)
   else:raise RuntimeError(name+': no completion marker')
  finally:
   reader.terminate();reader.wait(timeout=3)
 text=path.read_text();assert required in text,(name,text[-1500:])
 assert 'FATAL EXCEPTION' not in text and 'OPEN_ERROR' not in text and 'AF_TIMEOUT' not in text and 'COMMAND_ERROR' not in text
 rows.append({'case':name,'status':'PASS','log':str(path),'real_preview':True})
 print(name,'PASS',flush=True)
shell('am force-stop org.lineageos.lumiacameracheck')
assert shell('cat /proc/sys/kernel/random/boot_id')==boot
assert shell('pidof mm-qcamera-daemon')==pid
assert shell('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]=='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
report={'status':'PASS','boot_id':boot,'daemon_pid':pid,'cases':rows,'photos_saved':False,'Windows_AF_algorithm_installed':False}
(P/'native-af-ack-live-validation.json').write_text(json.dumps(report,indent=2)+'\n')
