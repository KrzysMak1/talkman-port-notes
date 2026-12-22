#!/usr/bin/env python3
"""Disassemble set_chromatix_ptr / trigger_update in Clark libmmcamera_isp_*.so to extract exact Chromatix 0x0304 struct offsets."""
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, "$WORK/camera-re16-20261211/.pylib")
import capstone

LIBDIR = Path("$WORK/android-19/vendor/msft/talkman/proprietary/vendor/lib")
MODULES = [
    "libmmcamera_isp_linearization40.so",
    "libmmcamera_isp_demux40.so",
    "libmmcamera_isp_bpc44.so",
    "libmmcamera_isp_bcc44.so",
    "libmmcamera_isp_abf44.so",
    "libmmcamera_isp_demosaic44.so",
    "libmmcamera_isp_mesh_rolloff44.so",
    "libmmcamera_isp_wb40.so",
    "libmmcamera_isp_color_correct40.so",
    "libmmcamera_isp_gamma44.so",
    "libmmcamera_isp_ltm44.so",
    "libmmcamera_isp_luma_adaptation40.so",
    "libmmcamera_isp_clf44.so",
    "libmmcamera_isp_chroma_enhan40.so",
    "libmmcamera_isp_chroma_suppress40.so",
    "libmmcamera_isp_mce40.so",
    "libmmcamera_isp_sce40.so",
]

md = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB)

for name in MODULES:
    p = LIBDIR / name
    # Dump symbols via readelf -sW
    syms = subprocess.check_output(["readelf", "-s", "-W", str(p)], text=True)
    # Dump .text section
    secs = subprocess.check_output(["readelf", "-S", "-W", str(p)], text=True)
    text_addr = text_off = text_sz = 0
    for line in secs.splitlines():
        if " .text " in line:
            parts = line.split()
            i = parts.index(".text")
            text_addr = int(parts[i + 2], 16)
            text_off = int(parts[i + 3], 16)
            text_sz = int(parts[i + 4], 16)
    data = p.read_bytes()
    # Find large immediate loads (movw / ldr [pc,...]) in .text that match Chromatix offsets (0x0080..0xe850)
    # Also note literal pool 32-bit constants in .text
    imms = set()
    code = data[text_off : text_off + text_sz]
    insns = list(md.disasm(code, text_addr))
    for ins in insns:
        if ins.mnemonic in ("movw", "add.w", "addw") and "#" in ins.op_str:
            tok = ins.op_str.split("#")[-1].strip("]")
            try:
                v = int(tok, 0)
                if 0x40 <= v < 0xE854:
                    imms.add(v)
            except ValueError:
                pass
        if ins.mnemonic == "ldr" and "[pc," in ins.op_str:
            # compute pc-relative target
            tok = ins.op_str.split("#")[-1].strip("]")
            try:
                disp = int(tok, 0)
                target = ((ins.address + 4) & ~3) + disp
                foff = target - text_addr + text_off
                if 0 <= foff <= len(data) - 4:
                    v = int.from_bytes(data[foff : foff + 4], "little")
                    if 0x40 <= v < 0xE854:
                        imms.add(v)
            except ValueError:
                pass
    # Also find named functions
    fn_names = []
    for line in syms.splitlines():
        if " FUNC " in line and " UND " not in line:
            parts = line.split()
            fn_names.append(f"{parts[-1]}@{parts[1]}")
    print(f"\n=== {name} ===")
    print("  funcs:", ", ".join(fn_names[:6]))
    print("  offsets in [0x40..0xe854]:", [hex(x) for x in sorted(imms)])
