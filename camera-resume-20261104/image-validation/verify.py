from pathlib import Path
import json,subprocess,hashlib,os,posixpath
P=Path(__file__).resolve().parent;ROOT=P.parents[2];OUT=ROOT/'work/android/out/target/product/talkman';pairs=[];rows=[]
for arch in ['vendor','system']:
 r=subprocess.run(['e2fsck','-fn',str(P/(arch+'.raw.img'))],capture_output=True,text=True);(P/(arch+'-fsck.txt')).write_text(r.stdout+r.stderr);assert r.returncode==0,(arch,r.returncode)
for rel in ['lib/libtalkman_windows_color.so','lib/libtalkman_camera_compat.so','lib/libmmcamera_interface.so','bin/mm-qcamera-daemon','etc/camera/windows-rear-color.lcm','etc/camera/windows-front-color.lcm']:
 pairs.append(('vendor',rel,OUT/'vendor'/rel))
pairs.append(('vendor','lib/libmmcamera_isp_color_correct40.so',ROOT/'work/android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_color_correct40.so'))
for rel in ['lib/libcameraservice.so','app/AparatLumia/AparatLumia.apk']:
 pairs.append(('system','system/'+rel,OUT/'system'/rel))
for row in json.load(open(ROOT/'$PROJECT/archiwum/windows/windows-microphone-20261104/final-installed-files.json')):
 rel=row['phone'].removeprefix('/vendor/');pairs.append(('vendor',rel,ROOT/row['source']))
for row in json.load(open(ROOT/'$PROJECT/archiwum/windows/windows-microphone-20261104/original-ACDB-verification.json')):
 pairs.append(('system','system/etc/acdbdata/'+row['name'],ROOT/'work/local-resources/extracted/windows-camera-audio'/row['name']))
# Verify every camera payload audited against the working physical phone.
for row in json.load(open(ROOT/'work/camera-resume-20261104/camera-payload-audit.json')):
 phone=row['phone'];arch='vendor' if phone.startswith('/vendor/') else 'system'
 rel=phone.removeprefix('/vendor/') if arch=='vendor' else phone.removeprefix('/')
 entry=(arch,rel,OUT/phone.removeprefix('/'))
 if not any(a==arch and r==rel for a,r,_ in pairs):pairs.append(entry)
for n,(arch,rel,expected) in enumerate(pairs):
 image_rel='/'+rel;link_target=None
 if expected.is_symlink():
  link_target=os.readlink(expected)
  stat=subprocess.run(['debugfs','-R','stat '+image_rel,str(P/(arch+'.raw.img'))],capture_output=True,text=True)
  assert 'Fast link dest: "'+link_target+'"' in stat.stdout,(arch,rel,link_target,stat.stdout)
  image_rel=posixpath.normpath(posixpath.join(posixpath.dirname(image_rel),link_target)) if not link_target.startswith('/') else link_target
  if arch=='vendor' and image_rel.startswith('/vendor/'):image_rel=image_rel.removeprefix('/vendor')
 dest=P/('checked-'+str(n)+'.bin');dest.unlink(missing_ok=True)
 r=subprocess.run(['debugfs','-R','dump '+image_rel+' '+str(dest),str(P/(arch+'.raw.img'))],capture_output=True,text=True);assert dest.exists(),(arch,rel,r.stderr)
 actual=hashlib.sha256(dest.read_bytes()).hexdigest();want=hashlib.sha256(expected.read_bytes()).hexdigest();assert actual==want,(arch,rel,actual,want);rows.append(dict(image=arch,path='/'+rel,sha256=actual,matches_source=True,link_target=link_target));dest.unlink()
result=dict(status='PASS',filesystem_checks=['system:e2fsck -fn exit0','vendor:e2fsck -fn exit0'],selected_files=rows,installed_to_phone=False,full_optical_parity=False,camera_phone_audit='camera-payload-audit.json',AF_wrapper_equivalence='af-build-equivalence.json')
(P/'verification.json').write_text(json.dumps(result,indent=2));print('PASS both image filesystems and',len(rows),'camera/app/audio files extracted byte-for-byte')
