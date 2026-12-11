from pathlib import Path
import subprocess,time,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];rows=[];start=time.monotonic();baseline=None
for n in range(21):
 c=subprocess.check_output(A+['shell','cat /proc/sys/kernel/random/boot_id; pidof mm-qcamera-daemon; pidof talkman-stock-awbd; pidof talkman-stock-afd; pidof talkman-stock-lscd'],text=True,timeout=20).strip().splitlines()
 if baseline is None:baseline=c
 assert c==baseline,(baseline,c);rows.append(dict(elapsed=time.monotonic()-start,state=c))
 if n<20:time.sleep(3)
(P/'steady-state-monitor.json').write_text(json.dumps(dict(status='PASS',samples=rows,seconds=rows[-1]['elapsed'],phone_and_camera_restarts=False),indent=2)+'\n');print('PASS stable final phone/camera/worker PIDs for',rows[-1]['elapsed'],'seconds')
