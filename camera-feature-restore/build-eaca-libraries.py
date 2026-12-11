#!/usr/bin/env python3
"""Build a new EACA descriptor and data-only CAF contrast-AF tuning exports."""
import hashlib,importlib.util,json,pathlib,struct,subprocess
from elftools.elf.elffile import ELFFile
root=pathlib.Path(__file__).resolve().parent;out=root/'eaca-candidate';out.mkdir(exist_ok=True)
android=root.parent/'android';vendor=root.parent/'research/clark-vendor/proprietary/vendor/lib'
descriptor=bytearray(0x1350)
def text_at(off,s):
 b=s.encode();assert len(b)<32;descriptor[off:off+32]=b.ljust(32,b'\0')
def u16(o,v):struct.pack_into('<H',descriptor,o,v)
def u32(o,v):struct.pack_into('<I',descriptor,o,v)
text_at(0,'Lumia950 EACA BU24210');text_at(0x20,'talkman_bu24210')
for o,v in [(0x40,0x7c),(0x44,2),(0x48,2),(0x4c,3)]:u32(o,v)
u16(0x50,16);u16(0xf44,621);u16(0xf46,1)
# One normalized 0..1000 region. The guarded kernel computes the actual
# non-overrunning 621..1481 table from this exact phone's verified NVM.
u16(0xf48,1000);u16(0xf4a,0);u16(0xf4c,1);u32(0xf50,1)
u32(0xf84,1023);u32(0xf88,0);u32(0xf8c,1024)
u16(0x1346,621);u16(0x1348,1481)
assert descriptor[0x54]==0 and descriptor[0x118:0x11a]==b'\0\0' and descriptor[0xe3c:0xe3e]==b'\0\0'
records=[]
def emit(name,symbol,data,origin):
 c=out/(name+'.c');lines=[', '.join('0x%02x'%x for x in data[i:i+16]) for i in range(0,len(data),16)]
 c.write_text('/* '+origin+' */\n__attribute__((aligned(8))) static unsigned char data[] = {\n'+',\n'.join(lines)+'\n};\n__attribute__((visibility("default"))) void *'+symbol+'(void) { return data; }\n')
 records.append({'name':name,'symbol':symbol,'data_size':len(data),'data_sha256':hashlib.sha256(data).hexdigest(),'source':str(c),'origin':origin})
emit('libactuator_talkman_bu24210','actuator_driver_open_lib',descriptor,'New descriptor: no donor motor register tables, no power-down sequence. Actual EACA hardware is controlled by the guarded kernel backend.')
for mode in ['camera','camcorder']:
 source=vendor/f'libactuator_mot_lc898212xd_{mode}.so'
 with source.open('rb') as f:
  elf=ELFFile(f);section=elf.get_section_by_name('.data');start=section['sh_addr']+8;data=bytearray(section.data()[8:]);assert start==0x4008 and len(data)==0x1320
  # All relocation targets must lie outside the exported data-only block.
  for rel in elf.get_section_by_name('.rel.dyn').iter_relocations():assert not start<=rel['r_offset']<start+len(data)
  old=next(s for s in elf.get_section_by_name('.dynsym').iter_symbols() if 'af_algo_open_lib' in s.name);addr=old['st_value']&~1;seg=next(s for s in elf.iter_segments() if s['p_type']=='PT_LOAD' and s['p_vaddr']<=addr<s['p_vaddr']+s['p_filesz']);code=source.read_bytes()[seg['p_offset']+addr-seg['p_vaddr']:][:12]
  assert code[:8]==bytes.fromhex('01487844704700bf')
  assert addr+6+struct.unpack_from('<I',code,8)[0]==start
 # Header names identify the new driver. Camera defaults below use this
 # module's NVM; the remaining algorithm tuning is still the donor's baseline.
 assert data[2:34].rstrip(b'\0')==b'onsemi' and data[34:66].rstrip(b'\0')==b'mot_lc898212xd'
 data[2:34]=b'Talkman CAF contrast'.ljust(32,b'\0');data[34:66]=b'talkman_bu24210'.ljust(32,b'\0')
 if mode=='camera':
  # This exact phone's NVM and guarded kernel step map, verified at physical901.
  calibration=json.loads((android/'device/msft/talkman/camera/actuators/talkman_bu24210/stock-af-calibration.json').read_text())
  assert calibration['NVM_sha256']=='<SHA256>'
  assert struct.unpack_from('<H',data,0x52)[0]==calibration['native_far_end_index']==999
  for offset,key in [(0x50,'native_normal_default'),(0x54,'native_normal_hyperfocal')]:
   assert struct.unpack_from('<H',data,offset)[0]==880
   index=calibration[key];step=999-index
   assert 621+860*step//1000==calibration['factory_horizontal_infinity']==901
   struct.pack_into('<H',data,offset,index)
 emit(f'libactuator_talkman_bu24210_{mode}',f'talkman_bu24210_{mode}_af_algo_open_lib',data,'Data-only CAF contrast algorithm tuning from '+source.name+' SHA256 '+hashlib.sha256(source.read_bytes()).hexdigest()+'. Not the donor hardware driver or I2C firmware.')
clang=android/'prebuilts/clang/host/linux-x86/clang-r383902b1/bin/clang';inter=android/'out/soong/.intermediates/bionic/libc';libc=inter/'libc/android_arm_armv8-a_cortex-a53_shared/libc.so';cb=inter/'crtbegin_so/android_arm_armv8-a_cortex-a53/crtbegin_so.o';ce=inter/'crtend_so/android_arm_armv8-a_cortex-a53/obj/bionic/libc/arch-common/bionic/crtend_so.o'
for r in records:
 obj=out/(r['name']+'.o');lib=out/(r['name']+'.so')
 subprocess.run([str(clang),'--target=armv7a-linux-androideabi30','-mthumb','-mcpu=cortex-a53','-fPIC','-fvisibility=hidden','-Oz','-Wall','-Wextra','-Werror','-c',r['source'],'-o',str(obj)],check=True)
 subprocess.run([str(clang),'--target=armv7a-linux-androideabi30','-fuse-ld=lld','-nostdlib','-shared','-Wl,--no-undefined','-Wl,-z,relro,-z,now','-Wl,--hash-style=both','-Wl,-soname,'+lib.name,str(cb),str(obj),str(libc),str(ce),'-o',str(lib)],check=True)
 r['library']=str(lib);r['sha256']=hashlib.sha256(lib.read_bytes()).hexdigest();r['size']=lib.stat().st_size
(out/'build-manifest.json').write_text(json.dumps(records,indent=2));print(json.dumps([{k:r[k] for k in ['name','size','sha256']} for r in records],indent=2))
