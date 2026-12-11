#!/usr/bin/env python3
"""Local PE Thumb disassembly, references and unwind function anchors."""
import re
import sys
import struct
from pathlib import Path

import pefile
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

path, mode, *args = sys.argv[1:]
pe = pefile.PE(path, fast_load=True)
base = pe.OPTIONAL_HEADER.ImageBase
raw = Path(path).read_bytes()
cs = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
cs.skipdata = True
section = next(s for s in pe.sections if s.Name.startswith(b".text"))
text_va = base + section.VirtualAddress
text_data = section.get_data()[:section.Misc_VirtualSize]
pdata = next(s for s in pe.sections if s.Name.startswith(b".pdata")).get_data()
starts = sorted({base + (rva & ~1) for rva, info in struct.iter_unpack("<II", pdata)
                 if text_va <= base + rva < text_va + len(text_data)})

def read(va, length):
    return pe.get_data(va - base, length)

def location(va):
    return f"{va:08x} file+{pe.get_offset_from_rva(va-base):06x}"

def address(offset):
    return base + pe.get_rva_from_offset(offset)

if mode == "asm":
    low, high = map(lambda value: int(value, 16), args)
    for va, size, op, operands in cs.disasm_lite(read(low, high-low), low):
        print(f"{location(va)} {'<entry>' if va in starts else '       '} {op:10} {operands}")
    sys.exit()

targets = set()
if mode == "refs":
    for value in args:
        if value.startswith("@"):
            targets.add(address(int(value[1:], 16)))
        elif value.startswith("="):
            targets.add(int(value[1:], 16))
        else:
            for match in re.finditer(re.escape(value.encode()) + b"\x00", raw):
                targets.add(address(match.start()))
    for v in sorted(targets):
        print("target", hex(v))
elif mode == "operands":
    patterns = [re.compile(arg) for arg in args]
else:
    raise ValueError(mode)

from bisect import bisect_right
lows = {}
for va, size, op, operands in cs.disasm_lite(text_data, text_va):
    found = None
    if mode == "operands":
        if any(pattern.search(operands) for pattern in patterns):
            found = ""
    else:
        if op in ("bl", "blx", "b", "b.w") and operands.startswith("#"):
            target = int(operands[1:], 0)
            if target in targets:
                found = hex(target)
        if op.startswith("ldr") and "[pc" in operands:
            match = re.search(r"\[pc(?:, #(-?0x[\da-f]+|-?\d+))?\]", operands)
            if match:
                anchor = ((va+4)&~3) + int(match.group(1) or "0", 0)
                data = read(anchor, 4)
                if len(data) == 4:
                    target, = struct.unpack("<I", data)
                    if target in targets:
                        found = f"literal {anchor:#x} = {target:#x}"
        if op == "movw":
            reg, literal = operands.split(", #")
            lows[reg] = (va, int(literal, 0))
        if op == "movt":
            reg, literal = operands.split(", #")
            previous, low = lows.get(reg, (0, 0))
            target = (int(literal, 0) << 16) | low
            if va-previous < 64 and target in targets:
                found = f"movw {previous:#x} = {target:#x}"
    if found is not None:
        enclosing = starts[bisect_right(starts, va)-1]
        print(f"{location(va)} [{enclosing:#x}] {op:10} {operands} {found}")
