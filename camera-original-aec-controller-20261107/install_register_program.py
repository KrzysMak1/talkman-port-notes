import pathlib,subprocess,json,hashlib,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-original-aec-live-20261107/install'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=25).strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check=json.loads((P/'native-loader-final.json').read_text());assert check['status']=='PASS'
assert 'PASS_MANUAL_AWB' in (P/'test_manual_AWB-final.log').read_text()
assert 'PASS_REGISTER_PROGRAM' in (P/'register-program-guards.log').read_text()
assert json.loads((P/'register-program-preservation.json').read_text())['status']=='PASS'
assert json.loads((P/'front-program-preservation.json').read_text())['status']=='PASS'
assert digest(R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so')==check['helper_sha256']
assert sh('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]==check['core_sha256']
boot=sh('cat /proc/sys/kernel/random/boot_id');rows=[];sh('mkdir -p '+remote)
for name in ['libtalkman_windows_af.so','libtalkman_windows_awb.so','libmmcamera_mot_imx230_longexp.so','libmmcamera_ducati.so']:
 source=R/'work/android/out/target/product/talkman/vendor/lib'/name
 target='/vendor/lib/'+name;previous=sh('sha256sum '+target).split()[0];backup=P/'private'/('pre-manual-'+previous+'-'+name);subprocess.run(A+['pull',target,str(backup)],capture_output=True,check=True);assert digest(backup)==previous
 for file,suffix in [(backup,'.old'),(source,'.new')]:subprocess.run(A+['push',str(file),remote+'/'+name+suffix],capture_output=True,check=True);assert sh('sha256sum '+remote+'/'+name+suffix).split()[0]==digest(file)
 rows.append(dict(target=target,previous=previous,installed=digest(source),staged=remote+'/'+name))
sh('setprop persist.camera.talkman.aecprobe 0; am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 try:
  for r in rows:
   t=r['target'];sh('cp '+r['staged']+'.new '+t+'.new && chmod 0644 '+t+'.new && chown 0:0 '+t+'.new && chcon u:object_r:vendor_file:s0 '+t+'.new && mv '+t+'.new '+t);assert sh('sha256sum '+t).split()[0]==r['installed']
 except BaseException:
  for r in rows:sh('cp '+r['staged']+'.old '+r['target']+' && chmod 0644 '+r['target']+' && chown 0:0 '+r['target']+' && chcon u:object_r:vendor_file:s0 '+r['target'])
  raise
 sh('sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
(P/'register-AWB-installation.json').write_text(json.dumps(dict(status='PASS',files=rows,boot=boot,daemon=sh('pidof mm-qcamera-daemon'),exposure_changes=False,AWB_physical_exposure_correction=True,AWB_manual_exposure_global=True,shifted_integration_program_observer=True,flashed=False),indent=2)+'\n');print('PASS global original AWB manual-exposure input installed; native AEC decisions preserved; no flash')
