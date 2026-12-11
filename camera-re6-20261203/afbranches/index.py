"""Indeks Thumb w zakresach .pdata, także PAGE, oraz wskaźników w PE."""
import argparse
from collections import defaultdict
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
sys.path[:0] = [str(WORK / p) for p in (
    'windows-rear-camera-20261030/pythonlib', 'windows-ref-tools/re')]
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from pedis import PE


def index(image):
    pe = PE(image)
    header = struct.unpack_from('<I', pe.b, 0x3c)[0]
    exception_directory = header + 24 + 96 + 3 * 8
    rva, size = struct.unpack_from('<II', pe.b, exception_directory)
    decoder = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    decoder.skipdata = True
    targets = defaultdict(list)
    functions = {}
    for begin, unwind in struct.iter_unpack('<II', pe.read(pe.base + rva, size)):
        start = (begin + pe.base) & ~1
        length = ((unwind >> 2) & 0x7ff if unwind & 3 else
                  pe.u32(pe.base + unwind) & 0x3ffff) * 2
        functions[start] = length
        lo = {}
        for address, _, op, args in decoder.disasm_lite(pe.read(start, length), start):
            if op.startswith('b') and not op.startswith(('bic', 'bfi', 'bfc', 'bkpt')) and args.startswith('#'):
                target = int(args[1:], 0)
                if start <= target < start + length:
                    continue
                targets[target].append((start, address, op))
            elif op == 'movw' or op == 'movt':
                reg, imm = args.split(', #')
                if op == 'movw':
                    lo[reg] = (address, int(imm, 0))
                elif reg in lo and address - lo[reg][0] <= 20:
                    targets[int(imm, 0) << 16 | lo[reg][1]].append((start, address, op))
            elif op.startswith('ldr') and '[pc' in args and ']' in args:
                imm = int(args.split('#')[-1].rstrip(']'), 0) if '#' in args else 0
                literal = ((address + 4) & ~3) + imm
                targets[pe.u32(literal)].append((start, address, 'literal'))
    return pe, functions, targets


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('image')
    parser.add_argument('targets', nargs='+', type=lambda v: int(v, 16))
    args = parser.parse_args()
    pe, functions, targets = index(args.image)
    for target in args.targets:
        file_offset = pe.off(target)
        if file_offset is not None:
            print(f'{target:08x} file={file_offset:06x} len={functions.get(target, 0)}')
        else:
            print(f'{target:08x} literal outside PE')
        keys = (target,) if file_offset is None else dict.fromkeys((target, target | 1))
        for key in keys:
            for start, address, op in targets[key]:
                print(f'  {start:08x} @ {address:08x} file={pe.off(address):06x} {op}')
            if file_offset is None:
                continue
            for name, va, _, raw, size in pe.secs:
                if name in ('.reloc', '.pdata'):
                    continue
                needle = struct.pack('<I', key)
                data = pe.b[raw:raw + size]
                match = data.find(needle)
                while match >= 0:
                    if match % 4 == 0:
                        print(f'  aligned {name} {va + match:08x} file={raw + match:06x} -> {key:08x}')
                    match = data.find(needle, match + 1)


if __name__ == '__main__':
    main()
