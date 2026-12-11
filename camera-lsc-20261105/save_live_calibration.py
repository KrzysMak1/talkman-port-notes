"""Private, independently hashed rollback point of the actually tested camera.
No flashing, app data access, user photo copying or changes to the phone.
"""
from pathlib import Path
import datetime,hashlib,json,subprocess,tarfile
P=Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';O=A/'out/target/product/talkman'
D=R/'$PROJECT/archiwum/aparat/wyniki/camera-calibration-live-20261105';D.mkdir(exist_ok=True);D.chmod(0o700)
ADB=['adb','-s','<SERIAL>']
def digest(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def cp(p,rel):
 d=D/rel;d.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(['cp','--reflink=auto','--',str(p),str(d)],check=True);assert digest(p)==digest(d)
def sh(c):return subprocess.run(ADB+['shell',c],check=True,capture_output=True,text=True,timeout=45).stdout.strip()
assert json.loads((P/'integrated-image-verification.json').read_text())['status']=='PASS'
tests=json.loads((P/'global-preview-results.json').read_text())
assert len(tests)==6 and all(all(t[k] for k in ['passed','stock_lsc','stock_color','stock_linear','boot_unchanged','daemon_unchanged']) for t in tests)
state={'host_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'boot_id':sh('cat /proc/sys/kernel/random/boot_id'),
 'boot_sha256':sh('sha256sum /dev/block/mmcblk0p37').split()[0], 'daemon_pid':sh('pidof mm-qcamera-daemon'),
 'properties':{key:sh('getprop persist.camera.talkman.'+key) for key in ['wincolor','ownercolor','winlsc','winfrontlsc','winlinear','windowsgeometry','fullraw']},
 'init_services':{key:sh('getprop init.svc.'+key) for key in ['talkman-stock-lsc','talkman-stock-front-lsc']},
 'scope':'owner rear/front CCM, original dynamic LSC with original gain fallback, original AG/DG BLC, real geometry; complete Windows 3A and image parity remain unverified',
 'complete_windows_parity':False,'images_flashed':False,'phone_payloads':[]}
assert state['boot_sha256']=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
assert all(v=='1' for v in state['properties'].values());assert all(v=='running' for v in state['init_services'].values())
phone_paths=[r['target'] for r in json.loads((P/'live-installation.json').read_text())['files']]
phone_paths+=['/vendor/bin/talkman-stock-lscd','/vendor/etc/init/talkman-stock-lsc.rc','/vendor/etc/camera/windows-iq-mapped.bin','/vendor/etc/camera/windows-rear.dcc','/vendor/etc/camera/windows-front.dcc',
 '/vendor/lib/libmmcamera_isp_color_correct40.so','/vendor/lib/libactuator_talkman_bu24210_camera.so','/system/lib/libcameraservice.so',
 '/data/vendor/camera/windows-owner-parsed-nvm.bin','/data/vendor/camera/windows-owner-front-parsed-nvm.bin','/data/vendor/camera/windows-owner-rear-color.lcm','/data/vendor/camera/windows-owner-front-color.lcm']
for path in dict.fromkeys(phone_paths):
 dest=D/'installed'/path.lstrip('/');dest.parent.mkdir(parents=True,exist_ok=True)
 with dest.open('wb') as f:subprocess.run(ADB+['exec-out','cat '+path],check=True,stdout=f,stderr=subprocess.PIPE,timeout=60)
 h=digest(dest);assert sh('sha256sum '+path).split()[0]==h
 state['phone_payloads'].append({'path':path,'sha256':h,'bytes':dest.stat().st_size})
for name in ['vendor','system']:cp(O/(name+'.img'),'images/'+name+'.img')
for path in [P/'private/front-owner-nvm.bin',P/'private/front-owner-parsed-nvm.bin',R/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/proven/eaca-nvm-768bytes.bin']:
 cp(path,'owner-only/'+path.name)
excluded={'.git','.gradle','build','__pycache__','.idea','.cxx'}
for source,name in [(A/'device/msft/talkman','device-talkman-working-source.tar.gz'),(A/'vendor/msft/talkman','vendor-talkman-working-payload.tar.gz')]:
 target=D/'sources'/name;target.parent.mkdir(exist_ok=True)
 with tarfile.open(target,'w:gz') as tar:
  def clean(info):
   if any(part in excluded for part in Path(info.name).parts):return None
   if Path(info.name).suffix in ['.jks','.keystore','.key','.pem','.p12']:return None
   return info
  tar.add(source,arcname=source.name,filter=clean)
for f in P.iterdir():
 if f.is_file() and f.suffix in ['.py','.c','.h','.S','.json','.md']:cp(f,'evidence/'+f.name)
for f in (P/'original').glob('*.so'):cp(f,'rollback/'+f.name)
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'SHA256SUMS').write_text(''.join(digest(f)+'  '+str(f.relative_to(D))+'\n' for f in sorted(D.rglob('*')) if f.is_file() and f.name!='SHA256SUMS'))
print('Saved private working calibration, exact live payloads, sources and verified integrated images:',D)
