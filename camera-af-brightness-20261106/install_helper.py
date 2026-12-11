"""Reversible userspace-only camera helper update; no partitions or data wipe."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
A=['adb','-s','<SERIAL>'];target='/vendor/lib/libtalkman_windows_af.so'
source=R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so'
backup=P/'private/af-before.so';stage='/data/local/tmp/talkman-af-brightness-20261106'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
history=P/'helper-installs.json';rows=json.loads(history.read_text())if history.exists()else[]
pair=json.loads((P/'pair-installation.json').read_text())if(P/'pair-installation.json').exists()else None
expected=rows[-1]['sha256']if rows else digest(backup)
if pair and not rows[-1].get('after_pair'):expected=pair['files']['lib/libtalkman_windows_af.so']['sha256']
if pair:assert sh('sha256sum /vendor/bin/talkman-stock-afd').split()[0]==pair['files']['bin/talkman-stock-afd']['sha256']
assert sh('sha256sum '+target).split()[0]==expected
assert sh('sha256sum /vendor/lib/libmmcamera2_stats_modules.so').split()[0]=='909282cbcc2b6565859bf10eff7f839f318c0f3b589d05d675976241f7860cc1'
assert sh('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]=='f02935f2be480fa39fbc05c0ee957246297bcebcce7dc34725e2b1f7630e2ad3'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
sh('mkdir -p '+stage)
for p,n in [(source,'candidate.so'),(backup,'rollback.so')]:
 subprocess.run(A+['push',str(p),stage+'/'+n],capture_output=True,check=True)
 assert sh('sha256sum '+stage+'/'+n).split()[0]==digest(p)
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 sh(' && '.join(['cp '+stage+'/candidate.so '+target+'.brightness-new','chmod 0644 '+target+'.brightness-new','chown 0:0 '+target+'.brightness-new','chcon u:object_r:vendor_file:s0 '+target+'.brightness-new','mv '+target+'.brightness-new '+target]))
 assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
for _ in range(65):
 state=sh('dumpsys media.camera')
 if 'Number of camera devices: 2' in state and 'Allowed user IDs: 0' in state:break
 time.sleep(.2)
else:raise RuntimeError('camera enumeration')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),worker=sh('pidof talkman-stock-afd'),daemon=sh('pidof mm-qcamera-daemon'))
assert before['boot']==after['boot']and before['worker']==after['worker']
rows.append(dict(before=before,after=after,sha256=digest(source),rollback_sha256=digest(backup),after_pair=bool(pair),partitions_flashed=False))
history.write_text(json.dumps(rows,indent=2)+'\n')
print('Camera helper installed; boot and worker unchanged; two cameras enumerated.')
