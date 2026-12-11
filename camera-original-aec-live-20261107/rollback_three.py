"""Validate or restore the3 preceding camera libraries. No partition writes."""
import pathlib,json,subprocess,hashlib,sys,time
P=pathlib.Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
manifest=json.loads((P/'manifest.json').read_text());allowed={'libmmcamera2_q3a_core.so','libtalkman_windows_af.so','libtalkman_windows_awb.so'}
assert len(manifest['files'])==3
for row in manifest['files']:
 assert row['name']in allowed and row['target']=='/vendor/lib/'+row['name']
 assert hashlib.sha256((P/row['name']).read_bytes()).hexdigest()==row['restore_sha256']
 assert sh('sha256sum '+row['target']).split()[0]==row['installed_sha256']
if '--apply'not in sys.argv:print('PASS read-only rollback preflight;3 installed hashes and3 backups verified; nothing changed');sys.exit()
remote='/data/local/tmp/talkman-original-aec-rollback';sh('mkdir -p '+remote)
for row in manifest['files']:
 subprocess.run(A+['push',str(P/row['name']),remote+'/'+row['name']],check=True,capture_output=True)
 assert sh('sha256sum '+remote+'/'+row['name']).split()[0]==row['restore_sha256']
boot=sh('cat /proc/sys/kernel/random/boot_id');sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for row in manifest['files']:
  t=row['target'];sh('cp '+remote+'/'+row['name']+' '+t+'.new && chmod 0644 '+t+'.new && chown 0:0 '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t)
  assert sh('sha256sum '+t).split()[0]==row['restore_sha256']
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('PASS3 preceding camera libraries restored; no partition flashed or NVM changed')
