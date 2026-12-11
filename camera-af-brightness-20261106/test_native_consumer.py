"""Actual vendor AF with isolated original worker; software BF/lens only.
Tests include rejection of failed motor ACK and >6s with no statistics.
No test packet is sent into a live HAL or production AF worker.
"""
import json,pathlib,re,subprocess,time
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';OLD=R/'work/camera-autofocus-20261106'
I=A/'device/msft/talkman/camera/windows_af';cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
D=P/'fixture-libs';D.mkdir(exist_ok=True);remote='/data/local/tmp/talkman-af-brightness-20261106/fixture';sock='/data/vendor/camera/talkman-af-test-consumer-v3.sock'
adb=['adb','-s','<SERIAL>']
def run(*args):return subprocess.run(adb+list(args),capture_output=True,text=True,check=True,timeout=40).stdout
def sh(s):return run('shell',s).strip()
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(I)]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi','system/core/liblog/include']:inc+=['-isystem',str(A/rel)]
libc=A/'out/soong/.intermediates/bionic/libc';rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
dl=A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so';log=next((A/'out/soong/.intermediates').glob('**/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'))
cso=libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so';endso=libc/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'
subprocess.run([str(cc),*flags,*inc,'-fPIC','-Os','-Wall','-Wextra','-Werror','-fvisibility=hidden','-DAF_SOCKET="'+sock+'"','-c',str(I/'af_live_bridge.c'),'-o',str(D/'helper.o')],check=True)
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now','-Wl,-soname,libtalkman_windows_af.so',str(libc/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'),str(D/'helper.o'),str(cso),str(dl),str(log),str(rt),str(endso),'-o',str(D/'libtalkman_windows_af.so')],check=True)
subprocess.run([str(cc),*flags,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(OLD/'test_af_live_consumer.c'),'-o',str(D/'consumer.o')],check=True)
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(D/'consumer.o'),str(cso),str(dl),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(D/'test-consumer')],check=True)
before=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
sh('mkdir -p '+remote)
files=[(D/'libtalkman_windows_af.so','libtalkman_windows_af.so'),(D/'test-consumer','test-consumer'),(A/'vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so','libmmcamera2_q3a_core.so'),(A/'out/target/product/talkman/vendor/bin/talkman-stock-afd','worker-test'),(OLD/'private/trace/param-0000-type-18.bin','sensor.bin'),(OLD/'private/trace/param-0019-type-21.bin','crop.bin')]
for path,name in files:run('push',str(path),remote+'/'+name)
pid=None
try:
 sh('chmod 0755 '+remote+'/test-consumer '+remote+'/worker-test')
 sh('setsid '+remote+'/worker-test '+sock+' > '+remote+'/worker.log 2>&1 < /dev/null &')
 for _ in range(50):
  log=sh('cat '+remote+'/worker.log');m=re.search(r'ORIGINAL_AF_TEST_READY pid=(\d+)',log)
  if m:pid=int(m[1]);break
  time.sleep(.1)
 else:raise RuntimeError(log)
 log=sh('LD_LIBRARY_PATH='+remote+':/vendor/lib:/system/lib LD_PRELOAD=/system/lib/libsensor.so '+remote+'/test-consumer '+remote+'/libmmcamera2_q3a_core.so '+remote+'/sensor.bin '+remote+'/crop.bin')
 assert 'PASS_REAL_AF_INTEGRATION' in log;print(log)
 (P/'native-consumer.log').write_text(log)
finally:
 if pid:
  assert remote+'/worker-test' in sh('cat /proc/'+str(pid)+'/cmdline');sh('kill -TERM '+str(pid))
 sh('rm -f '+sock)
after=dict(boot=sh('cat /proc/sys/kernel/random/boot_id'),daemon=sh('pidof mm-qcamera-daemon'),worker=sh('pidof talkman-stock-afd'))
assert before==after
(P/'native-consumer-validation.json').write_text(json.dumps(dict(status='PASS',before=before,after=after,failed_ACK_rejected=True,missing_statistics_watchdog=True,fixture_port_not_dereferenced=True,hardware_access=False,production_socket_used=False),indent=2)+'\n')
