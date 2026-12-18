"""find_imm.py - E6c: szuka w qccamcore8992.sys (ARM Thumb-2) instrukcji z podanymi stalymi (movw/add/ldr imm) przez Capstone."""
import sys, pefile, capstone
from pathlib import Path
p = Path(__file__).resolve().parent.parent / 'inputs' / 'qccamcore8992.sys'
pe = pefile.PE(str(p)); base = pe.OPTIONAL_HEADER.ImageBase
md = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB | capstone.CS_MODE_V8); md.detail = False
wanted = {int(a, 16) for a in sys.argv[1:]}
for s in pe.sections:
    if not (s.Characteristics & 0x20000000): continue
    data = s.get_data(); va = base + s.VirtualAddress
    off = 0
    while off < len(data) - 2:
        got = False
        for ins in md.disasm(data[off:off + 4], va + off, 1):
            got = True
            for w in wanted:
                if ('#0x%x' % w) in ins.op_str:
                    print('0x%x: %s %s' % (ins.address, ins.mnemonic, ins.op_str))
            off += ins.size
        if not got: off += 2
