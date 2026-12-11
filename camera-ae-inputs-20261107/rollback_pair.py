"""Restore preceding AF helper and sensor wrapper; unchanged AF v3 worker.
No boot, calibration, user files, formatting or partition operations.
"""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
state=json.loads((P/'gain-pair-installation.json').read_text())
rows=[(state['payloads'][0],P/'private/af-before.so'),(state['payloads'][1],P/'private/sensor-before.so')]
stage='/data/local/tmp/talkman-af-ae-rollback';sh('mkdir -p '+stage)
for row,source in rows:
 assert sha(source)==row['rollback_sha256']
 assert sh('sha256sum /vendor/lib/'+row['file']).split()[0]==row['sha256']
 subprocess.run(A+['push',str(source),stage+'/'+row['file']],capture_output=True,check=True)
 assert sh('sha256sum '+stage+'/'+row['file']).split()[0]==sha(source)
assert sh('sha256sum /vendor/bin/talkman-stock-afd').split()[0]=='d027347a70bd650c4381aac31a6980fcfefc7c04fff9349e30318b09842c3d71'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
before=sh('cat /proc/sys/kernel/random/boot_id')
sh('stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for row,source in rows:
  target='/vendor/lib/'+row['file']
  sh(' && '.join(['cp '+stage+'/'+row['file']+' '+target+'.rollback-new','chmod 0644 '+target+'.rollback-new','chown 0:0 '+target+'.rollback-new','chcon u:object_r:vendor_file:s0 '+target+'.rollback-new','mv '+target+'.rollback-new '+target]))
  assert sh('sha256sum '+target).split()[0]==sha(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert before==sh('cat /proc/sys/kernel/random/boot_id')
print('Preceding AF helper and sensor wrapper restored. Original calibration and user data preserved.')
