"""Restore the complete pre-GET-bridge userspace camera trio; no flash/data wipe."""
import hashlib,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
rows=[('lib/liboemcamera.so','oem-before.so','092c3525fd5e39ea7a0b4766a7fd06050940b8a683f7953cb618dacd591b9832','74965e9b7864f195b4236138c452b098333ba74793397d0e2a54c889d11bfec8'),('lib/libmmcamera_interface.so','interface-before.so','3190b1de270ff441a9b0294118501c65bb23ffee462182e34160e3b68eefd0d2','feb92f21f28795d00885ab9b2b92d122171bb27158a8b621836c38b4454327ce'),('lib/hw/camera.msm8992.so','HAL-before.so','08222ce9ff8e617a1b31a1e81bca25b6f9324a573fbd1cbfa64d8190e0e28982','4ae8927556906f9fe51c2bf81fd391e25245b769746e41a10d3d26e9f80e7d17')]
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id')
stages=[]
for relative,name,old,current in rows:
 file=P/name if (P/name).exists() else P/'private'/name
 assert hashlib.sha256(file.read_bytes()).hexdigest()==old
 assert sh('sha256sum /vendor/'+relative).split()[0] in [old,current]
 stage='/data/local/tmp/talkman-calibration-20261106/getparm-bridge/rollback-'+name
 subprocess.run(A+['push',str(file),stage],check=True,capture_output=True)
 assert sh('sha256sum '+stage).split()[0]==old
 stages.append(('/vendor/'+relative,stage,old))
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera')
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
sh('stop cameraserver; stop qcamerasvr')
try:
 for _ in range(40):
  if sh('getprop init.svc.cameraserver; getprop init.svc.qcamerasvr').splitlines()==['stopped','stopped']:break
  time.sleep(.1)
 else:raise RuntimeError('camera services did not stop')
 sh('mount -o remount,rw /vendor')
 for target,stage,sha in stages:
  temp=target+'.coord-rollback'
  sh(' && '.join(['cp '+stage+' '+temp,'chmod 0644 '+temp,'chown 0:0 '+temp,'chcon u:object_r:vendor_file:s0 '+temp,'mv '+temp+' '+target]))
  assert sh('sha256sum '+target).split()[0]==sha
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('Prior camera userspace restored; original AF worker, calibration, kernel, boot and user data preserved.')
