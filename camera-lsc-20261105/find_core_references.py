"""Find exact original PE string/address references in Thumb MOVW/MOVT and literals."""
from pathlib import Path
import sys,json,re,bisect
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
import pefile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
p=pefile.PE(str(R/'work/local-resources/extracted/windows-camera-audio/qccamcore8992.sys'));im=p.get_memory_mapped_image();base=p.OPTIONAL_HEADER.ImageBase
targets={}
for arg in sys.argv[1:]:
 if arg.startswith('0x'):targets[int(arg,0)]=arg
 else:
  for m in re.finditer(rb'[ -~]{5,}',im):
   if re.search(arg,m.group().decode(),re.I):targets[base+m.start()]=m.group().decode()
fs=json.loads((R/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/pe/qccamcore8992-functions.json').read_text());starts=[f['start_va'] for f in fs]
md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);md.skipdata=True;rows=[]
for s in p.sections:
 if not s.Characteristics&0x20000000:continue
 lo={}
 for i in md.disasm(im[s.VirtualAddress:s.VirtualAddress+s.Misc_VirtualSize],base+s.VirtualAddress):
  val=None
  if i.mnemonic=='movw':
   reg,imm=i.op_str.split(', ');lo[reg]=(int(imm[1:],0),i.address)
  elif i.mnemonic=='movt':
   reg,imm=i.op_str.split(', ')
   if reg in lo and i.address-lo[reg][1]<160:val=(int(imm[1:],0)<<16)|lo[reg][0]
  elif i.mnemonic.startswith('ldr') and '[pc, #' in i.op_str:
   imm=int(i.op_str.split('[pc, #')[1].split(']')[0],0);a=((i.address+4)&~3)+imm
   val=int.from_bytes(im[a-base:a-base+4],'little')
  elif i.mnemonic in ['bl','b.w'] and i.op_str.startswith('#'):val=int(i.op_str[1:],0)
  if val in targets:
   row=dict(instruction=hex(i.address),target=hex(val),function=hex(starts[bisect.bisect_right(starts,i.address)-1]),text=targets[val]);rows.append(row);print(row)
(P/'analysis/last-exact-references.json').write_text(json.dumps(rows,indent=2)+'\n')
