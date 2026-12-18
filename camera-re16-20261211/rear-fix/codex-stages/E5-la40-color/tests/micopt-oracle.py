#!/usr/bin/env python3
"""E5 / LUKA 19: original Windows MICOPT step (qccamcore:0x49aca0) in Unicorn on the 32 recorded BG/BHIST frames of
each camera, with the SAME call sequence as original_micopt_frame() in windows_aec/original_aec_engine.h
(ctor 0x49aab4(tuning+4); per frame before the AE block when config+0xa9 && config+0x4c != 5:
 4953ec, 494590, 48d6c0, 48ed8c, 49aca0(obj, si, ci, ri, config+0x34); LUT = *(results+0x1a74)).
Checks: (1) the AE result (116 B) and the 3A config block are bit-identical with and without the MICOPT call
(it must not disturb the existing, Unicorn-verified AE), (2) rear LUT is the identity ramp on every frame while the
front LUT is shaped (Windows really enables live contrast on the front only for this owner tuning), (3) results
layout (count 256, bits 8, buffers allocated).  Needs the emulator python env (see run-checks.sh)."""
import contextlib, io, pathlib, struct, sys
RE16 = pathlib.Path('$WORK/camera-re16-20261211')
sys.path[:0] = [str(RE16/'p0-aec/tests'), str(RE16/'../camera-parity-20261113/gamma')]
import glue_oracle as ae

D = RE16/'../camera-original-aec-actuation-20261108/private-shadow-24590'

def run3a(e, q, micopt):
    """glue_oracle.Eng.run3a_glue with the MICOPT hook placed where CNips3A::Run3A has it (before the AE block)."""
    d = e.d; w = q[160:128756]; h = struct.unpack_from('<12I', w); ev, locked = struct.unpack_from('<iI', q, 96)
    flags = ae.FLAGS
    ae.O.AWB.frame(e, w[48:124500]+bytes(248872-124452), w[124500:], control=h[7], cap=h[8], exposure_us=h[4], analog=h[5], digital=h[6])
    c = e.config; r = e.results; st = e.stats; s = e.settings
    for off in [0x10, 0x1a0, 0x150]: d.u.mem_write(s+off, struct.pack('<f', ev/6.))
    for off, v in [(0xaa, 1), (0xab, 1), (0xac, 0)]: d.u.mem_write(c+off, bytes([v]))
    for off in [0x54, 0x58, 0x90, 0x94, 0x88, 0x98, 0x9c, 0x8c]: d.w32(c+off, d.r32(c+off)+1)
    d.call(0x4960f0, c, r+8); d.call(0x48efa4, r, e.awb+8)
    skip = ae.b(d, e.awb+0x78); d.u.mem_write(c+0xb7, bytes([skip]))
    if not skip:
        d.w32(c+0x74, d.r32(c+0x74)+1); d.w32(c+0x90, 0)
    d.call(0x4960f0, c, r+8)
    if ae.b(d, c+0xa8) and d.r32(c+0x4c) != 5:
        d.w32(c+0x94, 0); d.w32(c+0x78, d.r32(c+0x78)+1); d.call(0x4960f0, c, r+8)
    lut = None
    if micopt is not None and ae.b(d, c+0xa9) and d.r32(c+0x4c) != 5:      # == original_micopt_frame()
        d.call(0x4953ec, st, r, d.r32(c+0x3c))
        si = d.call(0x494590, st); ci = d.call(0x48d6c0, s); ri = d.call(0x48ed8c, r, ci)
        d.call(0x49aca0, micopt, si, ci, ri, c+0x34, budget=60000000)
        d.u.mem_write(r+0xb40, bytes(d.u.mem_read(micopt+0x30, 2)))
        assert (d.r32(r+0x1a6c), d.r32(r+0x1a70)) == (256, 8) and d.r32(r+0x1a74) and d.r32(r+0x1a78)
        lut = bytes(d.u.mem_read(d.r32(r+0x1a74), 256))
    if ae.b(d, c+0xa4) and d.r32(c+0x4c) != 5 and not locked:
        d.call(0x48cc5c, s, d.r32(c+0x3c)); d.u.mem_write(st+0x163, b'\0\0'); d.u.mem_write(st+0x2e6, b'\1'); d.u.mem_write(st+0x2e5, b'\1')
        d.call(0x4953ec, st, r, d.r32(c+0x3c)); inp = d.call(0x494104, st); prev = d.call(0x48eca8, r)
        d.w32(c+0xc, d.r32(c+0x3c)); d.u.mem_write(c+0x15, bytes([int(d.r32(c+0x4c) in [3, 4, 5])]))
        if ae.b(d, c+0xb5): d.u.mem_write(c+0x14, b'\1')
        d.call(0x4891b0, e.aec, inp, s+4, prev, c+8, e.commands+0xa4, budget=30000000)
        m = d.r32(c+0x3c)
        cap = d.r32(s+0x3a0) if m in (0, 1, 3) else d.r32(s+(0x394 if ae.b(d, s+0x328) else 0x38c)) if m in (2, 4, 6, 7) else d.r32(s+0x39c)
        d.call(0x48ee84, r, e.aec+0x120, cap); d.w32(c+0x5c, d.r32(c+0x5c)+1); d.u.mem_write(c+0xae, b'\0')
        if ae.b(d, c+0x35): d.u.mem_write(c+0x13, b'\0')
        d.u.mem_write(c+0xaf, b'\0'); d.w32(c+0x88, 0); d.w32(c+0x6c, d.r32(c+0x6c)+1)
        if ae.b(d, c+0xb4): d.w32(c+0x84, d.r32(c+0x84)+1)
        d.u.mem_write(c+0xb4, bytes([ae.b(d, e.aec+0x16c)])); d.call(0x4960f0, c, r+8)
    return bytes(d.u.mem_read(e.aec+0x120, 116)), bytes(d.u.mem_read(c+8, 0xb0)), lut

def make(cam, caps):
    with contextlib.redirect_stdout(io.StringIO()):
        return ae.Eng(cam, caps)

ok = True
for cam in (0, 1):
    req = (D/f'requests-{cam}.bin').read_bytes(); n = len(req)//128760
    caps = list(struct.unpack_from('<12I', req, 48))
    plain = make(cam, caps); withm = make(cam, caps)
    mic = withm.d.call(0x49aab4, withm.t+4); assert mic, 'MICOPT adapter construction failed'
    identity = shaped = ran = diff = 0
    for fr in range(n):
        q = req[fr*128760:(fr+1)*128760]
        a = run3a(plain, q, None); b = run3a(withm, q, mic)
        diff += int(a[:2] != b[:2])
        if b[2] is not None:
            ran += 1
            if b[2] == bytes(range(256)): identity += 1
            else:
                shaped += 1; l = b[2]
                assert l[0] == 0 and all(0 <= v <= 255 for v in l)
    print(f'camera {cam} ({"front" if cam else "rear"}): frames={n} MICOPT runs={ran} identity={identity} shaped={shaped} '
          f'AE/config differences with-vs-without MICOPT={diff}')
    ok &= diff == 0 and ran > 0 and (identity == ran if cam == 0 else shaped >= ran//2)
    withm.d.call(0x49ab4c, mic, 0, 0)    # destructor (vtable[0]) must also run cleanly
print('RESULT', 'PASS' if ok else 'FAIL')
sys.exit(0 if ok else 1)
