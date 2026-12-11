from pathlib import Path
import sys,json
P=Path(__file__).resolve().parent;R=P.parents[1]
sys.path[:0]=[str(R/'work/windows-rear-camera-20261030/pythonlib')]
import pefile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
address=int(sys.argv[1],0);pe=pefile.PE(str(R/'work/local-resources/extracted/windows-camera-audio/qccamcore8992.sys'));base=pe.OPTIONAL_HEADER.ImageBase;image=pe.get_memory_mapped_image()
functions=json.loads((R/'$PROJECT/archiwum/aparat/wyniki/windows-rear-driver-20261030/pe/qccamcore8992-functions.json').read_text());f=next(f for f in functions if f['start_va']==address)
md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);md.skipdata=True;out=[]
for i in md.disasm(image[address-base:f['end_va']-base],address):
 annotation=''
 if i.mnemonic.startswith('ldr') and '[pc, #' in i.op_str:
  try:
   imm=int(i.op_str.split('[pc, #')[1].split(']')[0],0);p=((i.address+4)&~3)+imm;v=int.from_bytes(image[p-base:p-base+4],'little');annotation=' ; literal '+hex(v)
   if base<=v<base+len(image):
    raw=image[v-base:v-base+180].split(b'\0')[0]
    if raw and all(32<=b<127 for b in raw):annotation+=' '+raw.decode()
  except (ValueError,IndexError):pass
 out.append(f'{i.address:08x}: {i.mnemonic:12s} {i.op_str}{annotation}')
d=P/'analysis';d.mkdir(exist_ok=True);(d/(f'{address:08x}.asm')).write_text('\n'.join(out)+'\n');print('\n'.join(out))
