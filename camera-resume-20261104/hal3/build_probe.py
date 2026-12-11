from pathlib import Path
import subprocess
P=Path(__file__).resolve().parent;A=P.parents[2]/'work/android';cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc';common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8'];inc=['-nostdlibinc']
for i in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi','hardware/libhardware/include','system/media/camera/include','system/core/libsystem/include','system/core/libcutils/include']:
 inc+=['-isystem',str(A/i)]
obj=P/'metadata_probe.o';exe=P/'metadata-probe';inter=A/'out/soong/.intermediates'
subprocess.run([str(cc),*common,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'metadata_probe.c'),'-o',str(obj)],check=True)
rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
libs=[libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so',inter/'bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so',inter/'system/media/camera/libcamera_metadata/android_arm_armv8-a_cortex-a53_shared/libcamera_metadata.so']
for lib in libs:assert lib.exists(),lib
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),*[str(x) for x in libs],str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
print('PASS built isolated HAL3 metadata inspection executable')
