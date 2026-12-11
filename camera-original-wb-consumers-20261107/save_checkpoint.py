"""Immutable complete camera source/payload/evidence checkpoint, read-only phone."""
import pathlib,json,subprocess,hashlib,shutil,tarfile,os
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];POST=R/'$PROJECT/archiwum/aparat/camera-original-wb-postboot-20261107';D=R/'outputs/camera-original-wb-consumers-20261107';BASE=R/'outputs/camera-wb-presets-20261107';OUT=R/'work/android/out/target/product/talkman';DEV=R/'work/android/device/msft/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=35).strip()
def digest(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for b in iter(lambda:f.read(1024*1024),b''):h.update(b)
 return h.hexdigest()
def cp(p,n):
 dest=D/n;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
reports=['original-WB-color-native-vs-Windows.json','original-full-WB-color-gains.json','original-AWB-CCT-LSC-native-vs-Windows.json','mixed-protocol-transport.json','worker-runtime-identity.json','public-calibration-verification.json','public-preset-delivery.json','live-validation.json','extended-validation.json','camera1-and-jpeg.json','installation.json','persistent-boot.json','image-validation/verification.json']
postreports=['public-calibration-verification.json','live-validation.json','camera1-and-jpeg.json']
for r in reports:assert json.loads((P/r).read_text())['status']=='PASS',r
for r in postreports:assert json.loads((POST/r).read_text())['status']=='PASS',r
assert 'PASS_APPLIED_WB'in(P/'history-guards.log').read_text()and'delayed_original_update_matched=true'in(P/'history-guards.log').read_text()
boot=json.loads((P/'persistent-boot.json').read_text());before,after=boot['before'],boot['after'];assert boot['planned_reboots']==1
pre=json.loads((P/'live-validation.json').read_text())['phone'];assert pre['boot']==before['boot']and pre['daemon']==before['daemon']and pre['worker']==before['AF']
post=json.loads((POST/'live-validation.json').read_text())['phone'];assert post['boot']==after['boot']and post['daemon']==after['daemon']and post['worker']==after['AF']
now=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AF=sh('pidof talkman-stock-afd'),AWB=sh('pidof talkman-stock-awbd'),LSC=sh('pidof talkman-stock-lscd'));assert now==after,(now,after)
for name in ['windowsawb','winlsc','wincolor']:assert sh('getprop persist.camera.talkman.'+name)=='1'
for name in ['windiag','lscdiag']:assert sh('getprop persist.camera.talkman.'+name)=='0'
for name in ['talkman-stock-af','talkman-stock-awb-rear','talkman-stock-awb-front','talkman-stock-lsc','talkman-stock-front-lsc']:assert sh('getprop init.svc.'+name)=='running'
assert '(ro,'in sh('mount | toybox grep " /vendor "')and not sh('pidof gdbserver || true')and'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
monitors=[]
for root,label,state,minimum in [(P,'final-monitor',before,150),(POST,'postboot-monitor',after,70)]:
 samples=json.loads((root/f'private/{label}/states.json').read_text());assert len(samples)>minimum
 expected=[state['daemon'],state['AF'],state['AWB'],state['LSC']]
 assert all(x['returncode']==0 and x['state'].splitlines()[0]==state['boot']and x['state'].splitlines()[2:]==expected for x in samples),(label,expected)
 for file in ['logcat.txt','kernel.txt']:
  text=(root/f'private/{label}'/file).read_text();assert not any(s in text for s in ['Fatal signal','FATAL EXCEPTION','Kernel panic']),(label,file)
 monitors.append(dict(label=label,samples=len(samples),seconds=samples[-1]['elapsed'],unplanned_restart_observed=False))
image=json.loads((P/'image-validation/verification.json').read_text());assert digest(OUT/'vendor.img')==image['image_sha256']and digest(OUT/'system.img')==image['system_image_sha256']
rows=json.loads((P/'installation.json').read_text())['files'];updates=json.loads((P/'helper-installations.json').read_text())
for row in rows:
 if row['file']=='lib/libtalkman_windows_awb.so':row['installed']=updates[-1]['sha256']
 assert sh('sha256sum '+row['target']).split()[0]==row['installed']
(P/'private/rollback/manifest.json').write_text(json.dumps(dict(files=rows),indent=2)+'\n')
assert not D.exists();D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in reports:cp(P/name,'evidence/'+name)
for name in postreports:cp(POST/name,'evidence/postboot/'+name)
for root,prefix in [(P,'evidence'),(POST,'evidence/postboot')]:
 for file in root.glob('*.log'):cp(file,prefix+'/'+file.name)
 for file in(root/'private').rglob('*'):
  if file.is_file()and file.suffix in ['.log','.json','.txt','.bin']and file.name=='public-lsc.bin' or file.is_file()and file.suffix in ['.log','.json','.txt']:
   cp(file,prefix+'/private/'+str(file.relative_to(root/'private')))
for directory in ['camera/windows_awb','camera/windows_af','camera/windows_color','camera/windows_lsc','camera/sensors','camera/compat','camera/QCamera2']:
 for file in(DEV/directory).rglob('*'):
  if file.is_file()and'__pycache__'not in file.parts:cp(file,'sources/device/'+str(file.relative_to(DEV)))
for name in ['AGENTS.md','device.mk','vendor.prop','sepolicy/file_contexts','extract-files.sh','changes.md']:cp(DEV/name,'sources/device/'+name)
probe=R/'work/camera-resume-20261104/probe'
for file in probe.glob('*.java'):cp(file,'sources/diagnostic/'+file.name)
for name in ['build.py','AndroidManifest.xml','out/LumiaLensCheck.apk']:cp(probe/name,'sources/diagnostic/'+name)
apk=sh('pm path org.lineageos.lumiacameracheck').removeprefix('package:');assert sh('sha256sum '+apk).split()[0]==digest(probe/'out/LumiaLensCheck.apk')
for repo,label in [(DEV,'device'),(R/'work/android/kernel/mmo/msm8994','kernel')]:
 for name,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:(D/'sources'/f'{label}-{name}').write_bytes(subprocess.check_output(['git','-C',str(repo),*args]))
with tarfile.open(D/'sources/full-WB-consumers-work.tar.gz','w:gz')as tar:
 def keep(info):return None if'__pycache__'in pathlib.Path(info.name).parts or'image-validation'in pathlib.Path(info.name).parts else info
 for root in [P,POST]:tar.add(root,arcname=root.name,filter=keep)
payload=[]
for row in image['verified_files']:
 if row['file']=='build.prop':continue
 target='/vendor/'+row['file'];sha=sh('sha256sum '+target).split()[0];assert sha==row['live_sha256']
 dest=D/'live/vendor'/row['file'];dest.parent.mkdir(parents=True,exist_ok=True);subprocess.run(A+['pull',target,str(dest)],check=True,capture_output=True);assert digest(dest)==sha
 payload.append(dict(file=row['file'],sha256=sha,build_sha256=row['sha256']))
for row in image['owner_calibration']:
 assert sh('sha256sum /data/vendor/camera/'+row['file']).split()[0]==row['sha256'];cp(BASE/'live/data-vendor-camera'/row['file'],'live/data-vendor-camera/'+row['file'])
cp(OUT/'vendor.img','images/vendor.img')
for name in ['system.img','unchanged-live-boot-partition.img']:os.link(BASE/'images'/name,D/'images'/name)
boot_hash=sh('sha256sum /dev/block/mmcblk0p37').split()[0];assert boot_hash==digest(D/'images/unchanged-live-boot-partition.img')=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe'
shutil.copytree(P/'private/rollback',D/'rollback')
state=dict(**now,payloads=payload,boot_sha256=boot_hash,base_checkpoint=str(BASE),AWB_protocol=2,AWB_snapshot_version=1,AWB_history_entries=32,AWB_history_freshness_us=250000,AF_protocol=4,original_AWB_cases_in_base=528,full_original_color_cases=40,full_LSC_cases=52,actual_public_LSC_floats_per_camera=884,public_LSC_verified_before_and_after_reboot=True,real_final_preboot_cases=21,real_postboot_cases=11,planned_normal_reboots=1,monitors=monitors,diagnostic_version=21,images_flashed=False,owner_NVM_changed=False,photographs_saved=False,complete_Windows_parity=False,optical_parity_tested=False,exact_applied_frame_association=False,unbound_AWB_state_byte='Original source+0x70 becomes CResults WB+0x44; not read by48fef8. Constructor default retained and differences explicitly recorded in gain fixtures.')
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Oryginalne dane balansu bieli w globalnej korekcji kolorów i winietowania obu aparatów.\nRzeczywiste mapy Camera2 są zgodne bajt w bajt z oryginalnym kodem Windows przed i po restarcie.\nCURRENT.md opisuje wynik i ograniczenia. CONTINUATION.md umożliwia kontynuację.\nŹródła, próby, obrazy i poprzednie pliki do przywrócenia znajdują się w podkatalogach.\nPełnego 1:1 całego aparatu jeszcze nie osiągnięto. Prywatne archiwum — nie publikować.\n')
manifest=[digest(f)+'  '+str(f.relative_to(D))for f in sorted(D.rglob('*'))if f.is_file()and f.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(manifest)+'\n')
for line in manifest:
 sha,name=line.split('  ',1);assert digest(D/name)==sha
assert sh('cat /proc/sys/kernel/random/boot_id')==now['boot']and sh('pidof mm-qcamera-daemon')==now['daemon']
print(D);print('PASS',len(manifest),'checksummed files;40 exact full-WB color cases;52 exact LSC cases;21+11 real cases; original public884-float maps before/after reboot; no flash/NVM changes')
