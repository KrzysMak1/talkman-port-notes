import os,sys,pefile,capstone as c
from pathlib import Path
src=Path(os.environ['W'])/'local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys'
def load(path):
 p=pefile.PE(str(path));return p.get_memory_mapped_image(),p.OPTIONAL_HEADER.ImageBase
if __name__=='__main__':
 b,base=load(os.environ.get("BIN",src))
 d=c.Cs(c.CS_ARCH_ARM,c.CS_MODE_THUMB);d.skipdata=True
 for a in sys.argv[1:]:
  s,e=[int(i,16) for i in a.split('-')]
  for i in d.disasm(b[s-base:e-base],s):
   x=''
   if '[pc, #' in i.op_str:
    p=(i.address+4 & ~3)+int(i.op_str.split('#')[1].split(']')[0],0)-base
    x='; '+hex(int.from_bytes(b[p:p+4],'little'))
   print('%x %-7s %s %s'%(i.address,i.mnemonic,i.op_str,x))
