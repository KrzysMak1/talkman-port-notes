#!/usr/bin/env python3
"""E5 / LUKA 13: data check of the sRGB 'full' mode.
(1) Real scene 13.12 logs (WIN_SRGB_SOURCE, AWB cap 256 era): the full SRGBMatrix of 0x4b8744 is degenerate
    (row sum clamped at 6.0x) -> why plain-safe was chosen.
(2) Original Windows AWB (Unicorn, 0x4977b8) on the 32 recorded BG/BHIST frames of each camera, cap 256 vs 4096:
    with 256 the WB40 gains (raw+0/4/8) are forced to 256 while the target (raw+44/48/52) is not; with the cap
    raised to 4096 (re16.srgb passes srgb_awb_cap_q8()) WB40 == target for every frame, which is exactly the
    precondition under which 0x4b8744 returns full == plain (no compensation) and the coherence guard accepts it.
Run with the emulator environment (see run-checks.sh)."""
import io, contextlib, pathlib, re, struct, sys
R = pathlib.Path('$WORK')
sys.path[:0] = [str(R/'camera-awb-solver-20261107')]
from awb_solver_oracle import AWB
LOG = R/'camera-re16-20261211/phone/scene-1213/R08-ltm-ltmhw.logcat.txt'
REQ = R/'camera-original-aec-actuation-20261108/private-shadow-24590'

rows = []
for line in LOG.read_text(errors='replace').splitlines():
    m = re.search(r'WIN_SRGB_SOURCE .* plain=([-0-9/]+) full=([-0-9/]+)', line)
    if m:
        plain = [int(x) for x in m[1].split('/')]; full = [int(x) for x in m[2].split('/')]
        rows.append((plain, full))
assert rows, 'no WIN_SRGB_SOURCE lines'
deg = sum(1 for p, f in rows if sum(f[:3]) > 96000)  # >5.86x in Q14
print(f'(1) R08 WIN_SRGB_SOURCE: {len(rows)} samples, full row0 sum >5.86x (clamped) in {deg}; plain row sums %s' %
      sorted({round(sum(p[i*3:i*3+3])/16384, 3) for p, _ in rows for i in range(3)}))
assert deg*10 >= len(rows)*8

ok = True
for cam in (0, 1):
    data = (REQ/f'requests-{cam}.bin').read_bytes(); n = len(data)//128760
    for control in (0, 1):
        res = {}
        for cap in (256, 4096):
            with contextlib.redirect_stdout(io.StringIO()):
                a = AWB(cam)          # fresh solver per cap: the temporal IIR/skip state must not leak
            eq = ran = 0
            for fr in range(n):
                q = data[fr*128760:(fr+1)*128760]; w = q[160:128756]; h = struct.unpack_from('<12I', w)
                r = a.frame(w[48:124500]+bytes(248872-124452), w[124500:], control=control, cap=cap,
                            exposure_us=h[4], analog=h[5], digital=h[6])
                lim = list(r['limited_gains_q8']); tgt = list(r['gains_q8'])
                if tgt != [256, 256, 256]:
                    ran += 1; eq += int(lim == tgt)
            res[cap] = (eq, ran)
        print(f'(2) camera {cam} control={control}: frames with non-unity target={res[4096][1]}  '
              f'WB40==target  cap256: {res[256][0]}  cap4096: {res[4096][0]}')
        # cap 4096 must never be worse than 256, and when the solver updates (control=0) must be exact
        ok &= res[4096][0] >= res[256][0] and (control != 0 or res[4096][0] == res[4096][1])
print('RESULT', 'PASS' if ok else 'FAIL')
sys.exit(0 if ok else 1)
