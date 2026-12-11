"""Read-only validation of the newly integrated images; never flashes hardware."""
from pathlib import Path
import hashlib,json,subprocess
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=ROOT/'work/android';OUT=A/'out/target/product/talkman'
D=P/'private/integrated-images';D.mkdir(exist_ok=True);D.chmod(0o700)
def digest(p):return hashlib.file_digest(p.open('rb'),'sha256').hexdigest()
rows=[]
for name in ['vendor','system']:
 raw=D/(name+'.raw.img')
 subprocess.run([str(A/'out/host/linux-x86/bin/simg2img'),str(OUT/(name+'.img')),str(raw)],check=True)
 r=subprocess.run(['e2fsck','-fn',str(raw)],capture_output=True,text=True)
 (D/(name+'-fsck.txt')).write_text(r.stdout+r.stderr);assert r.returncode==0,(name,r.returncode)
 paths=['bin/talkman-stock-lscd','etc/init/talkman-stock-lsc.rc','etc/camera/windows-iq-mapped.bin','etc/camera/windows-rear.dcc','etc/camera/windows-front.dcc',
 'lib/libtalkman_windows_lsc.so','lib/libtalkman_windows_color.so','lib/libmmcamera_isp_mesh_rolloff44.so','lib/libmmcamera_isp_linearization40.so','lib/libmmcamera_isp_color_correct40.so',
 'lib/libmmcamera_mot_imx230_longexp.so','lib/libmmcamera_ducati.so','lib/hw/camera.msm8992.so','build.prop'] if name=='vendor' else ['lib/libcameraservice.so','app/AparatLumia/AparatLumia.apk','build.prop']
 for n,rel in enumerate(paths):
  dest=D/('extract-'+name+'-'+str(n));image_path=('/' if name=='vendor' else '/system/')+rel
  r=subprocess.run(['debugfs','-R','dump '+image_path+' '+str(dest),str(raw)],capture_output=True,text=True)
  assert dest.exists(),(image_path,r.stderr)
  expected=OUT/name/rel;assert digest(dest)==digest(expected),(name,rel)
  if rel=='build.prop':
   props=dict(line.split('=',1) for line in dest.read_text().splitlines() if '=' in line and not line.startswith('#'))
   for flag in ['wincolor','ownercolor','winlsc','winfrontlsc','winlinear','windowsgeometry','fullraw']:
    # This non-Treble product keeps these defaults in system/build.prop.
    if name=='system':assert props.get('persist.camera.talkman.'+flag)=='1',(flag,props.get('persist.camera.talkman.'+flag))
  rows.append(dict(image=name,path=image_path,sha256=digest(dest),matches_integrated_output=True));dest.unlink()
result=dict(status='PASS',files=rows,images={name:dict(sha256=digest(OUT/(name+'.img')),bytes=(OUT/(name+'.img')).stat().st_size) for name in ['system','vendor']},flashed=False)
(P/'integrated-image-verification.json').write_text(json.dumps(result,indent=2)+'\n');print('PASS: both filesystems,',len(rows),'integrated camera payloads and calibration defaults; images not flashed')
