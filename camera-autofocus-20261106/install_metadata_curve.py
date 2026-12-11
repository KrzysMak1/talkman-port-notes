"""Install native metadata bounds validation; no tone curve is fabricated."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
source=R/'work/android/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so'
target='/vendor/lib/hw/camera.msm8992.so';stage='/data/local/tmp/talkman-calibration-20261106/af-live-test/camera-metadata-curve.so'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
old=digest(P/'private/camera-before-roi-query.so');assert sh('sha256sum '+target).split()[0]==old
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
boot=sh('cat /proc/sys/kernel/random/boot_id');daemon=sh('pidof mm-qcamera-daemon')
subprocess.run(A+['push',str(source),stage],check=True,capture_output=True)
subprocess.run(A+['push',str(P/'private/camera-before-roi-query.so'),stage+'.rollback'],check=True,capture_output=True)
assert sh('sha256sum '+stage).split()[0]==digest(source)
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 sh(' && '.join(['cp '+stage+' '+target+'.curve-new','chmod 0644 '+target+'.curve-new','chown 0:0 '+target+'.curve-new','chcon u:object_r:vendor_file:s0 '+target+'.curve-new','mv '+target+'.curve-new '+target]))
 assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for _ in range(50):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:break
 time.sleep(.2)
else:raise RuntimeError('camera service did not enumerate both cameras')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
(P/'metadata-curve-installation.json').write_text(json.dumps(dict(status='PASS',boot_id=boot,daemon_before=daemon,daemon_after=sh('pidof mm-qcamera-daemon'),old_sha256=old,installed_sha256=digest(source),rollback_stage=stage+'.rollback',phone_rebooted=False,images_flashed=False),indent=2)+'\n')
print('Installed measured metadata validity fix; both cameras enumerate; boot unchanged.')
