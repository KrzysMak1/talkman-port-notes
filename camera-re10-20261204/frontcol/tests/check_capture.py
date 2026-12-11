#!/usr/bin/env python3
"""Compare the worker/CCM and linearization diagnostic bytes in one B log."""
import collections
import functools
from pathlib import Path
import re
import struct
import sys

work = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(work / 'camera-lsc-20261105'),
                str(work / 'windows-rear-camera-20261030/pythonlib')]
from blacklevel_oracle import BlackLevel

FIELD = re.compile(r'(\w+)=([^\s]+)')
MARK = re.compile(r'WIN_FRONT_COLOUR_(WINDOWS|CCM|BLC) ')

def words(text):
    return [int(value) for value in text.split('/')]

def matrix_bytes(text):
    return struct.pack('<9i', *words(text))

def key(fields):
    return tuple(fields[name] for name in ('awbHash', 'AG', 'DG', 'still'))

def fnv(data):
    h = 2166136261
    for byte in data:
        h = ((h ^ byte) * 16777619) & 0xffffffff
    return f'{h:08x}'

def check(lines):
    observed = collections.defaultdict(list)
    for line in lines:
        match = MARK.search(line)
        if match:
            observed[match[1]].append(dict(FIELD.findall(line[match.end():])))
    worker = collections.defaultdict(set)
    for row in observed['WINDOWS']:
        worker[key(row)].add((matrix_bytes(row['plain']), matrix_bytes(row['full'])))
    stats = collections.Counter()
    for row in observed['CCM']:
        if row.get('route') != 'full-awb' or row['status'] != '1':
            continue
        options = worker.get(key(row))
        if not options:
            stats['unpaired'] += 1
        elif len(options) != 1:
            stats['ambiguous'] += 1
        else:
            (plain, full), = options
            stats['ccm_equal' if plain == matrix_bytes(row['q14']) else 'ccm_different'] += 1
            stats['windows_full_differs' if full != plain else 'windows_full_equal'] += 1
    oracle = None

    @functools.lru_cache(maxsize=256)
    def curve(ag, dg):
        return oracle.frame(ag, dg)

    for row in observed['BLC']:
        if row['route'] != 'windows' or row['status'] != '1':
            continue
        if oracle is None:
            oracle = BlackLevel(True)
        original = curve(int(row['AG']), int(row['DG']))
        packed = b''.join(bytes.fromhex(c['raw_hex']) for c in original['curves'])
        equal = original['black_raw10'] == words(row['RAW10black']) and fnv(packed) == row['curveHash']
        stats['blc_equal' if equal else 'blc_different'] += 1
    return stats

if __name__ == '__main__':
    with Path(sys.argv[1]).open() as capture:
        stats = check(capture)
    print(dict(stats))
    if not stats['ccm_equal'] or not stats['blc_equal'] or stats['ccm_different'] or stats['blc_different']:
        sys.exit(1)
