"""Replay the unmodified Windows mode selector against the front DCC."""
import contextlib
import io
import pathlib
import struct
import sys

RE16 = pathlib.Path(__file__).resolve().parents[2]
sys.path[:0] = [str(RE16 / ".pylib"), str(RE16 / "p0-aec/tests")]
import glue_oracle

requests = (RE16.parent / "camera-original-aec-actuation-20261108/requests-1.bin").read_bytes()
q = bytearray(requests[:128760])
# Attenuate a recorded front input while retaining scene geometry and counts.
sums = memoryview(q)[208 + 36:208 + 36 + 4 * 3888 * 4].cast("I")
for index in range(len(sums)):
    sums[index] //= 16
for channel in range(4):
    offset = 124660 + channel * 1024
    histogram = struct.unpack_from("<256I", q, offset)
    dark = [0] * 256
    for index, count in enumerate(histogram):
        dark[index // 16] += count
    struct.pack_into("<256I", q, offset, *dark)
dark_request = bytes(q)

for limit, expected in ((66000, 66000), (133000, 128473), (200000, 156834)):
    caps = list(struct.unpack_from("<12I", requests, 48))
    caps[8] = limit
    with contextlib.redirect_stdout(io.StringIO()):
        engine = glue_oracle.Eng(1, caps)
    driver = engine.d
    settings = engine.settings
    driver.w32(settings + 0x2b8, limit)
    driver.call(0x48cc5c, settings, 0)
    assert driver.r32(settings + 0x26c) == 66000
    stage = 0 if limit == 66000 else 5
    driver.call(0x48cc5c, settings, stage)
    assert driver.r32(settings + 0x26c) == limit
    driver.w32(engine.config + 0x3c, stage)
    result = engine.run3a_glue(dark_request, glue_oracle.FLAGS)
    assert result["ran"] == 1
    exposure, = struct.unpack_from("<I", result["ae"])
    assert exposure == expected
    driver.call(0x48cc5c, settings, 0)
    assert driver.r32(settings + 0x26c) == 66000
    print(f"PASS Windows front AEC: stage={stage} cap={limit} us dark-frame target={exposure} us")
