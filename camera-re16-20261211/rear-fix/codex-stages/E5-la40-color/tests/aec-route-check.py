#!/usr/bin/env python3
"""E5 / LUKA 17+18 closure: why re16.toneidx / re16.ltm (tone axis) / wingammaauto had no visible effect in scene 13.12.
The tone-index ring is filled only when the original Windows AEC result is APPLIED (aec_live.c: no ring entry while
ORIGINAL_AEC_ROUTE route=native). reason: 1 mode!=2, 2 inactive, 3 manual, 4 flash, 5 no result, 6 native_metering
(rear, LED AUTO/ON and persist.camera.talkman.flashnative=1), 7 front start wait."""
import re, sys
from pathlib import Path
D = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[3] / '../phone/scene-1213'
D = D.resolve(); bad = 0; rows = 0
print(f'{"log":22s} {"solver":>6s} {"applied":>7s} {"toneidx":>7s} routes')
for f in sorted(D.glob('R*.logcat.txt')):
    t = f.read_text(errors='replace')
    solver = t.count('ORIGINAL_AEC_SOLVER'); applied = t.count('ORIGINAL_AEC_APPLIED'); tone = t.count('RE16_TONE_INDEX')
    routes = sorted(set(re.findall(r'ORIGINAL_AEC_ROUTE profile=0 route=(\w+) reason=(\d+)', t)))
    print(f'{f.name[:-11]:22s} {solver:6d} {applied:7d} {tone:7d} {routes}')
    rows += 1; bad += int(applied == 0 and tone == 0)
print(f'\n{bad}/{rows} rear logs had the original AEC route native (reason 6) the whole time: no applied result, no tone sample.')
sys.exit(0 if rows and bad == rows else 1)
