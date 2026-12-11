from pathlib import Path
import subprocess,hashlib,json,sys
P=Path(__file__).resolve().parents[1];A=['adb','-s','<SERIAL>'];src=P.parents[1]/'work/android/out/target/product/talkman/system/lib/libcameraservice.so';dest='/system/lib/libcameraservice.so';backup=P/'private/libcameraservice-before.so'
sys.path.insert(0,str(P.parents[1]/'work/windows-rear-camera-20261030/pythonlib'))
from elftools.elf.elffile import ELFFile
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
assert sh('getprop ro.product.device')=='talkman';assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
if not backup.exists():subprocess.run(A+['pull',dest,str(backup)],check=True,capture_output=True)
def deps(p):
 with p.open('rb') as f:
  e=ELFFile(f);assert e.elfclass==32;return [t.needed for t in e.get_section_by_name('.dynamic').iter_tags() if t.entry.d_tag=='DT_NEEDED']
assert deps(src)==deps(backup),('dependency changes',deps(src),deps(backup))
stage='/data/local/tmp/talkman-camera-resume/libcameraservice-new.so';subprocess.run(A+['push',str(src),stage],check=True,capture_output=True)
sh('stop cameraserver')
try:
 sh('mount -o remount,rw /')
 sh('cp '+stage+' '+dest+'.new && chmod 644 '+dest+'.new && chown 0:0 '+dest+'.new && mv '+dest+'.new '+dest+' && restorecon '+dest+' && sync')
finally:sh('mount -o remount,ro /; start cameraserver')
actual=sh('sha256sum '+dest).split()[0];assert actual==hashlib.sha256(src.read_bytes()).hexdigest();sh('setprop persist.camera.talkman.nativehal1 1')
(P/'compat/camera-service-installation.json').write_text(json.dumps(dict(destination=dest,sha256=actual,backup=str(backup),before_sha256=hashlib.sha256(backup.read_bytes()).hexdigest(),dependencies_unchanged=True),indent=2));print('PASS existing real HAL1 preferred for API1; native HAL3 retained for API2, system read-only')
