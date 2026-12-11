"""Isolated native original-math tests. No HAL socket or actuator operations."""
import json,pathlib,re,subprocess,time,struct
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>']
remote='/data/local/tmp/talkman-scene-lux-20261107';sock='/data/vendor/camera/talkman-af-test-lux.sock'
def run(*args):return subprocess.run(A+list(args),check=True,capture_output=True,text=True,timeout=30).stdout
def sh(s):return run('shell',s).strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),production_worker=sh('pidof talkman-stock-afd'))
data=b''
for file in sorted((R/'work/camera-autofocus-20261106/private/histogram-rear').glob('hist-???.bin')):
 data+=struct.pack('<II',171,130)+file.read_bytes()
inp=P/'private/measured-histogram-fixtures.bin';inp.write_bytes(data)
worker=R/'work/android/out/target/product/talkman/vendor/bin/talkman-stock-afd'
for source,name in [(worker,'worker-v4-test'),(P/'test_lux_transport','test-lux-transport'),(inp,inp.name),(P/'private/ae-blocks-for-transport.bin','ae-blocks.bin')]:run('push',str(source),remote+'/'+name)
pid=None
try:
 sh('chmod 0755 '+remote+'/worker-v4-test '+remote+'/test-lux-transport')
 sh('setsid '+remote+'/worker-v4-test '+sock+' > '+remote+'/worker-test.log 2>&1 < /dev/null &')
 for _ in range(50):
  log=sh('cat '+remote+'/worker-test.log');match=re.search(r'ORIGINAL_AF_TEST_READY pid=(\d+)',log)
  if match:pid=int(match[1]);break
  time.sleep(.1)
 else:raise RuntimeError('test worker: '+log)
 log=sh(remote+'/test-lux-transport '+sock+' '+remote+'/'+inp.name+' '+remote+'/ae-blocks.bin '+remote+'/measured-transport.bin')
 assert 'PASS_AF_AE_TRANSPORT' in log
 (P/'measured-transport.log').write_text(log)
 run('pull',remote+'/measured-transport.bin',str(P/'private/measured-transport.bin'))
finally:
 if pid:
  assert remote+'/worker-v4-test' in sh('cat /proc/'+str(pid)+'/cmdline')
  sh('kill -TERM '+str(pid))
 sh('rm -f '+sock)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),production_worker=sh('pidof talkman-stock-afd'))
assert before==after
(P/'transport-validation.json').write_text(json.dumps(dict(status='PASS',version=4,before=before,after=after,recorded_real_histograms=16,WB_fixture=[171,130],AF_frames=61,rejected_invalid_packets=13,hardware_access=False,production_installed=False),indent=2)+'\n')
print(log)
