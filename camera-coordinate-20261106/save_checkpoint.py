"""Verified private checkpoint of camera query/mapping deployment and reboot."""
import hashlib,json,pathlib,shutil,subprocess,tarfile,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
D=R/'outputs/camera-coordinate-20261106';OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=40).stdout.strip()
def digest(file):
 h=hashlib.sha256()
 with file.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(file,relative):
 target=D/relative;target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(file,target)
reports=['getparm-alias-live-trial.json','coordinate-HAL-installation.json','mapped-region-crosscheck.json','mapped-region-crosscheck-postboot.json','postboot-regression-validation.json','postboot-regions-validation.json','wide-preview-validation.json','patch-guard-validation.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS'
reboot=json.loads((P/'planned-reboot-result.json').read_text());assert reboot['init_AF_autostart_passed']
boot=sh('cat /proc/sys/kernel/random/boot_id');assert boot==reboot['boot_id']
assert sh('pidof mm-qcamera-daemon')=='612' and sh('getprop init.svc.talkman-stock-af')=='running'
image=json.loads((P/'image-validation/verification.json').read_text());assert image['status']=='PASS'
assert digest(OUT/'vendor.img')==image['image_sha256'] and digest(OUT/'system.img')==image['system_image_sha256']
payloads=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 actual=sh('sha256sum /vendor/'+row['file']).split()[0];matches=actual==row['sha256']
 if not matches:assert row['file']=='lib/libactuator_talkman_bu24210_camera.so' and actual=='32d8b17b5a6f1ed60361a65b9387c6224d58d571ce67b6a78df57b55be7a17fe'
 payloads.append(dict(file=row['file'],sha256=actual,build_sha256=row['sha256'],build_file_identical=matches))
D.mkdir(mode=0o700,exist_ok='--resume' in sys.argv)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports+['getparm-dispatch-patch.json','planned-reboot-before.json','planned-reboot-result.json','query-route-capture.json','interface-query-trace.json','regression-validation.json','original-roi-mapped-live-validation.json']:cp(P/name,'evidence/'+name)
for name in ['native-get-alias-test.log','native-mapper-test.log','build-getparm-alias.log','build-coordinate-mapper.log','build-coordinate-test.log','build-coordinate-probe.log','build-vendor-getparm.log','postboot-regression.log','postboot-regions.log','interface-transport-change.patch']:cp(P/name,'evidence/'+name)
for name in ['verification.json','fsck.txt','system-fsck.txt','system-build.prop']:cp(P/'image-validation'/name,'evidence/images/'+name)
for file in (P/'private').rglob('*.log'):cp(file,'evidence/live/'+str(file.relative_to(P/'private')))
cp(R/'work/camera-autofocus-20261106/actuator-provider-equivalence.json','evidence/actuator-provider-equivalence.json')
device=R/'work/android/device/msft/talkman'
for directory in ['camera/windows_af','camera/windows_lsc','camera/windows_color','camera/compat']:
 for file in (device/directory).rglob('*'):
  if file.is_file() and '__pycache__' not in file.parts:cp(file,'sources/device/'+directory+'/'+str(file.relative_to(device/directory)))
for name in ['camera/QCamera2/HAL3/QCamera3CropRegionMapper.cpp','camera/QCamera2/HAL3/QCamera3CropRegionMapper.h','camera/QCamera2/HAL3/QCamera3HWI.cpp','camera/QCamera2/stack/common/cam_intf.h','camera/QCamera2/stack/mm-camera-interface/src/mm_camera.c','extract-files.sh','device.mk','system.prop','vendor.prop','sepolicy/file_contexts','changes.md']:cp(device/name,'sources/device/'+name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['build.py','AndroidManifest.xml','out/LumiaLensCheck.apk']:cp(probe/name,'sources/diagnostic/'+name)
repos={}
for label,path in [('device',device),('kernel',R/'work/android/kernel/mmo/msm8994'),('vendor',R/'work/android/vendor/msft/talkman')]:
 revision=subprocess.run(['git','-C',str(path),'rev-parse','HEAD'],capture_output=True,text=True)
 if revision.returncode:
  assert label=='vendor'
  repos[label]='generated vendor tree; exact payloads and extraction/patch sources preserved'
 else:repos[label]=revision.stdout.strip()
 if label in ['device','kernel']:
  data=subprocess.run(['git','-C',str(path),'diff','--binary'],check=True,capture_output=True).stdout
  (D/'sources'/f'{label}-working-tree.patch').write_bytes(data)
(D/'sources/revisions.json').write_text(json.dumps(repos,indent=2)+'\n')
with tarfile.open(D/'sources/coordinate-work.tar.gz','w:gz') as archive:
 def clean(info):
  path=pathlib.Path(info.name)
  return None if '__pycache__' in path.parts or path.suffix=='.img' else info
 archive.add(P,arcname='camera-coordinate-20261106',filter=clean)
for row in payloads:
 target=D/'live/vendor'/row['file']
 if row['build_file_identical']:cp(OUT/'vendor'/row['file'],'live/vendor/'+row['file'])
 else:
  target.parent.mkdir(parents=True,exist_ok=True)
  subprocess.run(A+['pull','/vendor/'+row['file'],str(target)],check=True,capture_output=True)
  cp(OUT/'vendor'/row['file'],'images/actuator-build-version.so')
 assert digest(target)==row['sha256']
for name in ['windows-owner-parsed-nvm.bin','windows-owner-front-parsed-nvm.bin']:
 target=D/'live/data-vendor-camera'/name;target.parent.mkdir(parents=True,exist_ok=True)
 path='/data/vendor/camera/'+name;expected=sh('sha256sum '+path).split()[0]
 subprocess.run(A+['pull',path,str(target)],check=True,capture_output=True);assert digest(target)==expected
for name in ['vendor.img','system.img']:cp(OUT/name,'images/'+name)
boot_image=D/'images/unchanged-live-boot-partition.img'
with boot_image.open('wb') as f:subprocess.run(A+['exec-out','cat','/dev/block/mmcblk0p37'],stdout=f,stderr=subprocess.PIPE,check=True,timeout=50)
assert digest(boot_image)==reboot['boot_sha256']
for name in ['oem-before.so','interface-before.so','HAL-before.so']:cp(P/'private'/name,'rollback/'+name)
cp(P/'rollback_coordinates.py','rollback/rollback_coordinates.py')
state=dict(boot_id=boot,boot_sha256=reboot['boot_sha256'],daemon_pid=sh('pidof mm-qcamera-daemon'),worker_pid=sh('pidof talkman-stock-afd'),worker_service=sh('getprop init.svc.talkman-stock-af'),AF_property=sh('getprop persist.camera.talkman.windowsaf'),payloads=payloads,diagnostic_version=12,planned_reboot_verified=True,init_autostart_verified=True,images_flashed=False,new_photographs_saved=False,complete_Windows_parity=False,base_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-roi-20261106'))
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('''Lumia 950: rzeczywisty odczyt parametrów i współrzędne Camera2.
Szczegóły wykonanych poprawek i ich ograniczeń: CURRENT.md.
Stan telefonu i sumy plików: phone-state.json; dowody prób: evidence/.
Kontrolowany restart oraz12 późniejszych prób przeszły bez awarii.

images/ zawiera nowy zweryfikowany vendor.img, zachowany zweryfikowany
system.img i dokładny odczyt niezmienionej partycji rozruchowej telefonu.
Nie flashowano żadnego z obrazów. live/ zawiera dokładne biblioteki oraz
kalibrację tego egzemplarza. Wersje actuator mają identyczny profil danych,
mimo różnego układu CRT; działającą wersję telefonu zachowano.

rollback/ przywraca poprzednie trzy biblioteki jako spójny zestaw, bez zmiany
oryginalnego autofocusu, kalibracji, kernela, rozruchu ani danych użytkownika.
Narzędzia powrotu nie uruchamiano. Archiwum prywatne; nie publikować automatycznie.
Pełnej zgodności obrazu i zachowania1:1 z Windowsem jeszcze nie osiągnięto.
''')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file() and file.name!='SHA256SUMS':manifest.append(digest(file)+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha,name
assert sh('cat /proc/sys/kernel/random/boot_id')==boot and sh('pidof mm-qcamera-daemon')=='612'
print(D);print('PASS:',len(manifest),'files verified; exact live boot, owner calibration and both ROM images saved.')
