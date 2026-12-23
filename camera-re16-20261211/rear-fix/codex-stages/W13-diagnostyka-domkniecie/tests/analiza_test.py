#!/usr/bin/env python3
"""Analyzer on a synthetic session: a good still, a lost still, AF reject, AE/ISP,
AWB change, face ROI after the backend dropped it, CCI->SOF lag."""
import struct, subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(w / 'tests/analiza'))
import tkdg

def rec(kind, frame, ms, data):
    return tkdg.RECORD.pack(tkdg.MAGIC, kind, 1, len(data), frame, int(ms * 1e6)) + data

def hal(sensor_ms, r_gain, faces, backend, blob=0):
    v = [int(sensor_ms * 1e6), 10_000_000, 33_000_000, 100, 100, r_gain, 1, 1, 1.5] + [0.0] * 9 + [1.2, 0, 0, 100, 80]
    v += [4, 2, 2, 2, 0, 0, 1, blob, faces, backend]
    v += [1, 2, 3, 4] * 8 + [5, 6, 7, 8] * 8
    return tkdg.HAL.pack(*v)

stage = lambda s, v=0: struct.pack('<Ii', s, v)
r = []
for i in range(12):
    r.append(rec(tkdg.HAL_RESULT, i, 1000 + 33 * i, hal(1000 + 33 * i, 1.5 if i < 6 else 1.9, 1 if i < 9 else 0, 1 if i < 7 else 0)))
for s, t in ((1, 2000), (2, 2001), (4, 2002), (5, 2100), (6, 2101)):
    r.append(rec(tkdg.HAL_STAGE, 50, t, stage(s)))
r.append(rec(tkdg.HAL_STAGE, 1, 2300, stage(7)))
r.append(rec(tkdg.HAL_STAGE, 90, 5000, stage(1)))  # second still never finishes
r.append(rec(tkdg.HAL_STAGE, 90, 5001, stage(2)))
r.append(rec(tkdg.AF_REJECT, 11, 1500, struct.pack('<iIII', -6, 13, 0, 901)))
ae = [0, 0, 7, 10000, 512, 512, 256, struct.unpack('<I', struct.pack('<f', 1.25))[0], 1, 2, 0, 64, 48, 0,
      1_000_000, 0, 0] + [0] * 1024 + [1000] * 768 + [10] * 768
r.append(rec(tkdg.AE_SUBMIT, 3, 1100, tkdg.AE.pack(*ae)))
r.append(rec(tkdg.SENSOR_ACK, 1, 1010, tkdg.ACK.pack(0, 1, 1, 10, 4000, 100, 3, 200, 256, 256, 256, 256, 1_010_000)))
r.append(rec(tkdg.AF_STATS, 4, 1140, tkdg.AF.pack(4, 0, 700, 1, 1, 1, 10000, 512, 1, 1, 1, 0)
             + tkdg.CELL.pack(1, 2, 3, 4, 0, 0, 0, 0, 1, 1, 1, 1)))
with tempfile.TemporaryDirectory() as td:
    scene = Path(td) / 'S1'
    (scene / 'diag').mkdir(parents=True)
    (scene / 'diag/x-0.tkdg').write_bytes(tkdg.FILE.pack(b'TKDG', 1, 32, 1, 0, 0, 0) + b''.join(r))
    (scene / 'logcat.txt').write_text(
        '12-22 10:00:00.000  1  1 I X: RE16_CAF_WAIT start state=1\n'
        '12-22 10:00:00.500  1  1 I X: RE16_AF_REJECT frame=11 exchange=-6 status=13 accepted=0\n')
    out = subprocess.run([sys.executable, w / 'tests/analiza/analiza.py', td], check=True,
                         capture_output=True, text=True).stdout
for want in ('still ramka 50: JPEG po 300 ms',
             'still ramka 90: BEZ JPEG, brakujące etapy: pp_reprocess, encode, jpeg',
             'cafwait: start state=1', 'x1: exchange=-6 status=13 accepted=0',
             'siatki BF: 1 klatek, soczewka 700..700', 'ISP gain (float z effective_bits): 1.2500',
             'BG 64x48, 1 klatek', 'AWB R 1.500..1.900', 'klatek z ROI po zniknięciu w backendzie: 2',
             'zapisy CCI: 1, shift [3]', 'koniec zapisu -> następny SOF: 23.00..23.00 ms'):
    assert want in out, (want, out)
print('PASS analiza: synthetic session')
