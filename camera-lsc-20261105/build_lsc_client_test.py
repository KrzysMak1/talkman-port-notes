from pathlib import Path
import subprocess,sys
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=ROOT/'work/android'
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc'
common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(A/'device/msft/talkman/camera/sensors/imx230_long_exposure')]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/rel)]
base='reconnect' if len(sys.argv)>1 and sys.argv[1]=='reconnect' else 'lsc-client'
source=P/'reconnect_test_all.c' if base=='reconnect' else P/'lsc_client_test_all.c'
if base=='lsc-client':source.write_text((P/'lsc_client.c').read_text()+'\n'+(P/'test_lsc_client.c').read_text())
obj=P/('test-'+base+'.o');exe=P/('test-'+base)
subprocess.run([str(cc),*common,*inc,'-D_GNU_SOURCE','-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(source),'-o',str(obj)],check=True)
builtins=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',
 str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),
 str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),
 str(A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so'),
 str(builtins),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
print('Built native geometry descriptor/unchanged-register verification')
