"""Pin original Gamma44, add typed hooks, verify FINAL ELF layout. Local only."""
from pathlib import Path
import hashlib,json,struct,subprocess,sys,argparse
P=Path(__file__).resolve().parent;R=P.parents[2];A=R/'work/android'
sys.path[:0]=[str(R/'work/image-tuning-port-20261031/pythonlib'),str(R/'work/windows-rear-camera-20261030/pythonlib')]
import lief
from elftools.elf.elffile import ELFFile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
options=argparse.ArgumentParser();options.add_argument('--original',type=Path,default=A/'vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_gamma44.so');args=options.parse_args()
original=args.original
assert hashlib.sha256(original.read_bytes()).hexdigest()=='e445605c466c0a5484d650ef86d486b3a2ea019831e8eaa21684a8781df2486e'
b=lief.parse(str(original));old_text=b.get_section('.text').virtual_address
hooks=[('gamma44_set_chromatix_ptr',0x1704,'talkman_gamma_chromatix',3),('gamma44_trigger_update',0x2f28,'talkman_gamma_trigger',3),(None,0x2d90,'talkman_gamma_queue',2),(None,0x27a4,'talkman_gamma_destroy',2)]
md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);prefixes=[]
for name,address,helper,args in hooks:
 if name:assert b.get_dynamic_symbol(name).value&~1==address
 prefix=bytes(b.get_content_from_virtual_address(address,4));ops=list(md.disasm(prefix,address));assert sum(i.size for i in ops)==4
 assert not any('[pc' in i.op_str or i.mnemonic.startswith(('b','cb')) for i in ops)
 prefixes.append(prefix)
manual_entry=0x309a
manual_prefix=bytes(b.get_content_from_virtual_address(manual_entry,4))
assert manual_prefix.hex()=='0020f064' # movs r0,0; str r0,[r6,0x4c]
b.add_library('libtalkman_windows_gamma.so')
rw=lief.ELF.Segment();rw.type=lief.ELF.Segment.TYPE.LOAD;rw.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.W;rw.alignment=4096;rw.content=[0]*4096;rw=b.add(rw)
for i,(_,_,name,_) in enumerate(hooks):
 symbol=lief.ELF.Symbol();symbol.name=name;symbol.type=lief.ELF.Symbol.TYPE.FUNC;symbol.binding=lief.ELF.Symbol.BINDING.GLOBAL;symbol.shndx=0;symbol=b.add_dynamic_symbol(symbol)
 relocation=lief.ELF.Relocation(rw.virtual_address+i*4,lief.ELF.Relocation.TYPE.ARM_GLOB_DAT,lief.ELF.Relocation.ENCODING.REL);relocation.symbol=symbol;b.add_dynamic_relocation(relocation)
assembly=['.syntax unified','.thumb','.text','.p2align 2']
for i,(_,_,_,args)in enumerate(hooks):
 register='r3'if args==3 else'r2'
 assembly +=[f'.global hook_{i}',f'hook_{i}:','push {r4,lr}',f'ldr.w ip, delta_{i}',f'.global add_{i}',f'add_{i}:','add ip,pc','ldr.w ip,[ip]',f'adr.w {register}, original_{i}',f'adds {register},#1','blx ip','pop {r4,pc}', '.p2align 2',f'.global delta_{i}',f'delta_{i}: .word 0',f'.global original_{i}',f'original_{i}:','.byte '+','.join(hex(v)for v in prefixes[i]),f'.global return_{i}',f'return_{i}: b.w return_{i}']
# The pinned old trigger processes its latched AEC curve even in manual mode,
# AFTER gamma44_manual_update has written the application's curve. Respect
# CONTRAST_CURVE: retain its native manual-update/queue path, then take the
# existing metadata tail on later frames. No replacement math or fake result.
assembly +=['.p2align 2','.global manual_guard','manual_guard:',
 '.byte '+','.join(hex(v)for v in manual_prefix),'movw ip,#0x3114',
 'ldr.w ip,[r6,ip]','cmp.w ip,#0','bne 1f','movs r7,#1',
 '.global manual_metadata','manual_metadata: b.w manual_metadata',
 '1:','.global manual_auto','manual_auto: b.w manual_auto']
(P/'gamma_trampolines.S').write_text('\n'.join(assembly)+'\n')
cc=A/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang'
subprocess.run([str(cc),'--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-c',str(P/'gamma_trampolines.S'),'-o',str(P/'gamma_trampolines.o')],check=True)
with (P/'gamma_trampolines.o').open('rb')as f:
 e=ELFFile(f);stub=bytearray(e.get_section_by_name('.text').data());symbols={s.name:s['st_value']&~1 for s in e.get_section_by_name('.symtab').iter_symbols()}
rx=lief.ELF.Segment();rx.type=lief.ELF.Segment.TYPE.LOAD;rx.flags=lief.ELF.Segment.FLAGS.R|lief.ELF.Segment.FLAGS.X;rx.alignment=4096;rx.content=list(stub)+[0]*(4096-len(stub));b.add(rx)
dest=P/'libmmcamera_isp_gamma44.so';b.write(str(dest));raw=bytearray(dest.read_bytes())
with dest.open('rb')as f:
 e=ELFFile(f);delta=e.get_section_by_name('.text')['sh_addr']-old_text
 segments=[{k:s[k]for k in['p_vaddr','p_offset','p_filesz','p_flags']}for s in e.iter_segments()if s['p_type']=='PT_LOAD']
 assert all(s['p_flags']&3!=3 for s in segments)
 base=next(s['p_vaddr']for s in segments if s['p_flags']&1 and raw[s['p_offset']:s['p_offset']+len(stub)]==stub)
 dyn=e.get_section_by_name('.dynsym');gots={}
 for section in e.iter_sections():
  if section['sh_type']=='SHT_REL':
   for rel in section.iter_relocations():
    if rel['r_info_type']==21:gots[dyn.get_symbol(rel['r_info_sym']).name]=rel['r_offset']
def off(address):
 s=next(s for s in segments if s['p_vaddr']<=address<s['p_vaddr']+s['p_filesz']);return s['p_offset']+address-s['p_vaddr']
def branch(source,target):
 v=target-source-4;assert v%2==0 and -(1<<24)<=v<(1<<24);v&=(1<<25)-1;sign=v>>24;i1=v>>23&1;i2=v>>22&1
 return struct.pack('<HH',0xf000|(sign<<10)|((v>>12)&1023),0x9000|((1^i1^sign)<<13)|((1^i2^sign)<<11)|((v>>1)&2047))
rows=[]
for i,(_,address,name,args)in enumerate(hooks):
 entry=address+delta;assert raw[off(entry):off(entry)+4]==prefixes[i]
 struct.pack_into('<I',stub,symbols['delta_'+str(i)],(gots[name]-(base+symbols['add_'+str(i)]+4))&0xffffffff)
 ret=base+symbols['return_'+str(i)];back=branch(ret,entry+4);stub[symbols['return_'+str(i)]:symbols['return_'+str(i)]+4]=back
 jump=branch(entry,base+symbols['hook_'+str(i)]);raw[off(entry):off(entry)+4]=jump
 assert list(md.disasm(jump,entry))[0].op_str=='#'+hex(base+symbols['hook_'+str(i)])
 assert list(md.disasm(back,ret))[0].op_str=='#'+hex(entry+4)
 rows.append(dict(original=hex(address),entry=hex(entry),helper=name,native_arguments=args,trampoline=hex(base+symbols['hook_'+str(i)]),original_prefix=prefixes[i].hex()))
entry=manual_entry+delta;assert raw[off(entry):off(entry)+4]==manual_prefix
for symbol,target in [('manual_metadata',0x3118+delta),('manual_auto',manual_entry+delta+4)]:
 source=base+symbols[symbol];jump=branch(source,target);stub[symbols[symbol]:symbols[symbol]+4]=jump
 assert list(md.disasm(jump,source))[0].op_str=='#'+hex(target)
jump=branch(entry,base+symbols['manual_guard']);raw[off(entry):off(entry)+4]=jump
assert list(md.disasm(jump,entry))[0].op_str=='#'+hex(base+symbols['manual_guard'])
rows.append(dict(original=hex(manual_entry),entry=hex(entry),helper='native_manual_tonemap_guard',trampoline=hex(base+symbols['manual_guard']),original_prefix=manual_prefix.hex(),manual_metadata_tail=hex(0x3118+delta),auto_resume=hex(manual_entry+delta+4)))
raw[off(base):off(base)+len(stub)]=stub;dest.write_bytes(raw)
# The real native packer remains intact; exported store-to-packer delta is exact.
assert raw[off(0x23e4+delta):off(0x23e4+delta)+32].hex()=='2de9f04782b00d468046002d73d04ff2000408f2044008f104010022c0f6ff74'
(P/'gamma-bridge-build.json').write_text(json.dumps(dict(status='PASS_FINAL_ELF_LAYOUT',original_sha256=hashlib.sha256(original.read_bytes()).hexdigest(),patched_sha256=hashlib.sha256(raw).hexdigest(),delta=delta,hook_layout=rows,pack_prefix_unchanged=True,W_X_separate=True,phone_changed=False),indent=2)+'\n')
print('PASS_GAMMA_FINAL_ELF',len(rows),'typed hooks; packer unchanged; no W+X')
