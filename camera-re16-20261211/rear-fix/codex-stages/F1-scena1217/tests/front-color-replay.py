"""Measure FA's RAW and replay its saved Analyzer parameters on flat patches.

Original Icaros reads the Kurre. Patch RGB models the linear/gamma operations
only. Demosaic, denoise, color cube, and GPU composition are outside this model.
"""
from array import array
from pathlib import Path
from statistics import median
import struct
import sys

from PIL import Image

work = Path(__file__).resolve().parents[5]
sys.path.insert(0, str(work / 'camera-parity-20261113/gamma'))
from icaros_decoder import Icaros
from unicorn.arm_const import UC_ARM_REG_R3, UC_ARM_REG_R8, UC_ARM_REG_R11

sample = work / 'camera-re16-20261211/phone/scene-1217/FA-przod-wszystko'
packet = (sample / 'arc-dump-front.packet').read_bytes()
magic, ver, w, h, stride, depth, bayer, et, iso, size, ts, ag, dg = struct.unpack_from('<10IQ2I', packet)
assert (magic, ver, w, h, stride, depth, bayer) == (0x5741524c, 2, 2592, 1944, 5184, 10, 1)
assert size == len(packet) - 56 == stride * h
print(f'RAW {w}x{h} timestamp={ts} BayerOrder={bayer} GRBG exposure={et}us ISO={iso} AG/DG={ag}/{dg}')

# The TIFF CFA pattern is independent of the ARC enum.
dng = (sample / 'IMG_20261217_185646.dng').read_bytes()
assert dng[:4] == b'II*\0'
ifd, = struct.unpack_from('<I', dng, 4)
count, = struct.unpack_from('<H', dng, ifd)
tags = {tag: (kind, n, data) for tag, kind, n, data in
        struct.iter_unpack('<HHI4s', dng[ifd+2:ifd+2+count*12])}
assert tags[33422] == (1, 4, bytes((1, 0, 2, 1)))
print('DNG CFAPattern=1,0,2,1 (GRBG)')

ring = (sample / 'dngwin-meta-front.bin').read_bytes()
assert ring[:4] == b'DWM1'
black = next(struct.unpack_from('<4H', ring, off + 24)
             for off in range(16, len(ring), 80)
             if struct.unpack_from('<Q', ring, off + 8)[0] == ts)
assert black == (66,) * 4
print(f'DNGWIN same timestamp BlackLevel={black}')

raw = (sample / 'arc-dump-front-metadata.kurre').read_bytes()
d = Icaros()
d.bind_math_runtime()
d.u.reg_write(UC_ARM_REG_R3, bayer)
d.u.emu_start(0x10183322 | 1, 0x10183340, count=20)
assert (d.u.reg_read(UC_ARM_REG_R8), d.u.reg_read(UC_ARM_REG_R11)) == (0, 0)
print('Original Icaros BayerOrder=1 uses GRBG offsets 0/0 (0x10183322)')


def mem(data):
    ptr = d.alloc(len(data))
    d.u.mem_write(ptr, data)
    return ptr

def key(name):
    return mem(name.encode() + b'\0')

pool = d.call(0x100BB7E0)
assert d.call(0x100BC748, pool, mem(raw), len(raw), 0, 0) == 0

def stash(name):
    out = d.alloc(4)
    if d.call(0x100BBC1C, pool, key(name), out):
        return None
    return d.r32(out)

def scalar(obj, name, getter, fmt):
    out = d.alloc(4)
    assert d.call(getter, obj, key(name), out), name
    return struct.unpack(fmt, bytes(d.u.mem_read(out, struct.calcsize(fmt))))[0]

def encoded(obj):
    length = d.call(0x100C11F8, obj)
    out = d.alloc(length)
    assert d.call(0x100C1338, obj, out, length, 0, 0) == 0
    return bytes(d.u.mem_read(out, length))

def array_value(obj, name, form, count):
    payload = encoded(obj)
    pos = payload.index(name.encode() + b'\0')
    size, = struct.unpack_from('<I', payload, pos - 4)
    assert size == 52 + struct.calcsize(form) * count
    return struct.unpack_from(f'<{count}{form}', payload, pos + len(name) + 1 + 52)

awb = stash('AWB')
weights = [scalar(awb, f'Gain{ch}', 0x100C04B0, '<I') / 256 for ch in 'RGB']
assert all(scalar(awb, f'Offset{ch}', 0x100C0430, '<i') == 0 for ch in 'RGB')
ccm = stash('CCM')
matrix = [[scalar(ccm, f'SRGBMatrix.{inp}in{out}', 0x100C0430, '<i') / 16384
           for inp in 'RGB'] for out in 'RGB']
gamma = array_value(stash('Gamma'), 'sRGBGammaLut', 'H', 4096)
assert gamma[0] == 0 and gamma[-1] == 4095 and list(gamma) == sorted(gamma)
lsc = stash('LSC')
grid = [array_value(lsc, 'Gain' + ch, 'f', 33*25) for ch in ('Gr', 'R', 'B', 'Gb')]
print(f'Icaros AWB={weights} CCT={scalar(awb, "ColourTemperature", 0x100C0430, "<i")}')
print(f'Icaros CCM rows={matrix} Gamma endpoints={gamma[0]}/{gamma[-1]}')
print(f'Icaros LSC min/max={[(round(min(ch), 3), round(max(ch), 3)) for ch in grid]}')
linear = stash('Linearization')
assert b'\x06\x01\0\0\0Ped.BitDepth\0\x0c' in encoded(linear)

pedestal = [scalar(linear, 'Ped.' + ch, 0x100C04B0, '<I') / 4
            for ch in ('Gr','R','B','Gb')]
print(f'Icaros pedestal if RawDecode scales 10 → 12 bits={pedestal}')
cube = array_value(stash('ColorCube'), 'CubeLUT', 'H', 33**3*3)

def cube_rgb(wb):
    # The translated GPU shader 5e1107be3cc37492 uses gamma before the
    # tetrahedrally sampled cube. The cube is packed in G/R/B axis order.
    at = [gamma[min(4095, max(0, round(ch*4)))] * 32 / 4095 for ch in wb]
    coord = [min(31, int(x)) for x in at]
    fractions = [x - y for x,y in zip(at,coord)]
    def corner():
        r,g,b = coord
        offset = ((r*33 + g)*33 + b)*3
        return [v * 255 / 4095 for v in cube[offset:offset+3]]
    rgb = corner()
    previous = rgb[:]
    for axis in sorted(range(3), key=fractions.__getitem__, reverse=True):
        coord[axis] += 1
        current = corner()
        rgb = [out + fractions[axis] * (v-p) for out,v,p in zip(rgb,current,previous)]
        previous = current
    return rgb



sensor = array('H')
sensor.frombytes(packet[56:])
if sys.byteorder != 'little':
    sensor.byteswap()
jpg = Image.open(sample / 'IMG_20261217_185646.jpg').convert('RGB')

# Coordinates in the final, unrotated JPEG (full frame, same geometry as RAW).
patches = {'blank-wall-left': (.58,.17,.63,.23), 'blank-wall-right': (.85,.14,.91,.20),
           'paper-bottom': (.60,.82,.65,.85), 'paper-right': (.83,.72,.87,.76),
           'dark': (.33,.956,.38,.976)}

def triple(grbg):
    gr, r, b, gb = grbg
    return (r, (gr + gb) / 2, b)

def transform(signal):
    wb = [p*g for p,g in zip(triple(signal), weights)]
    cc = [sum(a*b for a,b in zip(row, wb)) for row in matrix]
    g = [gamma[min(4095, max(0, round(ch*4)))] * 255 / 4095 for ch in cc]
    return [wb, cc, g]

def fmt(values):
    return '/'.join(f'{v:.1f}' for v in values)

for name, box in patches.items():
    x1, y1, x2, y2 = (int(value * length) // 2 * 2
                       for value, length in zip(box, (w,h,w,h)))
    lanes = [[sensor[row*w+col] for row in range(y1+dy,y2,4) for col in range(x1+dx,x2,4)]
             for dy, dx in ((0,0), (0,1), (1,0), (1,1))]
    phases = list(map(median, lanes))
    below = [100 * sum(v <= b for v in lane)/len(lane) for lane,b in zip(lanes,black)]
    net = [max(0,p-b) for p,b in zip(phases,black)]
    gx = round(32 * (x1+x2) / (2*w))
    gy = round(24 * (y1+y2) / (2*h))
    lens = [plane[gy*33 + gx] for plane in grid]
    with_lsc = [p*l for p,l in zip(net,lens)]
    wb,cc,g = transform(net)
    wb_l, cc_l, g_l = transform(with_lsc)
    old = [max(0,p-b)*l for p,b,l in zip(phases,pedestal,lens)]
    old_wb, _, _ = transform(old)
    crop = jpg.crop((x1, y1, x2, y2))
    jpg_rgb = list(map(median, zip(*crop.get_flattened_data())))
    print(f'{name} ROI={x1,y1,x2,y2}: RAW GRBG={fmt(phases)} <=black%={fmt(below)} '
          f'net RGB={fmt(triple(net))} WB={fmt(wb)} CCM={fmt(cc)} Gamma={fmt(g)} '
          f'LSC GRBG={fmt(lens)} WB+LSC={fmt(wb_l)} CCM+LSC={fmt(cc_l)} '
          f'Gamma+LSC={fmt(g_l)} cube={fmt(cube_rgb(wb_l))} cubeOldPed={fmt(cube_rgb(old_wb))} JPEG={fmt(jpg_rgb)}')

print('FA metadata and patch measurements PASS')
