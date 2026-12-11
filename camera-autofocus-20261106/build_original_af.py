from pathlib import Path
import subprocess,sys
P=Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android'
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc'
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(R/'work/camera-resume-20261104/owner-color')]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/rel)]
name='test_af_live_consumer' if '--live-consumer' in sys.argv else ('test_original_histogram' if '--histogram' in sys.argv else ('test_native_af_consumer' if '--native-consumer' in sys.argv else ('test_af_lens_command' if '--command' in sys.argv else ('test_af_transport' if '--client' in sys.argv else ('original_af_worker' if '--worker' in sys.argv else ('replay_original_af' if '--replay' in sys.argv else 'test_original_af'))))))
if '--roi-consumer' in sys.argv:name='test_af_roi_consumer'
obj=P/(name.replace('_','-')+'.o');exe=P/name.replace('_','-')
source=P/(name+'.c')
if '--canonical-worker' in sys.argv:
 if name!='original_af_worker':raise SystemExit('--canonical-worker requires --worker')
 source=A/'device/msft/talkman/camera/windows_af/original_af_worker.c'
subprocess.run([str(cc),*flags,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(source),'-o',str(obj)],check=True)
rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
extra=[str(A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so')] if '--native-consumer' in sys.argv or '--live-consumer' in sys.argv or '--roi-consumer' in sys.argv else []
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),*extra,str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
