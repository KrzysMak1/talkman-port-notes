"""Read-only image integrity, pinned payload correspondence, NVM preservation."""
import pathlib,json,hashlib,subprocess
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';OUT=A/'out/target/product/talkman';BASE=R/'$PROJECT/archiwum/aparat/wyniki/camera-physical-AE-inputs-20261107'
D=P/'image-validation';D.mkdir(exist_ok=True);raw=D/'vendor.raw.img'
def sha(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for chunk in iter(lambda:f.read(1024*1024),b''):h.update(chunk)
 return h.hexdigest()
def sh(s):return subprocess.check_output(['adb','-s','<SERIAL>','shell',s],text=True,timeout=30).strip()
old=json.loads((BASE/'evidence/image-validation/verification.json').read_text());changed={'lib/libmmcamera2_q3a_core.so','lib/libtalkman_windows_af.so','lib/libtalkman_windows_awb.so','lib/libmmcamera_mot_imx230_longexp.so','lib/libmmcamera_ducati.so'}
subprocess.run([str(A/'out/host/linux-x86/bin/simg2img'),str(OUT/'vendor.img'),str(raw)],check=True,capture_output=True)
check=subprocess.run(['e2fsck','-fn',str(raw)],capture_output=True,text=True);(D/'fsck.txt').write_text(check.stdout+check.stderr);assert check.returncode==0
rows=[]
for row in old['verified_files']:
 name=row['file'];file=D/'payload'/name;file.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['debugfs','-R','dump -p /'+name+' '+str(file),str(raw)],check=True,capture_output=True)
 assert file.read_bytes()==(OUT/'vendor'/name).read_bytes();digest=sha(file)
 if name not in changed|{'build.prop'}:assert digest==row['sha256'],name
 live=None
 if name!='build.prop':
  live=sh('sha256sum /vendor/'+name).split()[0]
  if name in changed:assert live==digest,name
  else:assert live==row['live_sha256'],name
 rows.append(dict(file=name,sha256=digest,live_sha256=live))
for name in ['lib/libmmcamera2_q3a_core.so','lib/libtalkman_windows_af.so','lib/libtalkman_windows_awb.so','lib/libmmcamera_mot_imx230_longexp.so','lib/libmmcamera_ducati.so']:
 assert any(r['file']==name and r['sha256']==r['live_sha256']for r in rows)
assert sha(OUT/'system.img')==old['system_image_sha256']
assert sha(A/'vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so')==sh('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]
owners=[]
for row in old['owner_calibration']:
 name=row['file'];live=sh('sha256sum /data/vendor/camera/'+name).split()[0];assert live==row['sha256'];owners.append(dict(file=name,sha256=live))
boot=sh('sha256sum /dev/block/mmcblk0p37').split()[0];assert boot=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
for path in ['/bin/test_original_awb','/bin/test_ais_forward','/bin/test_physical_AF','/bin/test_physical_timing','/bin/test_manual_AWB','/bin/test_aec_loader','/bin/test_register_program','/bin/test_exposure_snapshot']:
 assert b'File not found'in subprocess.run(['debugfs','-R','stat '+path,str(raw)],capture_output=True).stderr
result=dict(status='PASS',image_sha256=sha(OUT/'vendor.img'),system_image_sha256=sha(OUT/'system.img'),boot_sha256=boot,fsck_exit=check.returncode,verified_files=rows,owner_calibration=owners,changed_payloads=sorted(changed),unmodified_file_live_build_differences='Exactly those already verified in preceding checkpoint: AF/AWB worker GNU build IDs/debug data and actuator build metadata.',flashed=False,owner_NVM_changed=False)
(D/'verification.json').write_text(json.dumps(result,indent=2)+'\n');print('PASS vendor filesystem and27 camera payloads;5 changes match live; original owner NVM, system and boot unchanged; no flash')
