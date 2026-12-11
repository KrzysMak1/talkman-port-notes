"""Atomic userspace AF acknowledgement fix, with exact rollback backup.
No reboot, partition flash, user data or boot image changes.
"""
import datetime,hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent
ADB=['adb','-s','<SERIAL>']
OLD='0b6606ae3841022738ed86bed78db2cd2095092d9694f320b7e784c44890cbc7'
NEW='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
TARGET='/vendor/lib/libmmcamera2_q3a_core.so'
STAGE='/data/local/tmp/talkman-calibration-20261106/native-af-ack.stage'
ROLLBACK='/data/local/tmp/talkman-calibration-20261106/native-af-ack.original'
BACKUP=P/'private/native-q3a-before-ack.so'
def adb(*a):return subprocess.run(ADB+list(a),check=True,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=25).stdout
def shell(s):return adb('shell',s).strip()
def sha(data):return hashlib.sha256(data).hexdigest()
before_boot=shell('cat /proc/sys/kernel/random/boot_id');before_pid=shell('pidof mm-qcamera-daemon')
assert before_boot=='05fb5a0b-52bf-4105-93da-4866e8a0010e'
assert OLD==shell('sha256sum '+TARGET).split()[0]
camera=shell('dumpsys media.camera')
assert 'Active Camera Clients:\n[]' in camera
assert sha((P/'libmmcamera2_q3a_core-ack-fixed.so').read_bytes())==NEW
adb('pull',TARGET,str(BACKUP));assert sha(BACKUP.read_bytes())==OLD
adb('push',str(BACKUP),ROLLBACK);adb('push',str(P/'libmmcamera2_q3a_core-ack-fixed.so'),STAGE)
assert shell('sha256sum '+STAGE).split()[0]==NEW
def stop():
 shell('stop cameraserver; stop qcamerasvr')
 for _ in range(30):
  if shell('getprop init.svc.qcamerasvr; getprop init.svc.cameraserver').splitlines()==['stopped','stopped']:return
  time.sleep(.1)
 raise RuntimeError('Camera services did not stop')
def replace(stage,expected):
 shell('mount -o remount,rw /vendor')
 shell('cp '+stage+' /vendor/lib/.libmmcamera2_q3a_core.so.af-install && chmod 0644 /vendor/lib/.libmmcamera2_q3a_core.so.af-install && chown 0:0 /vendor/lib/.libmmcamera2_q3a_core.so.af-install && chcon u:object_r:vendor_file:s0 /vendor/lib/.libmmcamera2_q3a_core.so.af-install && mv /vendor/lib/.libmmcamera2_q3a_core.so.af-install '+TARGET)
 assert shell('sha256sum '+TARGET).split()[0]==expected
 shell('mount -o remount,ro /vendor')
def start():shell('start qcamerasvr; start cameraserver')
try:
 stop();replace(STAGE,NEW);start()
 for _ in range(50):
  if shell('getprop init.svc.qcamerasvr; getprop init.svc.cameraserver').splitlines()==['running','running']:break
  time.sleep(.1)
 else:raise RuntimeError('Camera services did not start')
 after_boot=shell('cat /proc/sys/kernel/random/boot_id');assert after_boot==before_boot
 result={'installed':True,'target':TARGET,'before_sha256':OLD,'sha256':NEW,
 'backup':str(BACKUP),'phone_backup':ROLLBACK,'boot_id':after_boot,
 'daemon_before':before_pid,'daemon_after':shell('pidof mm-qcamera-daemon'),
 'host_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),
 'scope':'Correct acknowledgement of failed native direct-DAC movement, not the NIPS algorithm replacement'}
 (P/'native-af-ack-installation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
except Exception:
 stop();replace(ROLLBACK,OLD);start();raise
