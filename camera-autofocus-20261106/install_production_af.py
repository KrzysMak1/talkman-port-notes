"""Install exact ROM-built AF helper/worker/init file, no image flash/reboot."""
import hashlib,json,pathlib,re,shlex,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];OUT=R/'work/android/out/target/product/talkman/vendor'
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-calibration-20261106/af-production'
def sh(s):return subprocess.run(A+['shell',s],check=True,capture_output=True,text=True,timeout=35).stdout.strip()
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert json.loads((P/'original-af-live-validation.json').read_text())['status']=='PASS'
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
assert sh('sha256sum /vendor/lib/libmmcamera2_q3a_core.so').split()[0]=='f02935f2be480fa39fbc05c0ee957246297bcebcce7dc34725e2b1f7630e2ad3'
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; setprop persist.camera.talkman.windowsaf 0')
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
previous=P/'original-af-production-installation.json'
if previous.exists():
 pid=int(json.loads(previous.read_text())['worker_pid']);expected='/vendor/bin/talkman-stock-afd'
else:
 log=sh('cat /data/local/tmp/talkman-calibration-20261106/af-live-test/phone-worker.log');pid=int(re.search(r'READY pid=(\d+)',log)[1]);expected='/af-live-test/original-af-worker'
assert expected in sh('cat /proc/'+str(pid)+'/cmdline')
sh('kill -TERM '+str(pid));sh('mkdir -p '+remote)
files=[('lib/libtalkman_windows_af.so',644,'vendor_file'),('bin/talkman-stock-afd',755,'camera_exec'),('etc/init/talkman-stock-af.rc',644,'vendor_file')]
for relative,mode,context in files:
 source=OUT/relative;stage=remote+'/'+source.name
 subprocess.run(A+['push',str(source),stage],check=True,capture_output=True)
 assert sh('sha256sum '+stage).split()[0]==digest(source)
sh('stop cameraserver; stop qcamerasvr')
try:
 for _ in range(40):
  if sh('getprop init.svc.cameraserver; getprop init.svc.qcamerasvr').splitlines()==['stopped','stopped']:break
  time.sleep(.1)
 else:raise RuntimeError('services did not stop')
 sh('mount -o remount,rw /vendor')
 for relative,mode,context in files:
  source=OUT/relative;stage=remote+'/'+source.name;target='/vendor/'+relative;temp=target+'.af-new'
  sh(' && '.join(['cp '+stage+' '+temp,'chmod '+str(mode)+' '+temp,'chown 0:0 '+temp,'chcon u:object_r:'+context+':s0 '+temp,'mv '+temp+' '+target]))
  assert sh('sha256sum '+target).split()[0]==digest(source)
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
sh('setsid /vendor/bin/talkman-stock-afd /data/vendor/camera/windows-af.sock > '+remote+'/worker.log 2>&1 < /dev/null &')
for _ in range(60):
 log=sh('cat '+remote+'/worker.log');match=re.search(r'READY pid=(\d+)',log)
 if match:pid=int(match[1]);break
 time.sleep(.1)
else:raise RuntimeError('ROM-built worker failed: '+log)
assert re.search(r'^Uid:\s+1006\s',sh('cat /proc/'+str(pid)+'/status'),re.M)
sh('setprop persist.camera.talkman.windowsaf 1')
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
assert before['boot']==after['boot']
(P/'original-af-production-installation.json').write_text(json.dumps(dict(installed=True,enabled=True,phone_before=before,phone_after=after,worker_pid=pid,worker_uid=1006,payloads={'/vendor/'+r:digest(OUT/r) for r,_,_ in files},init_file_installed=True,init_autostart_boot_tested=False,current_worker_launched_without_reboot=True,no_images_flashed=True),indent=2)+'\n')
print('Installed exact ROM-built AF helper, worker and init configuration. Camera UID worker',pid,'enabled; phone boot unchanged.')
