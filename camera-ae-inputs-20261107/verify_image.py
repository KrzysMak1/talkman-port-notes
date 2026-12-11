"""Read-only filesystem/image verification of current camera deployment."""
import hashlib,json,pathlib,subprocess
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';OUT=A/'out/target/product/talkman'
D=P/'image-validation';D.mkdir(exist_ok=True);raw=D/'vendor.raw.img'
def digest(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
subprocess.run([str(A/'out/host/linux-x86/bin/simg2img'),str(OUT/'vendor.img'),str(raw)],check=True,capture_output=True)
check=subprocess.run(['e2fsck','-fn',str(raw)],capture_output=True,text=True);(D/'fsck.txt').write_text(check.stdout+check.stderr);assert check.returncode==0
base=R/'work/camera-af-brightness-20261106/image-validation'
old=json.loads((base/'verification.json').read_text())
original_sensor=D/'original-sensor-before.so'
subprocess.run(['debugfs','-R','dump -p /lib/libmmcamera_mot_imx230_clark.so '+str(original_sensor),str(base/'vendor.raw.img')],capture_output=True,check=True)
previous_files=old['verified_files']+[
 dict(file='lib/libmmcamera_mot_imx230_longexp.so',sha256='efdb9de447e6443e1907659fefa5c5892591447cf58d043ca710a79ab3825c9e'),
 dict(file='lib/libmmcamera_mot_imx230_clark.so',sha256=digest(original_sensor))]
rows=[]
for previous in previous_files:
 name=previous['file'];file=D/'payload'/name;file.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['debugfs','-R','dump -p /'+name+' '+str(file),str(raw)],capture_output=True,check=True)
 assert file.read_bytes()==(OUT/'vendor'/name).read_bytes(),name
 sha=digest(file)
 if name not in ['lib/libtalkman_windows_af.so','lib/libmmcamera_mot_imx230_longexp.so','build.prop']:assert sha==previous['sha256'],name+' preceding calibration changed'
 live=None
 if name!='build.prop':
  live=subprocess.run(['adb','-s','<SERIAL>','shell','sha256sum /vendor/'+name],capture_output=True,text=True,check=True).stdout.split()[0]
  if live!=sha:assert name=='lib/libactuator_talkman_bu24210_camera.so'and live=='32d8b17b5a6f1ed60361a65b9387c6224d58d571ce67b6a78df57b55be7a17fe'
 rows.append(dict(file=name,sha256=sha,live_sha256=live))
for path in ['/bin/talkman-camera-coordinate-test','/bin/test_measured_transport','/bin/test-consumer']:
 assert b'File not found'in subprocess.run(['debugfs','-R','stat '+path,str(raw)],capture_output=True).stderr
assert digest(OUT/'system.img')==old['system_image_sha256']
owners=[]
for name in ['windows-owner-parsed-nvm.bin','windows-owner-front-parsed-nvm.bin']:
 expected=digest(R/'outputs/camera-coordinate-20261106/live/data-vendor-camera'/name)
 actual=subprocess.run(['adb','-s','<SERIAL>','shell','sha256sum /data/vendor/camera/'+name],capture_output=True,text=True,check=True).stdout.split()[0]
 assert expected==actual;owners.append(dict(file=name,sha256=actual))
assert digest(R/'work/camera-ae-inputs-20261107/private/sensor-before.so')=='<SHA256>'
result=dict(status='PASS',image_sha256=digest(OUT/'vendor.img'),system_image_sha256=digest(OUT/'system.img'),fsck_exit=0,verified_files=rows,owner_calibration=owners,prior_color_LSC_actuator_and_original_sensor_payloads_unchanged=True,flashed=False)
(D/'verification.json').write_text(json.dumps(result,indent=2)+'\n')
print('PASS',len(rows),'vendor image files; original owner calibration preserved; system.img unchanged; images not flashed.')
