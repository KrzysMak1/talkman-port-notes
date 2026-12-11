#!/usr/bin/env python3
"""Install audited front library and loader, preserving every replaced file."""
import hashlib,json,pathlib,shlex,subprocess
root=pathlib.Path(__file__).resolve().parent;p=root/'front-install';p.mkdir(exist_ok=True);(p/'before').mkdir(exist_ok=True);b=['adb','-s','<SERIAL>']
def a(*args):
 r=subprocess.run(b+list(args),capture_output=True,timeout=40)
 if r.returncode:raise RuntimeError((r.stdout+r.stderr).decode(errors='replace'))
 return r.stdout
assert a('shell','getprop ro.product.device').strip()==b'talkman' and b'uid=0' in a('shell','id')
patch=json.loads((root/'front-candidate/libmmcamera2_sensor_modules-ducati-candidate.json').read_text())
assert a('shell','sha256sum /vendor/lib/libmmcamera2_sensor_modules.so').decode().split()[0]==patch['source_sha256']
items=[(root/'../android/out/target/product/talkman/vendor/lib/hw/camera.msm8992.so','/vendor/lib/hw/camera.msm8992.so'),(root/'front-candidate/libmmcamera_ducati.so','/vendor/lib/libmmcamera_ducati.so'),(root/'front-candidate/libmmcamera2_sensor_modules-ducati-candidate.so','/vendor/lib/libmmcamera2_sensor_modules.so')]
deps=json.loads((root/'front-candidate/provisional-isp-dependencies.json').read_text())
for d in deps['files']:
 src=pathlib.Path(d['path']);assert hashlib.sha256(src.read_bytes()).hexdigest()==d['sha256'];items.append((src,'/vendor/lib/'+d['name']))
manifest=[]
for src,dest in items:
 sha=hashlib.sha256(src.read_bytes()).hexdigest();exists=a('shell',f'if test -f {shlex.quote(dest)}; then echo yes; fi').strip()==b'yes';entry={'source':str(src),'dest':dest,'sha256':sha,'existed':exists}
 if exists:
  old=p/'before'/pathlib.Path(dest).name;a('pull',dest,str(old));entry.update({'backup':str(old),'before_sha256':hashlib.sha256(old.read_bytes()).hexdigest()})
 stage='/data/local/tmp/front-'+src.name;a('push',str(src),stage);assert a('shell','sha256sum '+shlex.quote(stage)).decode().split()[0]==sha;entry['stage']=stage;manifest.append(entry)
(p/'manifest.json').write_text(json.dumps(manifest,indent=2))
a('shell','am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
try:
 a('shell','mount -o remount,rw /vendor')
 for i in manifest:
  dest=i['dest'];stage=i['stage'];a('shell',f'cp {shlex.quote(stage)} {shlex.quote(dest)}.new && chown 0:0 {shlex.quote(dest)}.new && chmod 644 {shlex.quote(dest)}.new && chcon u:object_r:vendor_file:s0 {shlex.quote(dest)}.new && mv {shlex.quote(dest)}.new {shlex.quote(dest)} && restorecon {shlex.quote(dest)}');assert a('shell','sha256sum '+shlex.quote(dest)).decode().split()[0]==i['sha256']
 a('shell','sync')
finally:a('shell','mount -o remount,ro /vendor')
print('PASS: front libraries read back; vendor read-only; camera services deliberately stopped pending boot installation')
