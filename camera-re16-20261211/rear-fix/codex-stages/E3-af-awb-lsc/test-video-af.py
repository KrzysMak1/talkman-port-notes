"""Replay Windows BF windows with the V02 VFE crop and VideoCapture byte."""
import struct

import unicorn  # Load the workspace build before legacy replay changes sys.path.

from replay_nips import Replay

d = Replay()
d.start()
for viewport_px, sensor, expected in [
    ((0, 0, 5344, 3008), (5344, 3008), (.55, .55)),
    ((1712, 964, 1920, 1080), (5344, 3008), (.37, .37)),
    ((376, 212, 1920, 1080), (2672, 1504), (.437425, .437134)),
]:
    d.u.mem_write(d.af, bytes(0xDC))
    d.call(0x48B200, d.af, d.converted + 0x1F8, d.lens)
    assert d.call(0x48B310, d.af) == 0
    d.call(0x48C71C, d.settings)
    viewport = [val / ref for val, ref in zip(viewport_px, sensor * 2)]
    d.u.mem_write(d.settings + 0x338, struct.pack("<5f", *viewport, 1 / max(viewport[2:])))
    d.w32(d.settings + 0xBC, 1)
    d.w32(d.statistics + 0x2DC, 901)
    d.u.mem_write(d.statistics + 0x2E0, bytes(5))
    d.u.mem_write(d.statistics + 0x314, bytes(5))
    d.u.mem_write(d.control, b"\0\0\1" + bytes(5))
    inp = d.call(0x4943E8, d.statistics)
    cfg = d.call(0x48D610, d.settings)
    d.call(0x48B500, d.af, 0, inp, 0, cfg, d.ae, d.control, d.aec + 0x194)
    assert d.call(0x48B9D8, d.af, cfg) == 0
    cx, cy, w, h, cols, rows = struct.unpack("<4f2I", d.u.mem_read(d.af + 0x9C, 24))
    assert abs(cx - .5) < 1e-6 and abs(cy - .5) < 1e-6
    assert abs(w - expected[0]) < 1e-6 and abs(h - expected[1]) < 1e-6
    assert (cols, rows) == (14, 14)
    print(f"PASS VideoCapture CAMIF={sensor} VFE={viewport_px} BF={w:.6f}x{h:.6f}, grid={cols}x{rows}")
    d.call(0x48B41C, d.af)
