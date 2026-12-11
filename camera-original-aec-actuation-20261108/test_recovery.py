from pathlib import Path
import subprocess,time,json,sys
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>']
def sh(c):return subprocess.check_output(A+['shell',c],text=True,timeout=20).strip()
workers=sh('pidof talkman-stock-awbd').split();pid=None
for p in workers:
 assert p.isdecimal()
 if 'windows-awb-rear.sock'in sh('cat /proc/'+p+'/cmdline'):pid=p
assert pid
log=P/'sessions/final-worker-recovery.log';output=(P/'worker-recovery-run.log').open('w')
proc=subprocess.Popen([sys.executable,str(P/'run_session.py'),'final-worker-recovery','0','LensCheckActivity','--es','steps',','.join(['read']*12),'--es','preview','640x480','--ez','buffers','true'],stdout=output,stderr=subprocess.STDOUT)
try:
 for _ in range(160):
  if log.exists()and'ORIGINAL_AEC_APPLIED'in log.read_text():break
  if proc.poll()is not None:raise RuntimeError('camera ended before fault check')
  time.sleep(.1)
 else:raise RuntimeError('no original AEC')
 sh('kill -STOP '+pid);time.sleep(1.5)
 assert 'route=native reason=5'in log.read_text(),log.read_text()[-3000:]
finally:sh('kill -CONT '+pid)
assert proc.wait(timeout=35)==0
text=log.read_text();at=text.index('route=native reason=5',text.index('ORIGINAL_AEC_APPLIED'))
assert 'route=original reason=0'in text[at:];assert 'ORIGINAL_AEC_APPLIED'in text[at:]
assert sh('pidof talkman-stock-awbd').split()==workers
(P/'worker-recovery.json').write_text(json.dumps(dict(status='PASS',test='briefly paused original math service; native AUTO fallback then original AEC resumed',pause_seconds=1.5,worker_pids_unchanged=True,whole_phone_reboot=False,photos_saved=False),indent=2)+'\n');print('PASS_ORIGINAL_AEC_RECOVERY native fallback and automatic resume')
