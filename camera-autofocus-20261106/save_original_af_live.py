"""Verified immutable checkpoint of the newly active original AF path."""
import hashlib,json,pathlib,shutil,subprocess,tarfile,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];D=R/'$PROJECT/archiwum/aparat/wyniki/camera-original-af-live-20261106'
OUT=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
D.mkdir(mode=0o700,exist_ok='--resume' in sys.argv)
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=40).stdout.strip()
def digest(file):
 h=hashlib.sha256()
 with file.open('rb') as f:
  for data in iter(lambda:f.read(1024*1024),b''):h.update(data)
 return h.hexdigest()
def cp(file,relative):
 target=D/relative;target.parent.mkdir(mode=0o700,parents=True,exist_ok=True);shutil.copy2(file,target)
reports=['original-af-live-validation.json','original-af-camera2-lock-validation.json','original-af-production-installation.json','af-live-consumer-validation.json','af-live-build.json']
for name in reports:
 data=json.loads((P/name).read_text())
 if 'status' in data:assert data['status']=='PASS'
 cp(P/name,'evidence/'+name)
image=json.loads((P/'image-validation-original-af/verification.json').read_text());assert image['status']=='PASS'
for name in ['verification.json','fsck.txt','system-fsck.txt','system-build.prop']:
 cp(P/'image-validation-original-af'/name,'evidence/images/'+name)
for name in ['build-original-af-images.log','af-live-original-native-consumer.log','af-live-disabled-native-consumer.log','build-camera2-af-probe.log']:
 cp(P/name,'evidence/'+name)
for file in (P/'private').glob('live-original-*.log'):cp(file,'evidence/live/'+file.name)
cp(P/'CONTINUATION.md','CONTINUATION.md')
device=R/'work/android/device/msft/talkman'
for dirname in ['windows_af','windows_lsc','windows_color']:
 for file in (device/'camera'/dirname).rglob('*'):
  if file.is_file() and '__pycache__' not in file.parts:cp(file,'sources/device/camera/'+dirname+'/'+str(file.relative_to(device/'camera'/dirname)))
for name in ['device.mk','system.prop','vendor.prop','sepolicy/file_contexts','changes.md']:cp(device/name,'sources/device/'+name)
for name in ['Camera2AFCheckActivity.java','Camera2CheckActivity.java','AndroidManifest.xml','build.py','out/LumiaLensCheck.apk']:
 cp(R/'work/camera-resume-20261104/probe'/name,'sources/diagnostic/'+name)
patch=subprocess.run(['git','-C',str(device),'diff','--binary'],check=True,capture_output=True).stdout
(D/'sources/device-working-tree.patch').write_bytes(patch)
with tarfile.open(D/'sources/autofocus-work.tar.gz','w:gz') as archive:
 def clean(info):
  path=pathlib.Path(info.name)
  if '__pycache__' in path.parts or path.suffix=='.img':return None
  return info
 archive.add(P,arcname='camera-autofocus-20261106',filter=clean)
for name in ['vendor.img','system.img']:
 cp(OUT/name,'images/'+name)
expected_boot='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]==expected_boot
payloads=[]
for row in image['verified_files']:
 name=row['file']
 if name=='build.prop':continue
 path='/vendor/'+name;actual=sh('sha256sum '+path).split()[0]
 if actual!=row['sha256']:
  # Existing on-phone actuator predates the new AF bridge; preserve both.
  # Never replace that working motor provider merely to match a build image.
  assert name=='lib/libactuator_talkman_bu24210_camera.so' and actual=='32d8b17b5a6f1ed60361a65b9387c6224d58d571ce67b6a78df57b55be7a17fe',path
  target=D/'live/vendor'/name;target.parent.mkdir(parents=True,exist_ok=True)
  subprocess.run(A+['pull',path,str(target)],check=True,capture_output=True)
  assert digest(target)==actual
  cp(OUT/'vendor'/name,'images/actuator-build-version.so')
  payloads.append(dict(file=name,sha256=actual,built_sha256=row['sha256'],matches_built=False,reason='pre-existing live actuator; both versions preserved, not replaced'))
 else:
  cp(OUT/'vendor'/name,'live/vendor/'+name);payloads.append(dict(**row,matches_built=True))
cp(P/'private/q3a-before-live-trial.so','rollback/libmmcamera2_q3a_core.so')
cp(P/'rollback_original_af.py','rollback/rollback_original_af.py')
state=dict(boot_id=sh('cat /proc/sys/kernel/random/boot_id'),daemon_pid=sh('pidof mm-qcamera-daemon'),original_AF_enabled=sh('getprop persist.camera.talkman.windowsaf'),worker_pid=sh('pidof talkman-stock-afd'),boot_sha256=expected_boot,live_payloads=payloads,images_flashed=False,phone_rebooted=False,user_photos_saved=False,init_autostart_boot_tested=False,base_calibration_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-af-live-20261106'))
assert state['original_AF_enabled']=='1' and state['worker_pid']
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('''Lumia 950: aktywny oryginalny pojedynczy autofocus z Windowsa, 6 listopada 2026.\n\nOryginalny kod NIPS z kalibracja tego egzemplarza steruje juz prawdziwym obiektywem tylnego aparatu w Androidzie. Zweryfikowano Camera1, ponowne ostrzenie, reczne/auto i standardowa sesje Camera2 z podgladem oraz YUV. Przedni aparat i publiczna kalibracja obu matryc przechodza testy. Ostatni test Camera2 zwrocil FOCUSED_LOCKED i utrzymal blokade przez15 kolejnych klatek bez ruchu obiektywu. Zadnych fotografii nie zapisano.\n\nTo jeszcze nie100% zgodnosci z Windowsem. Nowa sciezka obejmuje pojedynczy centralny autofocus przy znanym podgladzie bez zoomu. Ciagly AF, inne obszary/nieznany wycinek pozostaja natywne; pomocnicze dane3A/ruchu maja oryginalne wartosci domyslne. Nie wykonano kontrolowanego porownania optycznego zdjec.\n\nStan telefonu, aktywne pliki i raporty testow sa w phone-state.json, live/ i evidence/. Obrazy system.img/vendor.img zbudowano i zweryfikowano, ale nie flashowano. Konfiguracja autostartu jest zainstalowana; rozruch po restarcie nie byl testowany. Obecny proces zostal uruchomiony bez restartu telefonu.\n\nRollback zawiera przypieta poprzednia biblioteke AF i narzedzie odtworzenia. Przy kontynuowaniu przeczytac CONTINUATION.md i korzystac z narzedzia w oryginalnym workspace, gdzie zachowane sa zaleznosci i prywatny backup. Obrazy i archiwum sa prywatne; nie publikowac automatycznie.\n''')
with (D/'README.txt').open('a') as f:f.write('\nUwaga: istniejacy na telefonie sterownik obiektywu rozni sie od wersji w zbudowanym obrazie. Zachowano obie wersje i ich sumy w phone-state.json; dzialajacej wersji nie zmieniano.\n')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file() and file.name!='SHA256SUMS':manifest.append(digest(file)+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for row in manifest:
 h,name=row.split('  ',1);assert digest(D/name)==h
print(str(D));print('Verified',len(manifest),'checkpoint files, exact live payloads and both built images.')
