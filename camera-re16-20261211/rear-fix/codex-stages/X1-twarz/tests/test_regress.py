"""No-face regression, standalone AWB path, lock priority, clear-on-loss, pool leak, session reset."""
import math, sys, time
from multiprocessing import Pool
from common import *

FACE = (0.30, 0.25, 0.60, 0.60)


def noface_recorded(front):
    """Every recorded request, AEC (protocol 2) and standalone AWB (protocol 1): new == deployed."""
    data = (REQ / f'requests-{front}.bin').read_bytes()
    aec = [data[i:i + 128760] for i in range(0, len(data), 128760)]
    out = []
    for name, requests in (('aec', aec), ('awb', [awb_request(r) for r in aec])):
        feed = lambda i, p: requests[i] if i < len(requests) else None
        _, old = play(OLD, front, feed)
        _, new = play(NEW, front, feed)
        _, off = play(NEW, front, feed, props={FACEMAP: '0'})
        out.append((name, len(requests), old == new == off, all(struct.unpack_from('<I', r, 12)[0] == 0 for r in old)))
    return ('noface_recorded', front, out, all(x[2] and x[3] for x in out))


def noface_loop(front):
    """Closed loop without a face over changing light and colour: full replies new == deployed."""
    q0 = record(front)
    sent = []
    levels = [130] * 12 + [20] * 12 + [700] * 12 + [3] * 8 + [180] * 12
    tints = [(1, 1, 1, 1), (1.4, 1, 1, .7), (.7, 1, 1, 1.4), (1.1, 1, 1, .9)]

    def build(i, previous):
        if i >= len(levels):
            return None
        us, ag, dg = (10000, 256, 256)
        if previous:
            f = ae_fields(previous[32:148])
            us, ag, dg = f['us'], f['ag'], f['dg']
        g = (us / 10000.) * (ag / 256.) * (dg / 256.)
        q = scene(q0, levels[i] * g, levels[i] * .5 * g, FACE, tint=tints[(i // 7) % 4])
        sent.append(aec_request(set_exposure(q, us, ag, dg), None, 0))
        return sent[-1]
    _, new = play(NEW, front, build)
    _, old = play(OLD, front, lambda i, p: sent[i] if i < len(sent) else None)
    return ('noface_loop', front, len(levels), 'replies differ: %d' % sum(a != b for a, b in zip(new, old)), new == old)


def standalone_awb(front):
    """Protocol 1 with the face packet (re16.awbface route): new == Windows order, off == deployed."""
    plan = [None] * 4 + [FACE] * 6 + [(0.55, 0.45, 0.75, 0.70)] * 4 + [(0, 0, 1, 1)] * 3 + [(0, 0, .25, .3)] * 2 + [None] * 5 + [FACE] * 3 + [None] * 2
    q0 = record(front)
    requests, edges = [], []
    for i, rect in enumerate(plan):
        q = scene(q0, 60 + 3 * (i % 5), 150, rect or FACE, tint=(1.35, 1, 1, .75))
        e = edges_for(q, rect) if rect else None
        edges.append(e)
        requests.append(awb_request(q, e))
    feed = lambda i, p: requests[i] if i < len(requests) else None
    probes, left = [], []

    def after(port, i, reply):
        probes.append(port.awb_probe)
        ptr = port.d.r32(port.settings + 0xb4)
        left.append(ptr)
    _, new = play(NEW, front, feed, after=after)
    _, off = play(NEW, front, feed, props={FACEMAP: '0'})
    _, old = play(OLD, front, feed)
    win = WindowsAWB(front)
    bad, map_bad, expected_count = [], [], []
    for i, (s, e) in enumerate(zip(requests, edges)):
        w = win.frame(s, e)
        if new[i][16:132] != w:
            bad.append(i)
        p, wp = probes[i], win.awb_probe
        if (p['map'], p['count'], p['faces']) != (wp['map'], wp['count'], wp['faces']):
            map_bad.append(i)
        expected_count.append(p['count'] == (1 if e else 0))
    ok = not bad and not map_bad and all(expected_count) and not any(left) and off == old
    return ('standalone_awb', front, len(plan), dict(win_diff=bad, map_diff=map_bad, roi_pointer_left=sum(map(bool, left)),
            off_equals_old=off == old, frames_changed=sum(a != b for a, b in zip(new, old))), ok)


def clear_on_loss(front):
    """Pure Windows never passes a negative count to 0x499478; show what the port's clear changes."""
    q0 = record(front)
    rows = {}
    for clear in (True, False):
        win = Windows(front, aec_request(q0), clear=clear)
        pend, out, packed = (10000, 256, 256), [], []
        for i in range(40):
            rect = FACE if 8 <= i < 20 else None
            g = (pend[0] / 10000.) * (pend[1] / 256.) * (pend[2] / 256.)
            q = scene(q0, 130 * g, 60 * g, rect or FACE, tint=(1.35, 1, 1, .75))
            q = set_exposure(q, *pend)
            e = edges_for(q, rect) if rect else None
            r = win.frame(aec_request(q, e), e)
            f = ae_fields(r[:116])
            pend = (f['us'], f['ag'], f['dg'])
            out.append(r)
            packed.append(win.d.u.mem_read(win.e.awb + 0xac, 1)[0])
        rows[clear] = (out, packed)
    differ = [i for i in range(40) if rows[True][0][i] != rows[False][0][i]]
    return ('clear_on_loss', front, dict(packed_count_after_loss_with_clear=rows[True][1][-1],
            packed_count_after_loss_pure_windows=rows[False][1][-1], frames_with_different_output=differ), True)


def lock_priority(front):
    """A touch ROI lock in the settings object (+0x1d8/+0x1e0) keeps the face out, as in Windows.
    The daemon protocol itself carries no touch ROI for AE/AWB."""
    q0 = record(front)
    e = edges_for(q0, FACE)
    seen = []

    def feed(i, previous):
        return aec_request(q0, None if i < 2 else e) if i < 6 else None

    def after(port, i, reply):
        if i == 1:
            port.d.u.mem_write(port.settings + 0x1d8, b'\1')
            port.d.u.mem_write(port.settings + 0x1e0, b'\1')
        if i >= 2:
            seen.append((port.probe['aec_rois'], port.probe['awb_rois'], port.probe['count']))
    play(NEW, front, feed, after=after)
    return ('lock_priority', front, seen[-1], all(x == (0, 0, 0) for x in seen))


def leak(args):
    """Thousands of frames with faces coming and going, then reconnects toggling the switch."""
    front, frames = args
    q0 = record(front)
    with_face = [aec_request(q0, edges_for(q0, r)) for r in (FACE, (0.55, 0.45, 0.75, 0.70), (0, 0, 1, 1))]
    without = aec_request(q0)
    port = Port(NEW, front)
    live, maps = [], []

    def script():
        yield ('connect', 0)
        for i in range(frames):
            phase = (i // 5) % 4
            r = yield ('send', 0, without if phase == 3 else with_face[phase])
            assert r is not None and struct.unpack_from('<I', r, 12)[0] == 0, i
            live.append(len(port.d.live))
        yield ('close', 0)
        for n in range(12):
            port.d.props[FACEMAP] = '0' if n & 1 else '1'
            cid = n % 3
            yield ('connect', cid)
            for i in range(4):
                r = yield ('send', cid, without if i == 3 else with_face[0])
                assert r is not None and struct.unpack_from('<I', r, 12)[0] == 0, (n, i)
                maps.append((port.d.props[FACEMAP], port.probe['map'][0], port.probe['count']))
            yield ('close', cid)
            live.append(len(port.d.live))
    started = time.time()
    port.run(script())
    steady = live[20:frames]
    reconnect = live[frames:]
    toggled_ok = all((on == 1) == (prop == '1') or i % 4 == 3 for i, (prop, on, _) in enumerate(maps))
    stale = [m for i, m in enumerate(maps) if m[0] == '0' and (m[1] or m[2])]
    ok = max(steady) - min(steady) <= 1 and len(set(reconnect[2:])) <= 2 and toggled_ok and not stale
    return ('leak', front, frames, dict(live_allocations_min_max=(min(steady), max(steady)),
            after_reconnects=reconnect, stale_face_state_with_switch_off=len(stale),
            seconds=round(time.time() - started)), ok)


def run(job):
    name, args = job
    return globals()[name](args)


if __name__ == '__main__':
    frames = int(sys.argv[1]) if len(sys.argv) > 1 else 2000
    jobs = [(n, f) for n in ('noface_recorded', 'noface_loop', 'standalone_awb', 'clear_on_loss', 'lock_priority')
            for f in (0, 1)] + [('leak', (0, frames)), ('leak', (1, frames))]
    failed = 0
    with Pool(4) as pool:
        for r in pool.imap_unordered(run, jobs):
            print(r, flush=True)
            failed += not r[-1]
    print('FAIL' if failed else 'PASS', 'face regression: %d jobs, %d failed' % (len(jobs), failed))
    sys.exit(bool(failed))
