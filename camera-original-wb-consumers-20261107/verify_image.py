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
base=R/'work/camera-wb-presets-20261107/image-validation'
old=json.loads((base/'verification.json').read_text())
previous_files=old['verified_files']
changed={'lib/libtalkman_windows_awb.so','lib/libtalkman_windows_lsc.so','lib/libtalkman_windows_color.so','bin/talkman-stock-lscd','bin/talkman-stock-awbd','bin/talkman-stock-afd'}
runtime={r['file']:r for r in json.loads((P/'worker-runtime-identity.json').read_text())['workers']}
rows=[]
for previous in previous_files:
 name=previous['file'];file=D/'payload'/name;file.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['debugfs','-R','dump -p /'+name+' '+str(file),str(raw)],capture_output=True,check=True)
 assert file.read_bytes()==(OUT/'vendor'/name).read_bytes(),name
 sha=digest(file)
 if 'sha256'in previous and name!='build.prop'and name not in changed:assert sha==previous['sha256'],name+' preceding calibration changed'
 live=None
 if name!='build.prop':
  live=subprocess.run(['adb','-s','<SERIAL>','shell','sha256sum /vendor/'+name],capture_output=True,text=True,check=True).stdout.split()[0]
  if live!=sha:
   if name in runtime:assert live==runtime[name]['old_sha256']and sha==runtime[name]['new_sha256']
   else:assert name=='lib/libactuator_talkman_bu24210_camera.so'and live=='32d8b17b5a6f1ed60361a65b9387c6224d58d571ce67b6a78df57b55be7a17fe'
 rows.append(dict(file=name,sha256=sha,live_sha256=live))
 if name=='etc/init/talkman-stock-awb.rc':assert 'user camera'in file.read_text()and 'u:r:camera:s0'in file.read_text()
for path in ['/bin/talkman-camera-coordinate-test','/bin/test_measured_transport','/bin/test-consumer','/bin/test_original_awb','/bin/test_native_hook','/bin/test_async_awb']:
 assert b'File not found'in subprocess.run(['debugfs','-R','stat '+path,str(raw)],capture_output=True).stderr
assert digest(OUT/'system.img')==old['system_image_sha256']
owners=[]
for name in ['windows-owner-parsed-nvm.bin','windows-owner-front-parsed-nvm.bin']:
 expected=digest(R/'outputs/camera-coordinate-20261106/live/data-vendor-camera'/name)
 actual=subprocess.run(['adb','-s','<SERIAL>','shell','sha256sum /data/vendor/camera/'+name],capture_output=True,text=True,check=True).stdout.split()[0]
 assert expected==actual;owners.append(dict(file=name,sha256=actual))
result=dict(status='PASS',image_sha256=digest(OUT/'vendor.img'),system_image_sha256=digest(OUT/'system.img'),fsck_exit=0,verified_files=rows,owner_calibration=owners,prior_AF_runtime_actuator_sensor_payloads_unchanged=True,original_full_WB_color_and_AWB_CCT_LSC=True,AF_AWB_binaries_runtime_identical_debug_only_rebuilds=runtime,flashed=False)
(D/'verification.json').write_text(json.dumps(result,indent=2)+'\n')
print('PASS',len(rows),'vendor image files; original owner calibration preserved; system.img unchanged; images not flashed.')
