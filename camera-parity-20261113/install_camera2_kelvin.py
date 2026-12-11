from pathlib import Path
import subprocess,hashlib,json,time
P=Path(__file__).resolve().parent;R=P.parents[1];A=["adb","-s","<SERIAL>"];OUT=R/"work/android/out/target/product/talkman/vendor";B=P/"before-camera2-kelvin";B.mkdir(mode=0o700,exist_ok=True);remote="/data/local/tmp/parity-camera2-kelvin-install-20261113"
def sh(s):return subprocess.check_output(A+["shell",s],text=True,timeout=25).strip()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert json.loads((P/"kelvin-native-vs-original.json").read_text())["status"]=="PASS"
assert json.loads((P/"kelvin-socket-tests.json").read_text())["status"]=="PASS"
assert json.loads((P/"kelvin-color-native-vs-original.json").read_text())["status"]=="PASS"
assert "Active Camera Clients:\n[]" in sh("dumpsys media.camera")
boot=sh("cat /proc/sys/kernel/random/boot_id");rows=[];sh("mkdir -p "+remote)
for rel in ["lib/libtalkman_windows_awb.so","lib/libtalkman_windows_color.so","bin/talkman-stock-lscd","lib/hw/camera.msm8992.so"]:
 target="/vendor/"+rel;name=Path(rel).name;old=B/name;new=OUT/rel
 assert not old.exists(),old
 subprocess.run(A+["pull",target,str(old)],check=True,capture_output=True)
 for path,suffix in [(old,".old"),(new,".new")]:
  subprocess.run(A+["push",str(path),remote+"/"+name+suffix],check=True,capture_output=True)
  assert sh("sha256sum "+remote+"/"+name+suffix).split()[0]==sha(path)
 rows.append(dict(target=target,previous=sha(old),installed=sha(new),staged=remote+"/"+name,mode="0755" if rel.startswith("bin/") else "0644"))
for cmd in ["am force-stop org.lineageos.lumiacameracheck","am force-stop org.lineageos.lumiacamera","stop cameraserver","stop qcamerasvr","stop talkman-stock-awb-rear","stop talkman-stock-awb-front","stop talkman-stock-lsc","stop talkman-stock-front-lsc"]:sh(cmd)
time.sleep(.3)
def replace(row,suffix):
 t=row["target"];sh("cp "+row["staged"]+suffix+" "+t+".parity-new && chmod "+row["mode"]+" "+t+".parity-new && chown 0:0 "+t+".parity-new && chcon u:object_r:vendor_file:s0 "+t+".parity-new && mv "+t+".parity-new "+t)
try:
 sh("mount -o remount,rw /vendor")
 try:
  for row in rows:replace(row,".new");assert sh("sha256sum "+row["target"]).split()[0]==row["installed"]
 except BaseException:
  for row in rows:replace(row,".old")
  raise
 sh("sync")
finally:
 sh("mount -o remount,ro /vendor")
 for cmd in ["start talkman-stock-lsc","start talkman-stock-front-lsc","start talkman-stock-awb-rear","start talkman-stock-awb-front","start qcamerasvr","start cameraserver"]:sh(cmd)
assert sh("cat /proc/sys/kernel/random/boot_id")==boot
(P/"camera2-kelvin-installation.json").write_text(json.dumps(dict(status="PASS",files=rows,boot=boot,daemon=sh("pidof mm-qcamera-daemon"),whole_phone_reboot=False,partitions_flashed=False),indent=2)+"\n")
print("PASS_KELVIN_INSTALL four files, no whole-phone reboot")
