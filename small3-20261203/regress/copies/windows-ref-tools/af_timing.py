#!/usr/bin/env python3
"""Podsumuj skany TalkmanWindowsAF z zapisanego logcat w formacie threadtime."""

import argparse
import json
import re
from dataclasses import asdict, dataclass
from datetime import datetime
from pathlib import Path


EVENT = re.compile(
    r'^(?P<time>\d\d-\d\d \d\d:\d\d:\d\d\.\d{3})\s+'
    r'(?P<pid>\d+)\s+(?P<tid>\d+)\s+[VDIWEF]\s+TalkmanWindowsAF:\s+'
    r'(?P<event>ORIGINAL_AF_BEGIN|ORIGINAL_LENS_ACK|ORIGINAL_AF_STATE|RESTORE_NATIVE)\b'
    r'(?P<fields>.*)'
)


@dataclass
class Scan:
    start: str
    mode: str
    generation: int
    start_frame: int
    final_dac: int
    moves: int = 0
    last_move_frame: int | None = None
    final_state: int | None = None
    terminal_frame: int | None = None
    duration_ms: int | None = None
    same_frame: bool | None = None
    status: str = "truncated"
    abort_reason: str | None = None


def elapsed_ms(start, end):
    pattern = '%Y %m-%d %H:%M:%S.%f'
    first = datetime.strptime('2000 ' + start, pattern)
    last = datetime.strptime('2000 ' + end, pattern)
    if last.month == 1 and first.month == 12:
        last = last.replace(year=2001)
    delta = last - first
    return delta // (datetime.resolution * 1000)


def parse_scans(lines):
    scans = []
    active = {}
    for line in lines:
        match = EVENT.match(line)
        if match is None:
            continue
        stamp, pid, tid, event, payload = match.groups()
        stream = (pid, tid)
        fields = dict(re.findall(r'(\w+)=([^\s]+)', payload))
        try:
            if event in ('RESTORE_NATIVE', 'ORIGINAL_AF_BEGIN'):
                previous = active.pop(stream, None)
                if previous is not None:
                    previous.status = 'aborted'
                    previous.abort_reason = event
            if event == 'RESTORE_NATIVE':
                continue
            if event == 'ORIGINAL_AF_BEGIN':
                scan = Scan(stamp, fields['mode'], int(fields['generation']),
                            int(fields['frame']), int(fields['physical']))
                active[stream] = scan
                scans.append(scan)
            elif stream in active:
                scan = active[stream]
                frame = int(fields['frame'])
                dac = int(fields['physical'])
                if event == 'ORIGINAL_LENS_ACK':
                    # ACK carries no generation. The active stream identifies the scan.
                    scan.moves += 1
                    scan.last_move_frame = frame
                    scan.final_dac = dac
                elif (int(fields['generation']) == scan.generation and fields['mode'] == scan.mode
                      and fields['inputAccepted'] == '1' and int(fields['state']) in (4, 5)):
                    duration = elapsed_ms(scan.start, stamp)
                    scan.final_state = int(fields['state'])
                    scan.final_dac = dac
                    scan.terminal_frame = frame
                    scan.duration_ms = duration
                    scan.same_frame = frame == scan.last_move_frame if scan.moves else None
                    scan.status = 'completed'
                    del active[stream]
        except (KeyError, ValueError):
            # Incomplete payloads cannot contribute measurements.
            continue
    return scans


def table(scans):
    rows = ['Start                 Tryb        ACK   DAC  Stan    ms  Ta sama klatka  Wynik']
    for scan in scans:
        state = scan.final_state if scan.final_state is not None else '—'
        duration = scan.duration_ms if scan.duration_ms is not None else '—'
        same = {True: 'tak', False: 'nie', None: '—'}[scan.same_frame]
        rows.append(f'{scan.start:21} {scan.mode:10} {scan.moves:4} {scan.final_dac:5}'
                    f' {state:>5} {duration:>5}  {same:14}  {scan.status}')
    return '\n'.join(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('logcat', type=Path)
    parser.add_argument('--json', type=Path, help='Zapisz JSON do pliku. Domyślnie wypisz go pod tabelą.')
    args = parser.parse_args()
    with args.logcat.open(encoding='utf-8', errors='replace') as source:
        scans = parse_scans(source)
    report = json.dumps([asdict(scan) for scan in scans], indent=2)
    print(table(scans))
    if args.json is None:
        print('\n' + report)
    else:
        args.json.write_text(report + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
