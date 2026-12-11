#!/usr/bin/env python3
"""Measure logged RDI spans without filling the bytes truncated by logcat."""
import argparse
from collections import Counter
from pathlib import Path
import re

CAPACITY = 21376
PATTERN = re.compile(
    r'PDAF2_RDI id=([0-9a-f]+) frame=(\d+) idx=(\d+) used=(\d+) '
    r'offset=(\d+) hex=([0-9a-f]+)')


def records(path):
    active = {}
    with path.open(errors='replace') as source:
        for line_no, line in enumerate(source, 1):
            match = PATTERN.search(line)
            if not match:
                continue
            prefix = line[:match.start()]
            pid = prefix.split()[2] if prefix[0].isdigit() else prefix.split('(')[1].split(')')[0].strip()
            key = (pid, *match.group(1, 2, 3, 4))
            offset = int(match[5])
            # An odd final digit is the first half of a truncated byte.
            digits = match[6]
            data = bytes.fromhex(digits[:len(digits) // 2 * 2])
            if offset == 0:
                active[key] = (line_no, {})
            if key not in active:
                continue
            start, chunks = active[key]
            if offset in chunks or offset + len(data) > CAPACITY:
                del active[key]
                continue
            chunks[offset] = data
            if offset + len(data) == CAPACITY:
                yield start, key, chunks
                del active[key]


def full_plane(chunks):
    plane = bytearray()
    for offset, chunk in sorted(chunks.items()):
        if offset != len(plane):
            return None
        plane.extend(chunk)
    return bytes(plane) if len(plane) == CAPACITY else None


def inspect(path):
    headers = Counter()
    cells = Counter()
    low_bits = Counter()
    complete = 0
    compare = Counter()
    tails = Counter()
    coverage = Counter()
    for _, _, chunks in records(path):
        complete += full_plane(chunks) is not None
        head = chunks[0]
        headers[head[:5].hex()] += 1
        coverage[len(head) // 5 - 1] += 1
        for offset, chunk in chunks.items():
            tails.update((offset, i, byte) for i, byte in enumerate(chunk)
                         if offset + i >= 6755 and byte)
            if offset >= 6755:
                continue
            start = 5 if offset == 0 else -offset % 5
            for i in range(start, min(len(chunk), 6755 - offset) - 4, 5):
                group = chunk[i:i + 5]
                cells[group[3:].hex()] += 1
                low_bits[group[2] & 0x3f] += 1
                src = 5 + (offset + i - 5) % 960
                if offset and src + 5 <= len(head):
                    compare[group == head[src:src + 5]] += 1
    print(path)
    print(f'  frames={sum(headers.values())} complete={complete} header={dict(headers)}')
    print(f'  cells_with_pad={dict(cells)} phase_low6={dict(low_bits)}')
    print(f'  first_span_cells={dict(sorted(coverage.items()))} repeat960_match={compare[True]} mismatch={compare[False]}')
    print(f'  nonzero_tail=[{min((o+i for o,i,_ in tails), default=None)},'
          f'{max((o+i for o,i,_ in tails), default=None)}] '
          f'values={len(tails)} identical_per_record={all(n == sum(headers.values()) for n in tails.values())}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--extract-prefixes', type=Path)
    parser.add_argument('--extract-full', type=Path)
    parser.add_argument('logs', type=Path, nargs='+')
    args = parser.parse_args()
    for path in args.logs:
        inspect(path)
        if args.extract_prefixes or args.extract_full:
            for start, key, chunks in records(path):
                name = f'{path.parent.name}-{path.stem}-line{start}-frame{key[2]}.bin'
                if args.extract_prefixes:
                    args.extract_prefixes.joinpath(name).write_bytes(chunks[0])
                if args.extract_full:
                    plane = full_plane(chunks)
                    if plane is not None:
                        args.extract_full.joinpath(name).write_bytes(plane)


if __name__ == '__main__':
    main()
