"""Reversible paired protocol2 deployment; do not alter boot/RC/stats/sensors."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];V=R/'work/android/out/target/product/talkman/vendor';remote='/data/local/tmp/talkman-original-wb-consumers-20261107/install';backup=P/'private/rollback';backup.mkdir(exist_ok=True)
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for name in ['original-WB-color-native-vs-Windows.json','original-AWB-CCT-LSC-native-vs-Windows.json','mixed-protocol-transport.json','worker-runtime-identity.json']:assert json.loads((P/name).read_text())['status']=='PASS'
assert 'PASS_APPLIED_WB'in(P/'snapshot-guards.log').read_text()
assert not(P/'installation.json').exists()
base=json.loads((R/'outputs/camera-wb-presets-20261107/phone-state.json').read_text());known={x['file']:x['sha256']for x in base['payloads']}
rows=[];boot=sh('cat /proc/sys/kernel/random/boot_id');daemon=sh('pidof mm-qcamera-daemon');sh('mkdir -p '+remote)
for name,mode in [('lib/libtalkman_windows_awb.so','0644'),('lib/libtalkman_windows_lsc.so','0644'),('lib/libtalkman_windows_color.so','0644'),('bin/talkman-stock-lscd','0755')]:
 target='/vendor/'+name;old=sh('sha256sum '+target).split()[0];assert old==known[name],(target,old);file=backup/pathlib.Path(name).name
 subprocess.run(A+['pull',target,str(file)],check=True,capture_output=True);assert digest(file)==old
 source=V/name;new=digest(source);assert new!=old
 for local,ext in [(file,'.old'),(source,'.new')]:
  dest=remote+'/'+pathlib.Path(name).name+ext;subprocess.run(A+['push',str(local),dest],check=True,capture_output=True);assert sh('sha256sum '+dest).split()[0]==digest(local)
 rows.append(dict(file=name,target=target,mode=mode,context='camera_exec'if name.startswith('bin/')else'vendor_file',previous=old,installed=new,staged=remote+'/'+pathlib.Path(name).name))
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr; stop talkman-stock-lsc; stop talkman-stock-front-lsc');time.sleep(.4)
assert not sh('pidof mm-qcamera-daemon || true')and not sh('pidof talkman-stock-lscd || true')
try:
 sh('mount -o remount,rw /vendor')
 try:
  for row in rows:
   t=row['target'];sh('cp '+row['staged']+'.new '+t+'.new && chown 0:0 '+t+'.new && chmod '+row['mode']+' '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t)
   assert sh('sha256sum '+t).split()[0]==row['installed']
 except BaseException:
  for row in rows:
   t=row['target'];sh('cp '+row['staged']+'.old '+t+' && chown 0:0 '+t+' && chmod '+row['mode']+' '+t+' && chcon u:object_r:'+row['context']+':s0 '+t)
   assert sh('sha256sum '+t).split()[0]==row['previous']
  raise
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start talkman-stock-lsc; start talkman-stock-front-lsc; start qcamerasvr; start cameraserver')
for _ in range(30):
 if len(sh('pidof talkman-stock-lscd || true').split())==2 and sh('pidof mm-qcamera-daemon || true'):break
 time.sleep(.2)
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
assert len(sh('pidof talkman-stock-lscd').split())==2
for name in ['talkman-stock-lsc','talkman-stock-front-lsc']:assert sh('getprop init.svc.'+name)=='running'
assert '(ro,'in sh('mount | toybox grep " /vendor "')
result=dict(status='PASS',files=rows,boot=boot,daemon_before=daemon,daemon_after=sh('pidof mm-qcamera-daemon'),AWB_workers=sh('pidof talkman-stock-awbd'),LSC_workers=sh('pidof talkman-stock-lscd'),protocol=2,images_flashed=False,planned_camera_service_restart=True,phone_rebooted=False)
(P/'installation.json').write_text(json.dumps(result,indent=2)+'\n');print('PASS original full-WB color and direct-CCT LSC consumers installed globally; AF/AWB workers unchanged; phone not rebooted')
