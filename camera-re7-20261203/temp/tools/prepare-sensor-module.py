#!/usr/bin/env python3
"""Stage only the paired ioctl/close imports of the pinned v19 Clark ELF."""
import hashlib
import io
from pathlib import Path
import struct
import sys

OUTPUT = Path(__file__).resolve().parents[1]
WORK = OUTPUT.parents[1]
sys.path[:0] = [
    str(WORK / "image-tuning-port-20261031/pythonlib"),
    str(WORK / "windows-rear-camera-20261030/pythonlib"),
]
import lief
from elftools.elf.elffile import ELFFile

MODULE = Path("vendor/lib/libmmcamera2_sensor_modules.so")
SOURCE = WORK / "android-19/vendor/msft/talkman/proprietary" / MODULE
PIN = "0e8aa8cce31d5e8b4d829cfa646026644960dc236570c7bcf5d48131ef607739"
RENAME = {"tlio0": "tlit0", "close": "tlcl0"}

def elf(data):
    return ELFFile(io.BytesIO(data))

def sha256(data):
    return hashlib.sha256(data).hexdigest()

def needed(elf_file):
    return [t.needed for t in elf_file.get_section_by_name(".dynamic").iter_tags()
            if t.entry.d_tag == "DT_NEEDED"]

source = SOURCE.read_bytes()
assert sha256(source) == PIN
binary = lief.parse(str(SOURCE))
for old, new in RENAME.items():
    symbol = binary.get_dynamic_symbol(old)
    assert symbol is not None
    symbol.name = new

# Same import/version technique as full-plan/sensor-ack/patch_sensor_module.py.
raw = bytearray(binary.write_to_bytes())
candidate = elf(raw)
versym = candidate.get_section_by_name(".gnu.version")
indices = {}
for i, symbol in enumerate(candidate.get_section_by_name(".dynsym").iter_symbols()):
    if symbol.name in RENAME.values():
        struct.pack_into("<H", raw, versym["sh_offset"] + 2 * i, 1)
        indices[symbol.name] = i
assert indices.keys() == set(RENAME.values())

original, candidate = elf(source), elf(raw)
assert needed(original) == needed(candidate)
assert needed(candidate).count("libtalkman_sensor_ack.so") == 1
assert all(not (s["p_type"] == "PT_LOAD" and s["p_flags"] & 3 == 3)
           for s in candidate.iter_segments())
for section in (".text", ".plt", ".rodata", ".ARM.exidx", ".ARM.extab",
                ".data.rel.ro", ".data", ".rel.dyn", ".rel.plt", ".got"):
    before = original.get_section_by_name(section)
    if before is None:
        continue
    after = candidate.get_section_by_name(section)
    assert before["sh_addr"] == after["sh_addr"] and before.data() == after.data(), section
    print(f"PASS unchanged bytes and address {section} offset={before['sh_offset']:#x}")

old_versions = original.get_section_by_name(".gnu.version")
new_versions = candidate.get_section_by_name(".gnu.version")
old_symbols = list(original.get_section_by_name(".dynsym").iter_symbols())
new_symbols = list(candidate.get_section_by_name(".dynsym").iter_symbols())
assert len(old_symbols) == len(new_symbols)
for i, (old, new) in enumerate(zip(old_symbols, new_symbols)):
    assert new.name == RENAME.get(old.name, old.name)
    assert dict(old.entry.items()) | {"st_name": new["st_name"]} == dict(new.entry.items())
    version = old_versions.get_symbol(i)["ndx"]
    if i in indices.values():
        assert old["st_shndx"] == "SHN_UNDEF"
        version = "VER_NDX_GLOBAL"
        print(f"PASS relocation import index={i} {old.name} -> {new.name}")
    assert new_versions.get_symbol(i)["ndx"] == version
out = OUTPUT / "build/rom-overlay" / MODULE
out.parent.mkdir(parents=True, exist_ok=True)
out.write_bytes(raw)
print(f"PASS sha256 {sha256(raw)} {out.relative_to(OUTPUT)}")
