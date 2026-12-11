"""Build candidate hooks; no installation. Preserve pinned native ACK fix."""
import hashlib,json,pathlib,struct,subprocess,sys
P=pathlib.Path(__file__).resolve().parent;R=P.parents[1];A=R/'work/android'
sys.path[:0]=[str(R/'work/image-tuning-port-20261031/pythonlib'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
import lief
from elftools.elf.elffile import ELFFile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
flags=['--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-mfloat-abi=softfp','-mfpu=neon-fp-armv8']
inc=['-nostdlibinc']
for rel in ['bionic/libc/include','bionic/libc/kernel/uapi','bionic/libc/kernel/uapi/asm-arm','bionic/libc/kernel/android/uapi','system/core/liblog/include']:inc+=['-isystem',str(A/rel)]
subprocess.run([str(cc),*flags,*inc,'-fPIC','-Os','-Wall','-Wextra','-Werror','-fvisibility=hidden','-c',str(P/'af_live_bridge.c'),'-o',str(P/'af_live_bridge.o')],check=True)
libc=A/'out/soong/.intermediates/bionic/libc';rt=next((cc.parents[1]/'lib64/clang').rglob('libclang_rt.builtins-arm-android.a'))
dl=A/'out/soong/.intermediates/bionic/libdl/libdl/android_arm_armv8-a_cortex-a53_shared/libdl.so';log=next((A/'out/soong/.intermediates').glob('**/liblog/android_arm_armv8-a_cortex-a53_shared/liblog.so'))
helper=P/'libtalkman_windows_af.so'
subprocess.run([str(cc),*flags,'-fuse-ld=lld','-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now','-Wl,-soname,libtalkman_windows_af.so',str(libc/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o'),str(P/'af_live_bridge.o'),str(libc/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so'),str(dl),str(log),str(rt),str(libc/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'),'-o',str(helper)],check=True)
original=P/'private/q3a-before-live-trial.so'
if not original.exists():original=A/'vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so'
sha=hashlib.sha256(original.read_bytes()).hexdigest();assert sha=='e81ac4f8703566250936e819b2810b4fb015115aaae53b21799f4ea07e221b6f'
b=lief.parse(str(original));oldtext=b.get_section('.text').virtual_address
hooks=[('af_process',0x16790,'talkman_af_process_live',3),('af_set_parameters',0x108b4,'talkman_af_set',3),('af_util_move_lens_done',0x8434,'talkman_af_done',2),('af_util_adjust_roi',0x8f3c,'talkman_af_roi',1),('af_destroy',0x6e24,'talkman_af_destroy',1)]
prefix=[];md=Cs(CS_ARCH_ARM,CS_MODE_THUMB)
for name,address,_,_ in hooks:
 assert b.get_dynamic_symbol(name).value&~1==address
 pre=bytes(b.get_content_from_virtual_address(address,4));ins=list(md.disasm(pre,address));assert sum(i.size for i in ins)==4 and all(i.mnemonic.startswith(('push','mov')) for i in ins)
 prefix.append(pre)
b.add_library(helper.name)
rw=lief.ELF.Segment();rw.type=lief.ELF.Segment.TYPE.LOAD;rw.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.W;rw.alignment=4096;rw.content=[0]*4096;rw=b.add(rw)
for i,(_,_,name,_) in enumerate(hooks):
 s=lief.ELF.Symbol();s.name=name;s.type=lief.ELF.Symbol.TYPE.FUNC;s.binding=lief.ELF.Symbol.BINDING.GLOBAL;s.shndx=0;s=b.add_dynamic_symbol(s)
 rel=lief.ELF.Relocation(rw.virtual_address+i*4,lief.ELF.Relocation.TYPE.ARM_GLOB_DAT,lief.ELF.Relocation.ENCODING.REL);rel.symbol=s;b.add_dynamic_relocation(rel)
asm=['.syntax unified','.thumb','.text','.p2align 2']
for i,(_,_,_,n) in enumerate(hooks):
 target,orig=('r4','r3') if n==3 else ('r3','r2')
 asm += [f'.global hook_{i}',f'hook_{i}:','push {r4,lr}',f'ldr {target}, delta_{i}',f'.global add_{i}',f'add_{i}:',f'add {target},pc',f'ldr {target},[{target}]',f'adr.w {orig}, original_{i}',f'adds {orig},#1',f'blx {target}','pop {r4,pc}','.p2align 2',f'.global delta_{i}',f'delta_{i}: .word 0',f'.global original_{i}',f'original_{i}:','.byte '+','.join(hex(v) for v in prefix[i]),f'.global return_{i}',f'return_{i}: b.w return_{i}']
(P/'af_live_trampolines.S').write_text('\n'.join(asm)+'\n')
subprocess.run([str(cc),*flags,'-c',str(P/'af_live_trampolines.S'),'-o',str(P/'af_live_trampolines.o')],check=True)
with (P/'af_live_trampolines.o').open('rb') as f:
 e=ELFFile(f);stub=bytearray(e.get_section_by_name('.text').data());symbols={s.name:s['st_value']&~1 for s in e.get_section_by_name('.symtab').iter_symbols()}
rx=lief.ELF.Segment();rx.type=lief.ELF.Segment.TYPE.LOAD;rx.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.X;rx.alignment=4096;rx.content=list(stub)+[0]*(4096-len(stub));b.add(rx)
dest=P/'libmmcamera2_q3a_core-original-af.so';b.write(str(dest));raw=bytearray(dest.read_bytes())
with dest.open('rb') as f:
 e=ELFFile(f);delta=e.get_section_by_name('.text')['sh_addr']-oldtext
 segs=[{k:s[k] for k in ['p_vaddr','p_offset','p_filesz','p_flags']} for s in e.iter_segments() if s['p_type']=='PT_LOAD'];base=next(s['p_vaddr'] for s in segs if s['p_flags']&1 and raw[s['p_offset']:s['p_offset']+len(stub)]==stub)
 dyn=e.get_section_by_name('.dynsym');gots={}
 for section in e.iter_sections():
  if section['sh_type']=='SHT_REL':
   for rel in section.iter_relocations():
    if rel['r_info_type']==21:gots[dyn.get_symbol(rel['r_info_sym']).name]=rel['r_offset']
def offset(a):
 s=next(s for s in segs if s['p_vaddr']<=a<s['p_vaddr']+s['p_filesz']);return s['p_offset']+a-s['p_vaddr']
def branch(source,target):
 x=target-source-4;assert x%2==0 and -(1<<24)<=x<(1<<24);x&=(1<<25)-1;sign=x>>24;i1=(x>>23)&1;i2=(x>>22)&1
 return struct.pack('<HH',0xf000|(sign<<10)|((x>>12)&1023),0x9000|((1^i1^sign)<<13)|((1^i2^sign)<<11)|((x>>1)&2047))
rows=[]
for i,(name,address,helpername,n) in enumerate(hooks):
 entry=address+delta;assert raw[offset(entry):offset(entry)+4]==prefix[i]
 struct.pack_into('<I',stub,symbols[f'delta_{i}'],(gots[helpername]-(base+symbols[f'add_{i}']+4))&0xffffffff)
 ret=base+symbols[f'return_{i}'];stub[symbols[f'return_{i}']:symbols[f'return_{i}']+4]=branch(ret,entry+4)
 raw[offset(entry):offset(entry)+4]=branch(entry,base+symbols[f'hook_{i}']);rows.append(dict(name=name,entry=hex(entry),helper=helpername,arguments=n,original_prefix=prefix[i].hex()))
raw[offset(base):offset(base)+len(stub)]=stub;dest.write_bytes(raw)
(P/'af-live-build.json').write_text(json.dumps(dict(original_sha256=sha,patched_sha256=hashlib.sha256(raw).hexdigest(),helper_sha256=hashlib.sha256(helper.read_bytes()).hexdigest(),delta=delta,hooks=rows,installed=False),indent=2)+'\n')
print('Built candidate original AF integration; no installation.',rows)
