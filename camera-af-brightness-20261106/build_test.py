import pathlib,subprocess
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android'
I=A/'device/msft/talkman/camera/windows_af';cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
subprocess.run(['cc','-O2','-Wall','-Wextra','-Werror','-I',str(I),str(P/'test_measure_cache.c'),'-o',str(P/'test_measure_cache')],check=True)
r=subprocess.run([str(P/'test_measure_cache')],capture_output=True,text=True,check=True);(P/'cache-validation.log').write_text(r.stdout);print(r.stdout.strip())
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-I',str(I)]
for d in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/d)]
obj=P/'test_measured_transport.o';libc=A/'out/soong/.intermediates/bionic/libc';rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
subprocess.run([str(cc),*flags,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'test_measured_transport.c'),'-o',str(obj)],check=True)
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(P/'test_measured_transport')],check=True)
