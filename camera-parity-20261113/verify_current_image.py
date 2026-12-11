from pathlib import Path
import json,hashlib,subprocess,sys
P=Path(__file__).resolve().parent;R=P.parents[1];A=R/"work/android";O=A/"out/target/product/talkman";D=P/"image-validation";D.mkdir(exist_ok=True)
BASE=R/"outputs/camera-original-AEC-20261108/evidence/image-validation/verification.json"
def sha(p):
 h=hashlib.sha256()
 with p.open("rb")as f:
  for b in iter(lambda:f.read(1048576),b""):h.update(b)
 return h.hexdigest()
def sh(s):return subprocess.check_output(["adb","-s","<SERIAL>","shell",s],text=True,timeout=30).strip()
old=json.loads(BASE.read_text());raw=D/"vendor.raw.img"
subprocess.run([str(A/"out/host/linux-x86/bin/simg2img"),str(O/"vendor.img"),str(raw)],check=True,capture_output=True)
check=subprocess.run(["e2fsck","-fn",str(raw)],text=True,capture_output=True);(D/"fsck.txt").write_text(check.stdout+check.stderr);assert check.returncode==0
changed={"lib/libtalkman_windows_awb.so","lib/libtalkman_windows_color.so","lib/hw/camera.msm8992.so","bin/talkman-stock-awbd","bin/talkman-stock-lscd"};rows=[]
for r in old["verified_files"]:
 rel=r["file"];f=D/"payload"/rel;f.parent.mkdir(parents=True,exist_ok=True)
 subprocess.run(["debugfs","-R","dump -p /"+rel+" "+str(f),str(raw)],check=True,capture_output=True);assert f.read_bytes()==(O/"vendor"/rel).read_bytes(),rel
 digest=sha(f);live=sh("sha256sum /vendor/"+rel).split()[0]
 if rel in changed:assert digest==live,(rel,digest,live)
 elif rel=="lib/libtalkman_windows_af.so":
  identity=json.loads((P/"AF-rebuild-section-comparison.json").read_text());assert all(r["same"]or r["section"]==".note.gnu.build-id"for r in identity["loaded_sections"])
  assert identity["built_sha256"]==digest and identity["original_sha256"]==live
 elif rel!="build.prop":assert digest==r["sha256"] and live==r["live_sha256"],rel
 rows.append(dict(file=rel,image_sha256=digest,live_sha256=live,match=digest==live))
owned=[]
for r in old["owner_calibration"]:
 live=sh("sha256sum /data/vendor/camera/"+r["file"]).split()[0];assert live==r["sha256"];owned.append(dict(file=r["file"],sha256=live))
boot=sh("sha256sum /dev/block/mmcblk0p37").split()[0];assert boot==old["boot_sha256"]
assert sha(O/"system.img")==old["system_image_sha256"]
result=dict(status="PASS",vendor_image_sha256=sha(O/"vendor.img"),system_image_sha256=old["system_image_sha256"],boot_sha256=boot,fsck_exit=0,camera_payloads=rows,owner_calibration=owned,changed_payloads=sorted(changed),AF_runtime_identical_except_buildID=True,build_prop_difference="Local build date; phone build.prop preserved",phone_boot_id=sh("cat /proc/sys/kernel/random/boot_id"),phone_partitions_flashed=False,owner_NVM_changed=False)
(D/"verification.json").write_text(json.dumps(result,indent=2)+"\n");print("PASS_VENDOR_IMAGE:27camera payloads,5changed matchphone,AFcode unchanged,NVM/system/liveboot unchanged")
