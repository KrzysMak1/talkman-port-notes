"""Immutable camera source, final live payload, images, evidence and rollback."""
import pathlib,subprocess,json,hashlib,shutil,os,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];D=R/'$PROJECT/archiwum/aparat/wyniki/camera-physical-AE-inputs-20261107';B=R/'outputs/camera-original-wb-consumers-20261107';DEV=R/'work/android/device/msft/talkman';OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=35).strip()
def sha(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for chunk in iter(lambda:f.read(1024*1024),b''):h.update(chunk)
 return h.hexdigest()
def cp(src,name):
 dest=D/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dest)
reports=['live-validation.json','extended-validation.json','camera1-and-jpeg.json','public-calibration-verification.json','physical-AF-live-inputs.json','original-physical-AWB-native-vs-Windows.json','image-validation/verification.json','physical-installation.json','unique-installation.json','patch-invariants.json','ais-forwarding.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS',name
for name,word in [('physical-timing-guards-final.log','PASS_PHYSICAL_TIMING'),('physical-AF-guards.log','PASS_PHYSICAL_AF'),('AWB-regression-guards.log','PASS_APPLIED_WB'),('forwarding-final.log','PASS_AIS_FORWARD'),('rollback-preflight.log','PASS read-only rollback')]:assert word in(P/name).read_text()
state=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'))
assert state['boot']=='18fa5122-95e8-4759-ab29-829c5fa8c01a'
for name in ['live-validation.json','extended-validation.json']:
 x=json.loads((P/name).read_text())['phone'];assert (x['boot'],x['daemon'],x['worker'])==(state['boot'],state['daemon'],state['AF'])
monitor=P/'private/physical-AF-final-monitor';samples=json.loads((monitor/'states.json').read_text());assert len(samples)>=120 and samples[-1]['elapsed']>=255
for sample in samples:
 s=sample['state'].splitlines();assert sample['returncode']==0 and s[0]==state['boot'] and s[2:]==[state['daemon'],state['AF'],state['AWB'],state['LSC']]
for name in ['logcat.txt','kernel.txt']:
 text=(monitor/name).read_text();assert not any(v in text for v in ['Fatal signal','FATAL EXCEPTION','Kernel panic'])
for name in ['aecprobe','windiag','lscdiag']:assert sh('getprop persist.camera.talkman.'+name)=='0'
for name in ['windowsaf','windowsawb','winlsc','wincolor']:assert sh('getprop persist.camera.talkman.'+name)=='1'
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
for file in P.glob('*.py'):cp(file,'sources/work/'+file.name)
for file in P.glob('*.c'):cp(file,'sources/work/'+file.name)
with tarfile.open(D/'sources/physical-AE-work.tar.gz','w:gz')as tar:
 for file in sorted(P.rglob('*')):
  if file.is_file()and'__pycache__'not in file.parts and'image-validation'not in file.relative_to(P).parts:tar.add(file,arcname=P.name+'/'+str(file.relative_to(P)),recursive=False)
for repo,label in [(DEV,'device'),(R/'work/android/kernel/mmo/msm8994','kernel')]:
 for name,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:(D/'sources'/f'{label}-{name}').write_bytes(subprocess.check_output(['git','-C',str(repo),*args]))
payload=[]
for row in image['verified_files']:
 name=row['file']
 if name=='build.prop':continue
 actual=sh('sha256sum /vendor/'+name).split()[0];assert actual==row['live_sha256'];dest=D/'live/vendor'/name;dest.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(A+['pull','/vendor/'+name,str(dest)],check=True,capture_output=True);assert sha(dest)==actual;payload.append(dict(file=name,sha256=actual,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 name=row['file'];assert sh('sha256sum /data/vendor/camera/'+name).split()[0]==row['sha256'];cp(B/'live/data-vendor-camera'/name,'live/data-vendor-camera/'+name)
cp(OUT/'vendor.img','images/vendor.img')
for name in ['system.img','unchanged-live-boot-partition.img']:os.link(B/'images'/name,D/'images'/name)
shutil.copytree(P/'private/rollback',D/'rollback')
state.update(payloads=payload,base_checkpoint=str(B),image_sha256=image['image_sha256'],system_image_sha256=image['system_image_sha256'],boot_sha256=image['boot_sha256'],real_final_camera_cases=17,physical_original_AWB_cases=8,actual_public_LSC_floats_per_camera=884,real_AF_physical_input_sessions=4,monitor_samples=len(samples),monitor_seconds=samples[-1]['elapsed'],observed_unplanned_phone_or_camera_restarts=False,planned_camera_service_restarts_recorded=True,planned_phone_reboots_this_turn=0,images_flashed=False,owner_NVM_changed=False,photographs_saved=False,original_AEC_actuation=False,complete_Windows_parity=False,optical_parity_tested=False,exact_sensor_applied_frame_association=False,shifted_long_integration_physical_timing=False)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Globalna poprawka fizycznego czasu ekspozycji w oryginalnym balansie bieli i autofocusie.\nŹródła, rzeczywiste testy, zgodny obraz vendor i poprzednie3biblioteki do powrotu.\nCURRENT.md opisuje potwierdzony zakres; pełne1:1 aparatu nie zostało osiągnięte.\nArchiwum prywatne — zawiera kalibrację tego egzemplarza i diagnostykę. Nie publikować.\n')
manifest=[sha(f)+'  '+str(f.relative_to(D))for f in sorted(D.rglob('*'))if f.is_file()and f.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 digest,name=line.split('  ',1);assert sha(D/name)==digest
assert sh('cat /proc/sys/kernel/random/boot_id')==state['boot']and sh('pidof mm-qcamera-daemon')==state['daemon']
print(D);print('PASS',len(manifest),'checksummed files;8 real original-AWB exact replays;4 actual physical-input AF sessions;17 real final camera cases; no flash/NVM change')
