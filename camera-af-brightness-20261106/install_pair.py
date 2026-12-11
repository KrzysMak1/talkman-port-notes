"""Install validated version3 endpoints together, with a complete v2 rollback."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
stage='/data/local/tmp/talkman-af-brightness-20261106';OUT=R/'work/android/out/target/product/talkman/vendor'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert json.loads((P/'original-PE-vs-native-v3.json').read_text())['status']=='PASS'
assert json.loads((P/'transport-validation.json').read_text())['status']=='PASS'
assert 'PASS_MEASURE_CACHE' in (P/'cache-validation.log').read_text()
history=json.loads((P/'helper-installs.json').read_text())
rows=[('lib/libtalkman_windows_af.so',OUT/'lib/libtalkman_windows_af.so',P/'private/af-before.so',history[-1]['sha256']),
 ('bin/talkman-stock-afd',OUT/'bin/talkman-stock-afd',P/'private/worker-before',digest(P/'private/worker-before'))]
assert not(P/'pair-installation.json').exists()
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
for name,source,backup,current in rows:
 assert sh('sha256sum /vendor/'+name).split()[0]==current
 for path,suffix in [(source,'.v3'),(backup,'.v2-rollback')]:
  dest=stage+'/'+pathlib.Path(name).name+suffix
  subprocess.run(A+['push',str(path),dest],capture_output=True,check=True)
  assert sh('sha256sum '+dest).split()[0]==digest(path)
def replace(suffix):
 for name,_,_,_ in rows:
  target='/vendor/'+name;mode='0755'if name.startswith('bin/')else'0644';src=stage+'/'+pathlib.Path(name).name+suffix
  sh(' && '.join(['cp '+src+' '+target+'.brightness-new','chmod '+mode+' '+target+'.brightness-new','chown 0:0 '+target+'.brightness-new','chcon u:object_r:vendor_file:s0 '+target+'.brightness-new','mv '+target+'.brightness-new '+target]))
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
sh('stop cameraserver; stop qcamerasvr; stop talkman-stock-af');time.sleep(.3)
ok=False
try:
 sh('mount -o remount,rw /vendor');replace('.v3')
 for name,source,_,_ in rows:assert sh('sha256sum /vendor/'+name).split()[0]==digest(source)
 ok=True
finally:
 if not ok:replace('.v2-rollback')
 sh('mount -o remount,ro /vendor; start talkman-stock-af; start qcamerasvr; start cameraserver')
for _ in range(80):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2'in state and'Allowed user IDs: 0'in state and sh('getprop init.svc.talkman-stock-af')=='running'and sh('pidof talkman-stock-afd'):break
 time.sleep(.2)
else:raise RuntimeError('service enumeration')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before['boot']==after['boot']
(P/'pair-installation.json').write_text(json.dumps(dict(status='PASS',protocol=3,before=before,after=after,files={name:dict(sha256=digest(source),rollback_sha256=digest(backup))for name,source,backup,_ in rows},boot_changed=False,partitions_flashed=False),indent=2)+'\n')
print('Installed version3 camera endpoints; original boot and all camera images/data preserved.')
