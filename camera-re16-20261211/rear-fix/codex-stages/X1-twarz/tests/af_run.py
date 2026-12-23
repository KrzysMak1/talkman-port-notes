"""Drive the real talkman-stock-afd binary (the very file on the phone) in Unicorn with synthetic
BF statistics. 'Windows' mode runs the DEPLOYED daemon and injects the original Windows setter
0x48cbd0(settings, enable, TRoi, is_face=1) just before 0x48d610, i.e. the order of 0x452fcc."""
import math, struct
import elfrun
from elfrun import Daemon, STOP
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import *

BEFORE = elfrun.W / 'camera-re16-20261211/rear-fix/codex-stages/X1-twarz/build/before/vendor/bin/talkman-stock-afd'
SENSOR = (4992, 3744)
REQ, REPLY = 20592, 112
TRAMP = 0x60001000


class AF(Daemon):
    def __init__(self, binary=BEFORE, props=None, face=None):
        super().__init__(binary, 0, props)
        self.face = face              # callable() -> None | (rect, type) for the injected Windows setter
        self.calls = []
        if face:
            self.on_image = [AF._hook_image]
        self.u.hook_add(UC_HOOK_CODE, self._tramp, begin=TRAMP, end=TRAMP + 3)
        self.saved = None

    def _hook_image(self):
        self.u.hook_add(UC_HOOK_CODE, self._before_input, begin=0x48d610, end=0x48d611)

    def _before_input(self, u, address, size, data):
        if self.saved is not None:        # second arrival, after the setter returned
            self.saved = None
            return
        regs = [u.reg_read(UC_ARM_REG_R0 + i) for i in range(4)]
        self.saved = regs + [u.reg_read(UC_ARM_REG_LR)]
        wanted = self.face()
        troi = self.malloc(0x1c)
        is_face = 1
        if wanted and wanted[0] == 'touch':          # user ROI: TRoi type 0, is_face=0 (sets the lock)
            is_face, wanted = 0, wanted[1]
        if wanted:
            u.mem_write(troi, struct.pack('<IffffIf', 0, *wanted, is_face, 0.0))
        self.calls.append(wanted)
        u.reg_write(UC_ARM_REG_R1, 1 if wanted else 0)
        u.reg_write(UC_ARM_REG_R2, troi)
        u.reg_write(UC_ARM_REG_R3, is_face)
        u.reg_write(UC_ARM_REG_LR, TRAMP | 1)
        u.reg_write(UC_ARM_REG_PC, 0x48cbd0 | 1)

    def _tramp(self, u, address, size, data):
        for i in range(4):
            u.reg_write(UC_ARM_REG_R0 + i, self.saved[i])
        u.reg_write(UC_ARM_REG_LR, self.saved[4])
        u.reg_write(UC_ARM_REG_PC, 0x48d610 | 1)

    def f_libc_init(self):
        main = self.arg(2)
        argv = [b'talkman-stock-afd', b'/data/vendor/camera/windows-af.sock']
        table = self.malloc(64)
        for i, s in enumerate(argv):
            p = self.malloc(len(s) + 1)
            self.u.mem_write(p, s)
            self.w32(table + 4 * i, p)
        self.u.reg_write(UC_ARM_REG_LR, STOP)
        self.u.reg_write(UC_ARM_REG_R0, len(argv))
        self.u.reg_write(UC_ARM_REG_R1, table)
        self.u.reg_write(UC_ARM_REG_PC, main | 1)

    def f_accept4(self):
        if self.accepted:
            self.finished = True
            raise elfrun.Stop()
        self.accepted = True
        return 1000

    def f_recvfrom(self):
        try:
            data = self.script.send(self.reply)
        except StopIteration:
            return 0
        self.reply = None
        self.u.mem_write(self.arg(1), data[:self.arg(2)])
        return len(data)

    def f_sendto(self):
        self.reply = self.read(self.arg(1), self.arg(2))
        return len(self.reply)

    f_sendto_chk = f_sendto

    def play(self, script):
        self.accepted = False
        self.run(script)


def request(command, frame, *, mode=1, physical=700, pixels=0, roi=None, roi_type=0, bf=None,
            viewport=(0.0, 0.0, 1.0, 1.0), zoom=1.0, busy=0, controls=1):
    q = bytearray(REQ)
    struct.pack_into('<8I', q, 0, 0x31464157, 4, command, frame, frame, physical, busy, pixels)
    struct.pack_into('<7I', q, 32, mode, 0, 1 if roi else 0, controls, roi_type, 0, 0)
    if roi:
        struct.pack_into('<4f', q, 64, *roi)
    struct.pack_into('<4f', q, 80, *viewport)
    struct.pack_into('<f', q, 120, zoom)
    if bf:
        q[344:344 + len(bf)] = bf
    return bytes(q)


class Reply:
    def __init__(self, raw):
        assert len(raw) == REPLY, len(raw)
        self.raw = raw
        _, self.sequence, self.status, self.frame = struct.unpack_from('<4I', raw, 0)
        self.result = struct.unpack_from('<8I', raw, 16)
        self.window = struct.unpack_from('<4f', raw, 48)      # centre x, y, width, height
        self.h, self.v = struct.unpack_from('<2I', raw, 64)
        self.accepted = struct.unpack_from('<I', raw, 96)[0]


def box(window):
    """sensor-normalised left, top, right, bottom of a reply window"""
    cx, cy, w, h = window
    return cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2


def bf_stats(config, window, h, v, dac, scene, level=300):
    """BF grid over `window`; each cell sharpness follows the object under its centre.
    scene(x, y) -> in-focus DAC of the object at that sensor position."""
    l, t, r, b = box(window)
    cells = h * v
    pixels = max(64, int((r - l) * SENSOR[0]) * int((b - t) * SENSOR[1]))
    count = pixels // 4 // cells
    sums, sharps, counts = [], [], []
    for j in range(v):
        for i in range(h):
            x, y = l + (i + .5) * (r - l) / h, t + (j + .5) * (b - t) / v
            fv = 0.002 + 0.05 * math.exp(-((dac - scene(x, y)) / 90.0) ** 2)
            sums.append(count * level)
            sharps.append(int(fv * count * level * level))
            counts.append(count)
    pad = lambda a: a + [0] * (252 - len(a))
    raw = struct.pack('<IIIB3x', config, h, v, 0)
    raw += struct.pack('<252I', *pad(sums)) * 4
    raw += struct.pack('<252Q', *pad(sharps)) * 4
    raw += struct.pack('<252I', *pad(counts)) * 4
    return raw, count * cells * 4
