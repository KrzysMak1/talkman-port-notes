"""Restore preceding Windows AF v2 endpoints together. No boot/partitions/wipe."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
pair=json.loads((P/'pair-installation.json').read_text());history=json.loads((P/'helper-installs.json').read_text())
current=history[-1]['sha256']if history[-1].get('after_pair')else pair['files']['lib/libtalkman_windows_af.so']['sha256']
assert sh('sha256sum /vendor/lib/libtalkman_windows_af.so').split()[0]==current
assert sh('sha256sum /vendor/bin/talkman-stock-afd').split()[0]==pair['files']['bin/talkman-stock-afd']['sha256']
rows=[('lib/libtalkman_windows_af.so',P/'private/af-before.so','0644'),('bin/talkman-stock-afd',P/'private/worker-before','0755')]
stage='/data/local/tmp/talkman-af-brightness-20261106';sh('mkdir -p '+stage)
for name,source,_ in rows:
 dest=stage+'/'+source.name;subprocess.run(A+['push',str(source),dest],capture_output=True,check=True);assert sh('sha256sum '+dest).split()[0]==digest(source)
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
sh('stop cameraserver; stop qcamerasvr; stop talkman-stock-af');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for name,source,mode in rows:
  target='/vendor/'+name;sh(' && '.join(['cp '+stage+'/'+source.name+' '+target+'.rollback-new','chmod '+mode+' '+target+'.rollback-new','chown 0:0 '+target+'.rollback-new','chcon u:object_r:vendor_file:s0 '+target+'.rollback-new','mv '+target+'.rollback-new '+target]));assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start talkman-stock-af; start qcamerasvr; start cameraserver')
print('Preceding AF v2 endpoints restored together. Boot, calibration and user data unchanged.')
