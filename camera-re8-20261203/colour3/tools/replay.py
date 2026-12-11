#!/usr/bin/env python3
"""Replay pinned WinCore packers and WinISP register writers with synthetic MMIO."""
import ctypes as C
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

import pefile
from unicorn import UC_HOOK_CODE, UC_HOOK_MEM_WRITE
from unicorn import arm_const as arm

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "camera-re6-20261203/colour2/tools"))
from probe_factory import Decoder, factory
from replay_clark import wb as replay_clark_wb

IMAGE = WORK / "local-resources/extracted/windows-camera-audio/qccamisp8992.sys"


def replay():
    model = C.CDLL(str(OUT / "build/colour3.so"))
    model.ccm.argtypes = [C.POINTER(C.c_int32), C.POINTER(C.c_int32), C.c_float,
                          C.POINTER(C.c_uint32)]
    model.wb_gain.argtypes = [C.POINTER(C.c_uint32), C.POINTER(C.c_uint32)]
    model.ccm.restype = model.wb_gain.restype = None
    d = Decoder()
    blocks = factory(d)
    wb, ctx, desc, payload, config, packed = (
        d.alloc(n) for n in (0xae0, 0xb8, 0x100, 0x2c, 8, 0x100))
    d.w32(ctx + 0x48, wb)
    d.w32(config + 4, packed)

    def alloc(emu, pc, size, data):
        assert emu.reg_read(arm.UC_ARM_REG_R1) in (0x10400015, 0x1040002c)
        emu.mem_write(payload, bytes(0x2c))
        emu.reg_write(arm.UC_ARM_REG_R0, payload)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    d.u.hook_add(UC_HOOK_CODE, alloc, begin=0x46bcb4, end=0x46bcb4)
    d.w32(desc + 4, 1)
    isp = Decoder()
    pe = pefile.PE(str(IMAGE), fast_load=True)
    isp.u.mem_write(pe.OPTIONAL_HEADER.ImageBase, pe.get_memory_mapped_image())
    mmio, obj, data = (isp.alloc(n) for n in (0x1000, 0x1100, 0x1000))
    isp.w32(obj + 0x44, mmio)
    writes = []

    def store(emu, access, addr, size, value, user):
        writes.append((addr-mmio, size, value))

    isp.u.hook_add(UC_HOOK_MEM_WRITE, store, begin=mmio, end=mmio+0xfff)

    def mmio_call(entry, packet, *args):
        writes.clear()
        isp.u.mem_write(data, packet)
        isp.call(entry, obj, *args, data)
        return list(writes)

    def command_handler(command):
        table = 0x416f32
        assert isp.r32(0x43c520 + 4*command) == 0
        branch, = struct.unpack('<H', isp.u.mem_read(table + 2*(command-7), 2))
        return table + 2*branch

    assert command_handler(0x72) == 0x417f70
    assert command_handler(0x2a) == 0x417426
    assert command_handler(0x6b) == 0x4175a8

    # Run the settings path through the original getter, configurator,
    # packer, submission and WinISP update. The test only supplies a U8
    # settings curve and stubs the unrelated registry/logging boundary.
    settings, src, dst, size, la_cfg, la, vtable, logger, log_vt = (
        d.alloc(n) for n in (0x300, 256, 256, 4, 8, 0x150, 0x500, 4, 16))
    stub = d.alloc(4)
    d.w32(settings, vtable)
    assert d.r32(0x5e6bc8 + 0x2e8) == 0x434681
    assert d.r32(0x5e6bc8 + 0x2ec) == 0x4346ad
    d.w32(vtable+0x2e8, 0x434681)
    d.w32(vtable+0x49c, stub|1)
    d.w32(la_cfg+4, la)
    d.w32(la+0x10c, settings)
    d.u.mem_write(la+0x110, b"\x01")
    submit_context = d.alloc(0x8000)
    d.w32(la+0x108, submit_context)
    d.w32(submit_context+0x7fcc, 1)
    d.w32(logger, log_vt)
    d.w32(log_vt+12, stub|1)
    submitted = []

    def boundary(emu, pc, size, user):
        r0, r1, r2, r3 = (emu.reg_read(reg) for reg in
            (arm.UC_ARM_REG_R0, arm.UC_ARM_REG_R1, arm.UC_ARM_REG_R2, arm.UC_ARM_REG_R3))
        if pc == stub and r0 == settings:
            d.w32(r1, 0)  # runtime type, apart from offline type 5
        elif pc == 0x43c318:
            emu.mem_write(r1, bytes(1))  # tuning override disabled
        elif pc == 0x43c2b0:
            d.w32(r0, logger)
        elif pc == 0x4122cc:
            submitted.append((r1, bytes(emu.mem_read(r2, r3))))
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    hooks = [d.u.hook_add(UC_HOOK_CODE, boundary, begin=address, end=address)
             for address in (stub, 0x43c318, 0x43c2b0, 0x4122cc)]

    la_hash = sha256()
    for old, curve in enumerate((bytes(range(256)), bytes(i ^ 0x35 for i in range(256)))):
        d.u.mem_write(src, curve)
        assert d.call(0x4346ac, settings, src, len(curve)) == 0
        assert d.call(0x434680, settings, dst, len(curve), size) == 0
        assert d.r32(size) == len(curve) and bytes(d.u.mem_read(dst, len(curve))) == curve
        assert d.call(0x524ccc, la_cfg, settings) == 0
        assert d.call(0x52500c, la_cfg) == 0
        command, la_payload = submitted.pop()
        assert command == 0x72 and len(la_payload) == 0x104 and la_payload[0] == 1

        gains = [min(4085, max(768, sum(1024 * curve[i] // i if i else 1024
                         for i in range(k, k+4)) // 4)) for k in range(0, 256, 4)]
        table = []
        for gain, next_gain in zip(gains, gains[1:]+[1024]):
            delta = min(2047, max(-2048, next_gain-gain)) & 0xfff
            table.append(((gain >> 4) & 0xff) | ((gain & 15) << 16) |
                         ((delta & 15) << 20) | ((delta & 0xff0) << 4))
        assert la_payload[4:] == struct.pack("<64I", *table)

        isp.u.mem_write(data, la_payload)
        writes.clear()
        isp.w32(obj+0x298, old)
        isp.u.reg_write(arm.UC_ARM_REG_R5, obj)
        isp.u.reg_write(arm.UC_ARM_REG_R4, data)
        isp.u.reg_write(arm.UC_ARM_REG_R7, len(la_payload))
        isp.u.reg_write(arm.UC_ARM_REG_SP, isp.stack + 0xff000)
        isp.u.emu_start(command_handler(command)|1, 0x4172d4, count=1500)
        assert isp.u.reg_read(arm.UC_ARM_REG_PC) == 0x4172d4
        expected = [(0x910, 4, 0x112 | (old ^ 1)), (0x914, 4, 0)]
        expected += [(0x91c, 4, value) for value in table]
        expected += [(0x910, 4, 0x100), (0x63c, 4, old ^ 1)]
        assert writes == expected
        la_hash.update(la_payload)
    for handle in hooks:
        d.u.hook_del(handle)

    # Operation 0x71 has three DMI tables and a separate metadata tail.
    assert command_handler(0x71) == 0x41802c
    def ignore_isp_log(emu, pc, size, data):
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    isp.u.hook_add(UC_HOOK_CODE, ignore_isp_log, begin=0x407ec0, end=0x407ec0)
    gamma_tail = bytes((i * 13 + 19) & 255 for i in range(0x180))
    gamma_tables = [tuple(1024 * c + i for i in range(256)) for c in range(3)]
    gamma_packet = (struct.pack("<2I", 1, 6) +
                    b"".join(struct.pack("<256I", *table) for table in gamma_tables) +
                    gamma_tail)
    assert len(gamma_packet) == 0xd88
    for old in (0, 1):
        bank = old ^ 1
        isp.u.mem_write(obj+0x29c, bytes([old] * 3))
        expected = []
        for channel, table in enumerate(gamma_tables):
            expected.extend([(0x910, 4, 0x109 + 2 * channel + bank), (0x914, 4, 0)])
            expected.extend((0x91c, 4, value) for value in table)
            expected.append((0x910, 4, 0x100))
        expected.append((0x638, 4, bank * 7))
        assert mmio_call(0x41c634, gamma_packet) == expected
        assert bytes(isp.u.mem_read(obj + 0xbf8, 0x180)) == gamma_tail
    gamma_writes_per_update = len(expected)

    # WhiteBalance.cpp packs Q7 words. This tests that converter separately
    # from the CAC/WB MMIO path, whose input is a different command packet.
    wb_cfg, wb_words = d.alloc(8), d.alloc(0x20)
    wb_inputs = [d.alloc(8) for _ in range(3)]
    d.w32(wb_cfg+4, wb_words)
    wb_hash = sha256()
    wb_cases = 0
    clark_wb_hash = sha256()
    for gain_codes in ((256, 256, 256), (255, 257, 259), (384, 640, 512),
                       (8190, 8191, 8192)):
        for codes, ptr in zip(gain_codes, wb_inputs):
            d.u.mem_write(ptr, struct.pack("<B3xi", 8, codes))
        assert not d.call(0x527d20, wb_cfg, *wb_inputs, -2, 73, -13)
        r, g, b = ((value+1)//2 for value in gain_codes)
        expected = struct.pack("<3H3h", g, b, r, 73, -13, -2)
        actual = bytes(d.u.mem_read(wb_words+4, 12))
        assert actual == expected
        native_wb = (C.c_uint32 * 2)()
        model.wb_gain((C.c_uint32*3)(*gain_codes), native_wb)
        g, b, r = (x & 0xfff for x in struct.unpack_from("<3H", actual))
        assert list(native_wb) == [g | (b << 16), r]
        clark_wb_hash.update(bytes(native_wb))
        wb_hash.update(actual)
        wb_cases += 1

    assert clark_wb_hash.hexdigest() == replay_clark_wb()["words_sha256"]

    cac_words = struct.pack("<BB6H", 1, 1, 0xF123, 0xE456, 0xD789,
                           0xE123, 0xF456, 0xC789)
    cac_expected = [(0x58c, 4, 0x04560123), (0x590, 4, 0x789), (0x588, 4, 1),
                    (0x594, 4, 0x14560123), (0x598, 4, 0x789)]
    assert mmio_call(0x424e54, cac_words) == cac_expected

    # The preview/update WB configurator has a no-op slot 0, but its words
    # are consumed by the neighbouring CAC config when CAC+0x5e is set.
    assert d.r32(0x5ecf90) == 0x412441
    assert d.r32(0x5ecf90 + 0x10) == 0x527d7d
    assert isp.r32(0x43c520 + 4*0x75) == 0x416791
    cac_context = d.alloc(0x21300)
    wb_object = cac_context + 0x2125c
    d.w32(submit_context + 0x20, cac_context)
    d.w32(wb_cfg+4, wb_object)
    d.w32(wb_object, 0x5ecf90)
    d.u.mem_write(wb_object+0x18, bytes([1, 0, 1]))
    d.w32(vtable+0x1b8, stub|1)
    cac_cfg, cac, cac_vt = (d.alloc(n) for n in (8, 0x64, 0x18))
    d.w32(cac_cfg+4, cac)
    d.w32(cac, cac_vt)
    d.w32(cac_vt+0x10, stub|1)
    d.w32(cac+0x54, submit_context)
    d.w32(cac+0x58, settings)
    d.u.mem_write(cac+0x5c, bytes([1, 0, 1]))
    get_tuning, get_cac_config, tuning_source, tuning_vtable, cac_tuning = (
        d.alloc(n) for n in (4, 4, 4, 0x18, 0xe710))
    d.w32(vtable+0x3fc, get_tuning|1)
    d.w32(tuning_source, tuning_vtable)
    d.w32(tuning_vtable+0x14, get_cac_config|1)
    d.w32(cac_tuning+0xe70c, 0xffffffff)  # Fixture selects the WB-only CAC update.
    input_gains = (256, 256, 256)
    def wb_cac_boundary(emu, pc, width, user):
        r0, r1, r2, r3 = (emu.reg_read(reg) for reg in
            (arm.UC_ARM_REG_R0, arm.UC_ARM_REG_R1, arm.UC_ARM_REG_R2, arm.UC_ARM_REG_R3))
        if pc == stub and r0 == settings:
            for ptr, code in zip((r1, r2, r3), input_gains):
                emu.mem_write(ptr, struct.pack("<B3xi", 8, code))
        elif pc == get_tuning:
            assert r0 == settings
            d.w32(r1, tuning_source)
        elif pc == get_cac_config:
            assert r0 == tuning_source
            emu.reg_write(arm.UC_ARM_REG_R0, cac_tuning)
            emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))
            return
        elif pc == 0x43c318:
            emu.mem_write(r1, bytes(1))
        elif pc == 0x43c2b0:
            d.w32(r0, logger)
        elif pc == 0x4122cc:
            submitted.append((r1, bytes(emu.mem_read(r2, r3))))
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    hooks = [d.u.hook_add(UC_HOOK_CODE, wb_cac_boundary, begin=a, end=a)
             for a in (stub, get_tuning, get_cac_config, 0x43c318, 0x43c2b0, 0x4122cc, 0x426700)]
    live_cases = []
    for input_gains, expected_q7 in (
            ((256, 256, 256), (128, 128, 128)),
            ((384, 640, 512), (192, 320, 256)),
            ((10240, 5120, 2560), (4096, 2048, 1024))):
        assert d.call(0x527e10, wb_cfg, settings) == 0
        assert d.call(d.r32(0x5ecf90), wb_object) == 0
        assert not submitted
        assert d.call(0x51c824, cac_cfg, settings) == 0
        assert d.call(0x51cc60, cac_cfg) == 0
        command, packet = submitted.pop()
        assert command == 0x75 and len(packet) == 0x50
        r, g, b = expected_q7
        out = list(struct.unpack_from("<3H", packet, 2))
        assert out == [g, b, r], (input_gains, out, expected_q7)
        assert struct.unpack_from("<3h", packet, 8) == (0, 0, 0)
        writes.clear()
        isp.u.mem_write(data, packet)
        assert isp.call(0x416790, obj, data, len(packet)) == 0
        actual = list(writes)
        r, g, b = (x & 0xfff for x in expected_q7)
        assert actual == [(0x58c, 4, g | (b << 16)), (0x590, 4, r),
                          (0x588, 4, 1), (0x594, 4, 0), (0x598, 4, 0)], (actual, packet.hex())
        live_cases.append({"source_q8_rgb": input_gains, "packed_q7_rgb": expected_q7,
                           "registers": actual})
    for handle in hooks:
        d.u.hook_del(handle)
    d.w32(wb_cfg+4, wb_words)

    # Replay full CCM config generation, fixed-point packing and actual MMIO.
    # The global gain stage is supplied through the original configurator object.
    root, tuning = d.alloc(0x24), d.alloc(0x4d00)
    d.w32(packed+0x24, root)
    d.w32(root+0x20, tuning)
    global_a, = struct.unpack('<I', d.u.mem_read(0x52312c, 4))
    d.u.mem_write(tuning+global_a, struct.pack('<f', 1.0))
    originals = (WORK / "camera-parity-20261113/full-plan/wb-components/composed-full.bin").read_bytes()
    archived = [originals[i:i+0xae0] for i in range(0, len(originals), 0xae0)]
    extra = []
    for peak in (1, 128, 32768, 65372, 65373, 130908, 130909, 261980, 261981, 524288):
        raw = bytearray(0xae0)
        struct.pack_into('<9i', raw, 0x624, peak, -peak, 1216, -1216, 0, 64, -64, 81, -81)
        struct.pack_into('<3i', raw, 0x10, -1024, 333, 700)
        extra.append(bytes(raw))
    result_hash = sha256()
    paired_hash = sha256()
    paired = 0
    diagonal_model_failures = 0
    words = 0
    q_modes = set()
    def skip_log(emu, pc, size, data):
        emu.reg_write(arm.UC_ARM_REG_R0, 0)
        emu.reg_write(arm.UC_ARM_REG_PC, emu.reg_read(arm.UC_ARM_REG_LR))

    d.u.hook_add(UC_HOOK_CODE, skip_log, begin=0x426700, end=0x426700)
    for index, raw in enumerate(archived + extra):
        matrix = struct.unpack_from('<9i', raw, 0x624)
        if index < len(archived):
            plain = struct.unpack_from('<9i', raw, 0x64c)
            # If each full column were a scalar multiple of the corresponding
            # plain column, all pairs in that column would share a ratio.
            # Allow one Q14 code of error for each coefficient in that test.
            diagonal_model_failures += any(
                abs(matrix[i]*plain[j] - matrix[j]*plain[i]) > abs(plain[i])+abs(plain[j])
                for i in range(9) for j in range(i+3, 9, 3))
        d.u.mem_write(wb, raw)
        delegate, vtable = blocks[0x1030000d]
        assert d.call(d.r32(vtable+0x18), delegate, desc, 0, ctx) == 0
        for global_gain in (1.0, 0.75, 1.25, 2.0, 2.6, 2.61, 4.0):
            d.u.mem_write(tuning+0x4c64, struct.pack('<f', global_gain))
            d.call(0x52306c, config, payload)
            d.call(0x5234fc, config, payload)
            reg_writes = mmio_call(0x419ce4, bytes(d.u.mem_read(packed+4, 0x20)))
            assert [(a, n) for a, n, v in reg_writes] == [(0x5d0+4*i, 4) for i in range(13)]
            expected = (C.c_uint32 * 13)()
            model.ccm((C.c_int32*9)(*matrix),
                      (C.c_int32*3)(*struct.unpack_from('<3i', raw, 0x10)),
                      global_gain, expected)
            actual = [v for a, n, v in reg_writes]
            assert actual == list(expected), (actual, list(expected), global_gain)
            if index < len(archived) and global_gain == 1.0:
                gains = struct.unpack_from('<3I', raw, 4)
                assert gains == (256, 256, 256)
                assert struct.unpack_from('<3i', raw, 0x10) == (0, 0, 0)
                for code, ptr in zip(gains, wb_inputs):
                    d.u.mem_write(ptr, struct.pack("<B3xi", 8, code))
                assert not d.call(0x527d20, wb_cfg, *wb_inputs, 0, 0, 0)
                assert bytes(d.u.mem_read(wb_words+4, 12)) == struct.pack("<6H", 128, 128, 128, 0, 0, 0)
                native_wb = (C.c_uint32 * 2)()
                model.wb_gain((C.c_uint32*3)(*gains), native_wb)
                paired_hash.update(bytes(native_wb) + bytes(expected))
                paired += 1
            words += 13
            q_modes.add(actual[-1])
            result_hash.update(bytes(expected))
            # The next gain case starts with a fresh intermediate config.
            assert d.call(d.r32(vtable+0x18), delegate, desc, 0, ctx) == 0

    return {"ccm": {"archived": len(archived), "synthetic": len(extra),
                    "compared_bytes": 4*words, "q_selectors": sorted(q_modes),
                    "mmio_sha256": result_hash.hexdigest()},
            "archived_wb_ccm_pair": {"cases": paired, "packed_bytes": paired * (8 + 52),
                                    "global_gain": 1.0,
                                    "packed_sha256": paired_hash.hexdigest(),
                                    "plain_column_scaling_failures": diagonal_model_failures},
            "la": {"banks": 2, "table_words_per_bank": 64,
                   "mmio_writes_per_bank": 68, "settings_roundtrip_bytes": 2*len(curve),
                   "settings_packet_sha256": la_hash.hexdigest(),
                   "commands": {"config": 42, "update": 114}},
            "gamma_0x71": {"banks": 2, "mmio_writes_per_update": gamma_writes_per_update,
                           "metadata_bytes_per_update": len(gamma_tail)},
            "wb_q7": {"cases": wb_cases, "compared_bytes": 12*wb_cases,
                      "packet_sha256": wb_hash.hexdigest(),
                    "clark_wb_words_sha256": clark_wb_hash.hexdigest()},
            "live_cac_wb": {"command": 0x75, "cases": live_cases},
            "cac_wb_mmio": {"entry": "0x424e54", "compared_bytes": 4*len(cac_expected)},
            "isp_sha256": sha256(IMAGE.read_bytes()).hexdigest()}


if __name__ == "__main__":
    print(json.dumps(replay(), indent=2))
