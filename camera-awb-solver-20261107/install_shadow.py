"""Reversible shadow-only deployment after isolated native/guard tests pass."""
import hashlib,json,pathlib,shlex,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-awb-solver-20261107/install';B=P/'private/rollback';B.mkdir(mode=0o700,exist_ok=True)
def run(*args):return subprocess.check_output(A+list(args),text=True,timeout=30).strip()
def sh(s):return run('shell',s)
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert 'PASS_NATIVE_AWB_HOOK'in(P/'native-hook-test.log').read_text()
assert 'PASS_FRONT_SNAPSHOT'in(P/'guard-tests.log').read_text()and'PASS_AWB_BRIDGE'in(P/'guard-tests.log').read_text()
assert json.loads((P/'original-AWB-native-vs-Windows.json').read_text())['status']=='PASS'
assert not(P/'shadow-installation.json').exists()
sources=[(P/'candidate/libmmcamera2_stats_modules.so','/vendor/lib/libmmcamera2_stats_modules.so','<SHA256>'),(OUT/'vendor/lib/libmmcamera_ducati.so','/vendor/lib/libmmcamera_ducati.so',digest(P/'private/front-before.so')),(OUT/'vendor/lib/libtalkman_windows_awb.so','/vendor/lib/libtalkman_windows_awb.so',None),(OUT/'vendor/bin/talkman-stock-awbd','/vendor/bin/talkman-stock-awbd',None),(R/'work/android/device/msft/talkman/camera/windows_awb/talkman-stock-awb.rc','/vendor/etc/init/talkman-stock-awb.rc',None)]
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),property=sh('getprop persist.camera.talkman.windowsawb'));assert not before['property']
sh('mkdir -p '+remote);rows=[]
for source,target,expected in sources:
 name=pathlib.Path(target).name
 if expected:
  assert sh('sha256sum '+target).split()[0]==expected;backup=B/name;assert not backup.exists();run('pull',target,str(backup));assert digest(backup)==expected;run('push',str(backup),remote+'/'+name+'.rollback')
 else:assert sh('test ! -e '+target+'; echo $?')=='0'
 run('push',str(source),remote+'/'+name+'.new');assert sh('sha256sum '+remote+'/'+name+'.new').split()[0]==digest(source)
 rows.append(dict(target=target,sha256=digest(source),previous=expected))
(P/'shadow-installation-prepared.json').write_text(json.dumps(dict(before=before,files=rows),indent=2)+'\n')
def copy(source,target):
 perm='0755'if'/bin/'in target else'0644';context='camera_exec'if'/bin/'in target else'vendor_file'
 sh('cp '+source+' '+target+'.awb-new && chown 0:0 '+target+'.awb-new && chmod '+perm+' '+target+'.awb-new && chcon u:object_r:'+context+':s0 '+target+'.awb-new && mv '+target+'.awb-new '+target)
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr');time.sleep(.3)
ok=False
try:
 sh('mount -o remount,rw /vendor')
 for row in rows:copy(remote+'/'+pathlib.Path(row['target']).name+'.new',row['target'])
 for row in rows:assert sh('sha256sum '+row['target']).split()[0]==row['sha256']
 sh('setprop persist.camera.talkman.windowsawb 2; sync');ok=True
finally:
 if not ok:
  sh('setprop persist.camera.talkman.windowsawb 0')
  for row in rows:
   if row['previous']:copy(remote+'/'+pathlib.Path(row['target']).name+'.rollback',row['target'])
   else:sh('rm -f '+row['target'])
 sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
if not ok:raise RuntimeError('rolled back')
for name,front in [('rear',0),('front',1)]:
 sh('nohup /vendor/bin/talkman-stock-awbd /data/vendor/camera/windows-awb-'+name+'.sock '+str(front)+' > /data/local/tmp/talkman-awb-solver-20261107/'+name+'-worker.log 2>&1 < /dev/null &')
for _ in range(40):
 if sh('test -S /data/vendor/camera/windows-awb-rear.sock && test -S /data/vendor/camera/windows-awb-front.sock; echo $?')=='0':break
 time.sleep(.1)
else:raise RuntimeError('math workers not ready; property2 does not apply their outputs')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),workers=sh('pidof talkman-stock-awbd'))
assert after['boot']==before['boot']and after['AF']==before['AF']
(P/'shadow-installation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,files=rows,applied_to_images=False,mode='shadow',partitions_flashed=False),indent=2)+'\n');print('PASS reversible shadow installation; original image gains unchanged; boot and AF worker unchanged')
