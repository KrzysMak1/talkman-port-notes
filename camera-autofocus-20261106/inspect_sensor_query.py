import pathlib,sys,struct,re,json
P=pathlib.Path(__file__).resolve().parent;sys.path[:0]=[str(P.parent/'windows-rear-camera-20261030/pythonlib'),str(P.parent/'image-tuning-port-20261031/pythonlib')]
from elftools.elf.elffile import ELFFile
from capstone import *
f=(P.parent/'android/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_sensor_modules.so').open('rb');e=ELFFile(f);loads=[s for s in e.iter_segments() if s['p_type']=='PT_LOAD']
def read(a,n):
 s=next(s for s in loads if s['p_vaddr']<=a and a+n<=s['p_vaddr']+s['p_filesz']);f.seek(s['p_offset']+a-s['p_vaddr']);return f.read(n)
targets={}
for section in e.iter_sections():
 data=section.data()
 for needle in [b'CAM_INTF_PARM_MAX_DIMENSION',b'sensor_get_raw_dimension',b'module_sensor_handle_parm_raw_dimension']:
  pos=data.find(needle)
  if pos>=0:
   start=data.rfind(b'\0',0,pos)+1;targets[section['sh_addr']+start]=data[start:data.find(b'\0',pos)].decode(errors='replace')
print('STRINGS',targets)
ex=e.get_section_by_name('.ARM.exidx');functions=[]
for i in range(0,len(ex.data()),8):
 v=struct.unpack_from('<I',ex.data(),i)[0]&0x7fffffff
 if v&0x40000000:v-=0x80000000
 functions.append((ex['sh_addr']+i+v)&~1)
print('SYMS',[(s.name,hex(s['st_value'])) for s in e.get_section_by_name('.dynsym').iter_symbols() if s['st_value']][:12])
print('EXIDX',[(hex(x),read(x,8).hex()) for x in functions[:8]])
text=e.get_section_by_name('.text');md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);md.detail=True;md.skipdata=True;ins=list(md.disasm(text.data(),text['sh_addr']));reg={};hits=[]
for i in ins:
 m=re.match(r'(r\d+), \[pc, #?(0x[0-9a-f]+|[0-9]+)\]',i.op_str)
 if i.mnemonic.startswith('ldr') and m:
  try:reg[m[1]]=(i.address,struct.unpack('<I',read(((i.address+4)&~3)+int(m[2],0),4))[0])
  except Exception:pass
 m=re.match(r'(r\d+), pc$',i.op_str)
 if i.mnemonic.startswith('add') and m and m[1] in reg:
  at,v=reg[m[1]];a=(i.address+4+v)&0xffffffff
  for target in targets:
   if abs(a-target)<10:hits.append(dict(address=i.address,string=targets[target],function=max(x for x in functions if x<=i.address)))
print('HITS',hits)
for h in hits:
 a=h['function'];end=min((x for x in functions if x>a),default=a+1500)
 print('\nFUNCTION',hex(a),h['string'])
 for i in md.disasm(read(a,end-a),a):print(f'{i.address:08x}: {i.mnemonic:12s} {i.op_str}')
