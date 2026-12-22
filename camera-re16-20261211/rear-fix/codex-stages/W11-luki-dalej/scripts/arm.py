from pathlib import Path
import sys,struct
c=Path(__file__).resolve().parents[4]
sys.path[:0]=[str(c/'.pylib'),str(c/'v2/tests')]
import capstone as cs
from pe_unicorn_v2 import *
e=ArmPeEmulator(BIN_ICAROS)
d=cs.Cs(cs.CS_ARCH_ARM,cs.CS_MODE_THUMB);d.skipdata=True
def dis(va,n):
 for i in d.disasm(e.read(va,n),va):print('%08x'%i.address,i.mnemonic,i.op_str)
if __name__=='__main__':dis(int(sys.argv[1],16),int(sys.argv[2],16))
def xref(addr):
 b=e.read(0x10001000,0x2a0000)
 lo=addr&0xffff
 op=struct.pack('<H',0xf240|((lo>>12)&15)|((lo>>1)&1024))
 i=b.find(op)
 while i!=-1:
  w=struct.unpack_from('<H',b,i+2)[0]
  if not i%2 and w&0xf0ff==((lo&0x700)<<4)|(lo&255):
   print(hex(0x10001000+i));dis(0x10001000+i,16)
  i=b.find(op,i+1)
def loads(offset):
 b=e.read(0x10000000,0x2a0000)
 return [i+0x10000000 for i in range(0,len(b)-4,2) if b[i+1]==0xf8 and b[i]>>4 in [9,11,13] and b[i+2]==offset%256 and b[i+3]&15==offset>>8]
