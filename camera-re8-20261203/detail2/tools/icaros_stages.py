"""Original rear Icaros tuning and pixel-level CPU Sharpen."""
import struct

from replay_registers import GAINS, Icaros, LIB, unpack
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3
import numpy as np


class Detail:
    def __init__(self):
        self.d = d = Icaros()
        d.bind_math_runtime()
        dcc = (LIB.parent / "etc/camera/windows-rear.dcc").read_bytes()
        src, self.obj, self.dest = d.alloc(len(dcc)), d.alloc(0x70), d.alloc(0x400)
        d.u.mem_write(src, dcc)
        d.call(0x100ce0b4, self.obj)
        assert d.call(0x100ce52c, self.obj, src, len(dcc), 0) == 0
        self.constants = {}
        self.stage = d.alloc(0x200)
        d.u.hook_add(UC_HOOK_CODE, self.constant_write, begin=0x10181a5c, end=0x10181a5c)

    def constant_write(self, u, *_):
        name = self.d.string(u.reg_read(UC_ARM_REG_R1)).decode()
        size = u.reg_read(UC_ARM_REG_R3)
        assert size == 4 and name not in self.constants
        value = bytes(u.mem_read(u.reg_read(UC_ARM_REG_R2), size))
        self.constants[name] = unpack(value, "f", 0)[0]
        u.reg_write(UC_ARM_REG_R0, 0)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def parameters(self, gain, exposure=15000, temperature=38):
        assert gain in GAINS
        d, obj, dest = self.d, self.obj, self.dest
        ag = min(8, gain) * 256
        dg = gain * 256 // min(8, gain)
        # Reproduce the selected S1 still parameter vector with folded DG for
        # Sharpen. The BM3D method has an independent ISP DG input.
        assert d.call(0x100cebc4, obj, ag, dg, exposure, dest) == 0
        sharpen = tuple(d.u.mem_read(dest, 7))
        assert d.call(0x100cee5c, obj, ag, 256, dest) == 0
        white = d.u.mem_read(dest, 1)[0]
        d.call(0x10181db8, dest)
        assert d.call(0x100cf448, obj, exposure, ag, 256, dg, 0, temperature, 0, dest) == 0
        bm3d = bytes(d.u.mem_read(dest, 0x234))
        return sharpen, white, bm3d

    def gpu_config(self, power, radius, clarity, threshold, limit):
        d = self.d
        self.constants = {}
        assert d.call(0x1015f3cc, self.stage, power, radius, clarity, threshold, limit) == 0
        assert set(self.constants) == {"KPower3x3", "KPower5x5", "KPower5o3", "KMaxDiff", "KThreshold"}
        return self.constants.copy()

    def gpu_white_noise_config(self):
        self.constants = {}
        assert self.d.call(0x10149618, self.stage) == 0
        assert set(self.constants) == {"KWeiMul", "KCenterWei", "KThreshold", "KThreshold2"}
        return self.constants.copy()

    def cpu_sharpen(self, luma, params, bits=12):
        """One synthetic Lab-L image, reflected vertical halo and original horizontal halo."""
        d, stage = self.d, self.stage
        power, radius, clarity, threshold, limit = params
        height, width = luma.shape
        assert width >= 16 and width % 16 == 0
        u16 = np.rint(np.clip(luma, 0, 255) * ((1 << bits) - 1) / 255).astype("<u2")
        padded = np.pad(u16, ((2, 2), (0, 0)), mode="reflect")
        # The wrapper filters width U16 samples, then copies width auxiliary bytes.
        line_size = 4 * width + 32
        buffers = d.alloc(line_size * 6)
        pointers, dst_list, count, pending = (d.alloc(n) for n in (20, 4, 4, 4))
        scratch = d.alloc(4 * (width + 16))
        d.w32(stage + 0x128, scratch)
        d.w32(stage + 0x18, width)
        d.call(0x1010c8b0, stage, stage + 0x12c, power, radius, clarity, threshold, limit, bits)
        fixed = bytes(d.u.mem_read(stage + 0x12c, 32))
        dst = buffers + 5 * line_size
        d.w32(dst_list, dst)
        inputs = [buffers + j * line_size for j in range(5)]
        d.u.mem_write(pointers, struct.pack("<5I", *inputs))
        output = np.empty_like(u16)
        auxiliary = bytes((x * 37 + 19) % 256 for x in range(width))
        for i in range(height):
            for address, row in zip(inputs, padded[i:i+5], strict=True):
                d.u.mem_write(address, row.tobytes() + auxiliary)
            assert d.call(0x1010c808, stage, pointers, dst_list, 0, count, pending) == 0
            assert d.r32(count) == 1 and d.u.mem_read(pending, 1) == b"\0"
            output[i] = np.frombuffer(d.u.mem_read(dst, 2 * width), dtype="<u2")
            assert bytes(d.u.mem_read(dst + 2 * width, width)) == auxiliary
        return output.astype(np.float32) * (255 / ((1 << bits) - 1)), fixed


def sharpen_fields(raw):
    power, radius, _, clarity, threshold, _, limit = raw
    return power, radius, clarity, threshold, limit
