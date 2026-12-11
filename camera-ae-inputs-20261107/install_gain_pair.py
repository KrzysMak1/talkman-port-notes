"""Install the checked AF/sensor input bridge pair. No boot or NVM changes."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
OUT=R/'work/android/out/target/product/talkman/vendor/lib';stage='/data/local/tmp/talkman-af-ae-20261107'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name in ['ae-pack-vs-original-Windows.json','original-PE-with-AE-vs-native-v3.json','transport-validation.json','sensor-snapshot-validation.json','native-consumer-validation.json']:
 assert json.loads((P/name).read_text())['status']=='PASS'
last=json.loads((P/'updates.json').read_text())[-1]
files=[('libtalkman_windows_af.so',P/'private/af-before.so',last['helper_sha256'],'<SHA256>'),
 ('libmmcamera_mot_imx230_longexp.so',P/'private/sensor-before.so','<SHA256>','<SHA256>')]
for name,backup,current,sha in files:
 assert digest(backup)==sha and sh('sha256sum /vendor/lib/'+name).split()[0]==current
 for source,suffix in [(OUT/name,'.candidate'),(backup,'.rollback')]:
  subprocess.run(A+['push',str(source),stage+'/'+name+suffix],capture_output=True,check=True)
  assert sh('sha256sum '+stage+'/'+name+suffix).split()[0]==digest(source)
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
def replace(suffix):
 for name,backup,current,sha in files:
  target='/vendor/lib/'+name
  sh(' && '.join(['cp '+stage+'/'+name+suffix+' '+target+'.new','chmod 0644 '+target+'.new','chown 0:0 '+target+'.new','chcon u:object_r:vendor_file:s0 '+target+'.new','mv '+target+'.new '+target]))
try:
 sh('mount -o remount,rw /vendor');replace('.candidate')
 for name,backup,current,sha in files:assert sh('sha256sum /vendor/lib/'+name).split()[0]==digest(OUT/name)
except BaseException:
 replace('.rollback');raise
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for _ in range(70):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2'in state and'Allowed user IDs: 0'in state:break
 time.sleep(.2)
else:raise RuntimeError('camera enumeration')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before['boot']==after['boot']and before['worker']==after['worker']
report=dict(status='PASS',before=before,after=after,payloads=[dict(file=name,sha256=digest(OUT/name),rollback_sha256=sha)for name,backup,current,sha in files],worker_changed=False,images_flashed=False)
(P/'gain-pair-installation.json').write_text(json.dumps(report,indent=2)+'\n')
print('Installed checked AF and sensor-input bridge pair; phone boot and owner calibration unchanged.')
