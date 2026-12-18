#!/usr/bin/env python3
"""Replay the sensor CPP provider and both ARM32 ASF packers."""
import hashlib
import math
from pathlib import Path
import struct
import sys

RE16 = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(RE16 / ".pylib"), str(RE16 / "tests")]
from pe_unicorn import ArmPeEmulator, BIN_CORE, BIN_REAR, WORK, align_up
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2,
                               UC_ARM_REG_R3, UC_ARM_REG_PC, UC_ARM_REG_LR,
                               UC_ARM_REG_CPSR, UC_ARM_REG_S0)

LIB = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/lib"
REGS = UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3
FMT = "<I"
CPP_SIZE = 0x884c
WIN_OFFSET = 0x47aa8


def word(value):
    return struct.pack(FMT, value)


def float_bits(value):
    return struct.unpack(FMT, struct.pack("<f", value))[0]


def f32(bits):
    return struct.unpack("<f", word(bits))[0]


def callback(vm, address, fn):
    def invoke(uc, _pc, _size, _data):
        result = fn(*(uc.reg_read(reg) for reg in REGS))
        if result is not None:
            uc.reg_write(UC_ARM_REG_R0, result)
        lr = uc.reg_read(UC_ARM_REG_LR)
        uc.reg_write(UC_ARM_REG_CPSR, uc.reg_read(UC_ARM_REG_CPSR) | 0x20)
        uc.reg_write(UC_ARM_REG_PC, lr)

    vm.mu.hook_add(UC_HOOK_CODE, invoke, begin=address, end=address)


class Clark(ArmPeEmulator):
    def _map_pe(self):
        phoff = struct.unpack_from(FMT, self.raw, 0x1c)[0]
        size, count = struct.unpack_from("<HH", self.raw, 0x2a)
        segments = [struct.unpack_from("<8I", self.raw, phoff + i * size)
                    for i in range(count)]
        load = [s for s in segments if s[0] == 1]
        end = align_up(max(s[2] + s[5] for s in load))
        self.mu.mem_map(0, end)
        for _, offset, va, _, file_size, _, _, _ in load:
            self.mu.mem_write(va, self.raw[offset:offset + file_size])
        return 0, end


def providers():
    common = BIN_REAR.read_bytes()[WIN_OFFSET:WIN_OFFSET + CPP_SIZE]
    assert hashlib.sha256(common).hexdigest() == "c1a677823e8cbdccb9590272239a989f1558807c87111135d6af93c2f338a722"
    # The primary sensor dispatch table's sole 0x884c provider uses command 0x72.
    for sensor in sorted(BIN_REAR.parent.glob("*SMIApp8992.sys")):
        data = sensor.read_bytes()
        assert data[WIN_OFFSET:WIN_OFFSET + CPP_SIZE] == common
    vm = ArmPeEmulator(BIN_REAR)
    command, out, length, cfg = vm.alloc(16), vm.alloc(CPP_SIZE), vm.alloc(4), vm.alloc(4)
    table = vm.read(0x402178, 0x73 * 2)
    op = struct.unpack("<115H", table).index((0x402540 - 0x402178) // 2)
    assert op == 0x72
    def copy(dst, src, count, _):
        assert src == 0x449ca8 and count == CPP_SIZE
        vm.write(dst, vm.read(src, count))
    callback(vm, 0x401580, copy)
    assert vm.call(0x402138, (cfg, op, command, 16), (out, CPP_SIZE, length)) == 0
    assert vm.read(length, 4) == word(CPP_SIZE) and vm.read(out, CPP_SIZE) == common
    donors = {}
    getters = {0x744, 0x748, 0x74c, 0x750, 0x754, 0x758}
    for path in sorted(LIB.glob("libchromatix_mot_imx230_cpp_*.so")):
        donor = Clark(path)
        # Find load_chromatix in the ELF's .dynsym using its exact symbol name.
        offset = struct.unpack_from(FMT, donor.raw, 0x20)[0]
        size, count = struct.unpack_from("<HH", donor.raw, 0x2e)
        sections = [struct.unpack_from("<10I", donor.raw, offset + i * size) for i in range(count)]
        sym = next(s for s in sections if s[1] == 11)
        strings = sections[sym[6]][4]
        for pos in range(sym[4], sym[4] + sym[5], sym[9]):
            name, address = struct.unpack_from("<II", donor.raw, pos)
            if donor.raw.startswith(b"load_chromatix\0", strings + name):
                break
        assert address & ~1 in getters, (path.name, hex(address))
        result = donor.call(address)
        payload = donor.read(result, CPP_SIZE)
        assert payload == donor.raw[0x3004:0x3004 + CPP_SIZE]
        assert payload[0x13f0] == payload[0x6fbc] == 1
        assert payload[0x6178:0x6184] == common[0x6178:0x6184]
        donors[path.stem.split("_cpp_")[1]] = payload
    assert len(donors) == 11
    donors["fullres_vf"] = donors["snapshot"]
    print(f"PASS CPP provider op=0x{op:x}, 0x884c bytes; 11 ELF getters, 12 Clark roles")
    return common, donors


def asf_windows(vm, block):
    chroma = vm.alloc(len(block), block)
    state, owner, methods, getter = (vm.alloc(n) for n in (0x25c8, 4, 12, 4))
    vm.write(owner, word(methods))
    vm.write(methods + 8, word(getter | 1))
    callback(vm, 0x43c27c, lambda out, *_: vm.write(out, word(owner)) or 0)
    callback(vm, getter, lambda obj, out, *_: vm.write(out, word(chroma)) or 0)
    callback(vm, 0x55ae54, lambda dst, cap, src, count:
             vm.write(dst, vm.read(src, count)) or 0 if count <= cap else 1)
    callback(vm, 0x426700, lambda *_: 0)
    gain_record, tuning, packed = (vm.alloc(n) for n in (8, 0x9b0, 0x648))

    def run(gain, scale):
        vm.write(gain_record, struct.pack("<II", 24, round(gain * (1 << 24))))
        vm.write(tuning, bytes(0x9b0))
        vm.call(0x508b0c, (state, gain_record, chroma, tuning))
        vm.write(state + 0x25c4, word(float_bits(scale)))
        vm.call(0x5085f0, (state,), fp_regs={UC_ARM_REG_S0: float_bits(scale)})
        factor = vm.mu.reg_read(UC_ARM_REG_S0)
        vm.write(packed, bytes(0x648))
        vm.call(0x5091bc, (state, tuning, packed), fp_regs={UC_ARM_REG_S0: factor})
        return vm.read(packed, 0x648), f32(factor)
    return run


def asf_clark(vm, block):
    chroma = vm.alloc(len(block), block)
    context, state, trigger = (vm.alloc(n) for n in (12, 0x4000, 8))
    vm.write(context + 8, word(chroma))
    vm.write(0x26b74, word(vm.alloc(4)))
    for pc in (0x4d88, 0x567c):
        callback(vm, pc, lambda dst, count, *_: vm.write(dst, bytes(count)))
    callback(vm, 0x513c, lambda dst, src, count, _: vm.write(dst, vm.read(src, count)))
    callback(vm, 0x4d64, lambda *_: 0)

    def rounding(bits, *_):
        value = f32(bits)
        return float_bits(math.copysign(math.floor(abs(value) + .5), value))
    callback(vm, 0x564c, rounding)
    def rounding_double(low, high, *_):
        value = struct.unpack("<d", struct.pack("<II", low, high))[0]
        result = math.copysign(math.floor(abs(value) + .5), value)
        lo, hi = struct.unpack("<II", struct.pack("<d", result))
        vm.mu.reg_write(UC_ARM_REG_R1, hi)
        return lo
    callback(vm, 0x5658, rounding_double)

    def run(gain, scale, mode=1):
        vm.write(state, bytes(0x4000))
        vm.write(state + 0x2c, word(mode))
        vm.write(state + 0x20, struct.pack("<d", 1.0))
        vm.write(state + 0x31f0, struct.pack("<2f", 1.0, scale))
        vm.write(trigger + 4, word(float_bits(gain)))
        status = vm.call(0x157f0, (state, context, trigger, 0))
        assert status == 0, hex(status)
        return vm.read(state, 0x964)
    return run


def verify_asf(common):
    windows = ArmPeEmulator(BIN_CORE)
    win = asf_windows(windows, common)
    kernel_pairs = ((0x2c, 0x2b0, 0x5dd464), (0x5e, 0x2e4, 0x5dd4c4),
                    (0x90, 0x34c, 0x5dd464), (0xc2, 0x380, 0x5dd4c4))
    clark = asf_clark(Clark(LIB / "libmmcamera2_cpp_module.so"), common)
    pairs = [struct.unpack_from("<2f", common, 0x13f4 + 0x9b0 * i) for i in range(6)]
    gains = sorted({1.0, 32.0} | {g for low, high in pairs for g in (low, (low + high) / 2, high)})
    scales = (.2, .25, .5, .69, .7, 1, 2, 11.9, 12, 13)
    # The Windows and Clark output records order the hardware LUTs differently.
    mappings = ((0x148, 0x44c), (0x248, 0x54c), (0x348, 0x64c),
                (0x448, 0x74c), (0x548, 0x84c))
    different = [0] * len(mappings)
    scale_mismatches = set()
    thresholds = set()
    for gain in gains:
        for scale in scales:
            w, factor = win(gain, scale)
            c = clark(gain, scale)
            assert abs(factor - (2 if scale <= .25 else
                2 - (scale - .25) / .75 if scale < 1 else max(0, 1 - (scale - 1) / 11))) < 1e-6
            assert c[0x958:0x964] == common[0x6178:0x6184]
            for i, (windows_offset, clark_offset) in enumerate(mappings):
                delta = sum(a != b for a, b in zip(
                    w[windows_offset:windows_offset + 256], c[clark_offset:clark_offset + 256]))
                different[i] += delta
                if delta:
                    scale_mismatches.add(scale)
            for wo, co, wide in kernel_pairs:
                wide_taps = struct.unpack("<8I", windows.read(wide, 32))
                taps = struct.unpack_from("<25h", c, co)
                expected = tuple(tap & (0xfff if i == 24 else 0x7ff if i in wide_taps else 0x3ff)
                                 for i, tap in enumerate(taps))
                assert struct.unpack_from("<25H", w, wo) == expected
            if scale < .7:
                assert w[0x112:0x130] == windows.read(0x5dd3b0, 30)
                assert w[0x112:0x130] != c[0x41c:0x43a]
                assert struct.unpack_from("<H", w, 0xa)[0] == 10000
            thresholds.add((struct.unpack_from("<H", w, 0xa)[0], struct.unpack_from("<H", c, 0x28a)[0]))
    assert different == [0, 0, len(gains) * 256, 0, 0] and scale_mismatches == {.2}
    assert thresholds == {(10000, 10000)}
    print(f"PASS ASF: {len(gains)*len(scales)} trigger/scale cases, four masked kernels, "
          f"LUT byte differences {different} at scale 0.20; Windows low-scale coring override")


def verify_wnr(common):
    win = ArmPeEmulator(BIN_CORE)
    clark = Clark(LIB / "libmmcamera2_cpp_module.so")
    chroma = win.alloc(len(common), common)
    cchroma = clark.alloc(len(common), common)
    state, owner, methods = (win.alloc(n) for n in (0x400, 4, 0xa0))
    gain_cb, lux_cb = win.alloc(4), win.alloc(4)
    win.write(state + 0x260, word(owner))
    win.write(owner, word(methods))
    win.write(methods + 0x3c, word(gain_cb | 1))
    win.write(methods + 0x9c, word(lux_cb | 1))
    gain = 0.0
    callback(win, gain_cb, lambda obj, out, *_:
             win.write(out, struct.pack("<II", 24, round(gain * (1 << 24)))) or 0)
    callback(win, lux_cb, lambda obj, out, *_: win.write(out, word(100)) or 0)
    # Isolate table interpolation from the stream-dependent scale calculation.
    callback(win, 0x5069a4, lambda *_: 0)
    callback(win, 0x426700, lambda *_: 0)
    callback(win, 0x55ae54, lambda dst, cap, src, count:
             win.write(dst, win.read(src, count)) or 0 if count <= cap else 1)
    ctx, cstate, trigger = (clark.alloc(n) for n in (12, 0x4000, 8))
    clark.write(ctx + 8, word(cchroma))
    # Resolve the internal PLT calls. Scale ratios are both 1.
    for source, target in ((0x5694, 0x17808), (0x56ac, 0x17210), (0x56b8, 0x173b4)):
        def jump(uc, _pc, _size, dest):
            uc.reg_write(UC_ARM_REG_CPSR, uc.reg_read(UC_ARM_REG_CPSR) | 0x20)
            uc.reg_write(UC_ARM_REG_PC, dest | 1)
        clark.mu.hook_add(UC_HOOK_CODE, jump, target, source, source)
    callback(clark, 0x4d64, lambda *_: 0)

    raw, packed = win.alloc(0xcc), win.alloc(0x64)
    cases = 0
    for row in range(6):
        low, high = struct.unpack_from("<2f", common, 0x6fc0 + row * 0xe0)
        points = (low * .95, low + (high - low) * .5, high)
        for gain in points:
            win.write(raw, bytes(0xcc))
            assert win.call(0x506dd4, (state, 1, chroma, chroma + 0x6fac), (raw,)) == 0
            assert win.read(raw, 4) == word(1)
            win.write(packed, bytes(0x64))
            win.call(0x5062c4, (state, raw, packed))
            out = win.read(packed, 0x64)
            assert out[0] == 1
            clark.write(cstate, bytes(0x4000))
            clark.write(cstate + 0x31f0, struct.pack("<2f", 1, 1))
            clark.write(trigger, struct.pack("<2f", 100, gain))
            assert clark.call(0x17f34, (ctx, cstate, trigger)) == 0
            c = clark.read(cstate, 0x17e0)
            for plane in range(3):
                for band in range(4):
                    base = 0x1280 + plane * 0x1e0 + band * 0x60
                    noise, blend, scale, softness = struct.unpack_from("<4d", c, base)
                    win_noise = struct.unpack("<f", win.read(raw + 0x14 + 0x20 * plane + band * 4, 4))[0]
                    assert math.isclose(noise, win_noise, rel_tol=2e-6), (gain, noise, win_noise)
                    assert math.isfinite(noise) and noise > 0 and softness > 0
                    edge = (64 / 3) / (math.sqrt(softness / 1.31) * noise)
                    edge *= (1 / 4 if band == 3 else 1 / 9) * 1024
                    assert struct.unpack_from("<I", out, 4 + plane * 16 + band * 4)[0] == int(edge + .5)
                    assert out[0x52 + plane * 5 + band] == int((1 - blend) * 16 + .5)
                    assert struct.unpack_from("<H", out, 0x34 + plane * 10 + band * 2)[0] == min(
                        4095, int(scale * noise * 16 + .5))
            for plane in (1, 2):
                base = 0x1280 + plane * 0x1e0 + 4 * 0x60
                noise, blend, scale = struct.unpack_from("<3d", c, base)
                assert out[0x56 + plane * 5] == int((1 - blend) * 16 + .5)
                assert struct.unpack_from("<H", out, 0x3c + plane * 10)[0] == min(
                    4095, int(scale * noise * 16 + .5))
            cases += 1
    print(f"PASS WNR: {cases} triggers, Windows HW420 vs Clark noise, weights and thresholds")


def verify_vst_sigma():
    vm = ArmPeEmulator(BIN_CORE)
    out = vm.alloc(4)
    for gain, a, b, weight in ((256, 50000, 50000, 64), (1024, 180000, 100000, 120),
                                (1024, 180000, -200000, 120), (4096, 1000000, 1500000, 255)):
        multiplier = ((((gain * 0x12c6) >> 8) + 0x1a06e) * weight) >> 7
        root = math.isqrt(max(0, a + b) >> 15)
        assert vm.call(0x44a714, (max(0, a + b) >> 15,)) == root
        vm.call(0x449c64, (gain, a, b, weight), (out,))
        assert vm.read(out, 4) == word((root * multiplier + 0x8000) >> 16)
    print("PASS CMCD VST sigma: four fixed-point vectors, including negative A+B")


if __name__ == "__main__":
    common, donors = providers()
    verify_asf(common)
    verify_wnr(common)
    verify_vst_sigma()
