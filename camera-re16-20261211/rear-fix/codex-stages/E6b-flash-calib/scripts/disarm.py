#!/usr/bin/env python3
"""dis.py START END  - dezasembler Thumb-2 (capstone) VA z qccamflash8992.sys (tylko do analizy własnej)"""
import sys, pefile, capstone
pe = pefile.PE(sys.argv[3] if len(sys.argv) > 3 else 'inputs/qccamflash8992.sys')
base = pe.OPTIONAL_HEADER.ImageBase
img = pe.get_memory_mapped_image()
a, b = int(sys.argv[1], 0), int(sys.argv[2], 0)
md = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB)
md.detail = False
code = img[a-base:b-base]
for i in md.disasm(code, a):
    print(f'{i.address:08x}  {i.mnemonic:8s} {i.op_str}')
