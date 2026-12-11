import pathlib,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=['adb','-s','<SERIAL>'];remote='/data/local/tmp/talkman-wb-presets-20261107';V=R/'work/android/out/target/product/talkman/vendor'
def sh(s):return subprocess.check_output(A+['shell',s],text=True,timeout=30).strip()
def push(a,b):subprocess.run(A+['push',str(a),b],capture_output=True,check=True)
fixture=P/'fixture-patch';fixture.mkdir(exist_ok=True);original=R/'work/camera-awb-solver-20261107/private/rollback/libmmcamera2_stats_modules.so'
subprocess.run(['python',str(R/'work/android/device/msft/talkman/camera/windows_awb/patch_stats_awb.py'),str(original),str(fixture/'libmmcamera2_stats_modules.so'),'--helper-path',remote+'/fixture/libtalkman_windows_awb.so'],check=True)
sh('mkdir -p '+remote+'/fixture')
for file,dest in [(fixture/'libmmcamera2_stats_modules.so',remote+'/fixture/libmmcamera2_stats_modules.so'),(V/'lib/libtalkman_windows_awb.so',remote+'/fixture/libtalkman_windows_awb.so'),(V/'bin/talkman-stock-awbd',remote+'/private-worker'),(P/'test_native_hook',remote+'/test_native_hook'),(P/'test_async_awb',remote+'/test_async_awb'),(P/'private/awb-rear-expected.bin',remote+'/awb-rear-expected.bin')]:push(file,dest)
sh('chmod 0755 '+remote+'/private-worker '+remote+'/test_native_hook '+remote+'/test_async_awb')
print(sh('LD_LIBRARY_PATH='+remote+'/fixture:/vendor/lib:/system/lib LD_PRELOAD=/system/lib/libsensor.so '+remote+'/test_native_hook '+remote+'/fixture/libmmcamera2_stats_modules.so'),flush=True)
# Launch only a dedicated private worker; never stop or send fixtures to production.
sh('nohup '+remote+'/private-worker /data/vendor/camera/talkman-awb-test-async 0 > '+remote+'/private-worker.log 2>&1 < /dev/null &')
pid=None
try:
 for _ in range(50):
  log=sh('cat '+remote+'/private-worker.log')
  if 'ORIGINAL_AWB_READY'in log:
   import re;pid=int(re.search(r'READY pid=(\d+)',log)[1]);break
  time.sleep(.1)
 assert pid
 assert sh('cat /proc/'+str(pid)+'/cmdline').startswith(remote+'/private-worker')
 print(sh(remote+'/test_async_awb '+str(pid)+' '+remote+'/awb-rear-requests.bin '+remote+'/awb-rear-expected.bin'),flush=True)
finally:
 if pid:sh('kill -CONT '+str(pid)+'; kill '+str(pid))
(P/'private/fixture-worker.log').write_text(sh('cat '+remote+'/private-worker.log')+'\n')
