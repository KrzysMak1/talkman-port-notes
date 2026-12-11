"""Restore preceding central-only Windows AF and preceding public HAL; no flash."""
import hashlib,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
rows=[('/vendor/lib/libtalkman_windows_af.so','global-af-before-roi.so','2dd35f001de177e38898b612beef80509002e863debcd817fc639a472282c460','4013b9c84433a7ece7240d81f3c091420c448b5ae4579b2b2b1b5614a6b0efb3'),('/vendor/lib/hw/camera.msm8992.so','camera-before-roi-query.so','51fceb5351266f8f39fa078604a91c80d51380a4f8d0e8d7fe48d73ecd645cb8','08222ce9ff8e617a1b31a1e81bca25b6f9324a573fbd1cbfa64d8190e0e28982')]
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');worker=sh('pidof talkman-stock-afd')
stages=[]
for target,name,prior,current in rows:
 source=P/name if (P/name).exists() else P/'private'/name
 assert hashlib.sha256(source.read_bytes()).hexdigest()==prior
 assert sh('sha256sum '+target).split()[0] in [prior,current]
 stage='/data/local/tmp/talkman-calibration-20261106/af-live-test/rollback-'+name
 subprocess.run(A+['push',str(source),stage],check=True,capture_output=True)
 assert sh('sha256sum '+stage).split()[0]==prior
 stages.append((target,stage,prior))
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera')
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
sh('stop cameraserver; stop qcamerasvr')
try:
 for _ in range(40):
  if sh('getprop init.svc.cameraserver; getprop init.svc.qcamerasvr').splitlines()==['stopped','stopped']:break
  time.sleep(.1)
 else:raise RuntimeError('services did not stop')
 sh('mount -o remount,rw /vendor')
 for target,stage,prior in stages:
  temp=target+'.roi-rollback'
  sh(' && '.join(['cp '+stage+' '+temp,'chmod 0644 '+temp,'chown 0:0 '+temp,'chcon u:object_r:vendor_file:s0 '+temp,'mv '+temp+' '+target]))
  assert sh('sha256sum '+target).split()[0]==prior
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot and sh('pidof talkman-stock-afd')==worker
print('Restored preceding central Windows AF and public HAL. Calibration/worker/boot/user data unchanged.')
