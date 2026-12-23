#!/usr/bin/env python3
"""werdykty.py on data that agree and on deliberately broken data. The Unicorn
case uses AEC request/reply pairs recorded on the phone on 2026-11-08 (private,
local); it is skipped with a message when they or the private harness are absent."""
import struct
import sys
import tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(w / 'tests/analiza'))
import tkdg
import werdykty as v

pairs = v.WORK / 'camera-original-aec-actuation-20261108/private-shadow-20004'


def record(kind, data, frame=0, t=1000):
    return tkdg.RECORD.pack(tkdg.MAGIC, kind, 1, len(data), frame, t) + data


def scene(root, name, body):
    d = root / name / 'diag'
    d.mkdir(parents=True)
    (d / 'ae-0.tkdg').write_bytes(tkdg.FILE.pack(b'TKDG', 1, tkdg.FILE.size, 1, 0, 0, 0) + body)


def run(body, fn):
    with tempfile.TemporaryDirectory() as td:
        scene(Path(td), 'S1', body)
        return fn([('S1', tkdg.read_dir(Path(td) / 'S1/diag'))])


def exchange(kind, data, index, frame, t=1000, profile=0):
    return record(kind, tkdg.AEC_HEAD.pack(profile, 0, 0, index) + data, frame, t)


# 1. Unicorn replay: recorded pairs agree, one changed byte is found
done = 'skipped (no private captures)'
files = sorted(pairs.glob('aec-original-*camera0*.bin'), key=lambda f: int(f.stem.split('-')[-1]))[:3]
if files and v.ORACLE.is_dir():
    def body(damage):
        out = b''
        for i, f in enumerate(files):
            data = f.read_bytes()
            q, r = data[:128760], bytearray(data[128760:])
            if damage and i == 1:
                r[32] ^= 1  # exposure time of the second frame
            out += exchange(tkdg.AEC_REQUEST, q, i, 4 + i) + exchange(tkdg.AEC_REPLY, bytes(r), i, 4 + i)
        return out
    good = run(body(False), v.check_unicorn)
    assert good[0] == v.ZG and '3 klatkach' in good[1], good
    broken = run(body(True), v.check_unicorn)
    assert broken[0] == v.NZ and broken[1].startswith('1 z 3') and 'klatka 5' in broken[1] and '[0]' in broken[1], broken
    done = 'ZGODNE 3 klatki, uszkodzony bajt wykryty'
    # a gap in the indices must not be replayed with an unknown engine state
    data = files[0].read_bytes()
    gap = run(exchange(tkdg.AEC_REQUEST, data[:128760], 160, 9) + exchange(tkdg.AEC_REPLY, data[128760:], 160, 9),
              v.check_unicorn)
    assert gap[0] == v.BD, gap
print('PASS werdykty/unicorn:', done)


# 2. chain reply -> program -> CCI
def request(coarse, shift, ag=256):
    q = bytearray(128760)
    struct.pack_into('<II', q, 56, 6000, 600000000)  # line length, pixel clock: 10 us per line
    struct.pack_into('<II', q, 116, coarse, shift)
    struct.pack_into('<II', q, 136, ag, 256)
    return bytes(q)


def reply(us, ag=256, dg=256):
    r = bytearray(280)
    struct.pack_into('<I', r, 32, us)
    struct.pack_into('<H', r, 32 + 0x12, ag)
    struct.pack_into('<I', r, 32 + 0x1c, dg)
    return bytes(r)


def ack(coarse, shift, done_us, code=0):
    return tkdg.ACK.pack(0, 1, 1, 17, 4000, coarse, shift, code, 256, 256, 256, 256, done_us)


def chain(coarse_ack, us):
    return (exchange(tkdg.AEC_REPLY, reply(us), 0, 1, t=100_000_000)
            + exchange(tkdg.AEC_REQUEST, request(1000, 0), 1, 2, t=200_000_000)
            + record(tkdg.SENSOR_ACK, ack(coarse_ack, 0, 150000), t=150_000_000))


assert run(chain(1000, 10000), v.check_chain)[0] == v.ZG
for body in (chain(999, 10000), chain(1000, 20000)):
    got = run(body, v.check_chain)
    assert got[0] == v.NZ and got[1].startswith('1 z 1'), got
assert run(b'', v.check_chain)[0] == v.BD


# 3. latch frame from the BG step
def stats(frame, level):
    sums = [level * 10] * 768
    counts = [10] * 768
    data = tkdg.AE.pack(*([0] * 17), *([0] * 1024), *sums, *counts)
    return record(tkdg.AE_SUBMIT, data, frame)


def latch(effect_frame):
    body = b''.join(record(tkdg.ISP_EVENT, tkdg.ISP_EV.pack(3, f, 0, f, f * 33000), f) for f in range(1, 12))
    body += record(tkdg.SENSOR_ACK, ack(1000, 0, 100000)) + record(tkdg.SENSOR_ACK, ack(2000, 0, 3 * 33000 + 100))
    return body + b''.join(stats(f, 100 if f < effect_frame else 200) for f in range(1, 12))


assert run(latch(5), v.check_latch)[0] == v.ZG
late = run(latch(6), v.check_latch)
assert late[0] == v.NZ and '{3: 1}' in late[1], late
assert run(b'', v.check_latch)[0] == v.BD


# 4. SOF continuity and shutter -> JPEG
def sof(skip=None):
    return b''.join(record(tkdg.ISP_EVENT, tkdg.ISP_EV.pack(3, f, 0, f, f * 33000), f)
                    for f in range(1, 14) if f != skip)


assert run(sof(), v.check_sof)[0] == v.ZG
got = run(sof(4), v.check_sof)
assert got[0] == v.NZ and 'po klatce 3' in got[1], got


def shot(frame):
    values = [0, 0, 0, 0, 0] + [0.0] * 14 + [0] * 4 + [0, 0, 0, 0, 0, 0, 0, 1] + [0] * 66
    return record(tkdg.HAL_RESULT, tkdg.HAL.pack(*values), frame)


jpeg = record(tkdg.HAL_STAGE, struct.pack('<Ii', 7, 0))
assert run(shot(5) + jpeg, v.check_shutter)[0] == v.ZG
got = run(shot(5) + shot(9) + jpeg, v.check_shutter)
assert got[0] == v.NZ and '1 z 2' in got[1], got
# every one of the 41 groups gets a line, also for an empty session
with tempfile.TemporaryDirectory() as td:
    rows = v.verdicts(td, unicorn=False)
    assert len(rows) == 41 and {x[1][0] for r in rows for x in r[2]} == {v.BD, v.NR}
print('PASS werdykty: chain, latch, SOF, shutter (good and broken), 41 groups')
