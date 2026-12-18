"""Offline vectors for the rear still stage and original Icaros stash ABI."""
import contextlib
import io
from pathlib import Path
import struct
import sys

re16 = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(re16 / ".pylib"), str(re16 / "p0-aec/tests"),
                str(re16.parent / "camera-parity-20261113/gamma")]
import glue_oracle as ae
from icaros_decoder import Icaros

request = (ae.REQ / "requests-0.bin").read_bytes()[:128760]
caps = list(struct.unpack_from("<12I", request, 48))
caps[8] = 66000
for level, target in [(1, 66000), (8, 45796), (12, 32015), (150, 19539)]:
    with contextlib.redirect_stdout(io.StringIO()):
        engine = ae.Eng(0, caps)
    driver = engine.d
    assert driver.r32(engine.settings + 0x2b8) == 66000
    driver.w32(engine.config + 0x3c, 5)
    result = engine.run3a_glue(ae.synth(request, level), ae.FLAGS)
    assert result["ran"] and ae.ae_fields(result["ae"])["us"] == target
    assert driver.r32(engine.settings + 0x26c) == 66000
    print(f"PASS rear Windows 0x48cc5c stage 5, BG mean {level}: {target} us")

icaros = Icaros()
icaros.bind_math_runtime()

def key(value):
    ptr = icaros.alloc(len(value) + 1)
    icaros.u.mem_write(ptr, value.encode() + b"\0")
    return ptr

pool = icaros.call(0x100BB7E0)
slot = icaros.alloc(4)
for stash, fields in [
    ("Arc.Run3AAndLSCA", [
        ("Awb.Enable", 1, 0x100BFDB8, 0x100C03D0, 1),
        ("Lsca.Enable", 1, 0x100BFDB8, 0x100C03D0, 1),
    ]),
    ("Arc.Task", [("Run3AAndLSCA.GlobalContrastMode", 0, 0x100BFE0C, 0x100C0430, 4)]),
]:
    assert icaros.call(0x100BBA90, pool, key(stash), slot) == 0
    settings, = struct.unpack("<I", icaros.u.mem_read(slot, 4))
    assert settings
    for name, value, setter, getter, size in fields:
        name_ptr = key(name)
        assert icaros.call(setter, settings, name_ptr, value) == 0
        out = icaros.alloc(4)
        icaros.u.mem_write(out, b"\xff" * 4)
        assert icaros.call(getter, settings, name_ptr, out) != 0
        assert int.from_bytes(icaros.u.mem_read(out, size), "little") == value
        print(f"PASS Icaros original typed stash setter/getter {stash}/{name}={value}")
