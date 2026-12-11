"""ARM32 replay of both exposure callbacks with the Clark ELF as oracle."""
import json
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "camera-re4-20261130/detail/tools"))
from replay_clark import Arm, BASE, HW, LIB, PROFILE, STACK, STOP
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_PC, UC_ARM_REG_LR, UC_ARM_REG_R0, UC_ARM_REG_R1
from unicorn.arm_const import UC_ARM_REG_R2, UC_ARM_REG_R3, UC_ARM_REG_SP

CLARK = LIB / "libmmcamera_mot_imx230.so"
WRAPPER = OUT / "build/libmmcamera_mot_imx230_longexp.so"
DONOR = 0x400000
VECTORS = (1., 1.01, 2., 4., 7.99, 8., 8.001, 12.5, 16., 32., 64., 126.78125)


class Wrapper(Arm):
    def __init__(self, path, properties):
        super().__init__(path, properties)
        self.donor = Arm(CLARK)
        self.u.mem_map(DONOR, 0x100000)
        layout = bytearray(self.donor.u.mem_read(BASE, 0x100000))
        for section in self.donor.elf.iter_sections():
            if section["sh_type"] != "SHT_REL":
                continue
            for rel in section.iter_relocations():
                if rel["r_info_type"] == 23:
                    off = rel["r_offset"]
                    value, = struct.unpack_from("<I", layout, off)
                    struct.pack_into("<I", layout, off, value + DONOR - BASE)
                elif rel["r_info_type"] == 22:
                    off = rel["r_offset"]
                    value, = struct.unpack_from("<I", layout, off)
                    struct.pack_into("<I", layout, off, value + 0x80000)
        self.u.mem_write(DONOR, bytes(layout))
        for stub in self.donor.imports:
            moved = stub + 0x80000
            self.imports[moved] = self.donor.imports[stub]
            self.u.mem_write(moved, b"\x70\x47")
            self.u.hook_add(UC_HOOK_CODE, self.stub, begin=moved, end=moved)

    def stub(self, u, address, *_):
        a, b, c = [u.reg_read(r) for r in (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2)]
        name = self.imports[address]
        val = 0
        if name == "dlopen":
            assert self.string(a) == "/vendor/lib/libmmcamera_mot_imx230_clark.so"
            val = DONOR
        elif name == "dlsym":
            assert a == DONOR and self.string(b) == "sensor_open_lib"
            val = DONOR + self.donor.symbol("sensor_open_lib")
        elif name == "dladdr":
            assert DONOR <= a < DONOR + 0x100000
            self.put(b, "IIII", 0, DONOR, 0, 0)
            val = 1
        elif name == "property_get":
            value = self.properties.get(self.string(a), self.string(c)).encode()
            self.u.mem_write(b, value + b"\0")
            val = len(value)
        elif name == "property_get_bool":
            val = int(self.properties.get(self.string(a), str(b)) == "1")
        elif name == "strcmp":
            sa, sb = self.string(a), self.string(b)
            val = (sa > sb) - (sa < sb)
        elif name == "clock_gettime":
            self.put(b, "II", 20, 5000)
        elif name == "memset":
            self.u.mem_write(a, bytes([b]) * c)
            val = a
        elif name in ("pthread_mutex_lock", "pthread_mutex_unlock"):
            pass
        elif name == "memmove":
            self.u.mem_write(a, bytes(self.u.mem_read(b, c)))
            val = a
        else:
            return super().stub(u, address)
        u.reg_write(UC_ARM_REG_R0, val & 0xffffffff)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def callbacks(self):
        obj = self.call(self.symbol("sensor_open_lib"))
        assert obj == DONOR + 0x6008
        return obj, self.get(obj + 0x1630, "II")


def program(arm, callback, exp, fll):
    analog, lines, sensor_dg, *_ = exp
    setting, regs = PROFILE + 0x3000, PROFILE + 0x4000
    arm.put(setting, "IIIII", regs, 0, 0, 0, 0)
    arm.u.mem_write(regs, b"\0" * 256)
    for reg, value in zip((UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                           UC_ARM_REG_SP, UC_ARM_REG_LR), (analog, sensor_dg, lines, fll, STACK, STOP | 1)):
        arm.u.reg_write(reg, value)
    arm.put(STACK, "III", 0, 0, setting)
    arm.u.emu_start(callback | 1, STOP, count=100000)
    assert arm.u.reg_read(UC_ARM_REG_PC) == STOP
    assert arm.u.reg_read(UC_ARM_REG_R0) == 0
    size, = arm.get(setting + 4, "H")
    return bytes(arm.u.mem_read(regs, size * 8))


def calculate(arm, calc, gain, lines):
    bits, = struct.unpack("<I", struct.pack("<f", gain))
    arm.u.mem_write(HW, b"\0" * 24)
    assert arm.call(calc - BASE, bits, lines, HW) == 0
    return arm.get(HW, "IIIfff")


def run():
    base_path = Path(sys.argv[1]) if len(sys.argv) > 1 else WRAPPER
    prop = "persist.camera.talkman.wingainsplit"
    longexp = "persist.camera.talkman.longexp"
    stock = Arm(CLARK)
    off = Wrapper(base_path, {})
    explicit_off = Wrapper(base_path, {prop: "0"})
    enabled = Wrapper(base_path, {prop: "1"})
    no_long = Wrapper(base_path, {prop: "1", longexp: "0"})
    unchanged = Wrapper(base_path, {longexp: "0"})
    _, original_callbacks = unchanged.callbacks()
    assert original_callbacks == (DONOR + 0x10e9, DONOR + 0x125d)
    sets = [arm.callbacks() for arm in (off, explicit_off, enabled, no_long)]
    stock_calc, stock_fill = BASE + 0x10e9, BASE + 0x125d
    records = []
    for lines, fll in ((1000, 4000), (60000, 64000), (398407, 398427)):
        for gain in VECTORS:
            baseline = calculate(stock, stock_calc, gain, lines)
            off_values = []
            for arm, (_, (calc, fill)) in zip((off, explicit_off, enabled, no_long), sets):
                if arm is no_long and lines > 65515:
                    continue
                exp = calculate(arm, calc, gain, lines)
                data = program(arm, fill, exp, fll)
                if arm in (off, explicit_off):
                    assert exp == baseline, (gain, exp, baseline)
                    if lines <= 65515:
                        reference = program(stock, stock_fill, baseline, fll)
                        assert data[16:-8] == reference
                    off_values.append(data)
                    continue
                assert exp[:2] == baseline[:2] and exp[3] == baseline[3]
                assert exp[2] == 256 and exp[4] == 1, (gain, exp)
                assert abs(exp[3] * exp[5] - gain) < 0.00002, (gain, exp)
                if arm is no_long:
                    reference = program(stock, stock_fill, baseline, fll)
                else:
                    reference = off_values[0]
                    assert off_values[0] == off_values[1]
                for before, after in zip(struct.iter_unpack("<HHI", reference),
                                         struct.iter_unpack("<HHI", data), strict=True):
                    addr = before[0]
                    if 0x020e <= addr <= 0x0215:
                        assert after == (addr, int(addr % 2 == 0), 0)
                    else:
                        assert before == after, (gain, before, after)
                if arm is enabled and lines == 1000:
                    records.append({"request": gain, "stock": baseline, "split": exp})
    for gain in (0.5, 127., 256.):
        ref = calculate(stock, stock_calc, gain, 1000)
        assert calculate(enabled, sets[2][1][0], gain, 1000) == ref
    for gain, expected in ((8., 1.), (32., 4.), (64., 8.)):
        assert next(row["split"] for row in records if row["request"] == gain) == (
            448, 1000, 256, 8., 1., expected)
    print(json.dumps(records, indent=2))
    print("PASS OFF, ON, longexp OFF, all exposure/register bytes except sensor DG", file=sys.stderr)


if __name__ == "__main__":
    run()
