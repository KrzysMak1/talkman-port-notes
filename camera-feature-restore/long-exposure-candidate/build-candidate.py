"""Build an opt-in, isolated exposure wrapper using the existing ARM32 tree."""
from pathlib import Path
import hashlib
import json
import subprocess

here = Path(__file__).resolve().parent
android = here.parents[1]/'android'
clang = android/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
inter = android/'out/soong/.intermediates/bionic/libc'
libc = inter/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'
begin = inter/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'
end = inter/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'
libs = android/'out/target/product/talkman/system/lib'
libdl = android/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so'
builtins = clang.parents[1]/'lib64/clang/11.0.2/lib/linux/libclang_rt.builtins-arm-android.a'
includes = ['bionic/libc/include','system/core/libcutils/include',
            'system/core/liblog/include','system/core/include',
            'bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm',
            'bionic/libc/kernel/android/uapi']
obj = here/'imx230_longexp_wrapper.o'
lib = here/'libmmcamera_mot_imx230_longexp.so'
compile_cmd = [str(clang),'--target=armv7a-linux-androideabi30','-march=armv7-a',
               '-mcpu=cortex-a53','-mthumb','-mfpu=neon','-mfloat-abi=softfp',
               '-fPIC','-fstack-protector-strong','-std=c11','-Wall','-Wextra',
               '-Werror','-Oz','-fvisibility=hidden']
compile_cmd += ['-I'+str(android/p) for p in includes]
compile_cmd += ['-c',str(here/'imx230_longexp_wrapper.c'),'-o',str(obj)]
link_cmd = [str(clang),'--target=armv7a-linux-androideabi30','-fuse-ld=lld',
            '-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now',
            '-Wl,--hash-style=both','-Wl,-soname,libmmcamera_mot_imx230_longexp.so',
            str(begin),str(obj),str(libs/'libcutils.so'),str(libs/'liblog.so'),
            str(libdl),str(libc),str(builtins),str(end),'-o',str(lib)]
for command in [compile_cmd,link_cmd]:
    subprocess.run(command,check=True)
headers = subprocess.check_output(['readelf','-hW',str(lib)]).decode()
assert 'ELF32' in headers and 'Machine:                           ARM' in headers
symbols = subprocess.check_output(['readelf','--dyn-syms','--wide',str(lib)]).decode()
assert 'sensor_open_lib' in symbols
(here/'build-validation.json').write_text(json.dumps(dict(
    status='PASS_BUILD_ONLY_NOT_INSTALLED',sha256=hashlib.sha256(lib.read_bytes()).hexdigest(),
    bytes=lib.stat().st_size,commands=[compile_cmd,link_cmd],
    sources={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in
             [here/'imx230_longexp_wrapper.c',here/'clark_sensor_abi.h']}
    ),indent=2)+'\n')
print('PASS isolated ARM32 build',lib.stat().st_size,hashlib.sha256(lib.read_bytes()).hexdigest())
