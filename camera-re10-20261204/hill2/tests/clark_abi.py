#!/usr/bin/env python3
"""Replay Clark's real flash consumers with an ioctl recorder."""
import hashlib
from pathlib import Path
import struct
import sys

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
sys.path.insert(0, str(root / "camera-re4-20261130/detail/tools"))
from replay_clark import Arm, BASE, PROFILE, SET, STUB
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2,
                               UC_ARM_REG_R3, UC_ARM_REG_SP, UC_ARM_REG_LR,
                               UC_ARM_REG_PC)

vendor = root / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
kernel_input = root / "android-19/out/target/product/talkman/vendor/lib"
candidate = out / "build/libflash_hill.so"
clark = vendor / "libmmcamera2_sensor_modules.so"
assert clark.read_bytes() == (kernel_input / clark.name).read_bytes()
assert hashlib.sha256(clark.read_bytes()).hexdigest() == "9533f9d8aaa7f858b218710b6afc627b9d77571046e099b019430d2f238be321"
for name in ("libflash_sky81296.so", "libflash_hill.so"):
    elf = Arm(vendor / name if "sky" in name else candidate)
    ptr = elf.call(elf.symbol("flash_driver_open_lib"))
    assert elf.get(ptr + 0x24, "I") == (1,)
    assert elf.get(ptr + 0x578, "I") == ((0x6e if "sky" in name else 0x60),)
    assert elf.get(ptr + 0x748, "3I") == (1500, 0, 0)
    print(f"{name}: flash_driver_open_lib() => mapped data at ELF {ptr - BASE:#x}, current=(1500, 0, 0)")

sensor = Arm(vendor / "libmmcamera_mot_imx230.so")
assert (vendor / "libmmcamera_mot_imx230.so").read_bytes() == (kernel_input / "libmmcamera_mot_imx230_clark.so").read_bytes()
sensor_ptr = sensor.call(sensor.symbol("sensor_open_lib"))
assert sensor_ptr - BASE == 0x6008
assert sensor.string(sensor_ptr) == "mot_imx230"
assert sensor.get(sensor_ptr + 0x80, "32s")[0] == b"sky81296".ljust(32, b"\0")
print("Sensor Clark: sensor_open_lib() + 0x80 = 'sky81296'")

bytes_hill = bytes(elf.u.mem_read(ptr, 0x76c))


donor = Arm(out / "build/libflash-hill-community.so")
donor_ptr = donor.call(donor.symbol("flash_driver_open_lib"))
assert donor.get(donor_ptr + 0x24, "I") == (1,)
assert donor.get(donor_ptr + 0x578, "I") == (0x60,)
assert donor.get(donor_ptr + 0x28 + 0x2a4, "H") == (1,)
assert donor.get(donor_ptr + 0x28 + 0x54c, "H") == (1,)
assert donor.get(donor_ptr + 0x748, "3I") == (1000, 1000, 1000)
assert donor.get(donor_ptr + 0x760, "3I") == (1280, 1280, 1280)
print("Community ELF: Clark offsets match; GPIO power records and 3 x 1000/1280 differ")


class ClarkFlash(Arm):
    def __init__(self):
        super().__init__(clark)
        self.heap = 0x2a0000
        self.calls = []
        self.table_addr = PROFILE
        self.u.mem_write(self.table_addr, bytes_hill)
        self.open_stub = STUB + 0xe000
        self.imports[self.open_stub] = "recorded_flash_driver_open_lib"
        self.u.mem_write(self.open_stub, b"\x70\x47")

    def stub(self, u, address, *args):
        name = self.imports[address]
        a, b, c, d = [u.reg_read(reg) for reg in
                      (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3)]
        sp = u.reg_read(UC_ARM_REG_SP)
        value = 0
        if name in ("malloc", "calloc"):
            value = self.heap
            self.heap += ((a * b if name == "calloc" else a) + 15) & ~15
        elif name == "memset":
            u.mem_write(a, bytes([b & 0xff]) * c)
            value = a
        elif name == "strcpy":
            u.mem_write(a, self.string(b).encode() + b"\0")
            value = a
        elif name == "free":
            pass
        elif name in ("ioctl", "__ioctl", "tlit0"):
            cfg, *numbers, pointer = self.get(c, "i6iI")
            if cfg == 0:
                driver, slave, power, setting = self.get(pointer, "4I")
                self.calls.append((cfg, (driver, slave), numbers,
                                   bytes(u.mem_read(power, 0x550)), self.read_table(setting)))
            else:
                self.calls.append((cfg, self.read_table(pointer)))
        elif name in ("snprintf", "__sprintf_chk", "__snprintf_chk"):
            if name == "snprintf":
                fmt, arg = c, d
            elif name == "__sprintf_chk":
                fmt, arg = d, self.get(sp, "I")[0]
            else:
                fmt, arg = self.get(sp, "II")
            assert self.string(fmt) == "libflash_%s.so"
            assert self.string(arg) == "hill"
            outname = b"libflash_hill.so"
            u.mem_write(a, outname + b"\0")
            value = len(outname)
        elif name == "dlopen":
            assert self.string(a) == "libflash_hill.so"
            value = 1
        elif name == "dlsym":
            assert a == 1 and self.string(b) == "flash_driver_open_lib"
            value = self.open_stub | 1
        elif name == "recorded_flash_driver_open_lib":
            value = self.table_addr
        else:
            return super().stub(u, address, *args)
        u.reg_write(UC_ARM_REG_R0, value)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    def read_table(self, addr):
        count, address_type, data_type, delay = self.get(addr + 0x60, "H2xIIH")
        return address_type, data_type, delay, [self.get(addr + 8*i, "HHI") for i in range(count)]

arm = ClarkFlash()
arm.u.mem_write(SET, bytes(96))
arm.u.mem_write(SET + 0x100, b"hill\0")
# Distinguish all three entries of each array. Test both translation loops
# with one artificial power record in each half.
arm.put(PROFILE + 0x748, "3i", 201, 202, 203)
arm.put(PROFILE + 0x760, "3i", 41, 42, 43)
for offset, count, value in ((0, 0x2a4, 17), (0x2a8, 0x54c, 29)):
    arm.put(PROFILE + 0x28 + count, "H", 2)
    arm.put(PROFILE + 0x28 + offset, "IH2xIH", 1, value, 2, 3)
    arm.put(PROFILE + 0x28 + offset + 56, "IH2xIH", 4, value + 1, 5, 6)
assert arm.call(0x241a0, SET, SET + 0x100) == 0
cfg, inner, numbers, power, table = arm.calls.pop()
assert cfg == 0 and inner == (1, 0x60)
assert numbers == [201, 202, 203, 41, 42, 43]
for offset, count, value in ((0, 0x2a4, 17), (0x2a8, 0x54c, 29)):
    assert struct.unpack_from("<H", power, count) == (2,)
    assert struct.unpack_from("<IH2xIH", power, offset) == (1, value, 2, 3)
    assert struct.unpack_from("<IH2xIH", power, offset + 56) == (4, value + 1, 5, 6)
assert table == arm.read_table(PROFILE + 0x584)
print("Clark flash_init 0x241a0: dlopen, dlsym, type/address/power/init/current[3]/duration[3] verified")

jump_table = arm.get(BASE + 0x24cac, "17H")
for ip, code, offset in ((0x24d1a, 2, 0x5f4), (0x24d2c, 3, 0x664), (0x24e00, 4, 0x6d4)):
    event = 113 + jump_table.index((ip - 0x24cac) // 2)
    assert arm.call(0x24c34, SET, event, 0) == 0
    assert arm.calls.pop() == (code, arm.read_table(PROFILE + offset))
    print(f"Clark flash_process 0x24c34: event={event} cfg={code} reads lib+{offset:#x}")


class ClarkWrapper(Arm):
    def __init__(self, prop, backend, match):
        super().__init__(out / "build/imx230-wrapper-test.so")
        self.prop = prop
        self.backend = backend
        self.match = match
        self.checked_backend = False
        self.u.mem_map(BASE, 0x100000)
        self.u.mem_write(BASE, bytes(sensor.u.mem_read(BASE, 0x100000)))

    def stub(self, u, address, *args):
        name = self.imports[address]
        a, b, c = [u.reg_read(reg) for reg in (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2)]
        if name == "dlopen":
            assert self.string(a).endswith("libmmcamera_mot_imx230_clark.so")
            value = 1
        elif name == "dlsym":
            assert a == 1 and self.string(b) == "sensor_open_lib"
            value = BASE + sensor.symbol("sensor_open_lib")
        elif name == "property_get":
            result = self.prop if self.string(a) == "persist.camera.talkman.hillflash" else "0"
            u.mem_write(b, result.encode() + b"\0")
            value = len(result)
        elif name == "property_get_bool":
            value = 0
        elif name in ("open", "__open_2"):
            assert self.string(a) == "/sys/devices/virtual/talkman_hill/flash0/hill_ready"
            self.checked_backend = True
            value = 42 if self.backend is not None else 0xffffffff
        elif name == "read":
            assert a == 42 and c == 1
            u.mem_write(b, b"1" if self.backend else b"0")
            value = 1
        elif name == "close":
            assert a == 42
            value = 0
        elif name == "dladdr":
            assert a == BASE + sensor.symbol("sensor_open_lib")
            self.put(b, "IIII", 0, BASE if self.match else BASE + 4096, 0, 0)
            value = 1
        elif name == "memcmp":
            value = int(u.mem_read(a, c) != u.mem_read(b, c))
        elif name == "memset":
            u.mem_write(a, bytes([b & 0xff]) * c)
            value = a
        else:
            return super().stub(u, address, *args)
        u.reg_write(UC_ARM_REG_R0, value)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))


# Run the ARM32 wrapper with the ROM's original Clark sensor ELF in its own
# mapping. Stub only the loader, sysfs and Android property boundary.
import replay_clark
replay_clark.BASE = 0x400000
try:
    for prop, backend, match, expected in (("", True, True, "sky81296"),
                                            ("0", True, True, "sky81296"),
                                            ("1", None, True, "sky81296"),
                                            ("1", False, True, "sky81296"),
                                            ("1", True, False, "sky81296"),
                                            ("1", True, True, "hill")):
        wrapper = ClarkWrapper(prop, backend, match)
        assert wrapper.call(wrapper.symbol("sensor_open_lib")) == sensor_ptr
        assert wrapper.string(sensor_ptr + 0x80) == expected
        assert wrapper.checked_backend == (prop == "1" and match)
        print(f"Sensor wrapper: property={prop!r} backend={backend} ABI={match} => {expected}")
finally:
    replay_clark.BASE = BASE
