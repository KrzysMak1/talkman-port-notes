#!/usr/bin/env python3
"""Reuse colour3's WinCore/WinISP replay. Add WB-only CAC offsets and order."""
import ctypes as C
from hashlib import sha256
import importlib.util
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parents[1]
COLOUR3 = HERE.parents[1] / "camera-re8-20261203/colour3"
sys.path.insert(0, str(COLOUR3 / "tools"))
spec = importlib.util.spec_from_file_location("colour3_replay", COLOUR3 / "tools/replay.py")
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
base.OUT = HERE

def replay_cac():
    # Use the same Decoder, pinned images and original packer boundaries as
    # colour3. The extra vectors exercise signed offsets through both stages.
    core, isp = base.Decoder(), base.Decoder()
    pe = base.pefile.PE(str(base.IMAGE), fast_load=True)
    isp.u.mem_write(pe.OPTIONAL_HEADER.ImageBase, pe.get_memory_mapped_image())
    config, packed = core.alloc(8), core.alloc(0x20)
    core.w32(config + 4, packed)
    gain_in = [core.alloc(8) for _ in range(3)]
    mmio, obj, data = [isp.alloc(n) for n in (0x1000, 0x1100, 0x50)]
    isp.w32(obj + 0x44, mmio)
    writes = []

    def store(_emu, _access, address, size, value, _user):
        writes.append((address - mmio, size, value))

    isp.u.hook_add(base.UC_HOOK_MEM_WRITE, store, begin=mmio, end=mmio + 0xfff)
    model = C.CDLL(str(HERE / "build/colour3.so"))
    model.cac_wb.argtypes = [C.POINTER(C.c_uint32), C.POINTER(C.c_int16), C.POINTER(C.c_uint32)]
    model.cac_wb.restype = None
    vectors = [
        ((256, 256, 256), (0, 0, 0)),
        ((255, 257, 259), (-2, 73, -13)),
        ((384, 640, 512), (-4096, 4095, 1)),
        ((8190, 8191, 8192), (4096, -4097, 0)),
    ]
    offsets = (0x58c, 0x590, 0x588, 0x594, 0x598)
    digest = sha256()
    for gains, bias in vectors:
        for ptr, gain in zip(gain_in, gains):
            core.u.mem_write(ptr, struct.pack("<B3xi", 8, gain))
        assert not core.call(0x527d20, config, *gain_in, *bias)
        # Match the WB portion of the 0x75 packet after copy in 0x51c824.
        isp.u.mem_write(data, b"\x01\x01" + core.u.mem_read(packed + 4, 12) + bytes(66))
        writes.clear()
        assert not isp.call(0x416790, obj, data, 0x50)
        model_words = (C.c_uint32 * 5)()
        model.cac_wb((C.c_uint32 * 3)(*gains), (C.c_int16 * 3)(*bias), model_words)
        assert writes == list(zip(offsets, (4,) * len(offsets), model_words)), writes
        digest.update(struct.pack("<5I", *model_words))

    return {"cases": len(vectors), "compared_bytes": 20 * len(vectors),
            "register_order": [hex(x) for x in offsets], "mmio_sha256": digest.hexdigest()}

result = base.replay()
result["signed_wb_only_cac"] = replay_cac()
print(json.dumps(result, indent=2))
