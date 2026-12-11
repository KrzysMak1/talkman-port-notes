"""Private, read-only Windows PE disassembly; output stays in this investigation."""
from pathlib import Path
import sys,json,struct,argparse
P=Path(__file__).resolve().parent;R=P.parents[2]
sys.path.insert(0,str(R/'work/windows-rear-camera-20261030/pythonlib'))
import pefile
from capstone import Cs,CS_ARCH_ARM,CS_MODE_THUMB
args=argparse.ArgumentParser();args.add_argument('--image');args.add_argument('addresses',nargs='+');opt=args.parse_args()
source=P/'windows-user-pipeline'/opt.image if opt.image else R/'work/local-resources/extracted/windows-camera-audio/qccamcore8992.sys'
pe=pefile.PE(str(source))
base=pe.OPTIONAL_HEADER.ImageBase;data=pe.get_memory_mapped_image()
fs=[]
for s in pe.sections:
 if s.Name.rstrip(b'\0')!=b'.pdata':continue
 raw=s.get_data()
 for off in range(0,len(raw)-7,8):
  start,unwind=struct.unpack_from('<II',raw,off);start&=~1;flag=unwind&3
  if not start or not unwind:continue
  if flag in [1,2]:length=((unwind>>2)&0x7ff)*2
  elif flag==0:length=(struct.unpack('<I',pe.get_data(unwind,4))[0]&0x3ffff)*2
  else:continue
  if length and start+length<=len(data):fs.append(dict(start_va=base+start,end_va=base+start+length))
md=Cs(CS_ARCH_ARM,CS_MODE_THUMB);md.skipdata=True
for a in opt.addresses:
 address=int(a,0);f=next(f for f in fs if f['start_va']<=address<f['end_va'])
 out=[]
 for i in md.disasm(data[f['start_va']-base:f['end_va']-base],f['start_va']):
  ann=''
  if i.mnemonic.startswith('ldr')and'[pc, #'in i.op_str:
   try:
    imm=int(i.op_str.split('[pc, #')[1].split(']')[0],0);p=((i.address+4)&~3)+imm;v=int.from_bytes(data[p-base:p-base+4],'little');ann=' ; '+hex(v)
    if base<=v<base+len(data):
     raw=data[v-base:v-base+180].split(b'\0')[0]
     if raw and all(32<=c<127 for c in raw):ann+=' '+raw.decode()
   except(ValueError,IndexError):pass
  out.append(f'{i.address:08x}: {i.mnemonic:12s} {i.op_str}{ann}')
 path=P/f'{f["start_va"]:08x}.asm';path.write_text('\n'.join(out)+'\n')
 print(path.name, len(out),'instructions');print('\n'.join(out[:180]))
