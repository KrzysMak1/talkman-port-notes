#!/usr/bin/env python3
"""Reference model of the Lumia 950 Windows "Color profile" (host only, python3 -I).

  python3 -I lumia_colour_model.py DPP/linearDispCalProd.bin [--check]

Implements, from windows-display-20261125/lumia-color-spec-codex.md:
  - preset table (Standard 6500/1/25, Vivid 7000/1/75, Cool 8300/1/50, Advanced sliders),
  - ColorProfile.exe white-point polynomial and tint multiplier,
  - Matrix/PA/CIE anchor interpolation (this unit's ColorData record: 100,100,105 / 100,100,102 /
    50,150,200) and the CIE primary interpolation towards the panel max-saturation primaries,
  - the linear panel matrix M = A^-1 C diag(g) S(m) from the factory DPP measurements.
--check compares with the matrices derived in the spec (section 4) to 1e-6.
This is the oracle for the Java implementation in frameworks/base (LumiaColorProfile).
"""
import struct
import sys

REF = [(0.4124, 0.2126, 0.0193), (0.3576, 0.7152, 0.1192), (0.1805, 0.0722, 0.9505)]
MAXSAT = [(0.572543502, 0.287765026, 0.000585643), (0.245051533, 0.726068735, 0.045547768),
          (0.183909938, 0.063278235, 1.070530414)]
ANCHORS = {'matrix': (100, 100, 105), 'pa': (100, 100, 102), 'cie': (50, 150, 200)}
LUMA = (0.2126699984, 0.7151600122, 0.0721689984)
PRESETS = {0: (6500.0, 1.0, 25), 1: (7000.0, 1.0, 75), 2: (8300.0, 1.0, 50)}
TEMP_MAX = 9000.0


def temperature_from_slider(v):
    h = TEMP_MAX / 2
    return 4000 + 2500 * v / h if v < h else 6500 + 4500 * (v - h) / h


def white(T, t):
    X0 = 1.222033e-8 * T * T - 4.7733618e-13 * T * T * T - 0.00010173395 * T + 1.2261649
    Z0 = 8.0670181e-13 * T * T * T - 3.0824319e-8 * T * T + 0.00044977775 * T - 0.75517099
    return (X0 / (1 / t), 1.0, Z0 / (1 / t))


def interp(s, L, M, H):
    return L + (M - L) * (s / 50) if s <= 50 else M + (H - M) * ((s - 50) / 50)


def crt_round(x):  # MSVC round(): half away from zero
    return int(x + 0.5) if x >= 0 else -int(-x + 0.5)


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def mat_inv(m):
    (a, b, c), (d, e, f), (g, h, i) = m
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [[(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
            [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
            [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det]]


def read_dpp(path):
    d = open(path, 'rb').read()
    start, count = struct.unpack_from('<II', d, 0)
    if struct.unpack_from('<H', d, 8)[0] < 4 or struct.unpack_from('<I', d, 0x14)[0] != 0xACCAEAD5:
        sys.exit('not a Lumia DPP display calibration file')
    recs = {}
    for i in range(count):
        rgb, X, Y, Z, cond = struct.unpack_from('<IfffI', d, start + 20 * i)
        if cond == 0x1ffff:
            recs.setdefault(rgb & 0xffffff, (X, Y, Z))
    need = {'black': 0x000000, 'red': 0x0000ff, 'green': 0x00ff00, 'blue': 0xff0000, 'white': 0xffffff}
    return {k: recs[v] for k, v in need.items()}


def panel_matrix(cal, profile, temp_slider=4500, tint=100, sat=25):
    if profile in PRESETS:
        T, t, s = PRESETS[profile]
    else:
        T, t, s = temperature_from_slider(temp_slider), tint / 100.0, sat
    m = crt_round(interp(s, *ANCHORS['matrix'])) / 100.0
    k = (interp(s, *ANCHORS['cie']) - 100) / 100.0
    prim = [tuple(r + k * (mx - r) for r, mx in zip(REF[c], MAXSAT[c])) for c in range(3)]
    W = white(T, t)
    # C: target primary columns normalised to Y=1; g solves C g = W
    C = [[prim[c][row] / prim[c][1] for c in range(3)] for row in range(3)]
    g = [sum(mat_inv(C)[i][j] * W[j] for j in range(3)) for i in range(3)]
    CG = [[C[r][c] * g[c] for c in range(3)] for r in range(3)]
    blk, wht = cal['black'], cal['white']
    scale = wht[1] - blk[1]
    A = [[(cal[ch][row] - blk[row]) / scale for ch in ('red', 'green', 'blue')] for row in range(3)]
    S = [[m * (i == j) + (1 - m) * LUMA[j] for j in range(3)] for i in range(3)]
    return mat_mul(mat_mul(mat_inv(A), CG), S)


SPEC = {0: [[0.72653622, 0.17904241, 0.03260469], [0.00558966, 0.87887183, 0.00147119],
            [0.01748190, 0.07290068, 0.86648010]],
        1: [[0.91286546, -0.01388621, 0.01390920], [-0.00814996, 0.90855163, -0.01108411],
            [-0.00164550, -0.00351427, 1.02760348]],
        2: [[0.77991705, 0.06131314, 0.02509364], [0.00014127, 0.89959609, -0.00624808],
            [0.00819026, 0.03567863, 1.12099405]]}


def main():
    cal = read_dpp(sys.argv[1])
    worst = 0.0
    for p, name in ((0, 'Standard'), (1, 'Vivid'), (2, 'Cool')):
        M = panel_matrix(cal, p)
        print(name)
        for row in M:
            print('  ' + ' '.join('%11.8f' % x for x in row))
        if '--check' in sys.argv:
            worst = max(worst, max(abs(M[i][j] - SPEC[p][i][j]) for i in range(3) for j in range(3)))
    if '--check' in sys.argv:
        print('max |diff| vs spec = %.2e -> %s' % (worst, 'PASS' if worst < 1e-6 else 'FAIL'))


if __name__ == '__main__':
    main()
