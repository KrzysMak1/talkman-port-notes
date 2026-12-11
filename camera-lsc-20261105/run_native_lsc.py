from pathlib import Path
import subprocess,json,struct,hashlib
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=['adb','-s','<SERIAL>']
stage='/data/local/tmp/talkman-stock-lsc-nov05'
def sh(cmd):
 return subprocess.run(A+['shell',cmd],capture_output=True,text=True,check=True,timeout=30).stdout.strip()
boot=sh('cat /proc/sys/kernel/random/boot_id')
sh('mkdir -p '+stage+'; chmod 700 '+stage)
files=[(P/'test-native-stock-lsc','test'),(ROOT/'work/camera-resume-20261104/owner-color/windows-iq-mapped.bin','image.bin'),
       (ROOT/'work/local-resources/extracted/windows-camera-dsp/dcc/0AEACA05.dcc','profile.dcc'),
       (ROOT/'work/camera-resume-20261104/nvm/original-parsed-nvm.bin','owner-nvm.bin')]
for source,name in files:
 subprocess.run(A+['push',str(source),stage+'/'+name],capture_output=True,check=True,timeout=30)
sh('chmod 700 '+stage+'/test')
r=subprocess.run(A+['shell',stage+'/test '+stage+'/image.bin '+stage+'/profile.dcc '+stage+'/owner-nvm.bin '+stage+'/native-results.bin'],
                 capture_output=True,text=True,timeout=45)
(P/'native-phone.log').write_text(r.stdout+r.stderr)
assert r.returncode==0,(r.returncode,r.stdout[-1800:],r.stderr)
assert 'PASS_NATIVE_ORIGINAL_LSC' in r.stdout,r.stdout
raw=subprocess.run(A+['exec-out','cat '+stage+'/native-results.bin'],capture_output=True,check=True,timeout=30).stdout
(P/'native-results.bin').write_bytes(raw)
assert struct.unpack_from('<6I',raw)==(0x3143534c,1,11,17,13,4)
want=json.loads((P/'per-frame-original-fixtures.json').read_text())
offset=32
for row in want:
 cct,gain,lux,scale=struct.unpack_from('<IIff',raw,offset);offset+=16
 assert (cct,gain,lux)==(row['cct'],row['gain_q8'],row['lux'])
 assert struct.pack('<f',scale)==struct.pack('<f',row['scale'])
 for name in ['R','Gr','Gb','B']:
  data=raw[offset:offset+884];offset+=884
  expected=struct.pack('<221f',*row['channels'][name]['values'])
  assert data==expected,(cct,gain,lux,name)
assert offset==len(raw)
assert sh('cat /proc/sys/kernel/random/boot_id')==boot,'phone rebooted during isolated math'
proof=dict(status='PASS',native_ARM_vs_original_Unicorn='all float32 bits identical',
           frames=len(want),gain_samples=11*4*221,boot_unchanged=True,boot_id=boot,
           real_sensor_capture=False,camera_or_boot_files_changed=False,
           SHA256=hashlib.sha256(raw).hexdigest())
(P/'native-vs-unicorn-frames.json').write_text(json.dumps(proof,indent=2)+'\n')
print('PASS original native Windows per-frame LSC on phone:',len(want),'frames;',11*4*221,'gains bit-identical; no camera files changed')
