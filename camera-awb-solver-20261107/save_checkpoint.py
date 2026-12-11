"""Private immutable deployment/source/evidence checkpoint, verified first."""
import hashlib,json,pathlib,shutil,subprocess,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];D=R/'outputs/camera-awb-solver-20261107';A=['adb','-s','<SERIAL>'];OUT=R/'work/android/out/target/product/talkman';device=R/'work/android/device/msft/talkman'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=35).strip()
def digest(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(source,name):
 dest=D/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(source,dest)
reports=['original-AWB-native-vs-Windows.json','patch-invariants.json','shadow-installation.json','persistent-boot.json','Camera1-WB-controls.json','live-validation.json','extended-validation.json','image-validation/verification.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS',name
for name in ['async-guard-test.log','final-native-guards.log','invalid-requests-and-resets.log']:assert 'PASS'in(P/name).read_text(),name
assert 'Saved bounded host-side logs'in(P/'final-confirmed-monitor.log').read_text()
phone=json.loads((P/'live-validation.json').read_text())['phone'];assert phone==json.loads((P/'extended-validation.json').read_text())['phone']
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']and sh('pidof talkman-stock-afd')==phone['worker']
workers=sh('pidof talkman-stock-awbd');assert len(workers.split())==2
for name in ['rear','front']:assert sh('getprop init.svc.talkman-stock-awb-'+name)=='running'
assert sh('getprop persist.camera.talkman.windowsawb')=='1'and sh('getprop persist.camera.talkman.windiag')=='0'
assert '(ro,'in sh('mount | toybox grep " /vendor "')and not sh('pidof gdbserver || true')
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
for camera in [0,1]:
 state=json.loads((P/f'private/final/camera{camera}-state.json').read_text());assert state['status']=='PASS'and state['after']['boot']==phone['boot']and state['after']['daemon']==phone['daemon']
samples=json.loads((P/'private/final-confirmed-monitor/states.json').read_text())
assert len(samples)>90 and all(s['returncode']==0 and s['state'].splitlines()[0]==phone['boot']and s['state'].splitlines()[2:]==[phone['daemon'],phone['worker'],workers]for s in samples)
image=json.loads((P/'image-validation/verification.json').read_text());assert digest(OUT/'vendor.img')==image['image_sha256']and digest(OUT/'system.img')==image['system_image_sha256']
assert not D.exists(),'Never overwrite a completed checkpoint'
D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports+['helper-installations.json']:cp(P/name,'evidence/'+name)
for file in P.glob('*.log'):cp(file,'evidence/'+file.name)
for file in(P/'private').rglob('*'):
 if file.is_file()and(file.suffix in['.log','.txt','.json']):cp(file,'evidence/private/'+str(file.relative_to(P/'private')))
for directory in ['camera/windows_awb','camera/windows_af','camera/windows_color','camera/windows_lsc','camera/compat','camera/sensors','camera/QCamera2']:
 for file in(device/directory).rglob('*'):
  if file.is_file()and'__pycache__'not in file.parts:cp(file,'sources/device/'+str(file.relative_to(device)))
for name in ['device.mk','vendor.prop','sepolicy/file_contexts','extract-files.sh','AGENTS.md','changes.md']:cp(device/name,'sources/device/'+name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['build.py','AndroidManifest.xml','out/LumiaLensCheck.apk']:cp(probe/name,'sources/diagnostic/'+name)
for label,path in [('device',device),('kernel',R/'work/android/kernel/mmo/msm8994')]:
 for key,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:
  data=subprocess.check_output(['git','-C',str(path),*args]);dest=D/'sources'/f'{label}-{key}';dest.parent.mkdir(exist_ok=True);dest.write_bytes(data)
with tarfile.open(D/'sources/original-awb-work.tar.gz','w:gz')as tar:
 def clean(info):
  path=pathlib.Path(info.name)
  if'__pycache__'in path.parts or'image-validation'in path.parts:return None
  return info
 tar.add(P,arcname=P.name,filter=clean)
payloads=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 actual=sh('sha256sum /vendor/'+row['file']).split()[0];assert actual==row['live_sha256']
 dest=D/'live/vendor'/row['file'];dest.parent.mkdir(parents=True,exist_ok=True);subprocess.run(A+['pull','/vendor/'+row['file'],str(dest)],capture_output=True,check=True);assert digest(dest)==actual
 payloads.append(dict(file=row['file'],sha256=actual,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 dest=D/'live/data-vendor-camera'/row['file'];dest.parent.mkdir(parents=True,exist_ok=True);subprocess.run(A+['pull','/data/vendor/camera/'+row['file'],str(dest)],capture_output=True,check=True);assert digest(dest)==row['sha256']
for name in ['vendor.img','system.img']:cp(OUT/name,'images/'+name)
boot=D/'images/unchanged-live-boot-partition.img'
with boot.open('wb')as f:subprocess.run(A+['exec-out','cat','/dev/block/mmcblk0p37'],stdout=f,stderr=subprocess.PIPE,check=True,timeout=50)
assert digest(boot)=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
initial=json.loads((P/'shadow-installation.json').read_text());rollback=[]
for row in initial['files']:
 target=row['target'];installed=sh('sha256sum '+target).split()[0]
 if row['previous']:cp(P/'private/rollback'/pathlib.Path(target).name,'rollback/vendor/'+target.removeprefix('/vendor/'))
 rollback.append(dict(target=target,installed_sha256=installed,previous_sha256=row['previous']))
cp(P/'rollback_all.py','rollback/rollback_all.py');(D/'rollback/manifest.json').write_text(json.dumps(dict(files=rollback),indent=2)+'\n')
state=dict(**phone,AWB_workers=workers,payloads=payloads,boot_sha256=digest(boot),mode=1,AWB_protocol=1,AF_protocol=4,diagnostic_version=15,real_final_cases=13,original_AWB_cases=80,original_reply_bytes=10560,final_monitor_samples=len(samples),final_monitor_seconds=round(samples[-1]['elapsed']-samples[0]['elapsed'],2),planned_normal_reboots=1,unplanned_phone_reboots_observed_this_work=0,pre_deployment_diagnostic_camera_daemon_abort=True,diagnostic_abort_root_cause_proven=False,final_monitor_restarts_observed=False,images_flashed=False,owner_NVM_changed=False,photographs_saved=False,complete_Windows_parity=False,optical_parity_tested=False,base_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-scene-lux-20261107'))
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Lumia950: oryginalny algorytm AUTO balansu bieli obu aparatów, globalnie.\nCURRENT.md opisuje wynik i rzeczywiste ograniczenia. CONTINUATION.md zawiera szczegóły kontynuacji.\nŹródła: sources/. Próby: evidence/. Rzeczywisty stan: phone-state.json. Obrazy: images/.\nrollback/ zawiera poprzednie pliki i narzędzie powrotu z kontrolą zgodności; nie uruchamiano go.\nPełne 1:1 całego aparatu z Windowsem nie zostało osiągnięte. Prywatne archiwum — nie publikować.\n')
manifest=[digest(f)+'  '+str(f.relative_to(D))for f in sorted(D.rglob('*'))if f.is_file()and f.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha,name
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']
print(D);print('PASS',len(manifest),'checksummed files; global original AUTO AWB; preserved calibration/AF/boot; verified images and complete AWB rollback')
