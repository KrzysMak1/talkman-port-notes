"""Reversible measured-dimension retry trial, no firmware/partition changes."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
source=R/'work/android/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so'
target='/vendor/lib/hw/camera.msm8992.so';stage='/data/local/tmp/talkman-calibration-20261106/af-live-test/camera-query-trial.so'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
old=digest(P/'private/camera-before-roi-query.so');assert sh('sha256sum '+target).split()[0]==old
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id');daemon=sh('pidof mm-qcamera-daemon')
subprocess.run(A+['push',str(source),stage],check=True,capture_output=True)
subprocess.run(A+['push',str(P/'private/camera-before-roi-query.so'),stage+'.rollback'],check=True,capture_output=True)
assert sh('sha256sum '+stage).split()[0]==digest(source)
def replace(file):
 sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
 try:
  sh('mount -o remount,rw /vendor')
  sh(' && '.join(['cp '+file+' '+target+'.query-new','chmod 0644 '+target+'.query-new','chown 0:0 '+target+'.query-new','chcon u:object_r:vendor_file:s0 '+target+'.query-new','mv '+target+'.query-new '+target]))
 finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
 for _ in range(50):
  state=sh('dumpsys media.camera')
  if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:break
  time.sleep(.2)
 else:raise RuntimeError('camera service did not enumerate both cameras')
replace(stage)
path=P/'private/live-sensor-query-trial.log'
passed=False
try:
 with path.open('w') as log:
  reader=subprocess.Popen(A+['logcat','-T','1','-v','threadtime','-s','TalkmanWindowsAF:I','LumiaCamera2AF:I','QCamera3HWI:I','QCamera3CropRegionMapper:I','AndroidRuntime:E'],stdout=log,stderr=subprocess.STDOUT)
  try:
   sh('input keyevent KEYCODE_WAKEUP; input swipe 720 2150 720 500 450')
   sh('am start -n org.lineageos.lumiacameracheck/.Camera2AFCheckActivity --es camera 0 --es roi left')
   for _ in range(100):
    text=path.read_text()
    if 'PASS_PUBLIC_CAMERA2_AF' in text or 'FAIL ' in text or 'FATAL EXCEPTION' in text:break
    time.sleep(.25)
  finally:reader.terminate();reader.wait(timeout=3)
 text=path.read_text();passed='mapper=1' in text and 'PASS_PUBLIC_CAMERA2_AF' in text and 'FAIL ' not in text
finally:
 sh('am force-stop org.lineageos.lumiacameracheck')
 if not passed:replace(stage+'.rollback')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
(P/'sensor-query-trial.json').write_text(json.dumps(dict(measured_mapper_initialized=passed,installed=passed,rolled_back=not passed,boot_id=boot,daemon_before=daemon,daemon_after=sh('pidof mm-qcamera-daemon'),old_sha256=old,trial_sha256=digest(source),log=str(path)),indent=2)+'\n')
print('Real dimension retry:',passed,'; previous HAL restored:',not passed)
for line in path.read_text().splitlines():
 if any(s in line for s in ['sensor output dimension','dimension retry=','PUBLIC_AF_TRIGGER','ORIGINAL_AF_BEGIN','PASS_PUBLIC_CAMERA2_AF','FAIL ']):print(line)
