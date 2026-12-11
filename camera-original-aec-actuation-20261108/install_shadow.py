from pathlib import Path
import subprocess,json,hashlib,time
P=Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];OUT=R/'work/android/out/target/product/talkman';remote='/data/local/tmp/talkman-aec-20261108/install'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert json.loads((P/'independent-original-PE-comparison.json').read_text())['status']=='PASS'
assert json.loads((P/'private-worker-validation.json').read_text())['status']=='PASS'
boot=sh('cat /proc/sys/kernel/random/boot_id');(P/'private-before').mkdir(mode=0o700,exist_ok=True);sh('mkdir -p '+remote)
rows=[]
for rel,expected in [('lib/libtalkman_windows_af.so','eb422002692a7036bcc2ae237cb97ae6921ff21b87798d431106b9917aa0f669'),('lib/libtalkman_windows_awb.so','51d16362b847d937a4310c8c73e52e8db48e128d430723eb9f70108b25e811eb'),('bin/talkman-stock-awbd',None)]:
 target='/vendor/'+rel;name=Path(rel).name;before=P/'private-before'/name;source=OUT/'vendor'/rel;previous=sh('sha256sum '+target).split()[0]
 if expected:assert previous==expected,(target,previous)
 subprocess.run(A+['pull',target,str(before)],capture_output=True,check=True);assert sha(before)==previous
 for p,suffix in [(before,'.old'),(source,'.new')]:subprocess.run(A+['push',str(p),remote+'/'+name+suffix],capture_output=True,check=True);assert sh('sha256sum '+remote+'/'+name+suffix).split()[0]==sha(p)
 rows.append(dict(target=target,previous=previous,installed=sha(source),staged=remote+'/'+name))
sh('setprop persist.camera.talkman.windowsae 0; setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr; stop talkman-stock-awb-rear; stop talkman-stock-awb-front');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 try:
  for r in rows:
   t=r['target'];mode='0755'if '/bin/'in t else'0644';sh('cp '+r['staged']+'.new '+t+'.new && chmod '+mode+' '+t+'.new && chown 0:0 '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t);assert sh('sha256sum '+t).split()[0]==r['installed']
 except BaseException:
  for r in rows:
   mode='0755'if '/bin/'in r['target']else'0644';sh('cp '+r['staged']+'.old '+r['target']+' && chmod '+mode+' '+r['target']+' && chown 0:0 '+r['target']+' && chcon u:object_r:vendor_file:s0 '+r['target'])
  raise
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start talkman-stock-awb-rear; start talkman-stock-awb-front; start qcamerasvr; start cameraserver')
sh('setprop persist.camera.talkman.windowsae 1; setprop persist.camera.talkman.aecprobe 6')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
(P/'shadow-installation.json').write_text(json.dumps(dict(status='PASS',files=rows,boot=boot,daemon=sh('pidof mm-qcamera-daemon'),flashed=False,actuation=False),indent=2)+'\n')
print('PASS_SHADOW_INSTALL no phone reboot no partitions flashed')
