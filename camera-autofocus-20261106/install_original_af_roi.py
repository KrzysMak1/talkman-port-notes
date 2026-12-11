"""Install tested original ROI handling only; preserve actuator/worker/boot."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
source=R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so'
target='/vendor/lib/libtalkman_windows_af.so';stage='/data/local/tmp/talkman-calibration-20261106/af-live-test/roi-production.so'
old='2dd35f001de177e38898b612beef80509002e863debcd817fc639a472282c460'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert digest(P/'private/global-af-before-roi.so')==old
assert 'PASS_ORIGINAL_ROI_CONSUMER' in (P/'roi-ROM-native-consumer.log').read_text()
assert json.loads((P/'af-live-consumer-validation.json').read_text())['status']=='PASS'
assert sh('sha256sum '+target).split()[0]==old
assert sh('getprop persist.camera.talkman.windowsaf')=='1'
assert sh('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]=='f02935f2be480fa39fbc05c0ee957246297bcebcce7dc34725e2b1f7630e2ad3'
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'),actuator=sh('sha256sum /vendor/lib/libactuator_talkman_bu24210_camera.so').split()[0])
subprocess.run(A+['push',str(source),stage],check=True,capture_output=True)
subprocess.run(A+['push',str(P/'private/global-af-before-roi.so'),stage+'.rollback'],check=True,capture_output=True)
assert sh('sha256sum '+stage).split()[0]==digest(source)
def copy(file):
 sh(' && '.join(['cp '+file+' '+target+'.roi-new','chmod 0644 '+target+'.roi-new','chown 0:0 '+target+'.roi-new','chcon u:object_r:vendor_file:s0 '+target+'.roi-new','mv '+target+'.roi-new '+target]))
sh('stop cameraserver; stop qcamerasvr')
try:
 for _ in range(40):
  if sh('getprop init.svc.cameraserver; getprop init.svc.qcamerasvr').splitlines()==['stopped','stopped']:break
  time.sleep(.1)
 else:raise RuntimeError('camera services did not stop')
 sh('mount -o remount,rw /vendor');copy(stage)
 assert sh('sha256sum '+target).split()[0]==digest(source)
except BaseException:
 sh('mount -o remount,rw /vendor');copy(stage+'.rollback');raise
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'),actuator=sh('sha256sum /vendor/lib/libactuator_talkman_bu24210_camera.so').split()[0])
assert before['boot']==after['boot'] and before['worker']==after['worker'] and before['actuator']==after['actuator']
(P/'original-af-roi-installation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,sha256=digest(source),rollback_sha256=old,rollback_stage=stage+'.rollback',image_flashed=False,phone_rebooted=False,scope='Original single AF central and requested single unzoomed ordinary/touch region; face/CAF/zoom remain native'),indent=2)+'\n')
print('Installed tested original single-AF ROI helper. Worker, actuator and boot unchanged.')
