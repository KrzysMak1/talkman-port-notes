"""Face AF closed loop on the real talkman-stock-afd binaries.

windows: DEPLOYED daemon, request without ROI, original setter 0x48cbd0 injected (order of 0x452fcc)
port:    NEW daemon, the face on the wire (flags&1, roi, roi_type=1)
Each side has its own closed loop (lens position and BF grid follow its own replies).
Also: without a face NEW == DEPLOYED byte for byte (incl. touch and zoom viewports)."""
import sys, math
from concurrent.futures import ProcessPoolExecutor
import elfrun
from af_run import AF, BEFORE, Reply, request, bf_stats, box

NEW = elfrun.W / 'camera-re16-20261211/rear-fix/codex-stages/X1-twarz/build/new/talkman-stock-afd'
FRAMES = 90


def face_at(name, i):
    """what the app/face tracker says at request i: None, a face rect, or ('touch', rect)"""
    if name == 'static':
        return (.55, .25, .2, .3)
    if name == 'moving':
        return (.10 + .007 * i, .25, .2, .3)
    if name == 'sizes':
        s = .04 + .007 * i
        return (.2, .1, min(s, .75), min(1.3 * s, .85))
    if name == 'edges':
        return [(0.0, 0.0, .12, .2), (.88, .8, .12, .2), (0.0, .8, .12, .2), (.88, 0.0, .12, .2),
                (0.0, 0.0, 1.0, 1.0)][(i // 12) % 5]
    if name == 'appear_disappear':
        return None if (i // 15) % 2 == 0 else (.55, .25, .2, .3)
    if name == 'other_face':           # the selected face switches between two people
        return (.1, .2, .15, .25) if (i // 20) % 2 == 0 else (.65, .5, .25, .4)
    if name == 'face_then_touch':      # touch takes over and stays (bridge stops sending faces)
        return (.55, .25, .2, .3) if i < 30 else ('touch', (.15, .15, .1, .1))
    raise KeyError(name)


def scene(x, y):
    return 1150 if .55 < x < .75 and .25 < y < .55 else 760


def session(binary, mode, name, *, inject, wire, viewport=(0., 0., 1., 1.), zoom=1.0):
    current = [None]
    d = AF(binary, face=(lambda: current[0]) if inject else None)
    out = []

    def wire_args(i):
        item = face_at(name, i) if name else None
        current[0] = item
        if not item:
            return {}
        if item[0] == 'touch':
            return {'roi': item[1], 'roi_type': 0} if (wire or inject) else {}
        return {'roi': item, 'roi_type': 1} if wire else {}

    def script():
        dac, frame = 700, 1
        r = None
        for i in range(FRAMES):
            extra = wire_args(i)
            if inject:
                extra = {}                      # the Windows side carries no ROI on the wire
            if i == 0:
                raw = yield request(1, frame, mode=mode, viewport=viewport, zoom=zoom, **extra)
            else:
                bf, pixels = bf_stats(1, r.window, r.h, r.v, dac, scene)
                raw = yield request(2, frame, mode=mode, physical=dac, pixels=pixels, bf=bf,
                                    viewport=viewport, zoom=zoom, **extra)
            out.append(raw)
            r = Reply(raw)
            assert not r.status, (name, mode, i, r.status)
            if i and r.result[1] and r.result[2] != 0xffffffff:
                dac = r.result[2]
            frame += 1
    d.play(script())
    return out, len(d.calls)


def differ(a, b):
    return [i for i, (x, y) in enumerate(zip(a, b)) if x != y] + ([len(a)] if len(a) != len(b) else [])


def face_case(args):
    mode, name, zoom = args
    view = (0., 0., 1., 1.) if zoom == 1 else (.5 - .5 / zoom, .5 - .5 / zoom, 1 / zoom, 1 / zoom)
    windows, calls = session(BEFORE, mode, name, inject=True, wire=False, viewport=view, zoom=zoom)
    port, _ = session(NEW, mode, name, inject=False, wire=True, viewport=view, zoom=zoom)
    blind, _ = session(BEFORE, mode, name if name == 'face_then_touch' else None,
                       inject=False, wire=False, viewport=view, zoom=zoom)
    bad = differ(windows, port)
    windows_vs_blind = len(differ(windows, blind))
    # every distinct BF window the engine asked for (box as fractions of the sensor)
    seen = []
    for raw in port:
        b = tuple(round(v, 3) for v in box(Reply(raw).window))
        if not seen or seen[-1] != b:
            seen.append(b)
    # single AF: a face first seen after the scan locked changes nothing in Windows either
    ok = not bad and calls == FRAMES and (windows_vs_blind > 0 or (mode, name) == (0, 'appear_disappear'))
    return ('face', mode, name, zoom, {'port_vs_windows_differs': bad[:6], 'setter_calls': calls,
            'replies_differ_from_no_face': windows_vs_blind, 'windows_seen': len(seen),
            'first': seen[:2], 'last': seen[-1]}, ok)


def noface_case(args):
    mode, kind, zoom = args
    view = (0., 0., 1., 1.) if zoom == 1 else (.5 - .5 / zoom, .5 - .5 / zoom, 1 / zoom, 1 / zoom)
    name = None

    def run(binary):
        d = AF(binary)
        out = []

        def script():
            dac, frame, r = 700, 1, None
            for i in range(FRAMES):
                extra = {}
                if kind == 'touch' and 10 <= i < 50:
                    extra = {'roi': (.55, .25, .1, .1)}
                if kind == 'touch_moving':
                    extra = {'roi': (.1 + .006 * i, .25, .1, .12)}
                if i == 0:
                    raw = yield request(1, frame, mode=mode, viewport=view, zoom=zoom, **extra)
                else:
                    bf, pixels = bf_stats(1, r.window, r.h, r.v, dac, scene)
                    raw = yield request(2, frame, mode=mode, physical=dac, pixels=pixels, bf=bf,
                                        viewport=view, zoom=zoom, **extra)
                out.append(raw)
                r = Reply(raw)
                if i and r.result[1] and r.result[2] != 0xffffffff:
                    dac = r.result[2]
                frame += 1
        d.play(script())
        return out
    a, b = run(BEFORE), run(NEW)
    bad = differ(a, b)
    return ('noface', mode, kind, zoom, {'differs': bad[:6], 'replies': len(a),
            'statuses': sorted({Reply(x).status for x in a})}, not bad)


def reject_case(_):
    """the deployed daemon refuses roi_type, the new one refuses it without an ROI or above 1"""
    out = {}
    for label, binary, kw in (('deployed_face', BEFORE, dict(roi=(.1, .1, .2, .2), roi_type=1)),
                              ('new_face', NEW, dict(roi=(.1, .1, .2, .2), roi_type=1)),
                              ('new_type_without_roi', NEW, dict(roi_type=1)),
                              ('new_type_2', NEW, dict(roi=(.1, .1, .2, .2), roi_type=2))):
        d = AF(binary)

        def script():
            out[label] = Reply((yield request(1, 1, **kw))).status
        d.play(script())
    return ('reject', out, out == {'deployed_face': 1, 'new_face': 0, 'new_type_without_roi': 1, 'new_type_2': 1})


def call(job):
    return job[0](job[1])


if __name__ == '__main__':
    names = ('static', 'moving', 'sizes', 'edges', 'appear_disappear', 'other_face', 'face_then_touch')
    jobs = [(face_case, (mode, n, 1)) for mode in (1, 0) for n in names]
    jobs += [(face_case, (mode, n, z)) for mode in (1, 0) for n in ('static', 'moving') for z in (2, 4)]
    jobs += [(noface_case, (mode, k, z)) for mode in (1, 0) for k in ('none', 'touch', 'touch_moving') for z in (1, 2)]
    jobs.append((reject_case, None))
    bad = 0
    with ProcessPoolExecutor(4) as pool:
        for r in pool.map(call, jobs):
            print(r, flush=True)
            bad += not r[-1]
    print('%s face AF closed loop: %d jobs, %d failed' % ('FAIL' if bad else 'PASS', len(jobs), bad))
    sys.exit(bool(bad))
