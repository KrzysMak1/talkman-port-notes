#!/usr/bin/env python3
"""Stage the independently named EACA actuator and calibrated sensor selection."""
import hashlib,json,pathlib,subprocess,shlex
root=pathlib.Path(__file__).resolve().parent;p=root/'eaca-install';p.mkdir(exist_ok=True);(p/'before').mkdir(exist_ok=True);adb=['adb','-s','<SERIAL>']
def a(*args):
 r=subprocess.run(adb+list(args),capture_output=True,timeout=40)
 if r.returncode:raise RuntimeError((r.stdout+r.stderr).decode(errors='replace'))
 return r.stdout
assert a('shell','getprop ro.product.device').strip()==b'talkman' and b'uid=0' in a('shell','id')
assert a('shell','sha256sum /vendor/lib/libmmcamera_mot_imx230.so').decode().split()[0]=='11bc13a4c1434c67c5ee0818d1bca497daeaf7dc3381fc01b7130dcd99d88fbb'
items=[(root/'eaca-candidate/libmmcamera_mot_imx230.so','/vendor/lib/libmmcamera_mot_imx230.so')]
for entry in json.loads((root/'eaca-candidate/build-manifest.json').read_text()):
 src=pathlib.Path(entry['library']);assert hashlib.sha256(src.read_bytes()).hexdigest()==entry['sha256'];items.append((src,'/vendor/lib/'+src.name))
out=root.parent/'android/out/target/product/talkman/vendor'
for name in ['lib/hw/camera.msm8992.so','lib/libmmcamera_interface.so','lib/libmmjpeg_interface.so']:items.append((out/name,'/vendor/'+name))
manifest=[]
for src,dest in items:
 entry={'source':str(src),'dest':dest,'sha256':hashlib.sha256(src.read_bytes()).hexdigest()};entry['existed']=a('shell',f'if test -f {shlex.quote(dest)}; then echo yes; fi').strip()==b'yes'
 if entry['existed']:
  backup=p/'before'/pathlib.Path(dest).name;a('pull',dest,str(backup));entry.update({'backup':str(backup),'before_sha256':hashlib.sha256(backup.read_bytes()).hexdigest()})
 entry['stage']='/data/local/tmp/eaca-'+src.name;a('push',str(src),entry['stage']);assert a('shell','sha256sum '+entry['stage']).decode().split()[0]==entry['sha256'];manifest.append(entry)
(p/'manifest.json').write_text(json.dumps(manifest,indent=2));a('shell','am force-stop org.lineageos.snap; am force-stop org.lineageos.talkmancameraprobe; stop cameraserver; stop qcamerasvr')
try:
 a('shell','mount -o remount,rw /vendor')
 for i in manifest:
  dest=i['dest'];stage=i['stage'];a('shell',f'cp {stage} {dest}.new && chown 0:0 {dest}.new && chmod 644 {dest}.new && chcon u:object_r:vendor_file:s0 {dest}.new && mv {dest}.new {dest} && restorecon {dest}');assert a('shell','sha256sum '+dest).decode().split()[0]==i['sha256']
 a('shell','sync')
finally:a('shell','mount -o remount,ro /vendor')
print('PASS: real EACA actuator libraries verified; camera services stopped pending guarded kernel boot')
