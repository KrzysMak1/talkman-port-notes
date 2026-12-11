#!/usr/bin/env python3
"""Build local ARM32 Gamma44/LTM44 variants from pinned ROM v17 inputs."""
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
BUILD = OUT / "build/isp"
sys.path[:0] = [str(WORK / p / "pythonlib") for p in
                ("image-tuning-port-20261031", "windows-rear-camera-20261030")]
import lief
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from elftools.elf.elffile import ELFFile

ANDROID = WORK / "android-19"
VENDOR = ANDROID / "vendor/msft/talkman/proprietary/vendor/lib"
CLANG = ANDROID / "prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang"
DEPENDENCY = "libtalkman_windows_gamma.so"
HOOKS = {
    "gamma44": ("0ee2053dd47c88fbfcfbffa8591fe3962a76bf5956cc8e12635c5fbb72b37813", [
        (0x2adc, "talkman_gamma_aec", "r3", 4),
    ]),
    "ltm44": ("0a0072a06cdc2f04a90580f286c4ce4332256fcaaf1d9e7550b59b42fdf86308", [
        (0x2ad8, "talkman_ltm_aec", "r3", 4),
        (0x3594, "talkman_ltm_dmi", "r2", 4),
        (0x49f8, "talkman_ltm_streamoff", "r3", 4),
    ]),
}


def branch(source, target):
    delta = target - source - 4
    assert delta % 2 == 0 and -(1 << 24) <= delta < (1 << 24)
    v = delta & 0x1ffffff
    sign, i1, i2 = v >> 24, (v >> 23) & 1, (v >> 22) & 1
    return struct.pack("<HH", 0xf000 | (sign << 10) | ((v >> 12) & 1023),
                       0x9000 | ((1 ^ i1 ^ sign) << 13) | ((1 ^ i2 ^ sign) << 11) |
                       ((v >> 1) & 2047))


def build(name, digest, hooks):
    source = VENDOR / f"libmmcamera_isp_{name}.so"
    destination = BUILD / source.name
    assert sha256(source.read_bytes()).hexdigest() == digest
    elf = lief.parse(str(source))
    old_text = elf.get_section(".text").virtual_address
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    if DEPENDENCY not in elf.libraries:
        elf.add_library(DEPENDENCY)
    rw = lief.ELF.Segment()
    rw.type = lief.ELF.Segment.TYPE.LOAD
    rw.flags = lief.ELF.Segment.FLAGS.R | lief.ELF.Segment.FLAGS.W
    rw.alignment = 4096
    rw.content = [0] * 4096
    rw = elf.add(rw)

    asm = [".syntax unified", ".thumb", ".text"]
    prefixes = []
    for i, (entry, name_c, original, span) in enumerate(hooks):
        # LIEF may remap the input sections while adding its first segment.
        delta = elf.get_section(".text").virtual_address - old_text
        prefix = bytes(elf.get_content_from_virtual_address(entry + delta, span))
        ops = list(md.disasm(prefix, entry))
        assert sum(op.size for op in ops) == span
        for op in ops:
            assert "pc" not in op.op_str and not op.mnemonic.startswith(("b", "cb"))
        prefixes.append(prefix)
        symbol = lief.ELF.Symbol()
        symbol.name = name_c
        symbol.type = lief.ELF.Symbol.TYPE.FUNC
        symbol.binding = lief.ELF.Symbol.BINDING.GLOBAL
        symbol = elf.add_dynamic_symbol(symbol)
        rel = lief.ELF.Relocation(rw.virtual_address + 4*i,
                                  lief.ELF.Relocation.TYPE.ARM_GLOB_DAT,
                                  lief.ELF.Relocation.ENCODING.REL)
        rel.symbol = symbol
        elf.add_dynamic_relocation(rel)
        asm.extend([
            ".p2align 2", f".global hook_{i}", f"hook_{i}:",
            "push {r4,lr}", f"ldr.w ip, delta_{i}",
            f".global add_{i}", f"add_{i}: add ip,pc", "ldr.w ip,[ip]",
            f"adr.w {original}, original_{i}", f"adds {original},#1",
            "blx ip", "pop {r4,pc}",
            ".p2align 2", f".global delta_{i}", f"delta_{i}: .word 0",
            f"original_{i}: .byte " + ",".join(map(str, prefix)),
            f".global back_{i}", f"back_{i}: b.w back_{i}",
        ])

    asm_file, obj = BUILD / f"{name}.S", BUILD / f"{name}.o"
    asm_file.write_text("\n".join(asm) + "\n")
    subprocess.run([str(CLANG), "--target=armv7a-linux-androideabi29", "-mthumb", "-c",
                    str(asm_file), "-o", str(obj)], check=True)
    with obj.open("rb") as f:
        e = ELFFile(f)
        stub = bytearray(e.get_section_by_name(".text").data())
        syms = {s.name: s["st_value"] for s in e.get_section_by_name(".symtab").iter_symbols()}

    rx = lief.ELF.Segment()
    rx.type = lief.ELF.Segment.TYPE.LOAD
    rx.flags = lief.ELF.Segment.FLAGS.R | lief.ELF.Segment.FLAGS.X
    rx.alignment = 4096
    rx.content = list(stub) + [0] * (4096 - len(stub))
    elf.add(rx)
    elf.write(str(destination))
    data = bytearray(destination.read_bytes())
    with destination.open("rb") as f:
        e = ELFFile(f)
        delta = e.get_section_by_name(".text")["sh_addr"] - old_text
        load = [s.header for s in e.iter_segments() if s["p_type"] == "PT_LOAD"]
        assert all(s.p_flags & 3 != 3 for s in load)
        base = next(s.p_vaddr for s in load if s.p_flags & 1 and
                    data[s.p_offset:s.p_offset + len(stub)] == stub)
        symtab = e.get_section_by_name(".dynsym")
        got = {symtab.get_symbol(r["r_info_sym"]).name: r["r_offset"]
               for s in e.iter_sections() if s["sh_type"] == "SHT_REL"
               for r in s.iter_relocations() if r["r_info_type"] == 21}

    def offset(va):
        return next(va - s.p_vaddr + s.p_offset for s in load
                    if s.p_vaddr <= va < s.p_vaddr + s.p_filesz)

    exact_hooks = []
    for i, (entry, helper, _, span) in enumerate(hooks):
        entry += delta
        pos = offset(entry)
        assert data[pos:pos + span] == prefixes[i]
        start = base + syms[f"hook_{i}"]
        data[pos:pos + 4] = branch(entry, start)
        assert next(md.disasm(data[pos:pos + 4], entry)).op_str == f"#{start:#x}"
        back = syms[f"back_{i}"]
        stub[back:back + 4] = branch(base + back, entry + span)
        assert next(md.disasm(stub[back:back + 4], base + back)).op_str == f"#{entry + span:#x}"
        struct.pack_into("<I", stub, syms[f"delta_{i}"],
                         (got[helper] - (base + syms[f"add_{i}"] + 4)) & 0xffffffff)
        exact_hooks.append(dict(entry=hex(entry), target=hex(start), continuation=hex(entry + span),
                                helper=helper, got=hex(got[helper]), prefix=prefixes[i].hex()))
    data[offset(base):offset(base) + len(stub)] = stub
    destination.write_bytes(data)
    return dict(module=name, sha256=sha256(data).hexdigest(), delta=delta, hooks=exact_hooks)


if __name__ == "__main__":
    BUILD.mkdir(parents=True, exist_ok=True)
    results = [build(name, *setup) for name, setup in HOOKS.items()]
    print(json.dumps(results, indent=2))
