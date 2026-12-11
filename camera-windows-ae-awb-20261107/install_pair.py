"""Install version4 helper/worker as one checked pair; retain calibration/boot."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];OUT=R/'work/android/out/target/product/talkman/vendor';stage='/data/local/tmp/talkman-lux-pair-20261107'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=40).stdout.strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name in ['original-scene-lux-validation.json','original-PE-with-lux-vs-native-v4.json','transport-validation.json','native-consumer-validation.json']:assert json.loads((P/name).read_text())['status']=='PASS',name
rows=[('lib/libtalkman_windows_af.so',P/'private/af-before.so','<SHA256>','0644'),('bin/talkman-stock-afd',P/'private/worker-before','<SHA256>','0755')]
sh('mkdir -p '+stage)
for i,(name,backup,current,mode)in enumerate(rows):
 assert sha(backup)==current and sh('sha256sum /vendor/'+name).split()[0]==current
 for source,suffix in [(OUT/name,'.new'),(backup,'.old')]:
  subprocess.run(A+['push',str(source),stage+'/'+str(i)+suffix],capture_output=True,check=True)
  assert sh('sha256sum '+stage+'/'+str(i)+suffix).split()[0]==sha(source)
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
assert sh('sha256sum /vendor/lib/libmmcamera_mot_imx230_longexp.so').split()[0]=='9a8993ba5fda06e7195a720c71e4b16c8f751b3ffbd508ac82df5592c96a4154'
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
sh('stop cameraserver; stop qcamerasvr; stop talkman-stock-af');time.sleep(.3)
def replace(suffix):
 for i,(name,backup,current,mode)in enumerate(rows):
  target='/vendor/'+name
  sh(' && '.join(['cp '+stage+'/'+str(i)+suffix+' '+target+'.lux-new','chmod '+mode+' '+target+'.lux-new','chown 0:0 '+target+'.lux-new','chcon u:object_r:vendor_file:s0 '+target+'.lux-new','mv '+target+'.lux-new '+target]))
try:
 sh('mount -o remount,rw /vendor');replace('.new')
 for name,backup,current,mode in rows:assert sh('sha256sum /vendor/'+name).split()[0]==sha(OUT/name)
except BaseException:
 replace('.old');raise
finally:sh('mount -o remount,ro /vendor; start talkman-stock-af; start qcamerasvr; start cameraserver')
for _ in range(100):
 state=sh('dumpsys media.camera');sockets=sh('cat /proc/net/unix')
 if 'Number of camera devices: 2'in state and'Allowed user IDs: 0'in state and'/data/vendor/camera/windows-af.sock'in sockets:break
 time.sleep(.2)
else:raise RuntimeError('camera/worker not ready')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before['boot']==after['boot']
report=dict(status='PASS',before=before,after=after,protocol=4,payloads=[dict(file=name,sha256=sha(OUT/name),rollback_sha256=current)for name,backup,current,mode in rows],images_flashed=False,owner_calibration_changed=False)
(P/'pair-installation.json').write_text(json.dumps(report,indent=2)+'\n')
print('Installed checked original global-lux AF pair; boot/calibration unchanged.')
