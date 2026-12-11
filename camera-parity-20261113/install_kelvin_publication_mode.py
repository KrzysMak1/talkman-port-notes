from pathlib import Path
import subprocess, hashlib, json, time
P=Path(__file__).resolve().parent;R=P.parents[1];A=["adb","-s","<SERIAL>"]
def sh(s):return subprocess.check_output(A+["shell",s],text=True,timeout=25).strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
target="/vendor/lib/libtalkman_windows_awb.so";old=P/"before-kelvin-publication-mode/libtalkman_windows_awb.so";old.parent.mkdir(mode=0o700,exist_ok=True);assert not old.exists();subprocess.run(A+["pull",target,str(old)],check=True,capture_output=True);new=R/"work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_awb.so";stage="/data/local/tmp/parity-awb-publication-mode-20261113"
assert sh("id -u")=="0"
assert sh("sha256sum "+target).split()[0]==sha(old)
assert "Active Camera Clients:\n[]" in sh("dumpsys media.camera")
boot=sh("cat /proc/sys/kernel/random/boot_id");before=sh("pidof mm-qcamera-daemon")
sh("mkdir -p "+stage)
for file,suffix in [(old,"old"),(new,"new")]:
 subprocess.run(A+["push",str(file),stage+"/"+suffix],check=True,capture_output=True)
 assert sh("sha256sum "+stage+"/"+suffix).split()[0]==sha(file)
sh("am force-stop org.lineageos.lumiacameracheck")
sh("am force-stop org.lineageos.lumiacamera")
sh("stop cameraserver");sh("stop qcamerasvr");time.sleep(.3)
try:
 sh("mount -o remount,rw /vendor")
 try:
  sh("cp "+stage+"/new "+target+".new && chmod 0644 "+target+".new && chown 0:0 "+target+".new && chcon u:object_r:vendor_file:s0 "+target+".new && mv "+target+".new "+target)
  assert sh("sha256sum "+target).split()[0]==sha(new)
 except BaseException:
  sh("cp "+stage+"/old "+target+" && chmod 0644 "+target+" && chown 0:0 "+target+" && chcon u:object_r:vendor_file:s0 "+target)
  raise
 sh("sync")
finally:
 sh("mount -o remount,ro /vendor");sh("start qcamerasvr");sh("start cameraserver")
assert sh("cat /proc/sys/kernel/random/boot_id")==boot
(P/"kelvin-publication-mode-installation.json").write_text(json.dumps(dict(status="PASS",target=target,previous=sha(old),installed=sha(new),boot=boot,daemon_before=before,daemon_after=sh("pidof mm-qcamera-daemon"),whole_phone_reboot=False,partitions_flashed=False),indent=2)+"\n")
print("PASS_INSTALL_AWB_LOCK",sha(new))
