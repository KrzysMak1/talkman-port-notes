from pathlib import Path
import subprocess
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=ROOT/'work/android'
ORIG=ROOT/'work/camera-resume-20261104/owner-color'
prefix=(ORIG/'native_runtime.c').read_text().split('static int make_table(')[0]
(P/'native_lsc_worker.c').write_text(prefix+(P/'lsc_worker_main.c').read_text())
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
libc=A/'out/soong/.intermediates/bionic/libc'
common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(ORIG)]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:
 inc+=['-isystem',str(A/rel)]
obj=P/'native-lsc-worker.o';exe=P/'talkman-stock-lscd'
subprocess.run([str(cc),*common,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'native_lsc_worker.c'),'-o',str(obj)],check=True)
builtins=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',
 str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),
 str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(builtins),
 str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),
 '-o',str(exe)],check=True)
print('Built isolated native original LSC test, hard-VFP ABI on original per-frame entrypoint')
