"""Locate PC-relative log anchors in the locally extracted PE images."""
from pathlib import Path
import struct
import sys

from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB

root = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(root / "windows-ref-tools/re"))
from pedis import PE

path = next((root / "local-resources/extracted").rglob(sys.argv[1]))
pe = PE(str(path))
addresses = {}
for target in sys.argv[2:]:
    for _, va, _, raw, size in pe.secs:
        data = pe.b[raw:raw + size]
        offset = data.find(target.encode())
        if offset >= 0:
            addresses[va + offset] = target
            print(f"{target}: VA={va+offset:#x}, file={raw+offset:#x}")
md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
for name, va, sz, raw, size in pe.secs:
    if name not in (".text", "PAGE"):
        continue
    for i in range(raw, raw + min(sz, size) - 4, 2):
        loc = va + i - raw
        word = struct.unpack_from("<H", pe.b, i)[0]
        if word & 0xf800 == 0x4800:
            literal = ((loc + 4) & ~3) + (word & 255) * 4
        elif word in (0xf85f, 0xf8df):
            off = struct.unpack_from("<H", pe.b, i + 2)[0] & 0xfff
            literal = ((loc + 4) & ~3) + (off if word == 0xf8df else -off)
        else:
            continue
        try:
            target = pe.u32(literal)
        except ValueError:
            continue
        if target in addresses:
            print(f"  {loc:#x} -> {target:#x} {addresses[target]}")
