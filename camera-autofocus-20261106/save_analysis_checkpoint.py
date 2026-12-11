"""Save verified source delta and phone state without modifying the phone."""
import hashlib,json,pathlib,shutil,subprocess,tarfile
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
D=R/'$PROJECT/archiwum/aparat/wyniki/camera-af-analysis-20261106'
D.mkdir(mode=0o700,exist_ok=False)
A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=40).stdout.strip()
def cp(src,relative):
 target=D/relative;target.parent.mkdir(mode=0o700,parents=True,exist_ok=True);shutil.copy2(src,target)
reports=['original-global-histogram-native-vs-Unicorn.json','original-AF-analysis-transport-native-vs-Unicorn.json','af-transport-v2-validation.json','native-af-ack-live-validation.json']
for name in reports:
 report=json.loads((P/name).read_text())
 if 'status' in report:assert report['status']=='PASS'
 else:assert all(s['status']=='PASS' for s in report['sensors'])
 cp(P/name,'evidence/'+name)
for name in ['original-histogram-rear-native.log','original-histogram-front-native.log','af-transport-v2-constructor-defaults.log','af-transport-v2-measured-global-histogram.log','af-transport-v2-bright-analysis-software-fixture.log','verify-af-analysis-port.log']:
 cp(P/name,'evidence/'+name)
for sensor in ['rear','front']:
 for name in ['frames.json','capture-state.json','gdb.log','gdbserver.log']:
  cp(P/'private'/('histogram-'+sensor)/name,'evidence/histogram-'+sensor+'/'+name)
cp(P/'CONTINUATION.md','CONTINUATION.md')
src=R/'work/android/device/msft/talkman/camera/windows_af'
for file in src.iterdir():
 if file.is_file():cp(file,'sources/windows_af/'+file.name)
with tarfile.open(D/'sources/autofocus-work.tar.gz','w:gz') as archive:
 def clean(info):return None if '__pycache__' in pathlib.Path(info.name).parts else info
 archive.add(P,arcname='camera-autofocus-20261106',filter=clean)
paths=['/vendor/lib/libmmcamera2_q3a_core.so','/vendor/lib/libtalkman_windows_color.so','/vendor/lib/libtalkman_windows_lsc.so','/vendor/bin/talkman-stock-lscd']
hashes={path:sh('sha256sum '+path).split()[0] for path in paths}
assert hashes[paths[0]]=='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
boot_hash=sh('sha256sum /dev/block/mmcblk0p37').split()[0]
assert boot_hash=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
pid=sh('pidof mm-qcamera-daemon');assert pid=='10646'
assert 'TracerPid:\t0' in sh('cat /proc/'+pid+'/status')
state=dict(boot_id=sh('cat /proc/sys/kernel/random/boot_id'),camera_daemon=pid,boot_sha256=boot_hash,production_hashes=hashes,services={key:sh('getprop init.svc.'+key) for key in ['talkman-stock-lsc','talkman-stock-front-lsc']},new_production_payload_installed=False,photographs_saved=False,production_base_checkpoint=str(R/'$PROJECT/archiwum/aparat/wyniki/camera-af-live-20261106'),acquisition_incidents='Two camera daemon crashes during initial ARM/Thumb debugger acquisition; phone did not reboot. Acquisition corrected; final captures and subsequent preview/AF/Camera2 tests stable with daemon10646.')
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Punkt powrotu: przenoszenie aparatu Lumia 950, 6 listopada 2026.\n\nZweryfikowano oryginalne obliczenia analizy histogramow obu matryc: 64 przypadki z rzeczywistymi histogramami, 6 testow brzegowych i 8 odrzuconych blednych wejsc. Wyniki ARM i niezaleznego wykonania kodu Windowsa sa bitowo zgodne (335088 bajtow). Poprawiono format danych AE dla autofocusu i odrzucanie nieaktualnych pomiarow BF. Test polaczenia AF/analizy: 61 zgodnych odpowiedzi oryginalnego sterownika, dodatkowo 3x60 klatek symulacji obiektywu oraz 3x14 odrzuconych pakietow.\n\nNowy modul jest testowy, bez dostepu do silnika obiektywu i bez zmian ekspozycji. Nie zostal wlaczony globalnie na telefonie. Oprogramowanie produkcyjne i obrazy ROM znajduja sie w bazowym punkcie camera-af-live-20261106. Zawartosc tego folderu to delta kodu/badania i aktualny stan telefonu. Nie jest to pelna zgodnosc 1:1 aparatu z Windowsem.\n\nDokladne rozroznienie kodu aktywnego i testowego oraz warunkow integracji znajduje sie w CONTINUATION.md. Dane prywatne i zrzuty pomiarow sa w sources/autofocus-work.tar.gz; nie publikowac bez sprawdzenia. Zadnych nowych fotografii nie utworzono ani nie usunieto.\n')
manifest=[]
for file in sorted(D.rglob('*')):
 if file.is_file():manifest.append(hashlib.sha256(file.read_bytes()).hexdigest()+'  '+str(file.relative_to(D)))
(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for row in manifest:
 digest,name=row.split('  ',1);assert hashlib.sha256((D/name).read_bytes()).hexdigest()==digest
print(str(D));print('Verified',len(manifest),'checkpoint files; production camera and boot unchanged.')
