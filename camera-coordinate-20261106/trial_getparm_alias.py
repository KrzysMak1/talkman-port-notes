"""Matched real-query ABI trial; no image flash/reboot. Restore both on failure."""
import hashlib,json,pathlib,re,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
remote='/data/local/tmp/talkman-calibration-20261106/getparm-bridge'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert 'PASS_QUERY_DISPATCH' in (P/'native-get-alias-test.log').read_text()
rows=[('liboemcamera.so',P/'liboemcamera-getparm.so',P/'private/oem-before.so'),('libmmcamera_interface.so',R/'work/android/out/target/product/talkman/vendor/lib/libmmcamera_interface.so',P/'private/interface-before.so')]
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
sh('mkdir -p '+remote)
for name,candidate,backup in rows:
 assert sh('sha256sum /vendor/lib/'+name).split()[0]==digest(backup)
 for source,stage in [(candidate,name),(backup,name+'.backup')]:
  subprocess.run(A+['push',str(source),remote+'/'+stage],check=True,capture_output=True)
  assert sh('sha256sum '+remote+'/'+stage).split()[0]==digest(source)
def replace(backup=False):
 sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
 try:
  sh('mount -o remount,rw /vendor')
  for name,_,_ in rows:
   stage=remote+'/'+name+('.backup' if backup else '');target='/vendor/lib/'+name;temp=target+'.getparm-new'
   sh(' && '.join(['cp '+stage+' '+temp,'chmod 0644 '+temp,'chown 0:0 '+temp,'chcon u:object_r:vendor_file:s0 '+temp,'mv '+temp+' '+target]))
 finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
 for _ in range(60):
  state=sh('dumpsys media.camera')
  if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:return
  time.sleep(.2)
 raise RuntimeError('camera enumeration')
passed=False;replace()
logs=[]
try:
 for camera,activity in [('0','Camera2AFCheckActivity'),('1','Camera2CheckActivity')]:
  path=P/'private'/('live-getparm-'+camera+'.log');logs.append(str(path))
  with path.open('w') as log:
   reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','QCamera3HWI:I','QCamera3CropRegionMapper:I','LumiaCamera2AF:I','LumiaCamera2Check:I','TalkmanWindowsAF:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
   try:
    sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
    sh('am start -n org.lineageos.lumiacameracheck/.'+activity+' --es camera '+camera)
    end='PASS_PUBLIC_CAMERA2_AF' if camera=='0' else 'PASS_PUBLIC_CAMERA2 camera=1'
    for _ in range(110):
     text=path.read_text()
     if end in text:break
     if 'FAIL ' in text or 'FATAL EXCEPTION' in text:raise RuntimeError(text[-5000:])
     time.sleep(.25)
    else:raise RuntimeError('no completion: '+text[-3000:])
   finally:reader.terminate();reader.wait(timeout=3)
  text=path.read_text()
  dims=re.findall(r'sensor output dimension = (\d+) x (\d+)',text)
  assert dims and all(int(w)>0 and int(h)>0 for w,h in dims),text[-6000:]
  assert 'not initialized!' not in text
  sh('am force-stop org.lineageos.lumiacameracheck')
  print('Real Camera2 sensor',camera,'dimensions',dims,'PASS',flush=True)
 passed=True
finally:
 sh('am force-stop org.lineageos.lumiacameracheck')
 if not passed:replace(True)
 after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
 assert before['boot']==after['boot'] and before['worker']==after['worker']
 (P/'getparm-alias-live-trial.json').write_text(json.dumps(dict(status='PASS' if passed else 'FAILED_RESTORED',installed=passed,rolled_back=not passed,before=before,after=after,logs=logs,files={name:dict(candidate_sha256=digest(candidate),backup_sha256=digest(backup)) for name,candidate,backup in rows},photos_saved=False,images_flashed=False),indent=2)+'\n')
print('Matched GET bridge installed:',passed)
