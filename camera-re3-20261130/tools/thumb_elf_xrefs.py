"""Find common Thumb PIC string references in the checked local ARM ELFs."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "windows-rear-camera-20261030/pythonlib"))
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from elftools.elf.elffile import ELFFile

with open(sys.argv[1], "rb") as stream:
    elf = ELFFile(stream)
    text = elf.get_section_by_name(".text")
    rodata = elf.get_section_by_name(".rodata")
    start = text["sh_addr"]
    data = text.data()
    targets = set()
    for needle in sys.argv[2:]:
        target = rodata.data().find(needle.encode())
        if target >= 0:
            targets.add((rodata["sh_addr"] + target, needle))
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    md.skipdata = True
    last = {}
    for address, _, op, operands in md.disasm_lite(data, start):
        if op.startswith("ldr") and "[pc," in operands:
            operand = int(operands.split("#")[-1].rstrip("]!"), 0)
            offset = ((address + 4) & ~3) + operand - start
            if 0 <= offset <= len(data) - 4:
                last[operands.split(",")[0]] = (address, int.from_bytes(data[offset:offset+4], "little"))
        if op == "add" and operands.endswith(", pc"):
            reg = operands.split(",")[0]
            if reg not in last:
                continue
            prev, value = last[reg]
            target = (value + address + 4) & 0xffffffff
            for expected, name in targets:
                if address - prev <= 32 and target == expected:
                    print(f"{address:#x} -> {target:#x} {name}")
