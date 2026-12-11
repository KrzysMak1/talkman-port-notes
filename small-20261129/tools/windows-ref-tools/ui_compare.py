#!/usr/bin/env python3
"""ui_compare: Windows vs Android screenshot of the same camera screen -> element offsets + overlay image.

  ui_compare.py WINDOWS.png ANDROID.png OVERLAY.png [--tol 2]   (prints JSON)

Element positions are measured from the top of the system navigation area.
Android gesture navigation is detected via its centred pill and solid background.
Use --windows-bar or --android-bar to set the respective height in pixels (0 for none).
UI elements = connected bright (white) components (rings, glyphs, text) outside the live preview colours.
Each Windows element is paired with the nearest Android element of similar size; offsets over the tolerance (px)
are counted. The overlay shows Windows in magenta and Android in green (white = identical).
"""
import argparse
import json
from PIL import Image, ImageChops

STEP = 2


def bar_top(im, platform='windows', override=None):
    """Return the first navigation row, or the image height for edge-to-edge content."""
    g = im.convert('RGB')
    w, h = g.size
    if override is not None:
        if not 0 <= override < h:
            raise ValueError(f'{platform} bar must be between 0 and {h - 1} px')
        return h - override

    px = g.load()
    if platform == 'android':
        # A gesture navbar has a short, centred neutral pill near the bottom.
        # Its surrounding black background must extend across both side strips.
        pill_rows = []
        middle = w // 2
        for y in range(h - max(1, round(h * 0.025)), h):
            colour = px[middle, y]
            if min(colour) < 160 or max(colour) - min(colour) > 15:
                continue
            left = right = middle
            while left > 0 and px[left - 1, y] == colour:
                left -= 1
            while right < w - 1 and px[right + 1, y] == colour:
                right += 1
            if 0.08 * w <= right - left + 1 <= 0.25 * w and abs(left + right + 1 - w) <= w * 0.02:
                pill_rows.append(y)
        if not pill_rows or pill_rows[-1] - pill_rows[0] + 1 != len(pill_rows):
            return h
        if not 1 < len(pill_rows) <= max(2, round(h * 0.009)):
            return h
        # Cap the search so a completely black lower preview cannot become a bar.
        limit = h - max(1, round(h * 0.04))
    else:
        limit = h - max(1, round(h * 0.15))

    edge = max(1, w // 16)
    black = (0, 0, 0)
    xs = range(0, w, max(1, w // 100))

    def bar_row(y):
        return (all(px[x, y] == black and px[w - 1 - x, y] == black for x in range(edge))
                and sum(px[x, y] == black for x in xs) >= 0.65 * len(xs))

    y = h
    while y > limit and bar_row(y - 1):
        y -= 1
    if platform == 'android':
        if y > pill_rows[0]:
            return h
        if y == limit:
            # The black app area can join the black navbar with no visible seam.
            # Use the measured Talkman gesture inset, scaled with screenshot width.
            nominal_top = h - max(1, round(w * 56 / 1440))
            return nominal_top if limit < nominal_top <= pill_rows[0] else h
    return y


def elements(im, top):
    px = im.convert('RGB').load(); w = im.size[0]
    mask = {(x, y) for y in range(0, top, STEP) for x in range(0, w, STEP) if min(px[x, y]) > 225}
    seen, out = set(), []
    for p in mask:
        if p in seen:
            continue
        stack, comp = [p], []
        seen.add(p)
        while stack:
            q = stack.pop(); comp.append(q)
            for dx, dy in ((STEP, 0), (-STEP, 0), (0, STEP), (0, -STEP)):
                n = (q[0] + dx, q[1] + dy)
                if n in mask and n not in seen:
                    seen.add(n); stack.append(n)
        if len(comp) >= 6:
            xs = [a for a, _ in comp]; ys = [b for _, b in comp]
            out.append({'x0': min(xs), 'x1': max(xs), 'y0': min(ys), 'y1': max(ys),
                        'cx': (min(xs) + max(xs)) / 2, 'cy_bottom': top - (min(ys) + max(ys)) / 2,
                        'w': max(xs) - min(xs), 'h': max(ys) - min(ys)})
    return out


def compare(win_path, and_path, overlay_path, tol=2, *, windows_bar=None, android_bar=None):
    a, b = Image.open(win_path).convert('RGB'), Image.open(and_path).convert('RGB')
    if a.width != b.width:
        raise ValueError('Screenshots must have the same width')
    ta = bar_top(a, 'windows', windows_bar)
    tb = bar_top(b, 'android', android_bar)
    ea, eb = elements(a, ta), elements(b, tb)
    pairs, used = [], set()
    for e in sorted(ea, key=lambda e: -(e['w'] * e['h'])):
        best = None
        for i, f in enumerate(eb):
            if i in used or abs(f['w'] - e['w']) > max(8, e['w'] * 0.25) or abs(f['h'] - e['h']) > max(8, e['h'] * 0.25):
                continue
            d = abs(f['cx'] - e['cx']) + abs(f['cy_bottom'] - e['cy_bottom']) + abs(f['w'] - e['w']) + abs(f['h'] - e['h'])
            if best is None or d < best[0]:
                best = (d, i, f)
        if best and best[0] < 200:
            used.add(best[1]); f = best[2]
            pairs.append({'windows': [e['cx'], e['cy_bottom'], e['w'], e['h']],
                          'dx': round(f['cx'] - e['cx']), 'dy': round(e['cy_bottom'] - f['cy_bottom']),
                          'dw': f['w'] - e['w'], 'dh': f['h'] - e['h']})
    # overlay: content areas aligned at the bar top
    w, h = a.width, max(ta, tb)
    ca = Image.new('L', (w, h)); ca.paste(a.convert('L').crop((0, 0, w, ta)), (0, h - ta))
    cb = Image.new('L', (w, h)); cb.paste(b.convert('L').crop((0, 0, w, tb)), (0, h - tb))
    Image.merge('RGB', (ca, cb, ca)).save(overlay_path)
    over = sum(1 for p in pairs if max(abs(p['dx']), abs(p['dy']), abs(p['dw']), abs(p['dh'])) > tol)
    return {'bar_windows': a.height - ta, 'bar_android': b.size[1] - tb, 'pairs': pairs, 'unmatched_windows': len(ea) - len(pairs),
            'over_tolerance': over, 'diff_mean': sum(i * n for i, n in enumerate(ImageChops.difference(ca, cb).histogram())) / (w * h)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('windows')
    parser.add_argument('android')
    parser.add_argument('overlay')
    parser.add_argument('--tol', type=int, default=2)
    parser.add_argument('--android-bar', type=int, metavar='PX')
    parser.add_argument('--windows-bar', type=int, metavar='PX')
    args = parser.parse_args()
    try:
        result = compare(args.windows, args.android, args.overlay, args.tol,
                         windows_bar=args.windows_bar, android_bar=args.android_bar)
    except ValueError as error:
        parser.error(str(error))
    print(json.dumps(result, indent=1))


if __name__ == '__main__':
    main()
