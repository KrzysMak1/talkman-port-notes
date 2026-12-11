#!/usr/bin/env python3
"""Build the isolated Ducati candidate using the already-built Android tree.

Writes only this work directory. Never installs the library or changes the
Android source tree. Android.mk is supplied for later source integration.
"""
from pathlib import Path
import hashlib
import json
import subprocess

HERE=Path(__file__).resolve().parent
ANDROID=HERE.parents[1]/'android'
CLANG=ANDROID/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
INTER=ANDROID/'out/soong/.intermediates/bionic/libc'
LIBC=INTER/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'
CRTBEGIN=INTER/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'
CRTEND=INTER/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'
LIBS=ANDROID/'out/target/product/talkman/system/lib'
BUILTINS=CLANG.parents[1]/'lib64/clang/11.0.2/lib/linux/libclang_rt.builtins-arm-android.a'
INCLUDES=['bionic/libc/include','system/core/libcutils/include',
          'system/core/liblog/include','system/core/include',
          'bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm',
          'bionic/libc/kernel/android/uapi']
common=[str(CLANG),'--target=armv7a-linux-androideabi30','-march=armv7-a',
        '-mcpu=cortex-a53','-mthumb','-mfpu=neon','-mfloat-abi=softfp',
        '-fPIC','-fstack-protector-strong','-std=c11','-Wall','-Wextra','-Werror',
        '-Oz','-fvisibility=hidden','-DLOG_TAG="ducati_sensor"']
common+=['-I'+str(ANDROID/path)for path in INCLUDES]
obj=HERE/'ducati_lib.o'
lib=HERE/'libmmcamera_ducati.so'
compile_cmd=common+['-c',str(HERE/'ducati_lib.c'),'-o',str(obj)]
link_cmd=[str(CLANG),'--target=armv7a-linux-androideabi30','-fuse-ld=lld',
          '-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now',
          '-Wl,--hash-style=both','-Wl,-soname,libmmcamera_ducati.so',
          str(CRTBEGIN),str(obj),str(LIBS/'libcutils.so'),str(LIBS/'liblog.so'),
          str(LIBC),str(BUILTINS),str(CRTEND),'-o',str(lib)]
for command in (compile_cmd,link_cmd):subprocess.run(command,check=True)
elf=subprocess.run(['readelf','-hW',str(lib)],check=True,text=True,capture_output=True).stdout
assert 'ELF32' in elf and 'Machine:                           ARM' in elf
dynamic=subprocess.run(['readelf','-dW',str(lib)],check=True,text=True,capture_output=True).stdout
symbols=subprocess.run(['readelf','-sW',str(lib)],check=True,text=True,capture_output=True).stdout
assert 'sensor_open_lib' in symbols
report={'status':'PASS_OFFLINE_BUILD_ONLY','library':str(lib),'size':lib.stat().st_size,
        'sha256':hashlib.sha256(lib.read_bytes()).hexdigest(),
        'compiler':str(CLANG),'commands':[compile_cmd,link_cmd],
        'elf_header':elf,'dynamic':dynamic,
        'hardware_tested':False,'installed':False,
        'source_sha256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest()
                         for p in (HERE/'ducati_lib.c',HERE/'ducati_clark_abi.h',HERE/'ducati_dcc_tables.h')}}
(HERE/'build-validation.json').write_text(json.dumps(report,indent=2)+'\n')
print(report['size'],report['sha256'],lib)
