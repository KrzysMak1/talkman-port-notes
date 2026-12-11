"""Private dynamic-loader ABI check; never initializes a camera or hardware."""
import pathlib,subprocess,json,hashlib
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1]
remote='/data/local/tmp/talkman-original-aec-controller-20261107/private-test'
A=['adb','-s','<SERIAL>']
helper=R/'work/android/out/target/product/talkman/vendor/lib/libtalkman_windows_af.so'
core=P/'candidate/libmmcamera2_q3a_core.so'
for source in [P/'test_aec_loader',helper,core]:subprocess.run(A+['push',str(source),remote+'/'+source.name],capture_output=True,check=True)
result=subprocess.run(A+['shell','LD_LIBRARY_PATH='+remote+':/vendor/lib:/system/lib LD_PRELOAD=/system/lib/libsensor.so '+remote+'/test_aec_loader '+remote+'/libmmcamera2_q3a_core.so'],capture_output=True,text=True,timeout=30)
log=result.stdout+result.stderr;(P/'native-loader-final.log').write_text(log);assert result.returncode==0 and 'PASS_NATIVE_AEC_LOADER' in log,log
(P/'native-loader-final.json').write_text(json.dumps(dict(status='PASS',helper_sha256=hashlib.sha256(helper.read_bytes()).hexdigest(),core_sha256=hashlib.sha256(core.read_bytes()).hexdigest(),hardware_access=False),indent=2)+'\n');print(log,end='')
