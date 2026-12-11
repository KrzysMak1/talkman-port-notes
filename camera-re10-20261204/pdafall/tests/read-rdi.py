#!/usr/bin/env python3
"""Read complete PDAF2_RDI records and print hypotheses as phase/confidence maps."""
import argparse
from pathlib import Path
import re
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('logcat', type=Path)
parser.add_argument('--offset', action='append', type=int)
args = parser.parse_args()
decoder = Path(__file__).resolve().parents[1] / 'build/decode-rdi'
pattern = re.compile(r'PDAF2_RDI id=([0-9a-f]+) frame=(\d+) idx=(\d+) used=(\d+) '
                     r'offset=(\d+) hex=([0-9a-f]+)\s*$')
active = {}
complete = 0
capacity = 21376  # Exact mmap extent required by pdaf2.
chunk_size = 965
with args.logcat.open(errors='replace') as stream:
    for line_no, line in enumerate(stream, 1):
        m = pattern.search(line)
        if not m:
            continue
        pid = line.split()[2]  # logcat -v threadtime without modifiers
        key = (pid, *m.group(1, 2, 3, 4))
        offset = int(m[5])
        raw = bytes.fromhex(m[6]) if len(m[6]) % 2 == 0 else b''
        if not offset:
            active[key] = (line_no, bytearray())
        if key not in active:
            continue
        start, data = active[key]
        if offset != len(data) or len(raw) != min(chunk_size, capacity - offset):
            del active[key]
            print(f'INCOMPLETE line={start} key={key}')
            continue
        data.extend(raw)
        if len(data) != capacity:
            continue
        del active[key]
        complete += 1
        print(f'BUFFER logline={start} pid={key[0]} id={key[1]} frame={key[2]} '
              f'idx={key[3]} used={key[4]} nonzero={sum(bool(x) for x in data)}', flush=True)
        for pos in args.offset if args.offset is not None else (0, 5344, 6680, 10688):
            for size, name in ((965, 'packed'), (772, 'direct')):
                if pos < 0 or pos + size > len(data):
                    continue
                print(f'CANDIDATE offset={pos} layout={name}', flush=True)
                subprocess.run([decoder], input=data[pos:pos + size], check=True)

for key, (start, data) in active.items():
    print(f'INCOMPLETE line={start} key={key} bytes={len(data)}')
if not complete:
    raise SystemExit('No complete PDAF2_RDI buffers')
