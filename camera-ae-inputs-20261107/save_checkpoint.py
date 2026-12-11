"""Private checked deployment/source/evidence checkpoint; never overwrites one."""
import hashlib,json,pathlib,shutil,subprocess,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
D=R/'outputs/camera-ae-inputs-20261107';OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=40).stdout.strip()
def digest(path):
 h=hashlib.sha256()
 with path.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(source,name):
 dest=D/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(source,dest)
reports=['live-validation.json','live-smoke.json','extended-validation.json','transport-validation.json','original-PE-with-AE-vs-native-v3.json','ae-pack-vs-original-Windows.json','native-consumer-validation.json','sensor-snapshot-validation.json','gain-pair-installation.json','image-validation/verification.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS',name
assert 'Saved bounded host-side logs'in(P/'final-monitor.log').read_text(),'monitor still running'
live=json.loads((P/'live-validation.json').read_text());extended=json.loads((P/'extended-validation.json').read_text())
assert live['phone']==extended['phone'];phone=live['phone']
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']
assert sh('pidof mm-qcamera-daemon')==phone['daemon']and sh('pidof talkman-stock-afd')==phone['worker']
assert sh('getprop init.svc.talkman-stock-af')=='running'
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
assert not sh('pidof gdbserver || true')
assert '(ro,'in sh('mount | grep " /vendor "')
assert any(int(a[1])==7 for case in live['cases']for a in case['AEC_samples']),'no real analog gain forwarding observed'
image=json.loads((P/'image-validation/verification.json').read_text())
assert digest(OUT/'vendor.img')==image['image_sha256']and digest(OUT/'system.img')==image['system_image_sha256']
pair=json.loads((P/'gain-pair-installation.json').read_text());assert pair['after']==phone
for row in pair['payloads']:assert sh('sha256sum /vendor/lib/'+row['file']).split()[0]==row['sha256']
samples=json.loads((P/'private/final-monitor/states.json').read_text())
assert len(samples)>90 and all(s['returncode']==0 and s['state'].splitlines()[0]==phone['boot']and s['state'].splitlines()[2:]==[phone['daemon'],phone['worker']]for s in samples)
assert not D.exists(),'completed checkpoint must not be overwritten'
D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports:cp(P/name,'evidence/'+name)
for file in P.glob('*.log'):cp(file,'evidence/'+file.name)
for name in ['installation.json','updates.json','image-validation/fsck.txt']:cp(P/name,'evidence/'+name)
for file in(P/'private').rglob('*.log'):cp(file,'evidence/live/'+str(file.relative_to(P/'private')))
for directory in ['continuous-monitor','final-monitor']:
 for file in(P/'private'/directory).rglob('*'):
  if file.is_file():cp(file,'evidence/'+directory+'/'+str(file.relative_to(P/'private'/directory)))
device=R/'work/android/device/msft/talkman'
for directory in ['camera/windows_af','camera/windows_lsc','camera/windows_color','camera/compat','camera/sensors/imx230_long_exposure']:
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
with tarfile.open(D/'sources/ae-inputs-work.tar.gz','w:gz')as tar:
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
for name in ['af-before.so','sensor-before.so']:cp(P/'private'/name,'rollback/private/'+name)
for name in ['rollback_pair.py','gain-pair-installation.json']:cp(P/name,'rollback/'+name)
state=dict(**phone,payloads=payloads,boot_sha256=digest(boot_image),protocol=3,diagnostic_version=13,real_camera_cases=len(live['cases'])+len(extended['cases']),final_monitor_samples=len(samples),final_monitor_elapsed_seconds=round(samples[-1]['elapsed']-samples[0]['elapsed'],2),unplanned_reboot_observed_this_work=False,prior_unplanned_reboot_root_cause_proven=False,images_flashed=False,new_photos_saved=False,complete_Windows_parity=False,optical_parity_tested=False,base_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-af-brightness-20261107'))
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('''Lumia950: dodatkowe wejścia ekspozycji do oryginalnego AF oraz usunięcie starego wyniku kolejnego ostrzenia.
Szczegóły i ograniczenia: CURRENT.md; źródła: sources/; techniczna kontynuacja: CONTINUATION.md.
Dowody prób: evidence/; rzeczywisty stan telefonu: phone-state.json; obrazy: images/.
rollback/ zawiera sprawdzone poprzednie biblioteki i samodzielne narzędzie powrotu (nie uruchamiano).
Nie osiągnięto pełnego1:1 z Windowsem. Nie wykonywano kontrolowanego porównania jakości zdjęć.
Kalibracja NVM i boot zachowane. Nie zmieniano danych użytkownika. Prywatne archiwum — nie publikować.
''')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file()and file.name!='SHA256SUMS':manifest.append(digest(file)+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha,name
assert sh('cat /proc/sys/kernel/random/boot_id')==phone['boot']and sh('pidof mm-qcamera-daemon')==phone['daemon']
print(D);print('PASS',len(manifest),'checksummed files; seven real camera cases; unchanged live boot/calibration; verified ROM images saved.')
