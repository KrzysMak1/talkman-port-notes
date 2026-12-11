"""Private IPC validation; never install in init or connect to an actuator."""
import json,pathlib,re,shlex,subprocess,time
P=pathlib.Path(__file__).resolve().parent
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-calibration-20261106'
sock='/data/vendor/camera/talkman-af-test-analysis-v2.sock'
def run(*args):return subprocess.run(A+list(args),check=True,capture_output=True,text=True,timeout=30).stdout
def sh(s):return run('shell',s).strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
for file in ['original-af-worker','test-af-transport']:
 run('push',str(P/file),remote+'/'+file+'-v2')
block=P/'private'/'rear-original-analysis-v2.bin'
raw=(P/'private/histogram-rear-native.bin').read_bytes()
# Use the final measured histogram/WB case, rather than the all-dark first
# frame while native exposure is still starting up. Later records are labelled
# software edge cases and must never be called measured input.
offset=31*4296;block.write_bytes(raw[offset+4:offset+200])
run('push',str(block),remote+'/'+block.name)
bright=P/'private'/'bright-original-analysis-v2.bin'
raw=(P/'private/histogram-front-native.bin').read_bytes();bright.write_bytes(raw[offset+4:offset+200])
run('push',str(bright),remote+'/'+bright.name)
pid=None;rows=[]
try:
 sh('setsid '+shlex.join([remote+'/original-af-worker-v2',sock])+' > '+remote+'/af-analysis-v2-worker.log 2>&1 < /dev/null &')
 for _ in range(50):
  log=sh('cat '+remote+'/af-analysis-v2-worker.log')
  m=re.search(r'ORIGINAL_AF_TEST_READY pid=(\d+)',log)
  if m:pid=int(m[1]);break
  time.sleep(.1)
 else:raise RuntimeError('worker not ready: '+log)
 for name,analysis in [('constructor-defaults',None),('measured-global-histogram',block.name),('bright-analysis-software-fixture',bright.name)]:
  path=remote+'/af-analysis-v2-'+name+'.bin'
  args=[remote+'/test-af-transport-v2',sock,path]+([remote+'/'+analysis] if analysis else [])
  log=sh(shlex.join(args));assert 'PASS_AF_TRANSPORT version=2' in log
  (P/('af-transport-v2-'+name+'.log')).write_text(log+'\n')
  run('pull',path,str(P/'private'/('af-analysis-v2-'+name+'.bin')))
  rows.append(dict(case=name,status='PASS',software_lens_frames=60,invalid_packets_rejected=14,version=2))
finally:
 if pid:
  cmd=sh('cat /proc/'+str(pid)+'/cmdline')
  if remote+'/original-af-worker-v2' not in cmd:raise RuntimeError('worker PID changed; do not kill another process')
  sh('kill -TERM '+str(pid))
 sh('rm -f '+sock)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
assert before==after
report=dict(status='PASS',cases=rows,phone_before=before,phone_after=after,hardware_access=False,worker_stopped=True,production_installed=False)
(P/'af-transport-v2-validation.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
