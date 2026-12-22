#!/usr/bin/env python3
"""Dump all camera-related Windows 10 Mobile registry keys/values from emulator hives."""
import ctypes as C
import json
import struct
import sys
from pathlib import Path

WORK = Path("$WORK")
HIVEX = WORK / "build-host/rootfs/usr/lib/x86_64-linux-gnu/libhivex.so.0"
INPUTS = WORK / "w10m-emulator-20261214/inputs"
OUT = WORK / "camera-re16-20261211/rear-fix/neon-tuning/dcc-decoded/windows-registry-camera.json"

lib = C.CDLL(str(HIVEX), use_errno=True)
handle, size, string = C.c_void_p, C.c_size_t, C.c_char_p
for name, (res, args) in {
    "open": (handle, [string, C.c_int]),
    "close": (C.c_int, [handle]),
    "root": (size, [handle]),
    "node_get_child": (size, [handle, size, string]),
    "node_children": (C.POINTER(size), [handle, size]),
    "node_name": (C.c_void_p, [handle, size]),
    "node_values": (C.POINTER(size), [handle, size]),
    "value_key": (C.c_void_p, [handle, size]),
    "value_value": (C.c_void_p, [handle, size, C.POINTER(C.c_int), C.POINTER(size)]),
}.items():
    fn = getattr(lib, "hivex_" + name)
    fn.restype, fn.argtypes = res, args

libc = C.CDLL(None)
libc.free.argtypes = [C.c_void_p]


def decode_val(vtype, raw):
    if vtype == 4 and len(raw) == 4:
        return struct.unpack("<I", raw)[0]
    if vtype == 11 and len(raw) == 8:
        return struct.unpack("<Q", raw)[0]
    if vtype in (1, 2):
        return raw.decode("utf-16le", errors="replace").rstrip("\x00")
    if vtype == 7:
        return [s for s in raw.decode("utf-16le", errors="replace").split("\x00") if s]
    return {"type": vtype, "len": len(raw), "hex": raw[:64].hex() + ("..." if len(raw) > 64 else "")}


def walk(h, node, depth=0, max_depth=8):
    out = {"values": {}, "subkeys": {}}
    vals = lib.hivex_node_values(h, node)
    if vals:
        i = 0
        while vals[i]:
            vh = vals[i]
            kp = lib.hivex_value_key(h, vh)
            k = C.string_at(kp).decode("utf-8", errors="replace") if kp else ""
            if kp:
                libc.free(kp)
            vt = C.c_int()
            vl = size()
            vp = lib.hivex_value_value(h, vh, C.byref(vt), C.byref(vl))
            raw = C.string_at(vp, vl.value) if vp else b""
            if vp:
                libc.free(vp)
            out["values"][k] = decode_val(vt.value, raw)
            i += 1
        libc.free(vals)
    if depth < max_depth:
        ch = lib.hivex_node_children(h, node)
        if ch:
            i = 0
            while ch[i]:
                cn = ch[i]
                np = lib.hivex_node_name(h, cn)
                nm = C.string_at(np).decode("utf-8", errors="replace") if np else ""
                if np:
                    libc.free(np)
                out["subkeys"][nm] = walk(h, cn, depth + 1, max_depth)
                i += 1
            libc.free(ch)
    if not out["subkeys"]:
        del out["subkeys"]
    if not out["values"]:
        del out["values"]
    return out


def open_path(h, path):
    n = lib.hivex_root(h)
    for p in path.split("\\"):
        if not p:
            continue
        n = lib.hivex_node_get_child(h, n, p.encode())
        if not n:
            return 0
    return n


result = {}
targets = [
    ("SYSTEM", r"ControlSet001\Services\CameraRearSensor"),
    ("SYSTEM", r"ControlSet001\Services\CameraFrontSensor"),
    ("SYSTEM", r"ControlSet001\Services\qccamcore"),
    ("SYSTEM", r"ControlSet001\Services\qcISP"),
    ("SYSTEM", r"ControlSet001\Services\qcFlash"),
    ("SYSTEM", r"ControlSet001\Services\qcCameraPlatform"),
    ("SYSTEM", r"ControlSet001\Services\qccamavs"),
    ("SYSTEM", r"ControlSet001\Services\CameraESP"),
    ("SOFTWARE", r"Microsoft\Camera"),
    ("SOFTWARE", r"Microsoft\Photos"),
    ("SOFTWARE", r"OEM\Nokia\Camera"),
    ("SOFTWARE", r"OEM\Microsoft\Camera"),
    ("SOFTWARE", r"Qualcomm"),
]
hives = {}
for hname in ("SYSTEM", "SOFTWARE"):
    hives[hname] = lib.hivex_open(str(INPUTS / hname).encode(), 0)

# Also search top-level OEM / Nokia / Lumia / Camera keys under SOFTWARE and SYSTEM\ControlSet001\Enum\ACPI
for hname, path in targets:
    n = open_path(hives[hname], path)
    if n:
        result[f"{hname}\\{path}"] = walk(hives[hname], n)

# Search SYSTEM\ControlSet001\Enum\ACPI for camera devices (QCOM24xx, MSFT, CAM, etc.)
acpi = open_path(hives["SYSTEM"], r"ControlSet001\Enum\ACPI")
if acpi:
    ch = lib.hivex_node_children(hives["SYSTEM"], acpi)
    if ch:
        i = 0
        while ch[i]:
            np = lib.hivex_node_name(hives["SYSTEM"], ch[i])
            nm = C.string_at(np).decode("utf-8", errors="replace")
            libc.free(np)
            if any(x in nm.upper() for x in ("CAM", "242", "243", "244", "245", "246", "247", "248", "249", "FLSH", "SMIAPP", "ISP", "AVS")):
                result[f"SYSTEM\\ControlSet001\\Enum\\ACPI\\{nm}"] = walk(hives["SYSTEM"], ch[i], max_depth=5)
            i += 1
        libc.free(ch)

for h in hives.values():
    lib.hivex_close(h)

OUT.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
print(f"Wrote {OUT} ({len(result)} root entries)")
for k in sorted(result.keys()):
    print(" ", k)
