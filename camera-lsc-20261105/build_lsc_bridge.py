from pathlib import Path
import hashlib,json,struct,subprocess,sys
P=Path(__file__).resolve().parent;ROOT=P.parents[1];A=ROOT/'work/android'
sys.path[:0]=[str(ROOT/'work/image-tuning-port-20261031/pythonlib'),str(ROOT/'work/windows-rear-camera-20261030/pythonlib')]
import lief
from elftools.elf.elffile import ELFFile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
original=P/'original/libmmcamera_isp_mesh_rolloff44.so'
if not original.exists():
 original=A/'vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_mesh_rolloff44.so'
assert hashlib.sha256(original.read_bytes()).hexdigest()=='e2506dcec976e0cf0690bbbfb51081a53481832c1675e58dda51877d17b879a3'
b=lief.parse(str(original));old_text=b.get_section('.text').virtual_address
hooks=[('mesh_rolloff44_set_chromatix_ptr',0x4734,'talkman_lsc_chromatix'),
       ('mesh_rolloff44_stats_awb_update',0x4538,'talkman_lsc_awb'),
       (None,0x3e04,'talkman_lsc_pack'),
       ('mesh_rolloff44_trigger_update',0x2988,'talkman_lsc_trigger'),
       # Keep the entry's original null check; relocate its PC-independent
       # four-byte MOVW, before the original free(private_state) tail call.
       (None,0x594e,'talkman_lsc_destroy')]
prefixes=[]
for name,address,helper in hooks:
 if name:assert b.get_dynamic_symbol(name).value&~1==address
 prefixes.append(bytes(b.get_content_from_virtual_address(address,4)))
b.add_library('libtalkman_windows_lsc.so')
rw=lief.ELF.Segment();rw.type=lief.ELF.Segment.TYPE.LOAD;rw.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.W;rw.alignment=4096;rw.content=[0]*4096
rw=b.add(rw)
for i,(_,_,name) in enumerate(hooks):
 s=lief.ELF.Symbol();s.name=name;s.type=lief.ELF.Symbol.TYPE.FUNC;s.binding=lief.ELF.Symbol.BINDING.GLOBAL;s.shndx=0;s=b.add_dynamic_symbol(s)
 rel=lief.ELF.Relocation(rw.virtual_address+i*4,lief.ELF.Relocation.TYPE.ARM_GLOB_DAT,lief.ELF.Relocation.ENCODING.REL);rel.symbol=s;b.add_dynamic_relocation(rel)
assembly=['.syntax unified','.thumb','.text','.p2align 2']
for i,pre in enumerate(prefixes):
 assembly += [f'.global hook_{i}',f'hook_{i}:','push {r4,lr}',f'ldr r3, delta_{i}',f'.global add_{i}',f'add_{i}:',
              'add r3,pc','ldr r3,[r3]',f'adr.w r2, original_{i}','adds r2,#1','blx r3','pop {r4,pc}',
              '.p2align 2',f'.global delta_{i}',f'delta_{i}: .word 0',f'.global original_{i}',f'original_{i}:',
              '.byte '+','.join(hex(v) for v in pre),f'.global return_{i}',f'return_{i}: b.w return_{i}']
(P/'lsc_trampolines.S').write_text('\n'.join(assembly)+'\n')
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
common=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
subprocess.run([str(cc),*common,'-c',str(P/'lsc_trampolines.S'),'-o',str(P/'lsc_trampolines.o')],check=True)
with (P/'lsc_trampolines.o').open('rb') as f:
 e=ELFFile(f);stub=bytearray(e.get_section_by_name('.text').data());symbols={s.name:s['st_value']&~1 for s in e.get_section_by_name('.symtab').iter_symbols()}
rx=lief.ELF.Segment();rx.type=lief.ELF.Segment.TYPE.LOAD;rx.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.X;rx.alignment=4096;rx.content=list(stub)+[0]*(4096-len(stub));b.add(rx)
dest=P/'libmmcamera_isp_mesh_rolloff44.so';b.write(str(dest));raw=bytearray(dest.read_bytes())
with dest.open('rb') as f:
 e=ELFFile(f);delta=e.get_section_by_name('.text')['sh_addr']-old_text
 segs=[{k:s[k] for k in ['p_vaddr','p_offset','p_filesz','p_flags']} for s in e.iter_segments() if s['p_type']=='PT_LOAD']
 base=next(s['p_vaddr'] for s in segs if s['p_flags']&1 and raw[s['p_offset']:s['p_offset']+len(stub)]==stub)
 dyn=e.get_section_by_name('.dynsym');gots={}
 for section in e.iter_sections():
  if section['sh_type']=='SHT_REL':
   for rel in section.iter_relocations():
    if rel['r_info_type']==21:gots[dyn.get_symbol(rel['r_info_sym']).name]=rel['r_offset']
def off(a):
 s=next(s for s in segs if s['p_vaddr']<=a<s['p_vaddr']+s['p_filesz']);return s['p_offset']+a-s['p_vaddr']
def branch(source,target):
 x=target-source-4;assert x%2==0 and -(1<<24)<=x<(1<<24);x&=(1<<25)-1
 sign=x>>24;i1=(x>>23)&1;i2=(x>>22)&1
 return struct.pack('<HH',0xf000|(sign<<10)|((x>>12)&1023),0x9000|((1^i1^sign)<<13)|((1^i2^sign)<<11)|((x>>1)&2047))
md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);rows=[]
for i,(_,address,name) in enumerate(hooks):
 entry=address+delta;assert raw[off(entry):off(entry)+4]==prefixes[i]
 assert sum(x.size for x in md.disasm(prefixes[i],entry))==4
 struct.pack_into('<I',stub,symbols['delta_'+str(i)],(gots[name]-(base+symbols['add_'+str(i)]+4))&0xffffffff)
 ret=base+symbols['return_'+str(i)]
 stub[symbols['return_'+str(i)]:symbols['return_'+str(i)]+4]=branch(ret,entry+4)
 raw[off(entry):off(entry)+4]=branch(entry,base+symbols['hook_'+str(i)])
 rows.append(dict(original=hex(address),entry=hex(entry),helper=name,trampoline=hex(base+symbols['hook_'+str(i)])))
raw[off(base):off(base)+len(stub)]=stub;dest.write_bytes(raw)
(P/'lsc_patch_layout.h').write_text('#define TALKMAN_LSC_SCALE_OFFSET 0x%xu\n'%(0x5c78+delta))
libc=A/'out/soong/.intermediates/bionic/libc';inc=['-nostdlibinc']
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi','system/core/liblog/include']:inc+=['-isystem',str(A/rel)]
(P/'lsc_bridge_all.c').write_text((P/'lsc_client.c').read_text()+'\n'+(P/'lsc_isp_bridge.c').read_text()+'\n'+(P/'linear_isp_bridge.c').read_text())
obj=P/'lsc_bridge.o';so=P/'libtalkman_windows_lsc.so'
subprocess.run([str(cc),*common,*inc,'-fPIC','-Os','-Wall','-Wextra','-Werror','-fvisibility=hidden','-c',str(P/'lsc_bridge_all.c'),'-o',str(obj)],check=True)
builtins=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
libdl=A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so'
liblog=next((A/'out/soong/.intermediates').glob('**/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'))
subprocess.run([str(cc),*common,'-fuse-ld=lld','-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now','-Wl,-soname,libtalkman_windows_lsc.so',
 str(libc/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'),str(obj),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),
 str(libdl),str(liblog),str(builtins),str(libc/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'),'-o',str(so)],check=True)
(P/'lsc-bridge-build.json').write_text(json.dumps(dict(original_sha256=hashlib.sha256(original.read_bytes()).hexdigest(),
 patched_sha256=hashlib.sha256(dest.read_bytes()).hexdigest(),helper_sha256=hashlib.sha256(so.read_bytes()).hexdigest(),
 native_scaler_offset=hex(0x5c78+delta),hook_layout=rows),indent=2)+'\n')
print('Built actual ISP44 hooks after final ELF layout; native geometry scaler retained',rows)
