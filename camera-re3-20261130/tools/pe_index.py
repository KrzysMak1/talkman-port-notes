"""Index direct Thumb calls and code references to local PE strings."""
import argparse
import re
import sys
from pathlib import Path

WORK = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(WORK / "windows-rear-camera-20261030/pythonlib"),
                str(WORK / "windows-ref-tools/re")]
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from pedis import PE

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("pe")
    parser.add_argument("--strings", default="(?!)")
    parser.add_argument("--calls", nargs="*", type=lambda value: int(value, 16), default=[])
    args = parser.parse_args()
    pe = PE(args.pe)
    strings = {}
    for section, va, _, raw, size in pe.secs:
        for match in re.finditer(rb"[ -~]{4,}\x00", pe.b[raw:raw+size]):
            text = match[0][:-1].decode()
            if re.search(args.strings, text, re.I):
                strings[va + match.start()] = text
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    md.skipdata = True
    last = {}
    _, va, _, raw, size = next(section for section in pe.secs if section[0] == ".text")
    for addr, _, op, operands in md.disasm_lite(pe.b[raw:raw+size], va):
        target = None
        if op.startswith("ldr") and "[pc," in operands:
            distance = int(operands.split("#")[-1].rstrip("]"), 0)
            target = pe.u32(((addr + 4) & ~3) + distance)
        elif op in ("movw", "movt") and ", #" in operands:
            reg, value = operands.split(", #")
            value = int(value, 0)
            if op == "movw":
                last[reg] = (addr, value)
            elif reg in last and addr-last[reg][0] <= 20:
                target = (value << 16) | last[reg][1]
        elif op in ("bl", "b.w") and operands.startswith("#") and int(operands[1:], 0) in args.calls:
            print(f"{addr:08x} file={pe.off(addr):06x} {op} {operands}")
        if target in strings:
            print(f"{addr:08x} file={pe.off(addr):06x} -> {target:08x} file={pe.off(target):06x} {strings[target]}")
    for target in args.calls:
        ptr = (target | 1).to_bytes(4, "little")
        for match in re.finditer(re.escape(ptr), pe.b):
            if match.start() % 4 == 0:
                print(f"file={match.start():06x} Thumb pointer -> {target:08x}")

if __name__ == "__main__":
    main()
