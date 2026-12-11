"""Restore preceding AF helper and worker together; unchanged sensor wrapper.
No boot, calibration, user files, formatting or partition operations.
"""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
state=json.loads((P/'pair-installation.json').read_text())
rows=[(state['payloads'][0],P/'private/af-before.so','0644'),(state['payloads'][1],P/'private/worker-before','0755')]
stage='/data/local/tmp/talkman-lux-rollback';sh('mkdir -p '+stage)
for i,(row,source,mode)in enumerate(rows):
 assert sha(source)==row['rollback_sha256']
 assert sh('sha256sum /vendor/'+row['file']).split()[0]==row['sha256']
 subprocess.run(A+['push',str(source),stage+'/'+str(i)],capture_output=True,check=True)
 assert sh('sha256sum '+stage+'/'+str(i)).split()[0]==sha(source)
assert sh('sha256sum /vendor/lib/libmmcamera_mot_imx230_longexp.so').split()[0]=='9a8993ba5fda06e7195a720c71e4b16c8f751b3ffbd508ac82df5592c96a4154'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
before=sh('cat /proc/sys/kernel/random/boot_id')
sh('stop cameraserver; stop qcamerasvr; stop talkman-stock-af');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for i,(row,source,mode)in enumerate(rows):
  target='/vendor/'+row['file']
  sh(' && '.join(['cp '+stage+'/'+str(i)+' '+target+'.rollback-new','chmod '+mode+' '+target+'.rollback-new','chown 0:0 '+target+'.rollback-new','chcon u:object_r:vendor_file:s0 '+target+'.rollback-new','mv '+target+'.rollback-new '+target]))
  assert sh('sha256sum '+target).split()[0]==sha(source)
finally:sh('mount -o remount,ro /vendor; start talkman-stock-af; start qcamerasvr; start cameraserver')
assert before==sh('cat /proc/sys/kernel/random/boot_id')
print('Preceding version3 AF helper and worker restored together. Sensor wrapper, original calibration and user data preserved.')
