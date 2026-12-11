from pathlib import Path
import subprocess,hashlib,json,datetime
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];private=P/'private';rows=[]
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,check=True,timeout=35).stdout.strip()
for manifest in ['final-installed-files.json','original-ACDB-verification.json','phone-ADSP-verification.json']:
 source=Path('$PROJECT/archiwum/windows/windows-microphone-20261104')/manifest;data=json.loads(source.read_text());print(manifest,'records',len(data),flush=True)
 if manifest=='final-installed-files.json':
  for row in data:
   actual=sh('sha256sum '+row['phone']).split()[0];assert actual==row['sha256'],row['phone'];rows.append(dict(path=row['phone'],sha256=actual,audio_preserved=True))
 if manifest=='original-ACDB-verification.json':
  for row in data:
   dest='/system/etc/acdbdata/'+row['name'];actual=sh('sha256sum '+dest).split()[0];assert actual==row['sha256'];rows.append(dict(path=dest,sha256=actual,original_Windows_identical=True))
(P/'audio-preservation.json').write_text(json.dumps(rows,indent=2))
boot='/dev/block/bootdevice/by-name/boot';bsha=sh('sha256sum '+boot).split()[0];assert bsha=='568229f527d2ca23d0f0c3ccd2d7542f6f1076c70515c2a696ddd4aed5ad27fe',bsha
vendor='/dev/block/bootdevice/by-name/vendor';before=sh('sha256sum '+vendor).split()[0];target=private/'vendor-camera-current.img';subprocess.run(A+['pull',vendor,str(target)],capture_output=True,check=True,timeout=90);digest=hashlib.sha256(target.read_bytes()).hexdigest();after=sh('sha256sum '+vendor).split()[0];assert before==digest==after
(P/'vendor-final-backup.json').write_text(json.dumps(dict(path=str(target),bytes=target.stat().st_size,sha256=digest,readback_verified=True,boot_unchanged_sha256=bsha,host=datetime.datetime.now().astimezone().isoformat()),indent=2))
print('PASS audio files/ACDB retained; boot unchanged; full current vendor block backed up and independently readback verified',flush=True)
