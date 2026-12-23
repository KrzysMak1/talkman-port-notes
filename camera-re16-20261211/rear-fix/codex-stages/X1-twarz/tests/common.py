"""Scenes, requests, probes and the Windows reference glue for the face-metering tests."""
import contextlib, io, struct, sys
import elfrun
from elfrun import Daemon, W
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import *

sys.path[:0] = [str(W / 'camera-re16-20261211/p0-aec/tests')]
from glue_oracle import Eng, REQ, set_exposure, ae_fields, FLAGS      # original Windows code, host side
import original_aec_oracle as O

NEW = '$WORK/camera-re16-20261211/rear-fix/codex-stages/X1-twarz/build/new/talkman-stock-awbd'
OLD = '$WORK/camera-re16-20261211/rear-fix/codex-stages/X1-twarz/build/before/vendor/bin/talkman-stock-awbd'
FACEMAP = 'persist.vendor.camera.talkman.re16.facemap'
H, V = 64, 48


def record(front, index=0):
    data = (REQ / f'requests-{front}.bin').read_bytes()
    index %= len(data) // 128760
    return data[index * 128760:(index + 1) * 128760]


def grid_size(q):
    h, v, ox, oy, pixels, rh, rw = struct.unpack_from('<7I', q, 208)
    return h * rw, v * rh


def edges_for(q, rect):
    """rect = (left, top, right, bottom) normalised -> BG pixel edges as the bridge sends them."""
    w, h = grid_size(q)
    l, t, r, b = rect
    return (int(l * w), int(t * h), int(r * w), int(b * h))


def f32(x):
    return struct.unpack('<f', struct.pack('<f', x))[0]


def troi(q, edges, kind=1):
    """Exactly talkman_windows_face_from_edges (front_face.h), vtable 0 and weight 0."""
    w, h = grid_size(q)
    left, top = f32(edges[0] / w), f32(edges[1] / h)
    return struct.pack('<I4fIf', 0, left, top, f32(f32(edges[2] / w) - left), f32(f32(edges[3] / h) - top), kind, 0.0)


def scene(q, bg_level, face_level, rect, tint=(1.0, 1.0, 1.0, 1.0)):
    """BG sums and BHIST of a uniform background with one rectangle of another level."""
    q = bytearray(q)
    bg = 208
    x0, y0, x1, y1 = rect[0] * H, rect[1] * V, rect[2] * H, rect[3] * V
    inside = [x0 <= (i % H) + .5 < x1 and y0 <= (i // H) + .5 < y1 for i in range(H * V)]
    frac = sum(inside) / (H * V)
    for ch in range(4):
        for i in range(H * V):
            level = face_level * tint[ch] if inside[i] else bg_level
            count = struct.unpack_from('<I', q, bg + 36 + (ch + 4) * 15552 + 4 * i)[0]
            struct.pack_into('<I', q, bg + 36 + ch * 15552 + 4 * i, int(min(255., level) * count + .5))
    hist = 160 + 124500
    for ch in range(4):
        total = sum(struct.unpack_from('<256I', q, hist + ch * 1024)) or 4672512
        out = [0] * 256
        a = int(total * frac)
        out[min(255, int(min(255., face_level * tint[ch]) / 4 + .5))] += a
        out[min(255, int(min(255., bg_level) / 4 + .5))] += total - a
        struct.pack_into('<256I', q, hist + ch * 1024, *out)
    return bytes(q)


def aec_request(q, edges=None, locked=0):
    q = bytearray(q)
    struct.pack_into('<I', q, 100, locked)
    struct.pack_into('<I', q, 4, 2 if edges else 1)
    q[104:112] = struct.pack('<4H', *edges) if edges else bytes(8)
    return bytes(q)


def awb_request(q, edges=None, magic=None):
    """Protocol 1 request built from the statistics block of an AEC record."""
    s = bytearray(q[160:160 + 128596])
    if edges:
        struct.pack_into('<I', s, 4, 4)
        struct.pack_into('<I', s, 36, 0)
        s[40:48] = struct.pack('<4H', *edges)
    return bytes(s)


# ---------------------------------------------------------------- probes on the original image
def probe_state(read, stats, settings):
    """Face weight maps, per-face statistics and AWB ROI count, address independent."""
    u32 = lambda a: struct.unpack('<I', read(a, 4))[0]
    out = {}
    for name, ptr, flag in (('map', 0x148, 0x14c), ('wide', 0x150, 0x154), ('third', 0x158, 0x15c)):
        on = read(stats + flag, 1)[0]
        out[name] = (on, bytes(read(u32(stats + ptr), 0x222c)) if on else b'')
    n = u32(stats + 0xbe0)
    out['count'] = n
    pool = u32(stats + 0xbe4)
    out['faces'] = bytes(read(pool, n * 0x34)) if n and pool else b''
    if settings:
        out['awb_rois'] = u32(settings + 0xb8)
        out['aec_rois'] = u32(settings + 0xa4)
    return out


class Port:
    """One daemon run; frames are fed lazily so the exposure loop can be closed."""

    def __init__(self, binary, front, props=None):
        self.d = Daemon(binary, front, props)
        self.d.on_image = [self._hooks]
        self.probe = None
        self.settings = 0
        self.stats = 0
        self.calls = []

    def _hooks(self, d):
        u = d.u

        def at(address, fn):
            u.hook_add(UC_HOOK_CODE, lambda uc, a, s, x: fn(), begin=address, end=address + 1)
        reg = u.reg_read

        def ctor():
            self.settings = reg(UC_ARM_REG_R0)
        at(0x48c71c, ctor)

        def builder(name):
            def fn():
                self.calls.append(name)
                self.stats = reg(UC_ARM_REG_R0)
                self.probe = probe_state(d.read, self.stats, self.settings)
                # The ROI list pointer may live on the daemon's stack only while the call runs.
                self.probe['roi_ptr'] = d.r32(self.settings + 0xb4)
            return fn
        at(0x494104, builder('aec_in'))

        def awb_in():
            self.calls.append('awb_in')
            self.awb_probe = probe_state(d.read, reg(UC_ARM_REG_R0), self.settings)
        at(0x4942ac, awb_in)
        for name, address in (('maps', 0x494d84), ('aec_roi', 0x48deb4), ('awb_roi', 0x48d970), ('pack', 0x499478)):
            at(address, lambda name=name: self.calls.append(name))

    def run(self, driver):
        """driver(send) is a generator; see Daemon.run."""
        self.d.run(driver)


def play(binary, front, frames, props=None, after=None):
    """frames(i, previous_reply) -> request bytes or None. Returns (port, replies)."""
    port = Port(binary, front, props)
    replies = []

    def script():
        yield ('connect', 0)
        previous, i = None, 0
        while True:
            request = frames(i, previous)
            if request is None:
                break
            port.calls = []
            previous = yield ('send', 0, request)
            assert previous is not None, 'daemon closed the client at frame %d: %s' % (i, port.d.logs[-4:])
            replies.append(previous)
            if after:
                after(port, i, previous)
            i += 1
        yield ('close', 0)
    port.run(script())
    return port, replies


# ---------------------------------------------------------------- Windows reference
class Windows:
    """Original code with the CNips3A::Run3A order: face ROI (0x452fcc) then, inside Run3A,
    0x494d84 before the AWB and AEC input builders. `clear` adds the port's 0x499478(-1) on loss."""

    def __init__(self, front, first, clear=True):
        with contextlib.redirect_stdout(io.StringIO()):
            self.e = Eng(front, struct.unpack_from('<12I', first, 48))
        d = self.d = self.e.d
        self.clear = clear
        self.had = False
        self.probe = None
        real = self.real = d.call
        e = self.e

        def hooked(address, *a, **kw):
            if address == 0x4942ac:
                real(0x494d84, e.stats, d.r32(e.settings + 0xb4), d.r32(e.settings + 0xb8), e.settings + 0x334, budget=30000000)
                self.awb_probe = probe_state(lambda p, n: bytes(d.u.mem_read(p, n)), e.stats, e.settings)
            if address == 0x494104:
                self.probe = probe_state(lambda p, n: bytes(d.u.mem_read(p, n)), e.stats, e.settings)
            return real(address, *a, **kw)
        d.call = hooked
        self.roi = d.alloc(0x1c)

    def set_face(self, q, edges):
        d, e = self.d, self.e
        if edges:
            d.u.mem_write(self.roi, troi(q, edges))
        if edges or self.had:
            n = 1 if edges else 0
            self.real(0x48deb4, e.settings, n, self.roi, 1)
            self.real(0x48d970, e.settings, n, self.roi, 1)
            if not n and self.clear:
                self.real(0x499478, e.awb, 0xffffffff, 0)
        self.had = bool(edges)

    def frame(self, request, edges):
        self.set_face(request, edges)
        with contextlib.redirect_stdout(io.StringIO()):
            r = self.e.run3a_glue(request, FLAGS)
        return r['ae'] + bytes.fromhex(r['wb']['raw']) + struct.pack('<I', r['wb']['grid_fnv'])


def outputs(reply):
    return reply[32:264]


class WindowsAWB:
    """Standalone AWB (protocol 1): same order, the single face as the ROI list."""

    def __init__(self, front, clear=True):
        with contextlib.redirect_stdout(io.StringIO()):
            self.a = O.AWB(front)
        d = self.d = self.a.d
        self.clear = clear
        self.had = False
        self.roi = d.alloc(0x1c)
        real = self.real = d.call
        a = self.a

        def hooked(address, *x, **kw):
            if address == 0x4942ac:
                real(0x494d84, a.stats, d.r32(a.settings + 0xb4), d.r32(a.settings + 0xb8), a.settings + 0x334, budget=30000000)
                self.awb_probe = probe_state(lambda p, n: bytes(d.u.mem_read(p, n)), a.stats, a.settings)
            return real(address, *x, **kw)
        d.call = hooked

    def frame(self, s, edges):
        d, a = self.d, self.a
        if edges or self.had:
            if edges:
                d.u.mem_write(self.roi, troi(bytes(160) + s, edges))
            d.w32(a.settings + 0xb4, self.roi if edges else 0)
            d.w32(a.settings + 0xb8, 1 if edges else 0)
            if not edges and self.clear:
                self.real(0x499478, a.awb, 0xffffffff, 0)
        self.had = bool(edges)
        h = struct.unpack_from('<12I', s)
        with contextlib.redirect_stdout(io.StringIO()):
            wb = a.frame(s[48:124500] + bytes(248872 - 124452), s[124500:], control=h[7], cap=h[8],
                         exposure_us=h[4], analog=h[5], digital=h[6])
        return bytes.fromhex(wb['raw']) + struct.pack('<I', wb['grid_fnv'])
