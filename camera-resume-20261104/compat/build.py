from pathlib import Path
import subprocess
P=Path(__file__).resolve().parent;A=P.parents[2]/'work/android';cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc';common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8'];inc=['-nostdlibinc']
for i in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi','system/core/liblog/include']:inc+=['-isystem',str(A/i)]
rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'));libdl=A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so';liblog=next((A/'out/soong/.intermediates').glob('**/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'));libs=[libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so',libdl,liblog,rt]
for name,outname,shared in [('camera_legacy_runtime','libtalkman_camera_compat.so',True),('test_legacy_runtime','test-camera-compat',False)]:
 obj=P/(name+'.o');out=P/outname
 subprocess.run([str(cc),*common,*inc,'-fPIC' if shared else '-fPIE','-Os','-Wall','-Wextra','-Werror','-fvisibility=hidden','-c',str(P/(name+'.c')),'-o',str(obj)],check=True)
 begin='crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o' if shared else 'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o';end='crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o' if shared else 'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'
 args=['-shared','-Wl,-soname,libtalkman_camera_compat.so'] if shared else ['-pie','-Wl,-dynamic-linker,/system/bin/linker']
 subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib',*args,'-Wl,--no-undefined',str(libc/begin),str(obj),*[str(l) for l in libs],str(libc/end),'-o',str(out)],check=True)
