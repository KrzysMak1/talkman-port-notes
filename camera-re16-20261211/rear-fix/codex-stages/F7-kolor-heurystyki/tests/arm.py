"""Small Thumb disassembly helper. Uses the local MainOS binaries."""
from pe_unicorn_v2 import ArmPeEmulator, BIN_ICAROS, BIN_CORE, BIN_REAR
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
import sys
if __name__ == '__main__':
    cs = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    cs.skipdata = True
    for span in sys.argv[1:]:
        a,b = (int(x,16) for x in span.split('-'))
        pe = ArmPeEmulator(BIN_REAR if span.startswith("0") else BIN_ICAROS if a >= 0x10000000 else BIN_CORE)
        for i in cs.disasm(pe.read(a,b-a),a):
            print('%x %s %s' % (i.address,i.mnemonic,i.op_str))
