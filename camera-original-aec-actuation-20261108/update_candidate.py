from pathlib import Path
import subprocess,hashlib,json,time
P=Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];OUT=R/'work/android/out/target/product/talkman/vendor';remote='/data/local/tmp/talkman-aec-20261108/update'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
boot=sh('cat /proc/sys/kernel/random/boot_id');rows=[];sh('mkdir -p '+remote)
for rel in ['lib/libtalkman_windows_af.so','lib/libtalkman_windows_awb.so','bin/talkman-stock-awbd']:
 p=OUT/rel;target='/vendor/'+rel;stage=remote+'/'+p.name;subprocess.run(A+['push',str(p),stage],capture_output=True,check=True);digest=hashlib.sha256(p.read_bytes()).hexdigest();assert sh('sha256sum '+stage).split()[0]==digest;rows.append((target,stage,digest))
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr; stop talkman-stock-awb-rear; stop talkman-stock-awb-front');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 for target,stage,digest in rows:
  mode='0755'if '/bin/'in target else'0644';sh('cp '+stage+' '+target+'.new && chmod '+mode+' '+target+'.new && chown 0:0 '+target+'.new && chcon u:object_r:vendor_file:s0 '+target+'.new && mv '+target+'.new '+target);assert sh('sha256sum '+target).split()[0]==digest
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start talkman-stock-awb-rear; start talkman-stock-awb-front; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print('PASS_CANDIDATE_UPDATE',json.dumps(rows),flush=True)
