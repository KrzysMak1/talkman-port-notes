"""Temporary isolated actual-library test, never hardware or init install."""
import json,pathlib,re,shlex,subprocess,time,sys
P=pathlib.Path(__file__).resolve().parent
A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-calibration-20261106/af-live-test'
sock='/data/vendor/camera/windows-af.sock'
def run(*a):return subprocess.run(A+list(a),check=True,capture_output=True,text=True,timeout=35).stdout
def sh(s):return run('shell',s).strip()
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
old=sh('getprop persist.camera.talkman.windowsaf');pid=None
existing='--existing-worker' in sys.argv
sh('mkdir -p '+remote)
for name in ['libtalkman_windows_af.so','libmmcamera2_q3a_core-original-af.so','test-native-af-consumer','test-af-live-consumer','original-af-worker']:
 run('push',str(P/name),remote+'/'+name)
for name,source in [('sensor.bin','param-0000-type-18.bin'),('crop.bin','param-0019-type-21.bin')]:run('push',str(P/'private/trace'/source),remote+'/'+name)
env=f'LD_LIBRARY_PATH={remote}:/vendor/lib:/system/lib LD_PRELOAD=/system/lib/libsensor.so '
try:
 sh('setprop persist.camera.talkman.windowsaf 0')
 baseline=sh(env+remote+'/test-native-af-consumer '+remote+'/libmmcamera2_q3a_core-original-af.so bridge')
 assert 'PASS_ACTUAL_NATIVE_AF_CONSUMER' in baseline
 (P/'af-live-disabled-native-consumer.log').write_text(baseline+'\n')
 if not existing:
  sh('setsid '+shlex.join([remote+'/original-af-worker',sock])+' > '+remote+'/worker.log 2>&1 < /dev/null &')
  for _ in range(50):
   log=sh('cat '+remote+'/worker.log');m=re.search(r'ORIGINAL_AF_TEST_READY pid=(\d+)',log)
   if m:pid=int(m[1]);break
   time.sleep(.1)
  else:raise RuntimeError('worker not ready: '+log)
 sh('setprop persist.camera.talkman.windowsaf 1')
 result=sh(env+shlex.join([remote+'/test-af-live-consumer',remote+'/libmmcamera2_q3a_core-original-af.so',remote+'/sensor.bin',remote+'/crop.bin']))
 (P/'af-live-original-native-consumer.log').write_text(result+'\n')
 assert 'PASS_REAL_AF_INTEGRATION' in result
 print(baseline);print(result)
finally:
 sh('setprop persist.camera.talkman.windowsaf '+shlex.quote(old))
 if pid:
  assert remote+'/original-af-worker' in sh('cat /proc/'+str(pid)+'/cmdline')
  sh('kill -TERM '+str(pid))
 if not existing:sh('rm -f '+sock)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'))
assert before==after
(P/'af-live-consumer-validation.json').write_text(json.dumps(dict(status='PASS',native_library=True,original_worker=True,hardware_access=False,phone_before=before,phone_after=after,property_restored=old,test_worker_stopped=not existing,existing_production_worker=existing,installed=False),indent=2)+'\n')
