"""Temporary diagnostic logging in real query transport; automatically restores."""
import json,hashlib,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
target='/vendor/lib/libmmcamera_interface.so';stage='/data/local/tmp/talkman-calibration-20261106/query-interface.so'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
backup=P/'private/interface-before.so';source=R/'work/android/out/target/product/talkman/vendor/lib/libmmcamera_interface.so'
assert sh('sha256sum '+target).split()[0]==digest(backup)
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'))
for file,path in [(source,stage),(backup,stage+'.rollback')]:
 subprocess.run(A+['push',str(file),path],check=True,capture_output=True)
 assert sh('sha256sum '+path).split()[0]==digest(file)
def replace(path):
 sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
 try:
  sh('mount -o remount,rw /vendor')
  sh(' && '.join(['cp '+path+' '+target+'.query-new','chmod 0644 '+target+'.query-new','chown 0:0 '+target+'.query-new','chcon u:object_r:vendor_file:s0 '+target+'.query-new','mv '+target+'.query-new '+target]))
 finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
 for _ in range(60):
  state=sh('dumpsys media.camera')
  if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:return
  time.sleep(.2)
 raise RuntimeError('enumeration')
path=P/'private/interface-query-trace.log';replace(stage)
try:
 with path.open('w') as log:
  reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanCameraQuery:I','QCamera3HWI:I','QCamera3CropRegionMapper:I','LumiaCamera2AF:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
  try:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   sh('am start -n org.lineageos.lumiacameracheck/.Camera2AFCheckActivity --es camera 0')
   for _ in range(100):
    current=path.read_text()
    if 'PASS_PUBLIC_CAMERA2_AF' in current or 'FAIL ' in current or 'FATAL EXCEPTION' in current:break
    time.sleep(.25)
   else:raise RuntimeError('timeout')
  finally:reader.terminate();reader.wait(timeout=3)
finally:
 sh('am force-stop org.lineageos.lumiacameracheck');replace(stage+'.rollback')
assert sh('sha256sum '+target).split()[0]==digest(backup)
assert sh('cat /proc/sys/kernel/random/boot_id')==before['boot'] and sh('pidof talkman-stock-afd')==before['worker']
(P/'interface-query-trace.json').write_text(json.dumps(dict(restored=True,before=before,after_daemon=sh('pidof mm-qcamera-daemon'),photos_saved=False),indent=2)+'\n')
print(path.read_text()[-10000:])
