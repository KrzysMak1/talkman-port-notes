import pathlib,subprocess
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android';I=A/'device/msft/talkman/camera/windows_af'
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc';rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8'];inc=['-nostdlibinc','-I',str(I)]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/rel)]
for name in ['test_native_hook','test_awb_bridge','test_async_awb','test_gamma_ae_state','test_gamma_publication','test_gamma_consumer']:
 source=P/(name+'.c')
 if not source.exists():continue
 obj=P/(name+'.o');exe=P/name
 subprocess.run([str(cc),*flags,*inc,'-isystem',str(A/'system/core/liblog/include'),'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(source),'-o',str(obj)],check=True)
 subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so'),str(A/'out/soong/.intermediates/system/core/liblog/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
