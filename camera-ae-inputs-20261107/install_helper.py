"""Update only the validated AF helper. Existing protocol3 worker unchanged."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
source=R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so';backup=P/'private/af-before.so'
target='/vendor/lib/libtalkman_windows_af.so';stage='/data/local/tmp/talkman-af-ae-20261107'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name in ['ae-pack-vs-original-Windows.json','original-PE-with-AE-vs-native-v3.json','transport-validation.json']:assert json.loads((P/name).read_text())['status']=='PASS'
assert digest(backup)=='4003ece4dda192f340bda7aa035f408248155170a6b49a7940503cd838538bf9'
history=P/'updates.json';updates=json.loads(history.read_text())if history.exists()else[]
first=P/'installation.json';installed=json.loads(first.read_text())if first.exists()else None
expected=updates[-1]['helper_sha256']if updates else(installed['helper_sha256']if installed else digest(backup))
assert sh('sha256sum '+target).split()[0]==expected
assert sh('sha256sum /vendor/bin/talkman-stock-afd').split()[0]=='d027347a70bd650c4381aac31a6980fcfefc7c04fff9349e30318b09842c3d71'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
for file,name in [(source,'candidate.so'),(backup,'rollback.so')]:
 subprocess.run(A+['push',str(file),stage+'/'+name],capture_output=True,check=True);assert sh('sha256sum '+stage+'/'+name).split()[0]==digest(file)
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 sh(' && '.join(['cp '+stage+'/candidate.so '+target+'.ae-new','chmod 0644 '+target+'.ae-new','chown 0:0 '+target+'.ae-new','chcon u:object_r:vendor_file:s0 '+target+'.ae-new','mv '+target+'.ae-new '+target]));assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for _ in range(70):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2'in state and'Allowed user IDs: 0'in state:break
 time.sleep(.2)
else:raise RuntimeError('camera enumeration')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before['boot']==after['boot']and before['worker']==after['worker']
report=dict(status='PASS',before=before,after=after,helper_sha256=digest(source),rollback_sha256=digest(backup),worker_changed=False,images_flashed=False)
if installed:updates.append(report);history.write_text(json.dumps(updates,indent=2)+'\n')
else:first.write_text(json.dumps(report,indent=2)+'\n')
print('Installed typed real-AEC input bridge; boot, worker and calibration unchanged.')
