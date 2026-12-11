"""Immutable sources, actual payloads/images/evidence and checked5-file rollback."""
import pathlib,subprocess,json,hashlib,shutil,os,tarfile,datetime
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];D=R/'$PROJECT/archiwum/aparat/wyniki/camera-manual-calibration-20261108';B=R/'$PROJECT/archiwum/aparat/wyniki/camera-physical-AE-inputs-20261107'
DEV=R/'work/android/device/msft/talkman';OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=35).strip()
def sha(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for data in iter(lambda:f.read(1024*1024),b''):h.update(data)
 return h.hexdigest()
def cp(src,name):
 dst=D/name;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
reports=['live-validation.json','extended-validation.json','camera1-and-jpeg.json','public-calibration-verification.json','physical-AF-live-inputs.json','actual-original-manual-AWB.json','actual-original-long-AWB.json','original-manual-AWB-native-vs-Windows.json','original-long-AWB-native-vs-Windows.json','slow-frame-public-delivery.json','callback-patch-invariants.json','register-program-preservation.json','front-program-preservation.json','native-loader-final.json','register-AWB-installation.json','image-validation/verification.json','configuration-order-fixed.json','original-IQ-module-base-ISO.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS',name
for name,word in [('test_manual_AWB-final.log','PASS_MANUAL_AWB'),('test_physical_timing-final.log','PASS_PHYSICAL_TIMING'),('test_physical_AF-final.log','PASS_PHYSICAL_AF'),('register-program-guards.log','PASS_REGISTER_PROGRAM'),('rollback-preflight.log','PASS read-only rollback')]:assert word in(P/name).read_text(),name
state=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'))
assert state['boot']=='e66efaf1-df53-49ca-92c1-9c1127d3f127'
for name in ['live-validation.json','extended-validation.json']:
 s=json.loads((P/name).read_text())['phone'];assert(s['boot'],s['daemon'],s['worker'])==(state['boot'],state['daemon'],state['AF'])
for name in ['actual-original-manual-AWB.json','actual-original-long-AWB.json','camera1-and-jpeg.json']:
 s=json.loads((P/name).read_text())['phone'];assert(s['boot'],s['daemon'],s['AF'])==(state['boot'],state['daemon'],state['AF'])
monitor=P/'private/final-calibration-monitor';samples=json.loads((monitor/'states.json').read_text());assert len(samples)>=100 and samples[-1]['elapsed']>=355
for sample in samples:
 s=sample['state'].splitlines();assert sample['returncode']==0 and s[0]==state['boot'] and s[2:]==[state['daemon'],state['AF'],state['AWB'],state['LSC']]
for name in ['logcat.txt','kernel.txt']:
 text=(monitor/name).read_text();assert not any(v in text for v in ['Fatal signal','FATAL EXCEPTION','Kernel panic'])
for key in ['aecprobe','windiag','lscdiag']:assert sh('getprop persist.camera.talkman.'+key)=='0'
for key in ['windowsaf','windowsawb','winlsc','wincolor']:assert sh('getprop persist.camera.talkman.'+key)=='1'
assert '(ro,'in sh('mount | toybox grep " /vendor "') and not sh('pidof gdbserver || true') and 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
image=json.loads((P/'image-validation/verification.json').read_text());assert sha(OUT/'vendor.img')==image['image_sha256'] and sha(OUT/'system.img')==image['system_image_sha256']
assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]==image['boot_sha256']
assert not D.exists();D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports:cp(P/name,'evidence/'+name)
for file in P.glob('*.log'):cp(file,'evidence/'+file.name)
for directory in ['camera/windows_aec','camera/windows_af','camera/windows_awb','camera/windows_color','camera/windows_lsc','camera/sensors','camera/compat','camera/QCamera2']:
 for file in(DEV/directory).rglob('*'):
  if file.is_file()and'__pycache__'not in file.parts:cp(file,'sources/device/'+str(file.relative_to(DEV)))
for name in ['AGENTS.md','.cursor/rules/talkman.mdc','device.mk','vendor.prop','extract-files.sh','changes.md','sepolicy/file_contexts']:cp(DEV/name,'sources/device/'+name)
for ext in ['*.py','*.c','*.asm']:
 for file in P.glob(ext):cp(file,'sources/work/'+file.name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/probe/'+file.name)
for name in ['AndroidManifest.xml','build.py','out/LumiaLensCheck.apk']:cp(probe/name,'sources/probe/'+pathlib.Path(name).name)
with tarfile.open(D/'sources/calibration-work.tar.gz','w:gz')as tar:
 for file in sorted(P.rglob('*')):
  if file.is_file()and'__pycache__'not in file.parts and'image-validation'not in file.relative_to(P).parts:tar.add(file,arcname=P.name+'/'+str(file.relative_to(P)),recursive=False)
for repo,label in [(DEV,'device'),(R/'work/android/kernel/mmo/msm8994','kernel')]:
 for name,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:(D/'sources'/f'{label}-{name}').write_bytes(subprocess.check_output(['git','-C',str(repo),*args]))
payload=[]
for row in image['verified_files']:
 name=row['file']
 if name=='build.prop':continue
 actual=sh('sha256sum /vendor/'+name).split()[0];assert actual==row['live_sha256'];dst=D/'live/vendor'/name;dst.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(A+['pull','/vendor/'+name,str(dst)],check=True,capture_output=True);assert sha(dst)==actual;payload.append(dict(file=name,sha256=actual,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 name=row['file'];assert sh('sha256sum /data/vendor/camera/'+name).split()[0]==row['sha256'];cp(B/'live/data-vendor-camera'/name,'live/data-vendor-camera/'+name)
cp(OUT/'vendor.img','images/vendor.img')
for name in ['system.img','unchanged-live-boot-partition.img']:os.link(B/'images'/name,D/'images'/name)
shutil.copytree(P/'private/rollback',D/'rollback')
short=json.loads((P/'original-manual-AWB-native-vs-Windows.json').read_text());long=json.loads((P/'original-long-AWB-native-vs-Windows.json').read_text())
short_n=sum(len(c['cases'])for c in short['cameras']);long_n=sum(len(c['cases'])for c in long['cases']);assert short_n==8 and long_n==10
state.update(created_UTC=datetime.datetime.now(datetime.timezone.utc).isoformat(),base_checkpoint=str(B),payloads=payload,image_sha256=image['image_sha256'],system_image_sha256=image['system_image_sha256'],boot_sha256=image['boot_sha256'],actual_final_camera_sessions=39,actual_original_AWB_short_replays=short_n,actual_original_AWB_long_replays=long_n,actual_public_LSC_floats_per_sensor=884,sensor_calculator_register_preservation_cases=72,monitor_samples=len(samples),monitor_seconds=samples[-1]['elapsed'],observed_unplanned_phone_or_camera_restarts_during_final_validation=False,initial_boot_changed_since_prior_checkpoint=True,initial_boot_cause_not_determined=True,planned_camera_service_restarts_recorded=True,issued_phone_reboots=0,images_flashed=False,owner_NVM_changed=False,user_photographs_changed=False,test_photographs_saved=False,original_AEC_actuation=False,complete_Windows_parity=False,optical_parity_tested=False,exact_sensor_applied_frame_association=False,manual_shifted_integration_program_timing=True,AUTO_AF_shifted_integration_timing=False)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Globalna oryginalna kalibracja balansu bieli obu aparatów przy ręcznej i długiej ekspozycji.\nŹródła, rzeczywiste próby, zgodny obraz vendor i pięć poprzednich bibliotek do powrotu.\nPełne1:1 całego aparatu nie zostało osiągnięte; zakres w CURRENT.md i evidence.\nPrywatne archiwum kalibracji tego egzemplarza i diagnostyki. Nie publikować.\n')
manifest=[sha(f)+'  '+str(f.relative_to(D))for f in sorted(D.rglob('*'))if f.is_file()and f.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 digest,name=line.split('  ',1);assert sha(D/name)==digest
assert sh('cat /proc/sys/kernel/random/boot_id')==state['boot'] and sh('pidof mm-qcamera-daemon')==state['daemon']
print(D);print('PASS',len(manifest),'checksummed files;39 actual sessions;18 independent original-AWB replays;72 preserved register/calculator cases; no flash/NVM change')
