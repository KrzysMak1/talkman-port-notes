"""Original AWB struct -> original typed ARC stash -> binary, host reference.

Explicit math fixtures, NOT a real camera frame or live 3A result. Exercises
the original full writer, including arrays, without hand-invented tag types.
"""
from pathlib import Path
import hashlib
import json
import struct
from icaros_decoder import Icaros

P = Path(__file__).resolve().parent
d = Icaros()
d.bind_math_runtime()
encoded = bytearray()
cases = []
for separate in [0, 1]:
    source = d.alloc(0xae0)
    d.u.mem_write(source, bytes(0xae0))
    assert d.call(0x1009f40c, source, separate, 0) == 0
    # Explicit distinguishable values, not a claim these belong to a live frame.
    for offset, value in [(4, 383+separate*10), (8, 256), (12, 493-separate*10), (16, -12), (20, 0), (24, 7)]:
        d.w32(source+offset, value & 0xffffffff)
    stash = d.call(0x100bfca0)
    assert stash
    assert d.call(0x101df5f0, stash, source) == 0
    count = d.call(0x100c1210, stash)
    size = d.call(0x100c11f8, stash)
    assert 1 <= count <= 256 and 32 <= size <= 65536
    output = d.alloc(size)
    assert d.call(0x100c1338, stash, output, size, 0, 0) == 0
    raw = bytes(d.u.mem_read(output, size))
    encoded += struct.pack('<I', size) + raw
    cases.append(dict(separateGamma=separate, typedTags=count, bytes=size, sha256=hashlib.sha256(raw).hexdigest()))
    slot = d.alloc(4)
    d.w32(slot, stash)
    d.call(0x100bfcb0, slot)
    assert d.r32(slot) == 0
(P/'icaros-metadata-expected.bin').write_bytes(encoded)
(P/'icaros-metadata-original-oracle.json').write_text(json.dumps(dict(
    status='PASS_ORIGINAL_HOST_TYPED_METADATA_ENCODER', cases=cases,
    sourceWriter='IcarosStashWriter::Write_Results3A_AWB101df5f0',
    exportFlags=[False, False], explicitMathFixture=True, liveFrameBinding=False,
    full_parity=False, sha256=hashlib.sha256(encoded).hexdigest()), indent=2)+'\n')
print(json.dumps(cases))
