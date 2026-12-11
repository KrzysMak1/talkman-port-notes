import pathlib,json,subprocess,hashlib,shutil,tarfile,os
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];D=R/'outputs/camera-wb-presets-20261107';BASE=R/'outputs/camera-awb-solver-20261107';OUT=R/'work/android/out/target/product/talkman';DEV=R/'work/android/device/msft/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=30).strip()
def digest(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(p,n):
 dest=D/n;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
reports=['original-WB-native-vs-Windows.json','public-preset-delivery.json','live-validation.json','extended-validation.json','camera1-and-jpeg.json','installation.json','image-validation/verification.json']
for r in reports:assert json.loads((P/r).read_text())['status']=='PASS',r
for label,camera in [('confirmed-presets-rear',0),('confirmed-presets-front',1),('lock-rear',0),('lock-front',1)]:assert json.loads((P/f'private/{label}/camera{camera}-state.json').read_text())['status']=='PASS'
assert 'PASS_ASYNC_AWB'in(P/'fixture-tests-final.log').read_text()and'PASS_NATIVE_AWB_HOOK'in(P/'fixture-tests-final.log').read_text()and'PASS_AWB_BRIDGE'in(P/'bridge-guard-final.log').read_text()
phone=json.loads((P/'live-validation.json').read_text())['phone'];assert phone==json.loads((P/'extended-validation.json').read_text())['phone']
workers=sh('pidof talkman-stock-awbd');assert len(workers.split())==2
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']and sh('pidof talkman-stock-afd')==phone['worker']
assert sh('getprop persist.camera.talkman.windowsawb')=='1'and sh('getprop persist.camera.talkman.windiag')=='0'
assert '(ro,'in sh('mount | toybox grep " /vendor "')and not sh('pidof gdbserver || true')and'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
assert 'camera_exec'in sh('ls -Z /vendor/bin/talkman-stock-awbd')
samples=json.loads((P/'private/final-monitor/states.json').read_text());assert len(samples)>100 and all(x['returncode']==0 and x['state'].splitlines()[0]==phone['boot']and x['state'].splitlines()[2:]==[phone['daemon'],phone['worker'],workers]for x in samples)
for file in ['logcat.txt','kernel.txt']:
 text=(P/'private/final-monitor'/file).read_text();assert not any(s in text for s in ['Fatal signal','FATAL EXCEPTION','Kernel panic'])
image=json.loads((P/'image-validation/verification.json').read_text());assert digest(OUT/'vendor.img')==image['image_sha256']and digest(OUT/'system.img')==image['system_image_sha256']
assert not D.exists();D.mkdir(mode=0o700)
for r in reports:cp(P/r,'evidence/'+r)
for r in ['CURRENT.md','CONTINUATION.md']:cp(P/r,r)
for file in P.glob('*.log'):cp(file,'evidence/'+file.name)
for file in(P/'private').rglob('*'):
 if file.is_file()and file.suffix in ['.log','.json','.txt']:cp(file,'evidence/private/'+str(file.relative_to(P/'private')))
for directory in ['camera/windows_awb','camera/windows_af','camera/windows_color','camera/windows_lsc','camera/sensors','camera/compat','camera/QCamera2']:
 for file in(DEV/directory).rglob('*'):
  if file.is_file()and'__pycache__'not in file.parts:cp(file,'sources/device/'+str(file.relative_to(DEV)))
for name in ['AGENTS.md','device.mk','vendor.prop','sepolicy/file_contexts','extract-files.sh','changes.md']:cp(DEV/name,'sources/device/'+name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['build.py','AndroidManifest.xml','out/LumiaLensCheck.apk']:cp(probe/name,'sources/diagnostic/'+name)
for repo,label in [(DEV,'device'),(R/'work/android/kernel/mmo/msm8994','kernel')]:
 for name,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:(D/'sources'/f'{label}-{name}').write_bytes(subprocess.check_output(['git','-C',str(repo),*args]))
with tarfile.open(D/'sources/working-evidence.tar.gz','w:gz')as tar:
 def keep(info):return None if'__pycache__'in pathlib.Path(info.name).parts or'image-validation'in pathlib.Path(info.name).parts else info
 for p in [P,R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107']:tar.add(p,arcname=p.name,filter=keep)
cp(R/'$PROJECT/archiwum/aparat/camera-aec-solver-20261107/original-AEC-native-vs-Windows.json','evidence/original-AEC-native-vs-Windows.json')
payload=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 target='/vendor/'+row['file'];sha=sh('sha256sum '+target).split()[0];assert sha==row['live_sha256']
 dest=D/'live/vendor'/row['file'];dest.parent.mkdir(parents=True,exist_ok=True);subprocess.run(A+['pull',target,str(dest)],check=True,capture_output=True);assert digest(dest)==sha;payload.append(dict(file=row['file'],sha256=sha,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 target='/data/vendor/camera/'+row['file'];sha=sh('sha256sum '+target).split()[0];assert sha==row['sha256'];cp(BASE/'live/data-vendor-camera'/row['file'],'live/data-vendor-camera/'+row['file'])
cp(OUT/'vendor.img','images/vendor.img')
for name in ['system.img','unchanged-live-boot-partition.img']:
 dest=D/'images'/name;os.link(BASE/'images'/name,dest)
boot=sh('sha256sum /dev/block/mmcblk0p37').split()[0];assert boot==digest(D/'images/unchanged-live-boot-partition.img')=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
shutil.copytree(P/'private/rollback',D/'rollback')
state=dict(**phone,AWB_workers=workers,AWB_protocol=2,AF_protocol=4,payloads=payload,boot_sha256=boot,base_checkpoint=str(BASE),original_AWB_cases=528,original_AWB_reply_bytes=69696,original_AEC_test_cases=8,AEC_production=False,diagnostic_version=19,real_integration_cases=19,final_monitor_samples=len(samples),final_monitor_seconds=samples[-1]['elapsed'],unplanned_phone_reboots_observed=False,unplanned_camera_daemon_restarts_observed=False,planned_camera_service_restarts=True,images_flashed=False,owner_NVM_changed=False,photographs_saved=False,complete_Windows_parity=False,optical_parity_tested=False)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Sprawdzona globalna obsługa oryginalnego balansu bieli AUTO i czterech nastaw obu aparatów.\nCURRENT.md opisuje wykonane zmiany i ograniczenia; CONTINUATION.md umożliwia wznowienie.\nNie osiągnięto jeszcze pełnego 1:1 całego aparatu. Prywatne archiwum — nie publikować.\n')
manifest=[digest(f)+'  '+str(f.relative_to(D))for f in sorted(D.rglob('*'))if f.is_file()and f.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']
print(D);print('PASS',len(manifest),'checksummed files; global Windows preset AWB,19 real cases,528 exact AWB replies; no flash/NVM changes; previous pair recoverable')
