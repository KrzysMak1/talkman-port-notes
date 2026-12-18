"""Replay stock 3A initialization and the first logged front LSC map."""

import contextlib
import io
from pathlib import Path
import struct
import sys

re16 = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(re16 / "p0-aec/tests"), str(re16.parent / "camera-lsc-20261105")]
import glue_oracle
from front_lsc_oracle import FrontLSC

for front in (0, 1):
    request = (glue_oracle.REQ / f"requests-{front}.bin").read_bytes()[:128760]
    with contextlib.redirect_stdout(io.StringIO()):
        engine = glue_oracle.Eng(front, struct.unpack_from("<12I", request, 48))
    driver = engine.d
    results = bytes(driver.u.mem_read(engine.results, 0x2a))
    assert struct.unpack_from("<2I", results, 0x14) == (15000, 15000)
    assert struct.unpack_from("<6H", results, 0x1c) == (256,) * 6
    wb = bytes(driver.u.mem_read(engine.awb + 8, 112))
    assert struct.unpack_from("<I", wb, 24) == (0xffffffff,)
    assert struct.unpack_from("<3I", wb, 44) == (256,) * 3
    print(f"PASS Windows CResults/AWB profile={front} 15000us AG/DG=256/256 RGB=256/256/256 CCT=unset")

with contextlib.redirect_stdout(io.StringIO()):
    lsc = FrontLSC().prepare_frame(2592, 1944)
cct = lsc.cct(158, 114)
assert cct == 3945
mesh = lsc.frame(cct, 2048)["channels"]
order = ("R", "Gr", "Gb", "B")
checksum = 2166136261
for pixel in zip(*(mesh[name]["values"] for name in order)):
    for byte in struct.pack("<4f", *pixel):
        checksum = ((checksum ^ byte) * 16777619) & 0xFFFFFFFF
assert checksum == 0x601025A3
extrema = " ".join(f"{name}={mesh[name]['minimum']:.4f}..{mesh[name]['maximum']:.4f}"
                   for name in order)
print(f"PASS front LSC CCT={cct} gainQ8=2048 mapFnv={checksum:08x} {extrema}")
