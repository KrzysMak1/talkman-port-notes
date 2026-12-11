"""Find Thumb references to named helpers in local MainOS PEs."""
from pathlib import Path
import argparse
import os
import re
import sys

WORK = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(WORK / p) for p in (
    "tools/pythondeps", "camera-parity-20261113/gamma",
    "camera-parity-20261113/full-plan/slowmo-20261124")]
from read_windows_system_file import NTFS, read_system
from inspect_slowmo import PE, functions, disasm, Cs, CS_ARCH_ARM, CS_MODE_THUMB
from inspect_mainos import imports

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("dll")
parser.add_argument("pattern")
args = parser.parse_args()
with (WORK / "windows-display-20261125/36.MainOS.ntfs").open("rb") as image:
    data, info = read_system(NTFS(image), "Windows/System32/" + args.dll)
with os.fdopen(os.memfd_create("video-pe"), "w+b") as handle:
    handle.write(data)
    handle.flush()
    pe = PE(f"/proc/self/fd/{handle.fileno()}")
print(info)
pattern = re.compile(args.pattern)
targets = {}
for name, va, _, raw, size in pe.secs:
    for m in re.finditer(rb"[ -~]{4,}", data[raw:raw + size]):
        label = m[0].decode("ascii")
        if pattern.search(label):
            targets[va+m.start()] = label
            print(f"{name} {va+m.start():#x} file {raw+m.start():#x} {label}")

md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
symbols = imports(pe) | targets
for start, size in functions(pe).items():
    low = {}
    refs = []
    for address, _, op, args in md.disasm_lite(pe.read(start, size), start):
        value = None
        if op.startswith("ldr") and "[pc" in args:
            value = pe.u32(((address+4) & ~3) + int(args.partition("#")[2].rstrip("]") or "0", 0))
        elif op in ("movw", "movt"):
            reg, imm = args.split(", #")
            if op == "movw":
                low[reg] = int(imm, 0)
            elif reg in low:
                value = (int(imm, 0) << 16) | low.pop(reg)
        if value in targets:
            refs.append((address, targets[value]))
    if refs:
        print(f"fn {start:#x} {size:#x} {refs}")
        disasm(pe, start, size, symbols)
