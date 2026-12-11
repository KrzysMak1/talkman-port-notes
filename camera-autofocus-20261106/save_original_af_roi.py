"""Private verified checkpoint of deployed ROI/metadata changes and build images."""
import hashlib,json,pathlib,shutil,subprocess,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
D=R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-roi-20261106';OUT=R/'work/android/out/target/product/talkman'
A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=40).stdout.strip()
def digest(path):
 h=hashlib.sha256()
 with path.open('rb') as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(file,relative):
 target=D/relative;target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(file,target)
reports=['original-af-roi-installation.json','metadata-curve-installation.json','original-af-roi-live-validation.json','original-af-roi-regression.json','af-live-consumer-validation.json','actuator-provider-equivalence.json']
for name in reports:assert json.loads((P/name).read_text())['status']=='PASS'
image=json.loads((P/'image-validation-original-roi/verification.json').read_text());assert image['status']=='PASS'
trial=json.loads((P/'sensor-query-trial.json').read_text());assert trial['rolled_back'] and not trial['installed']
boot=sh('cat /proc/sys/kernel/random/boot_id')
assert boot=='05fb5a0b-52bf-4105-93da-4866e8a0010e'
assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
assert sh('getprop persist.camera.talkman.windowsaf')=='1'
assert sh('pidof talkman-stock-afd')=='22967'
assert sh('pidof mm-qcamera-daemon')=='19131'
payloads=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 actual=sh('sha256sum /vendor/'+row['file']).split()[0]
 matches=actual==row['sha256']
 if not matches:assert row['file']=='lib/libactuator_talkman_bu24210_camera.so' and actual=='32d8b17b5a6f1ed60361a65b9387c6224d58d571ce67b6a78df57b55be7a17fe'
 payloads.append(dict(file=row['file'],sha256=actual,build_sha256=row['sha256'],build_file_identical=matches))
assert digest(OUT/'vendor.img')==image['image_sha256'] and digest(OUT/'system.img')==image['system_image_sha256']
D.mkdir(mode=0o700,exist_ok=False)
for name in reports+['sensor-query-trial.json','original-roi-geometry-probe.json','af-live-build.json']:cp(P/name,'evidence/'+name)
for name in ['verification.json','fsck.txt','system-fsck.txt','system-build.prop']:cp(P/'image-validation-original-roi'/name,'evidence/images/'+name)
for name in ['roi-native-consumer.log','roi-ROM-native-consumer.log','roi-baseline-consumer.log','probe-original-roi.log','metadata-curve-change.patch','build-original-af-roi-helper.log','build-HAL-metadata-curve.log','build-original-af-roi-image.log','build-camera2-roi-probe.log']:cp(P/name,'evidence/'+name)
for pattern in ['live-roi-*.log','live-sensor-query-trial.log']:
 for file in (P/'private').glob(pattern):cp(file,'evidence/live/'+file.name)
cp(P/'CONTINUATION.md','CONTINUATION.md')
cp(P/'LIVE_ROI_CONTINUATION.md','CURRENT.md')
device=R/'work/android/device/msft/talkman'
for dirname in ['windows_af','windows_lsc','windows_color']:
 for file in (device/'camera'/dirname).rglob('*'):
  if file.is_file() and '__pycache__' not in file.parts:cp(file,'sources/device/camera/'+dirname+'/'+str(file.relative_to(device/'camera'/dirname)))
for name in ['camera/QCamera2/HAL3/QCamera3HWI.cpp','camera/QCamera2/HAL3/QCamera3HWI.h','camera/QCamera2/HAL3/QCamera3CropRegionMapper.h','device.mk','system.prop','vendor.prop','sepolicy/file_contexts','changes.md']:cp(device/name,'sources/device/'+name)
for file in (R/'work/camera-resume-20261104/probe').glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['AndroidManifest.xml','build.py','out/LumiaLensCheck.apk']:cp(R/'work/camera-resume-20261104/probe'/name,'sources/diagnostic/'+name)
patch=subprocess.run(['git','-C',str(device),'diff','--binary'],check=True,capture_output=True).stdout
(D/'sources/device-working-tree.patch').write_bytes(patch)
with tarfile.open(D/'sources/autofocus-work.tar.gz','w:gz') as archive:
 def clean(info):
  path=pathlib.Path(info.name)
  return None if '__pycache__' in path.parts or path.suffix=='.img' else info
 archive.add(P,arcname='camera-autofocus-20261106',filter=clean)
for row in payloads:
 if row['build_file_identical']:cp(OUT/'vendor'/row['file'],'live/vendor/'+row['file'])
 else:
  cp(R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-live-20261106/live/vendor'/row['file'],'live/vendor/'+row['file'])
  cp(OUT/'vendor'/row['file'],'images/actuator-build-version.so')
 assert digest(D/'live/vendor'/row['file'])==row['sha256']
for name in ['vendor.img','system.img']:cp(OUT/name,'images/'+name)
for name in ['global-af-before-roi.so','camera-before-roi-query.so']:cp(P/'private'/name,'rollback/'+name)
cp(P/'rollback_original_af_roi.py','rollback/rollback_original_af_roi.py')
state=dict(boot_id=boot,daemon_pid=sh('pidof mm-qcamera-daemon'),original_worker_pid=sh('pidof talkman-stock-afd'),original_AF_property=sh('getprop persist.camera.talkman.windowsaf'),payloads=payloads,diagnostic_version=10,phone_rebooted=False,images_flashed=False,photos_saved=False,init_autostart_boot_tested=False,base_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-live-20261106'),full_Windows_parity=False)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('''Lumia 950 — sprawdzony stan aparatu, 6 listopada 2026.

Wgrano systemowa obsluge pojedynczego pola ostrosci przez oryginalny algorytm
Windows NIPS i poprawke pustych krzywych tonalnych w metadanych Camera2.
Szesciu polozeniom w oryginalnym kodzie Windowsa odpowiadaja identyczne okna
w tescie biblioteki Androida. Na telefonie przeszlo5 sesji pol ostrosci oraz7
sesji regresji obu aparatow. Odczyt pelnej listy metadanych obu kamer dziala.
Wynik AF moze byc takze negatywny; nie zamieniamy go na pozorny sukces.

To NIE jest pelna zgodnosc1:1 ani potwierdzenie optycznej jakosci zdjec.
Nadal brakuje m.in. oryginalnych biezacych wejsc AE/histogramu/ruchu, pelnego
CAF i przetwarzania obrazu. Camera2 ma nierozwiazane przeliczenie wspolrzednych
pelnej matrycy na aktualny podglad: zapytanie RAW_DIMENSION zwraca0x0.
Nieudana proba ponowienia odczytu zostala wycofana. Szczegoly: CURRENT.md.

images zawiera zbudowany i zweryfikowany nowy vendor.img oraz zachowany,
zweryfikowany system.img. Zadnego obrazu nie flashowano. Kernel/boot oraz
zdjecia i dane uzytkownika zachowane. Startu uslugi po restarcie nie testowano.
live zawiera dokladne pliki telefonu. Actuator w obrazie ma inny uklad CRT,
ale4896 bajtow profilu i funkcja zwracajaca go sa potwierdzone jako rownowazne;
istniejacej wersji na telefonie nie zmieniano.

rollback odtwarza poprzedni centralny autofocus Windows i poprzedni HAL bez
zmiany partycji rozruchowej/kalibracji/danych. Nie zostal uruchomiony.
Archiwum prywatne; nie publikowac automatycznie.
''')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file():manifest.append(digest(file)+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha,name
assert sh('cat /proc/sys/kernel/random/boot_id')==boot
print(D)
print('PASS:',len(manifest),'checkpoint files verified; exact live payloads and both images saved.')
