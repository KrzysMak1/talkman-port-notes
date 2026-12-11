"""Replace only the validated bridge; preserve full pre-AWB rollback."""
import hashlib,json,pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];target='/vendor/lib/libtalkman_windows_awb.so';source=R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_awb.so';remote='/data/local/tmp/talkman-original-wb-consumers-20261107/install'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=20).strip()
digest=hashlib.sha256(source.read_bytes()).hexdigest();old=sh('sha256sum '+target).split()[0];assert old!=digest
boot=sh('cat /proc/sys/kernel/random/boot_id');before=sh('pidof mm-qcamera-daemon');name='helper-'+old+'.so'
backup=P/'private'/name
if not backup.exists():subprocess.run(A+['pull',target,str(backup)],check=True)
assert hashlib.sha256(backup.read_bytes()).hexdigest()==old
subprocess.run(A+['push',str(source),remote+'/helper.new'],check=True);assert sh('sha256sum '+remote+'/helper.new').split()[0]==digest
sh('am force-stop org.lineageos.lumiacameracheck; am force-stop org.lineageos.lumiacamera; stop cameraserver; stop qcamerasvr');time.sleep(.3)
try:
 sh('mount -o remount,rw /vendor')
 sh('cp '+remote+'/helper.new '+target+'.new && chown 0:0 '+target+'.new && chmod 0644 '+target+'.new && chcon u:object_r:vendor_file:s0 '+target+'.new && mv '+target+'.new '+target)
 assert sh('sha256sum '+target).split()[0]==digest
 sh('setprop persist.camera.talkman.windowsawb 1; sync')
finally:sh('mount -o remount,ro /vendor; start qcamerasvr; start cameraserver')
time.sleep(1);assert sh('cat /proc/sys/kernel/random/boot_id')==boot
reports=P/'helper-installations.json';rows=json.loads(reports.read_text())if reports.exists()else[]
rows.append(dict(status='PASS',sha256=digest,previous=old,boot=boot,daemon_before=before,daemon_after=sh('pidof mm-qcamera-daemon'),enabled=True,images_flashed=False));reports.write_text(json.dumps(rows,indent=2)+'\n')
print('PASS bridge enabled globally; boot unchanged')
