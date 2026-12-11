#!/usr/bin/env python3
"""Read Thumb instructions and exception-table function starts from the local WinCore."""
from bisect import bisect_right
from pathlib import Path
import struct
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(WORK / "windows-rear-camera-20261030/pythonlib"))
import pefile
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

PE = pefile.PE(str(WORK / "local-resources/extracted/windows-camera-audio/qccamcore8992.sys"))
BASE = PE.OPTIONAL_HEADER.ImageBase
IMAGE = PE.get_memory_mapped_image()
MD = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
MD.skipdata = True
PDATA = next(sec for sec in PE.sections if sec.Name.startswith(b".pdata"))
STARTS = sorted({BASE + (rva & ~1) for rva, _ in struct.iter_unpack(
    "<II", PDATA.get_data()[:PDATA.Misc_VirtualSize]) if rva})


def function(address):
    return STARTS[bisect_right(STARTS, address) - 1]


def instructions(start, end):
    return MD.disasm_lite(IMAGE[start-BASE:end-BASE], start)


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        start, _, size = arg.partition("+")
        start = int(start, 16)
        end = start + int(size, 16) if size else STARTS[bisect_right(STARTS, start)]
        print(f"{start:#x}, plik {PE.get_offset_from_rva(start-BASE):#x}")
        for a, _, op, args in instructions(start, end):
            print(f"{a:08x} {op:10} {args}")
