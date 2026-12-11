#!/usr/bin/env python3
"""Display a specified executable slice of the local split Hexagon ELF."""
import pathlib
import struct
import subprocess
import sys
import tempfile

firmware = pathlib.Path(__file__).resolve().parents[3] / 'local-resources/extracted/modem-firmware/image'
header = (firmware / 'modem.b00').read_bytes()
start, stop = (int(value, 16) for value in sys.argv[1:])
phoff = struct.unpack_from('<I', header, 28)[0]
entsize, count = struct.unpack_from('<HH', header, 42)
for segment in range(count):
    typ, _, va, _, size, _, flags, _ = struct.unpack_from('<8I', header, phoff + entsize * segment)
    if typ == 1 and flags & 1 and va <= start < stop <= va + size:
        break
else:
    raise SystemExit('range not in an executable PT_LOAD')
data = (firmware / f'modem.b{segment:02}').read_bytes()[start-va:stop-va]
names = b'\0.text\0.shstrtab\0'
elf_header = struct.pack('<16sHHIIIIIHHHHHH', b'\x7fELF\x01\x01\x01', 2, 164, 1, start,
                         0, 52, 0, 52, 0, 0, 40, 3, 2)
offset = len(elf_header) + 120
text_section = struct.pack('<10I', 1, 1, 6, start, offset, len(data), 0, 0, 4, 0)
names_section = struct.pack('<10I', 7, 3, 0, 0, offset + len(data), len(names), 0, 0, 1, 0)
with tempfile.NamedTemporaryFile(dir=pathlib.Path(__file__).parent, suffix='.elf') as elf:
    elf.write(elf_header + bytes(40) + text_section + names_section + data + names)
    elf.flush()
    subprocess.run(['llvm-objdump', '-d', elf.name], check=True)
