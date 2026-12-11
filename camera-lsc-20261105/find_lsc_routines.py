"""Locate exact stock lens-shading/rolloff consumers from original string refs."""
from pathlib import Path
import sys,json,re,struct,hashlib
P=Path(__file__).resolve().parent;ROOT=P.parents[1];BASE=ROOT/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030'
sys.path.insert(0,str(ROOT/'work/windows-rear-camera-20261030/pythonlib'))
import pefile,capstone
from capstone.arm import ARM_OP_REG,ARM_OP_IMM,ARM_OP_MEM,ARM_REG_PC
md=capstone.Cs(capstone.CS_ARCH_ARM,capstone.CS_MODE_THUMB);md.detail=True
rows=[]
for name in ['qccamisp8992','qccamcore8992']:
 f=ROOT/'work/local-resources/extracted/windows-camera-audio'/(name+'.sys');pe=pefile.PE(str(f));base=pe.OPTIONAL_HEADER.ImageBase;image=pe.get_memory_mapped_image()
 strings={base+m.start():m.group().decode('ascii') for m in re.finditer(rb'[\x20-\x7e]{5,}\x00',image) if re.search(rb'(?i:rolloff|lens.?shad)|LSC',m.group())}
 for fn in json.load(open(BASE/'pe'/(name+'-functions.json'))):
  start,end=fn['start_va'],fn['end_va'];values={};refs=[];listing=[]
  for ins in md.disasm(pe.get_data(start-base,end-start),start):
   op=ins.operands;candidate=None
   if ins.mnemonic in ['movw','movt'] and len(op)==2 and op[0].type==ARM_OP_REG and op[1].type==ARM_OP_IMM:
    reg=op[0].reg
    if ins.mnemonic=='movw':values[reg]=op[1].imm&65535
    elif reg in values:values[reg]=(values[reg]&65535)|((op[1].imm&65535)<<16);candidate=values[reg]
   elif ins.mnemonic.startswith('ldr') and len(op)==2 and op[1].type==ARM_OP_MEM and op[1].mem.base==ARM_REG_PC:
    at=((ins.address+4)&~3)+op[1].mem.disp
    if base<=at<base+len(image)-4:candidate=struct.unpack_from('<I',image,at-base)[0]
    values.pop(op[0].reg,None)
   else:
    try:
     for reg in ins.regs_access()[1]:values.pop(reg,None)
    except capstone.CsError:pass
   if candidate in strings:refs.append(dict(instruction=hex(ins.address),text=strings[candidate].rstrip('\0'),literal=hex(candidate)))
   listing.append(f'{ins.address:08x}: {ins.mnemonic:12s} {ins.op_str}')
  if refs:
   path=P/(name+'-'+hex(start)+'.asm');path.write_text('\n'.join(listing)+'\n');rows.append(dict(driver=name,start=hex(start),end=hex(end),bytes=end-start,references=refs,disassembly=str(path)));print(name,hex(start),' | '.join(x['text'] for x in refs)[:220])
(P/'stock-lsc-routines.json').write_text(json.dumps(rows,indent=2))
