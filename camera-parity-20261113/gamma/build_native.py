from pathlib import Path
import subprocess,sys
P=Path(__file__).resolve().parent;R=P.parents[2];A=R/'work/android'
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
libc=A/'out/soong/.intermediates/bionic/libc'
rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(A/'device/msft/talkman/camera/windows_lsc')]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:
 inc+=['-isystem',str(A/rel)]
name=sys.argv[1] if len(sys.argv)>1 else 'test_stock_gamma'
assert name in ['test_stock_gamma','test_owner_gamma','test_temporal_gamma','test_win32_posix']
obj=P/(name+'.o');exe=P/name
subprocess.run([str(cc),*flags,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror',*(['-DBASELINE_TARGET']if '--baseline' in sys.argv else []),'-c',str(P/(name+'.c')),'-o',str(obj)],check=True)
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
print('BUILT_PRIVATE_STOCK_GAMMA',exe)
