#!/usr/bin/env python3
"""Read named ranges from local WinCore or WinISP, with file offsets."""
import argparse
from pathlib import Path
import struct
import pefile
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument("image", choices=("core", "isp"))
cli.add_argument("ranges", nargs="+", help="start:end hex virtual addresses")
args = cli.parse_args()
root = Path(__file__).resolve().parents[3]
pe = pefile.PE(str(root / f"local-resources/extracted/windows-camera-audio/qccam{args.image}8992.sys"), fast_load=True)
data, base = pe.get_memory_mapped_image(), pe.OPTIONAL_HEADER.ImageBase
cs = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
cs.skipdata = True
for span in args.ranges:
    lo, hi = (int(value, 16) for value in span.split(":"))
    for ins in cs.disasm(data[lo-base:hi-base], lo):
        extra = ""
        if ins.mnemonic.startswith("ldr") and "[pc, #" in ins.op_str:
            delta = int(ins.op_str.split("#")[1].split("]")[0], 16)
            literal = ((ins.address + 4) & ~3) + delta
            address, = struct.unpack_from("<I", data, literal-base)
            if base <= address < base + len(data):
                string = data[address-base:address-base+100].split(b"\0")[0]
                extra = f" [{address:#x}]"
                if string and all(32 <= byte < 127 for byte in string):
                    extra += " " + string.decode("ascii")
        print(f"{ins.address:08x} file+{pe.get_offset_from_rva(ins.address-base):06x} "
              f"{ins.mnemonic:10} {ins.op_str}{extra}")
