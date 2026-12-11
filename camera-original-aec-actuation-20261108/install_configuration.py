from pathlib import Path
import subprocess,hashlib,json
P=Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];O=R/'work/android/out/target/product/talkman/vendor';remote='/data/local/tmp/talkman-aec-20261108/config'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=20).strip()
rows=[];sh('mkdir -p '+remote)
for rel in ['etc/init/talkman-stock-awb.rc','build.prop']:
 p=O/rel;t='/vendor/'+rel;old=P/'private-before'/p.name;subprocess.run(A+['pull',t,str(old)],check=True,capture_output=True);stage=remote+'/'+p.name;subprocess.run(A+['push',str(p),stage],check=True,capture_output=True);digest=hashlib.sha256(p.read_bytes()).hexdigest();assert sh('sha256sum '+stage).split()[0]==digest;rows.append(dict(target=t,installed=digest,previous=hashlib.sha256(old.read_bytes()).hexdigest(),staged=stage))
try:
 sh('mount -o remount,rw /vendor')
 for r in rows:
  t=r['target'];sh('cp '+r['staged']+' '+t+'.new && chmod 0644 '+t+'.new && chown 0:0 '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t);assert sh('sha256sum '+t).split()[0]==r['installed']
 sh('sync')
finally:sh('mount -o remount,ro /vendor')
assert sh('getprop persist.camera.talkman.windowsae')=='2';assert sh('getprop persist.camera.talkman.aecprobe')=='0'
(P/'configuration-installation.json').write_text(json.dumps(dict(status='PASS',files=rows,init_reparse_deferred_until_normal_next_boot=True),indent=2)+'\n');print('PASS persistent original-AEC configuration installed, no reboot')
