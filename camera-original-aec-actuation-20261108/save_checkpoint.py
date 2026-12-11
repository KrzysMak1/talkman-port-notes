from pathlib import Path
import subprocess,json,hashlib,shutil,os,tarfile,datetime
P=Path(__file__).resolve().parent;R=P.parents[1];D=R/'outputs/camera-original-AEC-20261108';B=R/'$PROJECT/archiwum/aparat/wyniki/camera-manual-calibration-20261108';DEV=R/'work/android/device/msft/talkman';O=R/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>']
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=30).strip()
def sha(p):
 h=hashlib.sha256()
 with p.open('rb')as f:
  for b in iter(lambda:f.read(1048576),b''):h.update(b)
 return h.hexdigest()
def cp(src,name):
 p=D/name;p.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,p)
required=['image-validation/verification.json','private-worker-validation.json','worker-recovery.json','real-sensor-program-verification.json','public-calibration-verification.json','private-shadow-24590/independent-original-PE-comparison.json','steady-state-monitor.json']
for n in required:assert json.loads((P/n).read_text())['status']=='PASS',n
for n,token in [('final-isolated-guards.log','invalid_rejected=22'),('reply-guards.log','PASS_AEC_REPLY_GUARDS'),('final-test-worker.log','PASS_MULTI_CLIENT_ORIGINAL_WORKER'),('final-native-PE-comparison.log','PASS_ORIGINAL_PE_AEC camera 1 frames 32')]:assert token in(P/n).read_text(),n
sessions=[]
for p in sorted((P/'sessions').glob('*.json')):
 row=json.loads(p.read_text());assert row['status']=='PASS'and row['before']==row['after'];assert row['before']['boot']=='e66efaf1-df53-49ca-92c1-9c1127d3f127';sessions.append(dict(name=p.stem,**row))
state=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),AWB=sh('pidof talkman-stock-awbd'),AF=sh('pidof talkman-stock-afd'),LSC=sh('pidof talkman-stock-lscd'))
assert state['boot']=='e66efaf1-df53-49ca-92c1-9c1127d3f127'
for key in ['aecprobe','lscdiag','windiag']:assert sh('getprop persist.camera.talkman.'+key)=='0'
assert sh('getprop persist.camera.talkman.windowsae')=='2'
assert '(ro,'in sh('mount | toybox grep " /vendor "')
assert 'Active Camera Clients:\n[]'in sh('dumpsys media.camera')
image=json.loads((P/'image-validation/verification.json').read_text());assert sha(O/'vendor.img')==image['image_sha256'];assert sha(O/'system.img')==image['system_image_sha256'];assert sh('sha256sum /dev/block/mmcblk0p37').split()[0]==image['boot_sha256']
assert not D.exists();D.mkdir(mode=0o700)
for name in ['CURRENT.md','CONTINUATION.md']:cp(P/name,name)
for name in required:cp(P/name,'evidence/'+name)
for p in P.glob('*.log'):cp(p,'evidence/'+p.name)
for p in(P/'sessions').glob('*'):cp(p,'evidence/sessions/'+p.name)
for p in(DEV/'camera').rglob('*'):
 if p.is_file()and'__pycache__'not in p.parts:cp(p,'sources/device/'+str(p.relative_to(DEV)))
for n in ['AGENTS.md','.cursor/rules/talkman.mdc','device.mk','vendor.prop','extract-files.sh','sepolicy/file_contexts']:cp(DEV/n,'sources/device/'+n)
for p in P.glob('*.py'):cp(p,'sources/work/'+p.name)
for p in P.glob('*.c'):cp(p,'sources/work/'+p.name)
with tarfile.open(D/'sources/private-replay-evidence.tar.gz','w:gz')as t:
 for p in sorted(P.rglob('*')):
  if p.is_file()and'image-validation'not in p.relative_to(P).parts and'__pycache__'not in p.parts:t.add(p,arcname=P.name+'/'+str(p.relative_to(P)),recursive=False)
for repo,label in [(DEV,'device'),(R/'work/android/kernel/mmo/msm8994','kernel')]:
 for n,args in [('revision',['rev-parse','HEAD']),('status',['status','--short']),('working-tree.patch',['diff','--binary'])]:(D/'sources'/f'{label}-{n}').write_bytes(subprocess.check_output(['git','-C',str(repo),*args]))
for row in image['verified_files']:
 n=row['file'];actual=sh('sha256sum /vendor/'+n).split()[0];assert actual==(row['live_sha256']or row['sha256']);p=D/'live/vendor'/n;p.parent.mkdir(parents=True,exist_ok=True);subprocess.run(A+['pull','/vendor/'+n,str(p)],check=True,capture_output=True);assert sha(p)==actual
for row in image['owner_calibration']:
 assert sh('sha256sum /data/vendor/camera/'+row['file']).split()[0]==row['sha256'];cp(B/'live/data-vendor-camera'/row['file'],'live/data-vendor-camera/'+row['file'])
cp(O/'vendor.img','images/vendor.img')
for n in ['system.img','unchanged-live-boot-partition.img']:os.link(B/'images'/n,D/'images'/n)
rollback=[]
for n,target in [('libtalkman_windows_af.so','/vendor/lib/libtalkman_windows_af.so'),('libtalkman_windows_awb.so','/vendor/lib/libtalkman_windows_awb.so'),('talkman-stock-awbd','/vendor/bin/talkman-stock-awbd'),('talkman-stock-awb.rc','/vendor/etc/init/talkman-stock-awb.rc'),('build.prop','/vendor/build.prop')]:
 old=P/'private-before'/n;cp(old,'rollback/'+n);rollback.append(dict(name=n,target=target,installed_sha256=sh('sha256sum '+target).split()[0],restore_sha256=sha(old)))
(D/'rollback/manifest.json').write_text(json.dumps(dict(files=rollback,restore_windowsae_property='0',baseline=str(B)),indent=2)+'\n');cp(P/'rollback_five.py','rollback/rollback_five.py')
check=subprocess.run(['python',str(D/'rollback/rollback_five.py')],check=True,capture_output=True,text=True);(D/'evidence/rollback-preflight.log').write_text(check.stdout)
state.update(created_UTC=datetime.datetime.now(datetime.timezone.utc).isoformat(),baseline=str(B),validated_sessions=sessions,actual_final_AE_WB_original_PE_comparisons=64,actual_register_program_matches=57,public_LSC_floats_per_camera=884,original_AEC_live_actuation=True,complete_Windows_camera_parity=False,optical_parity_tested=False,exact_sensor_applied_frame_association=False,issued_phone_reboots=0,images_flashed=False,owner_NVM_changed=False,user_photos_changed=False,test_photographs_saved=False,planned_camera_service_restarts=True,vendor_image_sha256=image['image_sha256'],boot_sha256=image['boot_sha256'])
(D/'phone-state.json').write_text(json.dumps(state,indent=2)+'\n')
(D/'README.txt').write_text('Oryginalny regulator ekspozycji Windowsa aktywny globalnie dla obu aparatów w zwykłym AUTO.\nZakres i potwierdzone wyniki: CURRENT.md. Prywatna kalibracja tego egzemplarza; nie publikować.\n')
lines=[sha(p)+'  '+str(p.relative_to(D))for p in sorted(D.rglob('*'))if p.is_file()and p.name!='SHA256SUMS'];(D/'SHA256SUMS').write_text('\n'.join(lines)+'\n')
for line in lines:
 h,n=line.split('  ',1);assert sha(D/n)==h
assert sh('cat /proc/sys/kernel/random/boot_id')==state['boot']and sh('pidof mm-qcamera-daemon')==state['daemon']
print('PASS_IMMUTABLE_ORIGINAL_AEC_CHECKPOINT',D,'files',len(lines),'sessions',len(sessions),flush=True)
