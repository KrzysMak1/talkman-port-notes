from pe_unicorn import *
from capstone import *
import sys
a=ArmPeEmulator(BIN_CORE)
for region in sys.argv[1:]:
 x,y=[int(z,16) for z in region.split('-')]
 for i in Cs(CS_ARCH_ARM,CS_MODE_THUMB).disasm(a.read(x,y-x),x):
  print('%x'%i.address,i.mnemonic,i.op_str)
