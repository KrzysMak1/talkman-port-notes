"""Restore the checked ACK-fixed native AF library; preserve all calibration/data."""
import hashlib,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
expected='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
backup=P/'private/q3a-before-live-trial.so';assert hashlib.sha256(backup.read_bytes()).hexdigest()==expected
def sh(s,check=True):return subprocess.run(A+['shell',s],check=check,capture_output=True,text=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id')
stage='/data/local/tmp/talkman-calibration-20261106/af-rollback.so'
subprocess.run(A+['push',str(backup),stage],check=True,capture_output=True)
assert sh('sha256sum '+stage).split()[0]==expected
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; setprop persist.camera.talkman.windowsaf 0')
if sh('getprop init.svc.talkman-stock-af'):sh('stop talkman-stock-af')
for pid in sh('pidof talkman-stock-afd',False).split():
 if sh('cat /proc/'+pid+'/cmdline',False).startswith('/vendor/bin/talkman-stock-afd'):sh('kill -TERM '+pid)
sh('stop cameraserver; stop qcamerasvr')
for _ in range(40):
 if sh('getprop init.svc.qcamerasvr; getprop init.svc.cameraserver').splitlines()==['stopped','stopped']:break
 time.sleep(.1)
else:raise RuntimeError('camera services did not stop')
try:
 sh('mount -o remount,rw /vendor')
 path='/vendor/lib/libmmcamera2_q3a_core.so';temp=path+'.rollback-new'
 sh(' && '.join(['cp '+stage+' '+temp,'chmod 644 '+temp,'chown 0:0 '+temp,'chcon u:object_r:vendor_file:s0 '+temp,'mv '+temp+' '+path]))
 assert sh('sha256sum '+path).split()[0]==expected
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('Restored the checked native autofocus; original color/LSC calibration and user data preserved. No reboot/image flash.')
