"""Offline Windows WinCore and Clark CPP parameter replays."""
import hashlib
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
PREVIOUS = WORK / "camera-re4-20261130/detail"
sys.path.insert(0, str(PREVIOUS / "tools"))
from replay_clark import AEC, Arm, CPP, HW, LIB, PROFILE, SET
from replay_windows import Icaros, kernel_dcc
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_S0, UC_ARM_REG_D0

GAINS = (1, 2, 4, 8, 16, 32, 64)
KNOTS = (1, 2, 4, 8, 32, 64)
WIN_SENSOR = WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
WIN_CPP = WIN_SENSOR.read_bytes()[0x47aa8:0x502f4]


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def unpack(raw, fmt, offset):
    return struct.unpack_from("<" + fmt, raw, offset)


class Clark(Arm):
    FRAME = 0x290000
    COMMAND = 0x2a0000
    CONTEXT = 0x2b0000
    SIZE = 0x2c0000

    def __init__(self):
        super().__init__(CPP)

    def stub(self, u, address, *args):
        if self.imports[address] != "malloc":
            return super().stub(u, address, *args)
        size = u.reg_read(UC_ARM_REG_R0)
        assert 0 < size < 0x10000
        u.reg_write(UC_ARM_REG_R0, self.COMMAND)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def command(self, data, gain, sharpness=1., scale=1.):
        self.u.mem_write(PROFILE, data)
        self.u.mem_write(HW, bytes(0x4000))
        self.put(SET, "III", 0, 0, PROFILE)
        self.put(AEC, "ff", 100., gain)
        self.put(HW + 0x20, "d", sharpness)
        self.put(HW + 0x2c, "I", 1)
        self.put(HW + 0x31f0, "ff", scale, 1.)
        assert self.call(0x157f0, HW, SET, AEC) == 0
        assert self.call(0x17f34, SET, HW, AEC) == 0
        hw = bytes(self.u.mem_read(HW, 0x4000))
        self.put(HW + 0x1080, "2I", 256, 256)
        self.put(HW + 0x10c0, "2I", 256, 256)
        # 0x50010000 is CPP hardware revision used by the 1.8 host branch.
        self.put(self.CONTEXT + 0x44, "I", 0x50010000)
        self.put(self.CONTEXT + 0x48, "I", 0x10080000)
        self.u.mem_write(self.FRAME, bytes(0x1a00))
        self.call(0x18670, self.CONTEXT, HW, self.FRAME)
        before_bf = bytes(self.u.mem_read(self.FRAME, 0x1a00))
        self.call(0x12030, self.FRAME)
        frame = bytes(self.u.mem_read(self.FRAME, 0x1a00))
        # Supply the stripe descriptor read unconditionally by the packetizer.
        # Zero stripes isolate the frame-level registers without an ioctl.
        self.put(self.FRAME + 0xde4, "I", SET)
        self.put(self.FRAME + 0x16b0, "I", 0)
        ptr = self.call(0x1b590, self.FRAME, self.SIZE)
        assert ptr == self.COMMAND and self.get(self.SIZE, "I") == (0x1ee,)
        packet = bytes(self.u.mem_read(ptr, 0x1ee * 4))
        assert unpack(packet, "3I", 0) == (0x3e646d63, 0x1eb, 6)
        return hw, before_bf, frame, packet


class WinCore:
    def __init__(self, decoder):
        self.d = d = decoder
        self.profile = d.alloc(len(WIN_CPP))
        d.u.mem_write(self.profile, WIN_CPP)
        self.config = d.alloc(0x2600)
        self.provider, table, stub = d.alloc(4), d.alloc(0x650), d.alloc(4)
        d.w32(self.config + 0x25b8, self.provider)
        d.w32(self.provider, table)
        d.w32(table + 8, stub | 1)
        d.u.mem_write(stub, b"\x70\x47")
        self.raw, self.packed, self.gain = d.alloc(0x9a0), d.alloc(0x650), d.alloc(8)
        self.row_ptr = self.config + 0x25c0
        for address in (0x43c27c, stub):
            d.u.hook_add(UC_HOOK_CODE, self.provider_interface, begin=address, end=address)

        self.nr_config = d.alloc(0x4c0)
        self.nr_profile = d.alloc(0xcc)
        self.nr_packed = d.alloc(0x64)
        self.sensor_gain = 1.
        self.exposure_index = 256
        self.scale = 1.
        d.w32(self.nr_config + 0x260, self.provider)
        pipeline = d.alloc(0x20 + 4)
        geometry = d.alloc(0xc110)
        scale_table = d.alloc(0x2c)
        d.w32(self.nr_config + 0x25c, pipeline)
        d.w32(pipeline + 0x20, geometry)
        d.w32(geometry + 0x4738 + 0x90, self.provider)
        d.w32(geometry + 0x4738 + 0x94, 1)
        d.w32(geometry + 0x4738 + 0x98, 1)
        for offset in (0xbecc, 0xbd24, 0xc074):
            d.w32(geometry + offset, scale_table)
        self.callbacks = {}
        for vtable, offset, name in (
            (table, 0x9c, "exposure"),
            (table, 0x3c, "gain"),
            (table, 0x554, "output"),
            (table, 0x564, "crop"),
            (table, 0x5e4, "scale"),
            *((scale_table, offset, "unity") for offset in (0x10, 0x14, 0x24, 0x28)),
        ):
            address = d.alloc(4)
            self.callbacks[address] = name
            d.u.mem_write(address, b"\x70\x47")
            d.w32(vtable + offset, address | 1)
            d.u.hook_add(UC_HOOK_CODE, self.nr_service, begin=address, end=address)

    def nr_service(self, u, address, *_):
        d = self.d
        name = self.callbacks[address]
        arg = u.reg_read(UC_ARM_REG_R1)
        if name == "gain":
            u.mem_write(arg, struct.pack("<II", 8, round(self.sensor_gain * 256)))
        elif name == "exposure":
            d.w32(arg, self.exposure_index)
        elif name == "scale":
            u.mem_write(arg, struct.pack("<f", self.scale))
        elif name == "unity":
            u.reg_write(UC_ARM_REG_D0, unpack(struct.pack("<d", 1.), "Q", 0)[0])
        else:
            assert name in {"crop", "output"}
        u.reg_write(UC_ARM_REG_R0, 0)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def wnr(self, gain, output=1, scale=1., exposure_index=256):
        d = self.d
        assert output in (1, 2, 3)
        self.sensor_gain = gain
        self.scale = scale
        self.exposure_index = exposure_index
        d.u.mem_write(self.nr_profile, bytes(0xcc))
        d.u.mem_write(self.nr_packed, bytes(0x64))
        assert d.call(0x506dd4, self.nr_config, output, self.profile,
                      self.profile + 0x6fac, self.nr_profile) == 0
        assert d.r32(self.nr_profile) == 1
        assert d.call(0x5062c4, self.nr_config, self.nr_profile, self.nr_packed) == 0
        assert d.u.mem_read(self.nr_packed, 1) == b"\x01"
        return (bytes(d.u.mem_read(self.nr_profile, 0xcc)),
                bytes(d.u.mem_read(self.nr_packed, 0x64)))

    def provider_interface(self, u, address, *_):
        a, b = u.reg_read(UC_ARM_REG_R0), u.reg_read(UC_ARM_REG_R1)
        if address == 0x43c27c:
            assert b == self.provider
            self.d.w32(a, self.provider)
        else:
            assert a == self.provider
            self.d.w32(b, self.profile)
        u.reg_write(UC_ARM_REG_R0, 0)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def asf(self, gain, strength=1., scale=1.):
        d = self.d
        d.u.mem_write(self.raw, bytes(0x9a0))
        d.u.mem_write(self.packed, bytes(0x650))
        d.u.mem_write(self.gain, struct.pack("<II", 8, round(gain * 256)))
        d.u.mem_write(self.config + 0x25c4, struct.pack("<f", scale))
        assert d.call(0x508b0c, self.config, self.gain, self.profile, self.raw) == 0
        d.u.reg_write(UC_ARM_REG_S0, unpack(struct.pack("<f", scale), "I", 0)[0])
        d.call(0x5085f0, self.config)
        scaler_factor, = unpack(struct.pack("<I", d.u.reg_read(UC_ARM_REG_S0)), "f", 0)
        d.u.reg_write(UC_ARM_REG_S0, unpack(struct.pack("<f", strength*scaler_factor), "I", 0)[0])
        d.call(0x5091bc, self.config, self.raw, self.packed)
        return (d.r32(self.row_ptr), bytes(d.u.mem_read(self.raw, 0x9a0)),
                bytes(d.u.mem_read(self.packed, 0x650)))


