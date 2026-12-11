"""Find diagnostic string references in local W10M ARM32 PE functions."""
from pathlib import Path
import subprocess
import sys

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
for entry in ("windows-rear-camera-20261030/pythonlib", "windows-ref-tools/re"):
    sys.path.insert(0, str(root / entry))
from pedis import PE
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

needles = {
    "core": [b"TemporalDenoise.cpp", b"Temporal denoise not", b"IsTemporalDenoiseByPassed failed"],
    "isp": [b"CPP Drv config process frame temporal", b"CPP Drv error config process frame TNR",
            b"Next state output buffer is NULL"],
}
for binary, strings in needles.items():
    image = root / f"local-resources/extracted/windows-camera-audio/qccam{binary}8992.sys"
    pe = PE(image)
    targets = {}
    print(binary, "image", hex(pe.base))
    for needle in strings:
        offset = pe.b.index(needle)
        for _, va, _, raw, size in pe.secs:
            if raw <= offset < raw + size:
                targets[va + offset - raw] = needle
                print(hex(va + offset - raw), hex(offset), needle)
                break
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    md.skipdata = True
    functions = subprocess.check_output(
        [sys.executable, "-B", root / "windows-ref-tools/re/pdata.py", image], text=True)
    for line in functions.splitlines():
        address, size = line.split()
        function = int(address, 16)
        registers = {}
        for address, _, mnemonic, operands in md.disasm_lite(pe.read(function, int(size)), function):
            pair = operands.split(", ", 1)
            if len(pair) != 2:
                continue
            dest, src = pair
            if mnemonic.startswith("ldr") and src.startswith("[pc, #"):
                literal = ((address + 4) & ~3) + int(src[6:-1], 0)
                value = pe.u32(literal)
                registers[dest] = value
            elif mnemonic == "add" and src == "pc" and registers.get(dest) is not None:
                value = (registers[dest] + address + 4) & 0xffffffff
            elif mnemonic.startswith("adr") and src.startswith("#"):
                value = ((address + 4) & ~3) + int(src[1:], 0)
            else:
                registers.pop(dest, None)
                continue
            for va, needle in targets.items():
                if value is not None and va - 45 <= value <= va:
                    print(f"function {function:x} inst {address:x} file+{pe.off(address):x} "
                          f"string {value:x} {needle!r}")
