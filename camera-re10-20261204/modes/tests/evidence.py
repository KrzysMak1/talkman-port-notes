"""Summarize private inputs without exporting Windows register tables."""
from collections import Counter
import json
from pathlib import Path
import struct
import sys

out = Path(__file__).resolve().parents[1]
work = out.parents[1]
sys.path.insert(0, str(work / 'camera-re5-20261130/tools'))
from sensor_registers import CLARK, DCC_FILE, PACKAGED, REAR, clark_rows, digest, note, parse_dcc, windows_rows
from replay_pdaf import Sensor, ret
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R4, UC_ARM_REG_SP

def regs(rows):
    return {a: v for _, a, v in rows}

def word(r, addr):
    return (r[addr] << 8) | r[addr + 1] if addr in r and addr + 1 in r else None

def timing(vt, ll, active, fps100, blank, min_fll, bin_y):
    d = Sensor(REAR)
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: ret(u), begin=0x41f458, end=0x41f458)
    mode, chip = d.alloc(0x174), d.alloc(0x180)
    d.w32(0x83b3ac, chip)
    def h(base, offset, value):
        d.u.mem_write(base + offset, struct.pack('<H', value))
    h(chip, 0x164, 0xeaca)
    for offset, val in {0xcc: min_fll, 0xce: 65535, 0xd2: 65535, 0xd4: blank}.items():
        h(chip, offset, val)
    for offset, val in {2: active * bin_y, 0x7c: ll, 0x7e: ll, 0x92: fps100}.items():
        h(mode, offset, val)
    d.u.mem_write(mode + 0x98, bytes((bin_y * 0x11, 0x11)))
    d.w32(mode + 0x6c, vt // 1000)
    d.w32(mode + 0x70, vt // 1000)
    d.call(0x4128cc, mode, 0, 0)
    result, = struct.unpack('<H', d.u.mem_read(mode + 0x8a, 2))
    control = d.alloc(0x180)
    d.w32(control + 0xa0, mode)
    writes = []

    def i2c_word(u, *_):
        writes.append((u.reg_read(UC_ARM_REG_R1), u.reg_read(UC_ARM_REG_R2)))
        ret(u)

    d.u.hook_add(UC_HOOK_CODE, i2c_word, begin=0x40f138, end=0x40f138)
    d.u.reg_write(UC_ARM_REG_R4, control)
    d.u.reg_write(UC_ARM_REG_SP, d.stack + 0xff000)
    d.u.emu_start(0x41112e | 1, 0x411142, count=20)
    assert writes == [(0x0340, result)]
    return result

blocks = parse_dcc(DCC_FILE.read_bytes())
raw = CLARK.read_bytes()
assert PACKAGED.read_bytes() == raw
init = regs(windows_rows(*blocks[0]))
win = []
mode_signature = {}
for i in range(18):
    offset, data = blocks[0xff00 + i]
    r = regs(windows_rows(offset, data))
    assert 0x340 not in r and 0x341 not in r
    p = init | r
    ll = word(p, 0x342)
    # Values from local PLL bytes, assuming lane-based VT with 4 lanes.
    vt = 9600000 * word(p, 0x306) * 4 // (p[0x305] * p[0x301] * p[0x303])
    op = 9600000 * word(p, 0x30e) * 4 // (p[0x30d] * p[0x309] * p[0x30b])
    addresses = (0x112, 0x342, 0x344, 0x346, 0x34c, 0x34e, 0x306, 0x30e, 0x820)
    mode_signature[i+1] = tuple(word(p, a) for a in addresses)
    win.append(dict(dcc=i+1, block=hex(0xff00+i), file=hex(offset),
                    wh=[word(p, a) for a in (0x34c,0x34e)],
                    window=[word(p, a) for a in (0x344,0x346,0x348,0x34a)],
                    fmt=hex(word(p,0x112)), binning=p.get(0x901) if p.get(0x900) else 0x11,
                    vt=vt, op=op, ll=ll, fll=None))
clark = []
init = regs(clark_rows(raw, 0x5ad4))
for i in range(7):
    off = 0x5b8c + i * 20
    rows = init | (regs(clark_rows(raw, 0x5b8c)) if i == 1 else {}) | regs(clark_rows(raw, off))
    base = 0x5c78 + 56*i
    w,h,ll,fll,vt,op,b,mn,mx,typ,x,y = struct.unpack_from('<HHHHIIH2xffIII', raw, base)
    clark.append(dict(id=i, descriptor=hex(base), table=hex(off),
                      wh=[w,h], ll=ll, fll=fll, vt=vt, op=op, binning=b,
                      min_fps=mn, max_fps=mx, mode=typ, xy=[x,y],
                      registers={hex(a): word(rows,a) for a in (0x112,0x340,0x342,0x344,0x346,0x348,0x34a,0x34c,0x34e,0x900)}))
paths = sorted((work.parent / 'outputs/windows-ref-session/by-test').glob('*.dng'))
tables = note.tables(note.DEFAULT_ICAROS)
samples = Counter()
sample_dcc = Counter()
for path in paths:
    _, payload = note.decode(note.makernote_bytes(path), *tables)
    entries = note.parse_container(payload, *tables)
    for entry in note._walk(entries):
        if entry.get('name') == 'EmbeddedDataLines' and 'raw' in entry:
            r = note.embedded_regs(entry['raw'])
            sample = tuple(word(r, a) for a in (0x112,0x340,0x342,0x344,0x346,0x34c,0x34e,0x306,0x30e,0x820))
            samples[sample] += 1
            ids = tuple(i for i, signature in mode_signature.items() if signature == sample[:1] + sample[2:])
            sample_dcc[ids] += 1
assert samples and sample_dcc == {(11,): sum(samples.values())}, sample_dcc
replay = []
for vt,ll,active,fps,blank,floor,bin_y,expected in [
    (460800000,6024,1504,3000,86,234,2,2549),
    (460800000,6024,1504,6000,86,234,2,1590),
    (460800000,6024,100,6000,86,234,1,1274),
    (460800000,6000,100,60000,86,234,1,234),
    (480000000,6000,100,3000,86,234,1,2666),
    (480000000,6000,100,3000,86,3000,1,3000),
]:
    value = timing(vt,ll,active,fps,blank,floor,bin_y)
    assert value == expected, (value,expected)
    replay.append([vt,ll,active,fps,blank,floor,bin_y,value])
print(json.dumps(dict(inputs=[digest(p) for p in (REAR,DCC_FILE,CLARK,PACKAGED)], dcc=win, clark=clark,
                      windows_dng_embedded=[dict(words=k,count=v,matched_dcc=11) for k,v in samples.items()],
                      windows_fll_replay=replay),indent=2))
