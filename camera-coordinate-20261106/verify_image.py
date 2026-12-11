"""Verify actual vendor filesystem payload against built and live calibration."""
import hashlib,json,pathlib,subprocess
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';OUT=A/'out/target/product/talkman'
D=P/'image-validation';D.mkdir(exist_ok=True);raw=D/'vendor.raw.img'
subprocess.run([str(A/'out/host/linux-x86/bin/simg2img'),str(OUT/'vendor.img'),str(raw)],check=True,capture_output=True)
check=subprocess.run(['e2fsck','-fn',str(raw)],capture_output=True,text=True)
(D/'fsck.txt').write_text(check.stdout+check.stderr);assert check.returncode==0
old=json.loads((R/'work/camera-autofocus-20261106/image-validation/verification.json').read_text())
paths=[r['file'] for r in old['verified_files']]+['lib/libtalkman_windows_af.so','bin/talkman-stock-afd','etc/init/talkman-stock-af.rc','lib/hw/camera.msm8992.so','lib/liboemcamera.so','lib/libmmcamera_interface.so','build.prop']
rows=[]
for name in paths:
 file=D/'payload'/name;file.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['debugfs','-R','dump -p /'+name+' '+str(file),str(raw)],check=True,capture_output=True)
 data=file.read_bytes();assert data==(OUT/'vendor'/name).read_bytes(),name
 sha=hashlib.sha256(data).hexdigest()
 if name!='lib/libmmcamera2_q3a_core.so':
  before=next((r for r in old['verified_files'] if r['file']==name),None)
  if before:assert sha==before['sha256'],name+' earlier calibration changed'
 rows.append(dict(file=name,sha256=sha))
assert b'persist.camera.talkman.windowsaf=1' in (R/'work/android/device/msft/talkman/system.prop').read_bytes()
system_raw=D/'system.raw.img'
subprocess.run([str(A/'out/host/linux-x86/bin/simg2img'),str(OUT/'system.img'),str(system_raw)],check=True,capture_output=True)
system_check=subprocess.run(['e2fsck','-fn',str(system_raw)],capture_output=True,text=True)
(D/'system-fsck.txt').write_text(system_check.stdout+system_check.stderr);assert system_check.returncode==0
prop=None
for name in ['build.prop','system/build.prop']:
 data=subprocess.run(['debugfs','-R','cat /'+name,str(system_raw)],check=True,capture_output=True).stdout
 if b'persist.camera.talkman.windowsaf=1' in data:prop=data;break
assert prop is not None
(D/'system-build.prop').write_bytes(prop);assert prop==(OUT/'system/build.prop').read_bytes()
def digest(path):
 h=hashlib.sha256()
 with path.open('rb') as f:
  for data in iter(lambda:f.read(1024*1024),b''):h.update(data)
 return h.hexdigest()
result=dict(status='PASS',image_sha256=digest(OUT/'vendor.img'),system_image_sha256=digest(OUT/'system.img'),fsck_exit=check.returncode,system_fsck_exit=system_check.returncode,verified_files=rows,property_default_source='actual system.img build.prop (non-Treble product)',previous_calibration_payloads_unchanged=True,flashed=False)
(D/'verification.json').write_text(json.dumps(result,indent=2)+'\n')
assert b'File not found' in subprocess.run(['debugfs','-R','stat /bin/talkman-camera-coordinate-test',str(raw)],capture_output=True).stderr
print('PASS',len(rows),'vendor filesystem payloads verified; earlier Windows color/LSC calibration unchanged. Image not flashed.')
