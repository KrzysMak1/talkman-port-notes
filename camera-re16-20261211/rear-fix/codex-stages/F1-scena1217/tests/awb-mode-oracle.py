"""Replay the same archived BG/BHIST through both unmodified Windows branches."""
import contextlib
import io
from pathlib import Path
import struct
import sys

work = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(work / 'camera-awb-solver-20261107'))
from awb_solver_oracle import AWB

requests = (work / 'camera-original-aec-actuation-20261108/private-shadow-24590/requests-0.bin').read_bytes()
for frame in (0, 8, 24):
    payload = requests[frame * 128760 + 160:(frame + 1) * 128760 - 4]
    _, _, _, _, exposure, analog, digital, *_ = struct.unpack_from('<12I', payload)
    bg = payload[48:124500] + bytes(248872 - 124452)
    hist = payload[124500:]
    results = {}
    for mode in (0, 3, 5):
        with contextlib.redirect_stdout(io.StringIO()):
            solver = AWB(0)
        solver.d.w32(solver.settings + 0xac, mode)
        # Match the standalone re16.awb controls {0, 1, 0, 0}.
        solver.d.w32(solver.controls + 4, 1)
        # Repeated input warms the original solver's temporal state.
        for _ in range(8):
            result = solver.frame(bg, hist, control=0, cap=4096,
                                  exposure_us=exposure, analog=analog, digital=digital)
        results[mode] = result
        print(f"frame={frame} mode={mode} BG={result['grid_fnv']:08x} "
              f"CCT={result['CCT']} gainsQ8={result['gains_q8']}", flush=True)
    assert len({r['grid_fnv'] for r in results.values()}) == 1
    assert 1800 <= results[5]['CCT'] <= 2250
    assert results[0]['CCT'] > results[5]['CCT']
print('AWB MODE ORACLE PASS')
