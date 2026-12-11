"""Package verified original images for a private no-camera native math test."""
from pathlib import Path
import sys,json,hashlib,struct,subprocess
P=Path(__file__).resolve().parent;R=P.parents[2];A=R/'work/android'
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
import pefile
from pe_rebase import rebase_arm_pe
headers=['/* Generated from original owner Windows files; private test only. */']
allimports=[];exports={}
for label,name,base in [('icaros','Icaros.dll',0x10000000),('crt','msvcr120.dll',0x40000000)]:
 pe=pefile.PE(str(P/'windows-user-pipeline'/name));raw=rebase_arm_pe(pe,base);(P/(label+'-math-mapped.bin')).write_bytes(raw)
 fnv=2166136261
 for v in raw:fnv=((fnv^v)*16777619)&0xffffffff
 headers +=[f'#define {label.upper()}_BASE {base:#x}u',f'#define {label.upper()}_SIZE {len(raw)}u',f'#define {label.upper()}_FNV {fnv:#x}u',f'static const struct section {label}_sections[]={{']
 for s in pe.sections:
  headers.append('{%#x,%#x,%#x},'%(s.VirtualAddress,s.Misc_VirtualSize,s.Characteristics))
 headers.append('};')
 for m in pe.DIRECTORY_ENTRY_IMPORT:
  for x in m.imports:allimports.append((base+x.address-pe.OPTIONAL_HEADER.ImageBase,m.dll.decode(),x.name.decode()if x.name else'#'+str(x.ordinal)))
 if label=='crt':exports={s.name.decode():base+s.address for s in pe.DIRECTORY_ENTRY_EXPORT.symbols if s.name}
headers.append('static const struct pe_import extra_imports[]={')
for a,m,n in allimports:headers.append('{%#x,%s,%s},'%(a,json.dumps(m),json.dumps(n)))
headers.append('};\nstatic const struct pe_export crt_exports[]={')
for n,a in exports.items():headers.append('{%s,%#x},'%(json.dumps(n),a))
headers.append('};')
(P/'icaros_math_images.h').write_text('\n'.join(headers)+'\n')
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';libc=A/'out/soong/.intermediates/bionic/libc';rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8'];inc=['-nostdlibinc','-I',str(A/'device/msft/talkman/camera/windows_lsc')]
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi']:inc+=['-isystem',str(A/rel)]
name=sys.argv[1]if len(sys.argv)>1 else'test_icaros_math';assert name in['test_icaros_math','test_icaros_detail','test_icaros_api','test_icaros_arc','test_icaros_metadata','test_icaros_actual_wb']
obj=P/(name+'.o');exe=P/name
subprocess.run([str(cc),*flags,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/(name+'.c')),'-o',str(obj)],check=True)
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(exe)],check=True)
print('BUILT_PRIVATE_ICAROS_ORIGINAL_CRT',len(allimports),'imports guarded; no camera or I2C')
