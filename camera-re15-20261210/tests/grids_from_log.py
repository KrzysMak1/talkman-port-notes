#!/usr/bin/env python3
"""Join PDAF_GRID part=0/1 log lines into "DAC HEX" lines (772 B grids)."""
import re, sys
parts = {}
for line in open(sys.argv[1], errors='ignore'):
    m = re.search(r'PDAF_GRID frame=(\d+) dac=(\d+) busy=\d+ layout=\d+ part=(\d) hex=([0-9a-f]+)', line)
    if not m: continue
    key = (m[1], m[2]); parts.setdefault(key, {})[m[3]] = m[4]
for (frame, dac), p in parts.items():
    if set(p) == {'0', '1'} and len(p['0']) == len(p['1']) == 772:
        print(dac, p['0'] + p['1'])
