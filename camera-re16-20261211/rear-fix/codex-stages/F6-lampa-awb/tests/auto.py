"""Rear ISP tuning -> original ARM load, lux index and LED AUTO dispatch."""
import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / 'v2/tests'))
from pe_unicorn_v2 import ArmPeEmulator, BIN_CORE, BIN_REAR, bits_f32
from unicorn.arm_const import UC_ARM_REG_R7, UC_ARM_REG_R8, UC_ARM_REG_S0

raw = BIN_REAR.read_bytes()
signature = struct.pack('<6I', 1, 256, 461, 4096, 5, 20)
base = raw.index(signature) - (0x117b0 - 0x3004)
assert base == 0x502f8
chrom = raw[base:base+0xe854]
target = chrom[0xc07c]
n, = struct.unpack_from('<H', chrom, 0x7e2e)
threshold, = struct.unpack_from('<H', chrom, 0xd4e4)
last = struct.unpack_from('<H2xI', chrom, 0x7e38 + 8*(n-1))
assert (target, n, last, threshold) == (50, 394, (12800, 2116), 393)
print(f'PASS rear ISP base={base:#x} threshold@{base+0xd4e4:#x}={threshold} rows={n} last={last} target={target}')
emu = ArmPeEmulator(BIN_CORE)
qc, tuning = emu.alloc(0xa000), emu.alloc(len(chrom))
emu.write_u32(0x6028bc, 0)
emu.write(tuning, chrom)
# Start at the actual three-instruction copy with prepared register context.
for value in (250, threshold):
    emu.write(tuning+0xd4e4, struct.pack('<H', value))
    emu.mu.reg_write(UC_ARM_REG_R7, qc)
    emu.mu.reg_write(UC_ARM_REG_R8, tuning)
    emu.mu.emu_start(0x6488df, 0x6488ea, count=4)
    assert emu.read(qc+0x7c0, 2) == struct.pack('<H', value)
print('PASS 6488de..6488e6 Chromatix+0xd4e4 -> AEC+0x7c0 (control 250, original 393)')

def decision(lux, state):
    emu.write(qc+0x80e0, struct.pack('<f', lux))
    emu.write_u32(qc+0x244, state)
    emu.write_u32(qc+0x248, 1)
    expected = int(lux >= threshold or state == 1)
    assert emu.call(0x63ceb4, (qc,)) == expected
    assert emu.call(0x63c518, (qc,)) == expected
    return expected

for x in (0, 250, 392.999, 393, 393.001, 450):
    for state in (0, 1):
        decision(x, state)
print('PASS 63ceb4/63c518 AUTO boundary 12 cases incl. preflash')
for row, mean in [(250, 50), (392, 50), (393, 50), (393, 51), (393, 25), (380, 30)]:
    emu.write(qc+0x745, bytes([target]))
    for off, v in [(0x8998, 10), (0x8e48, 256), (0x7a4, row), (0x80bc, row), (0xb8, 0), (0xbc, 3)]:
        emu.write_u32(qc+off, v)
    emu.write(qc+0x8144, struct.pack('<256I', *([mean]*256)))
    emu.call(0x64054c, (qc,))
    lux = bits_f32(emu.mu.reg_read(UC_ARM_REG_S0))
    assert abs(lux - (row + math.log10(target/mean)/0.012837225)) < 0.001
    print(f'PASS 64054c row={row} mean={mean} lux={lux:.4f} LED={decision(lux, 0)}')
print(f'E7 exposure_s*ISO/50 required at 393 on estimated scale: {0.24 * 1.03**(threshold-250):.4f}')

# These logged indices are truncated toward zero. At an integral positive
# threshold that preserves the comparator. No LED state is inferred from logs.
for name in sys.argv[1:]:
    samples = []
    with Path(name).open(errors='replace') as source:
        for line in source:
            if 'WIN_TONE_SHADOW profile=0 ' not in line:
                continue
            fields = dict(word.split('=',1) for word in line.split('WIN_TONE_SHADOW ',1)[1].split() if '=' in word)
            now, lag = (int(fields[key]) for key in ('indexNow','indexLag3'))
            samples.append((now, lag, decision(now,0), decision(lag,0)))
    if not samples:
        raise SystemExit(f'No rear WIN_TONE_SHADOW in {name}')
    indices = [r[0] for r in samples]
    print(f'{Path(name).name}: {len(samples)} rear stats, indexNow {min(indices)}..{max(indices)}, '
          f'LED off-state threshold 393 now/lag3={sum(r[2] for r in samples)}/{sum(r[3] for r in samples)}, '
          f'hypothetical 250 on same index={sum(i>=250 for i in indices)} (shadow only)')
