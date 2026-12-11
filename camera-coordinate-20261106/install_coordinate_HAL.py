"""Install tested physical-window mapper; real GET bridge already verified."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
source=R/'work/android/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so';backup=P/'private/HAL-before.so'
target='/vendor/lib/hw/camera.msm8992.so';stage='/data/local/tmp/talkman-calibration-20261106/getparm-bridge/camera-coordinates.so'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert 'PASS_NATIVE_COORDINATES checks=17' in (P/'native-mapper-test.log').read_text()
assert json.loads((P/'getparm-alias-live-trial.json').read_text())['status']=='PASS'
assert sh('sha256sum '+target).split()[0]==digest(backup)
assert sh('sha256sum /vendor/lib/liboemcamera.so').split()[0]=='74965e9b7864f195b4236138c452b098333ba74793397d0e2a54c889d11bfec8'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
for file,path in [(source,stage),(backup,stage+'.backup')]:
 subprocess.run(A+['push',str(file),path],check=True,capture_output=True)
 assert sh('sha256sum '+path).split()[0]==digest(file)
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 sh(' && '.join(['cp '+stage+' '+target+'.coord-new','chmod 0644 '+target+'.coord-new','chown 0:0 '+target+'.coord-new','chcon u:object_r:vendor_file:s0 '+target+'.coord-new','mv '+target+'.coord-new '+target]))
 assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for _ in range(60):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:break
 time.sleep(.2)
else:raise RuntimeError('enumeration')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
assert before['boot']==after['boot'] and before['worker']==after['worker']
(P/'coordinate-HAL-installation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,sha256=digest(source),prior_sha256=digest(backup),rollback_stage=stage+'.backup',images_flashed=False),indent=2)+'\n')
print('Installed real-window coordinate mapper; boot and calibrated AF worker unchanged.')
