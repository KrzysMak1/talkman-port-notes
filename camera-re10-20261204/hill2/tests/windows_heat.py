#!/usr/bin/env python3
"""Read the local Windows driver to verify the two cooldown literals."""
from pathlib import Path

from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
import pefile

root = Path(__file__).resolve().parents[3]
image = root / 'local-resources/extracted/windows-camera-flash/qccamflash8992.sys'
pe = pefile.PE(str(image))
base = pe.OPTIONAL_HEADER.ImageBase
decoder = Cs(CS_ARCH_ARM, CS_MODE_THUMB)

for start, stop in ((0x406B1C, 0x406C6E), (0x408450, 0x408520),
                    (0x409C36, 0x409C78), (0x409CDC, 0x409D86)):
    print(f'VA={start:#x}, file={pe.get_offset_from_rva(start - base):#x}')
    instructions = list(decoder.disasm(pe.get_data(start - base, stop - start), start))
    for insn in instructions:
        print(f'{insn.address:08x} {insn.mnemonic:10} {insn.op_str}')
    if start == 0x406B1C:
        scale = next(insn for insn in instructions if insn.address == 0x406BB2)
        assert scale.mnemonic == 'movw' and scale.op_str == 'r2, #0x2710'

for va, expected in ((0x406C8C, 8_000_000), (0x406C80, 16_000_000)):
    rva = va - base
    value = pe.get_dword_at_rva(rva)
    assert value == expected, (hex(va), value)
    print(f'literal VA={va:#x} file={pe.get_offset_from_rva(rva):#x}: {value}')
print('PASS branch scale and cooldown literals')
