import sys,pefile,capstone as c
from pathlib import Path
p=Path(__file__).resolve().parents[2]/'E6c-flash-emu'/'inputs'
data=pefile.PE(str(p/('qccam'+sys.argv[1]+'8992.sys'))).get_memory_mapped_image()
md=c.Cs(c.CS_ARCH_ARM,c.CS_MODE_THUMB);md.skipdata=True
for a in sys.argv[2:]:
 x,y=[int(k,16) for k in a.split('-')]
 for i in md.disasm(data[x-0x400000:y-0x400000],x):print(f'{i.address:x} {i.mnemonic} {i.op_str}')
