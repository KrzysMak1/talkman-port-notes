"""Locate local image-processing code and shader metadata without exporting binaries."""
from collections import defaultdict
import json
from pathlib import Path
import re
import sys

from replay_registers import Icaros, WORK, kernel_dcc
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

SHADERS = WORK / "icaros-gpu/dxbc/index.json"


def main():
    core, _ = kernel_dcc()
    icaros = Icaros()
    engine = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    engine.skipdata = True
    targets = defaultdict(list)
    for item in json.loads(SHADERS.read_text()):
        offset = item["offset"]
        raw = icaros.pe.__data__[offset:offset+item["size"]]
        names = {m.decode() for m in re.findall(
            rb'(?:sharpen|bm3d|chromaNoise)[A-Za-z0-9_]*', raw, re.IGNORECASE)}
        if names:
            va = icaros.base + icaros.pe.get_rva_from_offset(offset)
            targets[va].append(item["sha"])
            print("shader", hex(offset), hex(va), item["sha"], sorted(names))
    for image in (core, icaros):
        section = next(s for s in image.pe.sections if s.Name.startswith(b".text"))
        va = image.base + section.VirtualAddress
        code = section.get_data()
        for address, _, mnemonic, operand in engine.disasm_lite(code, va):
            if image is core and mnemonic == "movw" and re.search(
                    r"#0x(?:6fbc|6fc0|6fc4|6fe0|7000|7020)", operand):
                print("WinCore WNR xref", hex(address), mnemonic, operand)
            elif image is icaros and mnemonic == "movw":
                reg, imm = operand.split(", ")
                for target, hashes in targets.items():
                    if int(imm[1:], 0) != target & 0xffff:
                        continue
                    for addr, _, mn, op in engine.disasm_lite(
                            code[address-va+4:address-va+44], address+4):
                        if mn == "movt" and op == f"{reg}, #{target >> 16:#x}":
                            print("Icaros DXBC xref", hex(address), hex(addr), *hashes)
    if len(sys.argv) > 1:
        image = icaros if sys.argv[1] == "icaros" else core
        start = int(sys.argv[2], 0)
        size = int(sys.argv[3], 0)
        print("file", hex(image.pe.get_offset_from_rva(start-image.base)))
        for address, _, mnemonic, operand in engine.disasm_lite(bytes(image.u.mem_read(start, size)), start):
            print(f"{address:08x} {mnemonic:10} {operand}")


if __name__ == "__main__":
    main()
