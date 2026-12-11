from pathlib import Path
import sys,subprocess,json,hashlib,struct
P=Path(__file__).resolve().parent;ROOT=P.parents[2];A=ROOT/'work/android'
sys.path.insert(0,str(ROOT/'work/image-tuning-port-20261031/pythonlib'))
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
import lief
from elftools.elf.elffile import ELFFile
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
libc=A/'out/soong/.intermediates/bionic/libc'
common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc','-isystem',str(A/'bionic/libc/include'),'-isystem',str(A/'bionic/libc/kernel/uapi'),'-isystem',str(A/'bionic/libc/kernel/uapi/asm-arm'),'-isystem',str(A/'bionic/libc/kernel/android/uapi'),'-isystem',str(A/'system/core/liblog/include')]
rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
liblog=A/'out/soong/.intermediates/system/logging/liblog/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'
if not liblog.exists():
 liblog=next((A/'out/soong/.intermediates').glob('**/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'))
obj=P/'windows_color_bridge.o';so=P/'libtalkman_windows_color.so'
subprocess.run([str(cc),*common,*inc,'-fPIC','-Os','-Wall','-Wextra','-Werror','-fvisibility=hidden','-c',str(P/'windows_color_bridge.c'),'-o',str(obj)],check=True)
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now','-Wl,-soname,libtalkman_windows_color.so',str(libc/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(liblog),str(rt),str(libc/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'),'-o',str(so)],check=True)
stubobj=P/'awb_trampoline.o'
subprocess.run([str(cc),*common,'-c',str(P/'awb_trampoline.S'),'-o',str(stubobj)],check=True)
with stubobj.open('rb') as f:
 e=ELFFile(f);stub=bytearray(e.get_section_by_name('.text').data());symbols={s.name:s['st_value']&~1 for s in e.get_section_by_name('.symtab').iter_symbols()}
original=P/'original/libmmcamera_isp_color_correct40.so'
assert hashlib.sha256(original.read_bytes()).hexdigest()=='a493231343ec0f132b8a4274b2310fd4698c21c45a58e6d3716557c42c0d658c'
b=lief.parse(str(original));symbol=b.get_dynamic_symbol('color_correct40_save_awb_params');entry=symbol.value&~1
assert entry==0x2600
expected=bytes(b.get_content_from_virtual_address(entry,6));assert expected==bytes(stub[symbols['bridge_original']:symbols['bridge_original']+6])
b.add_library(so.name)
s=lief.ELF.Symbol();s.name='talkman_windows_color_awb';s.type=lief.ELF.Symbol.TYPE.FUNC;s.binding=lief.ELF.Symbol.BINDING.GLOBAL;s.shndx=0
s=b.add_dynamic_symbol(s)
rw=lief.ELF.Segment();rw.type=lief.ELF.Segment.TYPE.LOAD;rw.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.W;rw.alignment=4096;rw.content=[0]*4096
rw=b.add(rw);got=rw.virtual_address
rel=lief.ELF.Relocation(got,lief.ELF.Relocation.TYPE.ARM_GLOB_DAT,lief.ELF.Relocation.ENCODING.REL);rel.symbol=s;b.add_dynamic_relocation(rel)
rx=lief.ELF.Segment();rx.type=lief.ELF.Segment.TYPE.LOAD;rx.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.X;rx.alignment=4096;rx.content=list(stub)+[0]*(4096-len(stub))
rx=b.add(rx);base=rx.virtual_address
def branch(source,target):
 off=target-source-4;assert off%2==0 and -(1<<24)<=off<(1<<24)
 off&=(1<<25)-1;sign=(off>>24)&1;i1=(off>>23)&1;i2=(off>>22)&1
 return struct.pack('<HH',0xf000|(sign<<10)|((off>>12)&0x3ff),0x9000|((1^i1^sign)<<13)|((1^i2^sign)<<11)|((off>>1)&0x7ff))
# Finish ELF layout FIRST: adding dynamic tables can shift the original text.
# No code-address patch is allowed until final symbol/segment addresses exist.
dest=P/'libmmcamera_isp_color_correct40.so';b.write(str(dest))
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
with dest.open('rb') as f:
 e=ELFFile(f)
 entry=e.get_section_by_name('.dynsym').get_symbol_by_name('color_correct40_save_awb_params')[0]['st_value']&~1
 segments=[dict((k,seg[k]) for k in ['p_type','p_flags','p_vaddr','p_offset','p_filesz']) for seg in e.iter_segments() if seg['p_type']=='PT_LOAD']
 rxseg=next(seg for seg in segments if seg['p_flags']&1 and dest.read_bytes()[seg['p_offset']:seg['p_offset']+len(stub)]==bytes(stub))
 base=rxseg['p_vaddr']
 dyn=e.get_section_by_name('.dynsym')
 got=next(rel['r_offset'] for sec in e.iter_sections() if sec['sh_type']=='SHT_REL' for rel in sec.iter_relocations() if rel['r_info_type']==21 and dyn.get_symbol(rel['r_info_sym']).name=='talkman_windows_color_awb')
def file_offset(address):
 seg=next(s for s in segments if s['p_vaddr']<=address<s['p_vaddr']+s['p_filesz'])
 return seg['p_offset']+address-seg['p_vaddr']
raw=bytearray(dest.read_bytes())
assert raw[file_offset(entry):file_offset(entry)+6]==expected
struct.pack_into('<I',stub,symbols['bridge_got_delta'],(got-(base+symbols['bridge_add_pc']+4))&0xffffffff)
stub[symbols['bridge_return']:symbols['bridge_return']+4]=branch(base+symbols['bridge_return'],entry+6)
raw[file_offset(base):file_offset(base)+len(stub)]=stub
raw[file_offset(entry):file_offset(entry)+6]=branch(entry,base)+b'\x00\xbf'
dest.write_bytes(raw)
dis=Cs(CS_ARCH_ARM,CS_MODE_THUMB)
entry_instruction=next(dis.disasm(bytes(raw[file_offset(entry):file_offset(entry)+4]),entry))
return_instruction=next(dis.disasm(bytes(stub[symbols['bridge_return']:symbols['bridge_return']+4]),base+symbols['bridge_return']))
assert int(entry_instruction.op_str.lstrip('#'),16)==base
assert int(return_instruction.op_str.lstrip('#'),16)==entry+6
result={'original_sha256':hashlib.sha256(original.read_bytes()).hexdigest(),'patched_sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'helper_sha256':hashlib.sha256(so.read_bytes()).hexdigest(),'actual_entry':hex(entry),'stub':hex(base),'got':hex(got),'symbols':symbols,'original_prologue':expected.hex(),'trampoline':stub.hex(),'branch_target_verified':entry_instruction.op_str,'return_target_verified':return_instruction.op_str,'patch_after_final_layout':True}
(P/'bridge-build.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
fixture=P/'test-color-consumer'
subprocess.run([str(cc),*common,*inc,'-fPIE','-Os','-Wall','-Wextra','-Werror','-c',str(P/'test_color_consumer.c'),'-o',str(P/'test_color_consumer.o')],check=True)
libdl=A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so'
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-pie','-Wl,--no-undefined','-Wl,-dynamic-linker,/system/bin/linker',str(libc/'crtbegin_dynamic/android_arm_armv8-a_cortex-a53/crtbegin_dynamic.o'),str(P/'test_color_consumer.o'),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(libdl),str(rt),str(libc/'crtend_android/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend.o'),'-o',str(fixture)],check=True)
