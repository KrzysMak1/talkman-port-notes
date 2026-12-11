"""Resolve simple Thumb literal-pool plus PC references in the saved listings."""
import re
import struct
import sys
from pathlib import Path

elf = Path(sys.argv[1]).read_bytes()
listing = Path(sys.argv[2]).read_text().splitlines()
targets = {int(word, 16) for word in sys.argv[3:]}
last = {}
for line in listing:
    load = re.search(r'^\s*([0-9a-f]+):.*\bldr(?:\.w)?\s+([^,]+), \[pc,.*@ 0x([0-9a-f]+)', line)
    if load:
        addr, register, literal = load.groups()
        last[register] = int(addr, 16), int(literal, 16)
    add = re.search(r'^\s*([0-9a-f]+):.*\badd\s+([^,]+), pc$', line)
    if add:
        addr, register = add.groups()
        addr = int(addr, 16)
        begin, literal = last.pop(register, (0, 0))
        if addr - begin < 64 and 0 < literal <= len(elf) - 4:
            target = (addr + 4 + struct.unpack_from('<i', elf, literal)[0]) & 0xffffffff
            if target in targets or 0x9190 <= target < 0x9200 and not targets:
                print(hex(begin), hex(addr), hex(target), elf[target:target+100].split(b'\0')[0])
