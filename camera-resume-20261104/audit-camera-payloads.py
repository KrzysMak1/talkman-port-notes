from pathlib import Path
import subprocess,hashlib,json,shlex
P=Path(__file__).resolve().parent;ROOT=P.parents[1];OUT=ROOT/'work/android/out/target/product/talkman';A=['adb','-s','<SERIAL>'];paths=[]
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=40).stdout.strip()
found=sh('ls /vendor/lib/libmmcamera* /vendor/lib/libchromatix* /vendor/lib/libactuator* /vendor/lib/libmmjpeg_interface.so /vendor/lib/libtalkman* /vendor/lib/hw/camera.msm8992.so /vendor/bin/mm-qcamera-daemon /system/lib/libcameraservice.so')
paths=sorted(set(found.splitlines()));lines=sh(shlex.join(['sha256sum',*paths])).splitlines();hashes={line.split(None,1)[1].strip():line.split()[0] for line in lines}
rows=[]
for phone in paths:
 local=OUT/phone.removeprefix('/');actual=hashlib.sha256(local.read_bytes()).hexdigest() if local.exists() else None
 source=ROOT/'work/android/vendor/msft/talkman/proprietary'/phone.removeprefix('/')
 sha_source=hashlib.sha256(source.read_bytes()).hexdigest() if source.exists() else None
 row=dict(phone=phone,phone_sha256=hashes[phone],build_sha256=actual,build_matches_phone=actual==hashes[phone],source=str(source) if source.exists() else None,source_matches_phone=sha_source==hashes[phone] if sha_source else None)
 rows.append(row)
(P/'camera-payload-audit.json').write_text(json.dumps(rows,indent=2));bad=[r for r in rows if not r['build_matches_phone']]
print('Audited',len(rows),'actual camera payloads; build mismatches',len(bad))
for r in bad:print(json.dumps(r))
