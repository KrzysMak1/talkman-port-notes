from pathlib import Path
import sys,json,hashlib,subprocess
P=Path(__file__).resolve().parent;ROOT=P.parents[2];A=ROOT/'work/android'
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
import pefile
pe=pefile.PE(str(ROOT/'work/local-resources/extracted/windows-camera-audio/qccamcore8992.sys'))
image=pe.get_memory_mapped_image().ljust(pe.OPTIONAL_HEADER.SizeOfImage,b'\0')
(P/'windows-iq-mapped.bin').write_bytes(image)
import os
DCC_NAME=os.environ.get('LUMIA_DCC','0A214000')
assert DCC_NAME in ['0A214000','0A214001']
dcc=(ROOT/('work/local-resources/extracted/windows-camera-dsp/dcc/'+DCC_NAME+'.dcc')).read_bytes()
def fnv(data):
 h=2166136261
 for b in data:h=((h^b)*16777619)&0xffffffff
 return h
h=[f'#define WIN_BASE 0x{pe.OPTIONAL_HEADER.ImageBase:x}u',f'#define WIN_IMAGE_SIZE {len(image)}u',f'#define WIN_IMAGE_FNV 0x{fnv(image):08x}u',f'#define DCC_SIZE {len(dcc)}u',f'#define DCC_FNV 0x{fnv(dcc):08x}u','struct section { uint32_t rva,size,flags; };','static const struct section sections[]={']
h.extend(f'{{0x{s.VirtualAddress:x},0x{s.Misc_VirtualSize:x},0x{s.Characteristics:x}}},' for s in pe.sections);h.append('};');(P/'win_image.h').write_text('\n'.join(h)+'\n')
known={'ExAllocatePoolWithTag':'pool_alloc','ExFreePoolWithTag':'pool_free_tag','ExFreePool':'pool_free','strlen':'strlen','strnlen':'strnlen','strcmp':'strcmp','strncmp':'strncmp','strncpy':'strncpy','isxdigit':'isxdigit','memcpy_s':'bounded_copy','strcpy_s':'copy_string','strncpy_s':'copy_string_n','vsprintf_s':'format_string','_vsnprintf':'format_string'}
lines=[];items=[]
for mod in pe.DIRECTORY_ENTRY_IMPORT:
 for imp in mod.imports:
  name=imp.name.decode();target=known.get(name)
  if not target:
   target='unsupported_'+str(len(items));lines.append(f'static void {target}(void) {{unsupported("{name}");}}')
  items.append((imp.address-pe.OPTIONAL_HEADER.ImageBase,target))
lines.extend(['struct import {uint32_t rva;void (*target)(void);};','static const struct import imports[]={'])
lines.extend(f'{{0x{rva:x},(void(*)(void)){name}}},' for rva,name in items);lines.append('};');(P/'win_imports.h').write_text('\n'.join(lines)+'\n')
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc'
obj=P/'native-runtime.o';exe=P/('test-native-windows-iq-'+DCC_NAME)
common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-isystem',str(A/'bionic/libc/include'),'-isystem',str(A/'bionic/libc/kernel/uapi'),'-isystem',str(A/'bionic/libc/kernel/uapi/asm-arm'),'-isystem',str(A/'bionic/libc/kernel/android/uapi')]
subprocess.run([str(cc),*common,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'native_runtime.c'),'-o',str(obj)],check=True)
runtime=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(runtime),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
print('PASS built isolated native Windows IQ validation executable')
