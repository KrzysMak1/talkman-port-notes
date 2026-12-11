"""Private, checksummed deploy/source/evidence/rollback checkpoint."""
import hashlib,json,pathlib,shutil,subprocess,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
D=R/'$PROJECT/archiwum/aparat/wyniki/camera-af-brightness-20261107';OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=40).stdout.strip()
def digest(path):
 h=hashlib.sha256()
 with path.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(source,name):
 dest=D/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(source,dest)
reports=['live-validation.json','extended-validation.json','transport-validation.json','original-PE-vs-native-v3.json','native-consumer-validation.json','image-validation/verification.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS',name
assert 'PASS_MEASURE_CONCURRENCY'in(P/'concurrency-validation.log').read_text()
assert 'PASS_MEASURE_CACHE checks=1064'in(P/'cache-validation.log').read_text()
assert 'Saved bounded host-side logs'in(P/'monitor.log').read_text(),'monitor still running'
live=json.loads((P/'live-validation.json').read_text());extended=json.loads((P/'extended-validation.json').read_text())
assert live['phone']==extended['phone'];phone=live['phone']
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']
assert sh('pidof mm-qcamera-daemon')==phone['daemon']and sh('pidof talkman-stock-afd')==phone['worker']
assert sh('getprop init.svc.talkman-stock-af')=='running'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
assert not sh('pidof gdbserver || true')
assert '(ro,'in sh('mount | grep " /vendor "')
image=json.loads((P/'image-validation/verification.json').read_text())
assert digest(OUT/'vendor.img')==image['image_sha256']and digest(OUT/'system.img')==image['system_image_sha256']
history=json.loads((P/'helper-installs.json').read_text());final=history[-1];assert final['sha256']=='4003ece4dda192f340bda7aa035f408248155170a6b49a7940503cd838538bf9'
samples=json.loads((P/'private/continuous-monitor/states.json').read_text())
stable=[s for s in samples if s['returncode']==0 and s['state'].splitlines()[2:3]==[phone['daemon']]]
assert len(stable)>20 and all(s['state'].splitlines()[0]==phone['boot']for s in stable)
assert not D.exists(),'completed checkpoint must not be overwritten'
D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports:cp(P/name,'evidence/'+name)
for file in P.glob('*.log'):cp(file,'evidence/'+file.name)
for name in ['helper-installs.json','pair-installation.json','native-observer-validation.json','image-validation/fsck.txt']:cp(P/name,'evidence/'+name)
for file in(P/'private').rglob('*.log'):cp(file,'evidence/live/'+str(file.relative_to(P/'private')))
for directory in ['unplanned-reboot','continuous-monitor']:
 for file in(P/'private'/directory).rglob('*'):
  if file.is_file():cp(file,'evidence/'+directory+'/'+str(file.relative_to(P/'private'/directory)))
device=R/'work/android/device/msft/talkman'
for directory in ['camera/windows_af','camera/windows_lsc','camera/windows_color','camera/compat']:
 for file in(device/directory).rglob('*'):
  if file.is_file()and'__pycache__'not in file.parts:cp(file,'sources/device/'+str(file.relative_to(device)))
for name in ['camera/QCamera2/HAL3/QCamera3CropRegionMapper.cpp','camera/QCamera2/HAL3/QCamera3CropRegionMapper.h','camera/QCamera2/HAL3/QCamera3HWI.cpp','camera/QCamera2/stack/common/cam_intf.h','camera/QCamera2/stack/mm-camera-interface/src/mm_camera.c','extract-files.sh','device.mk','system.prop','vendor.prop','sepolicy/file_contexts','changes.md']:cp(device/name,'sources/device/'+name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['build.py','AndroidManifest.xml','out/LumiaLensCheck.apk']:cp(probe/name,'sources/diagnostic/'+name)
for label,path in [('device',device),('kernel',R/'work/android/kernel/mmo/msm8994')]:
 revision=subprocess.run(['git','-C',str(path),'rev-parse','HEAD'],check=True,capture_output=True,text=True).stdout.strip()
 status=subprocess.run(['git','-C',str(path),'status','--short'],check=True,capture_output=True).stdout
 diff=subprocess.run(['git','-C',str(path),'diff','--binary'],check=True,capture_output=True).stdout
 (D/'sources'/f'{label}-revision.txt').write_text(revision+'\n');(D/'sources'/f'{label}-status.txt').write_bytes(status);(D/'sources'/f'{label}-working-tree.patch').write_bytes(diff)
with tarfile.open(D/'sources/brightness-work.tar.gz','w:gz')as tar:
 def clean(info):
  path=pathlib.Path(info.name)
  if'__pycache__'in path.parts or path.suffix=='.img'or'image-validation'in path.parts:return None
  return info
 tar.add(P,arcname=P.name,filter=clean)
payloads=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 name=row['file'];actual=sh('sha256sum /vendor/'+name).split()[0];assert actual==row['live_sha256']
 dest=D/'live/vendor'/name;dest.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(A+['pull','/vendor/'+name,str(dest)],capture_output=True,check=True);assert digest(dest)==actual
 payloads.append(dict(file=name,sha256=actual,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 name=row['file'];dest=D/'live/data-vendor-camera'/name;dest.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(A+['pull','/data/vendor/camera/'+name,str(dest)],capture_output=True,check=True);assert digest(dest)==row['sha256']
for name in ['vendor.img','system.img']:cp(OUT/name,'images/'+name)
boot_image=D/'images/unchanged-live-boot-partition.img'
with boot_image.open('wb')as f:subprocess.run(A+['exec-out','cat','/dev/block/mmcblk0p37'],stdout=f,stderr=subprocess.PIPE,check=True,timeout=50)
assert digest(boot_image)=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
for name in ['af-before.so','worker-before']:cp(P/'private'/name,'rollback/private/'+name)
for name in ['rollback_pair.py','pair-installation.json','helper-installs.json']:cp(P/name,'rollback/'+name)
state=dict(**phone,helper_sha256=final['sha256'],worker_sha256='d027347a70bd650c4381aac31a6980fcfefc7c04fff9349e30318b09842c3d71',protocol=3,boot_sha256=digest(boot_image),payloads=payloads,diagnostic_version=13,real_camera_cases=len(live['cases'])+len(extended['cases']),final_helper_monitor_samples=len(stable),final_helper_monitor_elapsed_seconds=round(stable[-1]['elapsed']-stable[0]['elapsed'],2),unplanned_reboot_observed_before_lock_refactor=True,unplanned_reboot_user_confirmed=True,reboot_root_cause_proven=False,post_refactor_cases_without_reboot=True,images_flashed=False,new_photos_saved=False,complete_Windows_parity=False,base_checkpoint=str(R/'outputs/camera-coordinate-20261106'))
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('''Lumia 950: oryginalny autofocus z rzeczywistą analizą jasności klatki.
Szczegóły i ograniczenia: CURRENT.md. Źródła i techniczna kontynuacja: sources/ i CONTINUATION.md.
Dowody prób: evidence/. Stan telefonu: phone-state.json. Obrazy ROM-u: images/.
Przed końcową poprawką wystąpił samoczynny restart; przyczyna nie została dowiedziona.
Po zmianie siedem rzeczywistych prób przeszło bez restartu. Pełne1:1 nie jest osiągnięte.
rollback/ przywraca poprzednią parę AF v2 razem, bez zmiany kalibracji, kernela i danych.
Narzędzia powrotu nie uruchamiano. Prywatne archiwum — nie publikować automatycznie.
''')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file()and file.name!='SHA256SUMS':manifest.append(digest(file)+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha,name
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']
print(D);print('PASS',len(manifest),'checksummed files; real camera cases7; exact live calibration/boot and ROM images saved.')
