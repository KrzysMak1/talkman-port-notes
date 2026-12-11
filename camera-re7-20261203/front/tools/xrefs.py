#!/usr/bin/env python3
"""Locate absolute Thumb references to named fields in the local PE images."""
import argparse
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / 'windows-ref-tools/re'))
from pedis import PE
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB


def references(pe, targets):
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    md.skipdata = True
    for name, va, _, raw, size in pe.secs:
        if name != '.text':
            continue
        low = {}
        for address, _, op, operands in md.disasm_lite(pe.b[raw:raw+size], va):
            if op in ('movw', 'movt'):
                reg, imm = operands.split(', #')
                value = int(imm, 0)
                if op == 'movw':
                    low[reg] = (address, value)
                elif reg in low:
                    previous, fragment = low.pop(reg)
                    target = (value << 16) | fragment
                    if address - previous <= 48 and target in targets:
                        yield address, target
            elif op.startswith('ldr') and '[pc' in operands:
                part = operands.split('#')[-1].removesuffix(']')
                target = pe.u32(((address + 4) & ~3) + (int(part, 0) if '#' in operands else 0))
                if target in targets:
                    yield address, target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('pe', type=Path)
    parser.add_argument('fields', nargs='+')
    options = parser.parse_args()
    pe = PE(options.pe)
    targets = {}
    for field in options.fields:
        for needle in (field.encode() + b'\0', field.encode('utf-16le') + b'\0\0'):
            for _, va, _, raw, size in pe.secs:
                index = pe.b.find(needle, raw, raw + size)
                while index >= 0:
                    targets[va + index - raw] = field
                    index = pe.b.find(needle, index + 1, raw + size)
    for address, target in references(pe, targets):
        print(f'{address:#010x} file={pe.off(address):#x} target={target:#010x} {targets[target]}')


if __name__ == '__main__':
    main()
