from pathlib import Path
import subprocess,time,concurrent.futures,json
P=Path(__file__).resolve().parent;A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-aec-20261108/'
def sh(s):return subprocess.run(A+['shell',s],capture_output=True,text=True,timeout=25,check=True).stdout.strip()
rows=[]
for profile in [0,1]:
 socket='/data/vendor/camera/talkman-awb-test-aec-'+str(profile)+'.sock'
 sh('rm -f '+socket)
 process=subprocess.Popen(A+['shell',remote+'test-awbd '+socket+' '+str(profile)],stdout=(P/f'private-worker-{profile}.log').open('w'),stderr=subprocess.STDOUT)
 try:
  for _ in range(50):
   if sh('test -S '+socket+' && echo READY || true')=='READY':break
   time.sleep(.1)
  def run(protocol):
   req=('requests-'if protocol=='ae'else'wb-requests-')+str(profile)+'.bin';out='socket-'+protocol+'-'+str(profile)+'.bin'
   result=sh(remote+'socket_replay '+socket+' '+remote+req+' '+remote+out+(' 128760 280'if protocol=='ae'else' 128596 132'))
   subprocess.run(A+['pull',remote+out,str(P/out)],capture_output=True,check=True);return result
  with concurrent.futures.ThreadPoolExecutor(2)as pool:results=list(pool.map(run,['ae','wb']))
  assert (P/f'socket-ae-{profile}.bin').read_bytes()==(P/f'replies-{profile}.bin').read_bytes()
  # The unmodified isolated WB executable provides an independent native WB baseline.
  subprocess.run(A+['push',str(P.parent/'camera-wb-presets-20261107/test_original_awb'),remote+'test-original-wb'],capture_output=True,check=True)
  print(sh(remote+'test-original-wb '+str(profile)+' '+remote+f'wb-requests-{profile}.bin '+remote+f'wb-baseline-{profile}.bin'),flush=True)
  subprocess.run(A+['pull',remote+f'wb-baseline-{profile}.bin',str(P/f'wb-baseline-{profile}.bin')],capture_output=True,check=True)
  assert (P/f'socket-wb-{profile}.bin').read_bytes()==(P/f'wb-baseline-{profile}.bin').read_bytes()
  rows.append(dict(profile=profile,simultaneous_AE_WB=True,AE_exact=True,WB_unchanged=True));print('PASS_MULTI_CLIENT_ORIGINAL_WORKER',profile,results,flush=True)
 finally:
  sh("pkill -f '^"+remote+'test-awbd '+socket+"' || true");process.wait(timeout=5)
(P/'private-worker-validation.json').write_text(json.dumps(dict(status='PASS',cases=rows,hardware_access=False),indent=2)+'\n')
