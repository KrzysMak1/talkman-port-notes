"""Closed loop of face metering through the real daemon binaries and the Windows glue.

For each camera one scripted sequence (face appears, moves, touches the edges, disappears,
returns, AE lock) is played to:
  new  : the daemon built with the fix, re16.facemap default
  win  : original Windows code in Run3A order (same requests, same face)
  off  : the new daemon with re16.facemap=0
  old  : the deployed daemon
Checks: new == win byte for byte (AE 116, WB 112, grid hash) and equal face weight maps and
per-face statistics at the AEC input builder; off == old byte for byte.
"""
import math, sys
from multiprocessing import Pool
from common import *

A_ = (0.30, 0.25, 0.60, 0.60)
B_ = (0.55, 0.45, 0.75, 0.70)
# (name, frames, face rectangle or None, AE locked)
PLAN = [('noface', 6, None, 0), ('appear', 10, A_, 0), ('move', 8, B_, 0),
        ('corner_tl', 3, (0.0, 0.0, 0.25, 0.30), 0), ('corner_br', 3, (0.70, 0.65, 1.0, 1.0), 0),
        ('full_frame', 3, (0.0, 0.0, 1.0, 1.0), 0), ('left_strip', 3, (0.0, 0.0, 0.004, 1.0), 0),
        ('tiny', 3, (0.50, 0.50, 0.505, 0.507), 0), ('gone', 10, None, 0), ('again', 6, A_, 0),
        ('locked', 4, A_, 1), ('unlocked', 6, A_, 0), ('end_gone', 4, None, 0)]


def timeline():
    out = []
    for name, n, rect, locked in PLAN:
        out += [(name, rect, locked)] * n
    return out


def requests_for(front, k, steps):
    """Closed loop: exposure of frame n is what the engine asked for at frame n-1."""
    q0 = record(front)
    level = 130.

    def build(i, previous):
        if i >= len(steps):
            return None
        name, rect, locked = steps[i]
        us, ag, dg = (10000, 256, 256)
        if previous:
            f = ae_fields(previous[32:148])
            us, ag, dg = f['us'], f['ag'], f['dg']
        gain = (us / 10000.) * (ag / 256.) * (dg / 256.)
        physical = rect if rect else A_
        q = scene(q0, level * gain, level * k * gain, physical, tint=(1.25, 1.0, 1.0, 0.8))
        q = set_exposure(q, us, ag, dg)
        # The bridge drops the face while AE is locked.
        edges = edges_for(q, rect) if rect and not locked else None
        build.edges = edges
        return aec_request(q, edges, locked)
    return build


def case(args):
    front, k = args
    steps = timeline()
    sent, probes, stack = [], [], []

    def keep(build):
        def f(i, previous):
            r = build(i, previous)
            if r is not None:
                sent.append((r, build.edges))
            return r
        return f

    def after(port, i, reply):
        assert struct.unpack_from('<I', reply, 12)[0] == 0, 'status at frame %d' % i
        probes.append((port.probe, list(port.calls), port.awb_probe))
        ptr = port.d.r32(port.settings + 0xb4)
        stack.append(elfrun.STACK - 0x400000 <= ptr < elfrun.STACK)

    port, new = play(NEW, front, keep(requests_for(front, k, steps)), after=after)

    def replay(i, previous):
        return sent[i][0] if i < len(sent) else None
    win = Windows(front, sent[0][0])
    win_rows = []
    for r, edges in sent:
        win_rows.append((win.frame(r, edges), win.probe, win.awb_probe))
    _, off = play(NEW, front, replay, props={FACEMAP: '0'})
    _, old = play(OLD, front, replay)

    result = dict(front=front, k=k, frames=len(steps), bad_win=[], bad_probe=[], bad_off=[],
                  stack_pointer_left=sum(stack), map_frames=0, changed_vs_old=0)
    for i, (name, rect, locked) in enumerate(steps):
        if outputs(new[i]) != win_rows[i][0]:
            result['bad_win'].append((i, name, [j for j in range(232) if outputs(new[i])[j] != win_rows[i][0][j]][:8]))
        p, calls, awb_p = probes[i]
        w = win_rows[i][1]
        if not locked:
            mine = {x: p[x] for x in ('map', 'wide', 'third', 'count', 'faces', 'awb_rois', 'aec_rois')}
            theirs = {x: w[x] for x in mine}
            if mine != theirs:
                result['bad_probe'].append((i, name, [x for x in mine if mine[x] != theirs[x]]))
            if awb_p['map'] != win_rows[i][2]['map'] or awb_p['count'] != win_rows[i][2]['count']:
                result['bad_probe'].append((i, name, 'awb input'))
        expect = 1 if rect and not locked else 0
        assert awb_p['count'] == expect and awb_p['awb_rois'] == expect, (i, name, awb_p['count'], awb_p['awb_rois'])
        assert calls.index('maps') < calls.index('awb_in'), calls
        result['map_frames'] += awb_p['map'][0]
        if outputs(off[i]) != outputs(old[i]) or off[i][268:276] != old[i][268:276]:
            result['bad_off'].append((i, name))
        result['changed_vs_old'] += outputs(new[i]) != outputs(old[i])
    # Same requests for new and deployed: which outputs does the change move?
    result['frames_AE_differs'] = sum(n[32:148] != o[32:148] for n, o in zip(new, old))
    result['frames_WB_differs'] = sum(n[148:260] != o[148:260] for n, o in zip(new, old))
    exposure = lambda r: (lambda f: f['us'] * f['ag'] * f['dg'] / (10000 * 256 * 256))(ae_fields(r[32:148]))
    at = lambda name: max(i for i, s in enumerate(steps) if s[0] == name)
    result['ev_new_vs_old'] = {n: round(math.log2(exposure(new[at(n)]) / exposure(old[at(n)])), 3)
                               for n in ('noface', 'appear', 'move', 'gone', 'again')}
    return result


if __name__ == '__main__':
    cases = [(f, k) for f in (0, 1) for k in (0.4, 2.0)]
    failed = 0
    with Pool(min(4, len(cases))) as pool:
        for r in pool.imap(case, cases):
            print(r, flush=True)
            failed += bool(r['bad_win'] or r['bad_probe'] or r['bad_off'] or r['stack_pointer_left'] or not r['map_frames'])
    print('FAIL' if failed else 'PASS', 'face closed loop: %d cases, %d failed' % (len(cases), failed))
    sys.exit(bool(failed))
