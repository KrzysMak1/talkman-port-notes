from pathlib import Path
import subprocess,shutil
P=Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android'
headers=P/'front-reader-include/media';headers.mkdir(parents=True,exist_ok=True)
for name in ['msm_cam_sensor.h','msm_camsensor_sdk.h']:shutil.copy2(A/'kernel/mmo/msm8994/include/media'/name,headers/name)
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc';common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(headers.parent)]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/rel)]
obj=P/'read-front-nvm.o';exe=P/'read-front-nvm'
subprocess.run([str(cc),*common,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'read_front_nvm.c'),'-o',str(obj)],check=True)
builtins=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(builtins),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
