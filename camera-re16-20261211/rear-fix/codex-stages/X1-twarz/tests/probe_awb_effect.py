"""Does the face weight map change standalone AWB output? Same statistics, deployed vs new."""
import itertools, struct
from multiprocessing import Pool
from common import *

def one(front):
    q0 = record(front)
    scenes = []
    for bg, face, tint, bgtint in itertools.product((40, 110, 200), (60, 160),
            ((1.5, 1, 1, .6), (.6, 1, 1, 1.5), (1.25, 1, 1, .8)), ((1, 1, 1, 1), (.7, 1, 1, 1.35), (1.35, 1, 1, .7))):
        rect = (0.2, 0.2, 0.8, 0.8)
        q = bytearray(scene(q0, bg, bg, rect, tint=bgtint))
        # background keeps bgtint, the face rectangle gets its own level and tint
        f = scene(q0, bg, face, rect, tint=tint)
        for ch in range(4):
            for i in range(H * V):
                if 0.2 * H <= (i % H) + .5 < 0.8 * H and 0.2 * V <= (i // H) + .5 < 0.8 * V:
                    o = 208 + 36 + ch * 15552 + 4 * i
                    q[o:o + 4] = f[o:o + 4]
        q = bytes(q)
        scenes.append(awb_request(q, edges_for(q, rect)))
    total = changed = 0
    for s in scenes:                      # fresh session per scene: no temporal filtering
        feed = lambda i, p: s if i < 3 else None
        _, new = play(NEW, front, feed)
        _, old = play(OLD, front, feed)
        total += 1
        changed += new != old
    return front, total, changed

if __name__ == '__main__':
  with Pool(2) as p:
    for r in p.map(one, (0, 1)):
        print('camera %d: %d colour scenes, AWB output changed by the maps in %d' % r)
