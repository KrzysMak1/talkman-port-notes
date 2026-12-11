from pathlib import Path
import subprocess,json,struct
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(c):return subprocess.check_output(A+['shell',c],text=True,timeout=20).strip()
pid=sh('pidof mm-qcamera-daemon');D=P/('private-shadow-'+pid);D.mkdir(mode=0o700,exist_ok=True)
sh('setprop persist.camera.talkman.aecprobe 0')
for profile in [0,1]:
 paths=sh(f'find /data/vendor/camera -maxdepth 1 -name aec-original-{pid}-camera{profile}-\\*.bin').splitlines();qs=[];rs=[]
 for path in sorted(paths,key=lambda s:int(s.rsplit('-',1)[1].split('.')[0])):
  file=D/Path(path).name;subprocess.run(A+['pull',path,str(file)],capture_output=True,check=True);b=file.read_bytes();assert len(b)==129040;qs.append(b[:128760]);rs.append(b[128760:])
 if not qs:continue
 (D/f'requests-{profile}.bin').write_bytes(b''.join(qs));(D/f'replies-{profile}.bin').write_bytes(b''.join(rs));print('CAPTURE',profile,len(qs))
print(D)
