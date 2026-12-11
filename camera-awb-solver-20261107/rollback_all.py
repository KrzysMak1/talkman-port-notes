"""Restore only this checked AWB deployment; refuse newer/unrecognized files.
Does not alter userdata, boot, NVM, AF, original color/LSC or rear sensor.
"""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-awb-rollback';manifest=json.loads((P/'manifest.json').read_text())
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=20).strip()
for row in manifest['files']:
 assert sh('sha256sum '+row['target']).split()[0]==row['installed_sha256'],'Newer file: '+row['target']
 if row['previous_sha256']:
  file=P/'vendor'/row['target'].removeprefix('/vendor/');assert hashlib.sha256(file.read_bytes()).hexdigest()==row['previous_sha256']
boot=sh('cat /proc/sys/kernel/random/boot_id');sh('mkdir -p '+remote)
for row in manifest['files']:
 if row['previous_sha256']:
  subprocess.run(A+['push',str(P/'vendor'/row['target'].removeprefix('/vendor/')),remote+'/'+pathlib.Path(row['target']).name],check=True,capture_output=True)
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; setprop persist.camera.talkman.windowsawb 0; stop cameraserver; stop qcamerasvr; stop talkman-stock-awb-rear; stop talkman-stock-awb-front');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for row in manifest['files']:
  target=row['target']
  if row['previous_sha256']:
   sh('cp '+remote+'/'+pathlib.Path(target).name+' '+target+'.awb-old && chmod 0644 '+target+'.awb-old && chown 0:0 '+target+'.awb-old && chcon u:object_r:vendor_file:s0 '+target+'.awb-old && mv '+target+'.awb-old '+target)
   assert sh('sha256sum '+target).split()[0]==row['previous_sha256']
  else:sh('rm -f '+target)
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('Restored pre-AWB stats/front libraries; new AWB disabled. Boot, NVM and userdata preserved.')
