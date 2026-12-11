"""Decode local DFC records and replay the original Windows flash ABIs offline."""
import hashlib
import json
from pathlib import Path
import struct
import sys

work = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(work / "windows-rear-camera-20261030/pythonlib"), str(work / "camera-resume-20261104/nvm")]
from primary_runtime import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R5, UC_ARM_REG_R6, UC_ARM_REG_SP

extracted = work / "local-resources/extracted"
flash = extracted / "windows-camera-flash"
audio = extracted / "windows-camera-audio"


def decode_dfc(path):
    data = path.read_bytes()
    version, size, count = struct.unpack_from("<BHB", data)
    assert version == 1 and size == len(data)
    sections = []
    offset = 4
    rebuilt = bytearray(struct.pack("<BHB", version, size, count))
    for _ in range(count):
        tag, length, revision = struct.unpack_from("<BHB", data, offset)
        payload = data[offset + 4:offset + length]
        assert length >= 4 and len(payload) == length - 4
        fields = {}
        if tag == 0:
            fields = dict(zip(("year", "month", "day"), struct.unpack("<HBB", payload)))
        elif tag == 1:
            fields["label"] = payload.rstrip(b"\0").decode("ascii")
        elif tag == 2:
            fields["u32"] = struct.unpack("<I", payload)[0]
        elif tag == 3:
            fields["header"] = list(payload[:13])
            fields["u16_words"] = list(struct.unpack("<400H", payload[13:]))
        elif tag == 5:
            a = struct.unpack("<202H", payload)
            assert a[:100] == a[100:200]
            fields["identical_u16_tables"] = list(a[:100])
            fields["tail_u16"] = a[200:]
        elif tag == 7:
            fields["first_two_u16"] = struct.unpack_from("<2H", payload)
            fields["two_records_u32_u16_u16_u32"] = [
                struct.unpack_from("<IHHI", payload, 4 + 12 * i) for i in range(2)
            ]
            fields["tail_u16"] = struct.unpack_from("<5H", payload, 28)
        else:
            fields["u16_words"] = struct.unpack(f"<{len(payload)//2}H", payload)
        sections.append(dict(offset=hex(offset), tag=tag, length=length, revision=revision, **fields))
        rebuilt.extend(struct.pack("<BHB", tag, length, revision))
        if tag == 0:
            rebuilt.extend(struct.pack("<HBB", fields["year"], fields["month"], fields["day"]))
        elif tag == 1:
            rebuilt.extend(fields["label"].encode("ascii") + b"\0")
        elif tag == 2:
            rebuilt.extend(struct.pack("<I", fields["u32"]))
        elif tag == 3:
            rebuilt.extend(bytes(fields["header"]))
            rebuilt.extend(struct.pack("<400H", *fields["u16_words"]))
        elif tag == 5:
            rebuilt.extend(struct.pack("<202H", *(fields["identical_u16_tables"] * 2), *fields["tail_u16"]))
        elif tag == 7:
            rebuilt.extend(struct.pack("<2H", *fields["first_two_u16"]))
            for row in fields["two_records_u32_u16_u16_u32"]:
                rebuilt.extend(struct.pack("<IHHI", *row))
            rebuilt.extend(struct.pack("<5H", *fields["tail_u16"]))
        else:
            rebuilt.extend(struct.pack(f"<{len(fields['u16_words'])}H", *fields["u16_words"]))
        offset += length
    assert offset == size and rebuilt == data
    return dict(bytes=size, sha256=hashlib.sha256(data).hexdigest(), byte_roundtrip=True, sections=sections)


def stub(d, address, callback=None, status=0):
    def invoke(u, *_):
        if callback is not None:
            callback(u)
        u.reg_write(UC_ARM_REG_R0, status)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))
    d.u.hook_add(UC_HOOK_CODE, invoke, begin=address, end=address)


def core_transfer():
    d = Decoder(audio / "qccamcore8992.sys")
    obj, result, driver, table = [d.alloc(n) for n in (0x500, 0xc00, 4, 0x6ec)]
    d.u.reg_write(UC_ARM_REG_SP, d.stack + 0xff000)
    d.w32(obj + 0x10, driver)
    d.w32(driver, table)
    d.w32(table + 0x6e8, d.stop + 0x101)
    stub(d, 0x426700)
    payloads = []
    for state, power, pulse, high, assist, index in ((0, 0, 0, 0, 0, 0), (2, 10, 80000, 0, 1, 1),
                                                     (2, 14, 40000, 1, 0, 2), (3, 100, 10000, 1, 0, 0)):
        d.u.mem_write(result + 0x2c, struct.pack("<IB3xIBB", state, power, pulse, high, index))
        d.u.mem_write(result + 0xb55, bytes([assist]))
        d.u.reg_write(UC_ARM_REG_R5, obj)
        d.u.reg_write(UC_ARM_REG_R6, result)
        d.u.mem_write(obj + 0x31c, bytes(16))
        # Stop on the dispatch target and inspect the real outgoing bytes.
        d.u.emu_start(0x5399bb, d.stop + 0x100, count=200)
        assert d.u.reg_read(UC_ARM_REG_PC) == d.stop + 0x100
        assert d.u.reg_read(UC_ARM_REG_R0) == driver and d.u.reg_read(UC_ARM_REG_R1) == obj + 0x31c
        block = bytes(d.u.mem_read(obj + 0x31c, 16))
        assert block == struct.pack("<IB3xIBBBx", state, power, pulse, high, assist, index)
        payloads.append(block.hex())
    return payloads


def pulse_validation():
    d = Decoder(flash / "qccamflash8992.sys")
    args = d.alloc(20)
    stub(d, 0x403930)
    rows = []
    for state, mode, power, pulse, wanted in (
            (0, 1, 10, 999, (1, 1000)), (1, 1, 10, 80000, (0, 80000)),
            (0, 2, 100, -1, (1, 80000)), (1, 2, 100, 10000, (1, 14000)),
            (2, 2, 100, 80000, (1, 79000)), (1, 3, 14, 79999, (1, 44000)),
            (2, 3, 100, 70000, (1, 40000)), (2, 3, 101, 10000, (0, 10000))):
        d.u.mem_write(args, struct.pack("<5i", state, mode, 0, power, pulse))
        ret = d.call(0x40756c, args)
        actual = ret, struct.unpack("<i", d.u.mem_read(args + 16, 4))[0]
        assert actual == wanted, (state, mode, power, pulse, actual)
        rows.append(dict(state=state, mode=mode, power=power, input_us=pulse, accepted=ret, output_us=actual[1]))
    return rows


def avs_completion():
    d = Decoder(audio / "qccamavs8992.sys")
    obj = d.alloc(0xac0)
    signal = []
    stub(d, 0x42b974)
    stub(d, 0x42bbb8, status=123456)
    event = d.stop + 0x100
    d.w32(0x4401a0, event | 1)
    stub(d, event, lambda u: signal.append(u.reg_read(UC_ARM_REG_R0) - obj))
    outputs = []
    for before in (0, 1):
        signal.clear()
        d.u.mem_write(obj + 0x1f0, bytes([0, before]))
        d.call(0x4a7630, obj)
        after = list(d.u.mem_read(obj + 0x1f0, 2))
        assert after == [before, 0] and signal == ([0x6c4] if before else [])
        assert d.r32(obj + 0xab8) == 123456
        outputs.append(dict(in_progress=before, complete=after[0], after_in_progress=after[1], signalled=list(signal)))
    pin, table = d.alloc(0x178), d.alloc(0x84)
    resumed = []
    d.w32(obj, table)
    d.w32(obj + 0x34, pin)
    d.w32(pin + 0x84, 42)
    d.w32(table + 0x80, (d.stop + 0x120) | 1)
    stub(d, d.stop + 0x120, lambda u: resumed.append(u.reg_read(UC_ARM_REG_R1)))
    d.u.mem_write(obj + 0x1f0, b"\x01")
    assert d.call(0x4a98f0, obj) == 0
    assert resumed == [42] and d.u.mem_read(obj + 0x1f0, 1) == b"\0"
    return dict(on_complete=outputs, single_still_resumed=resumed)


def thermal_and_module():
    d = Decoder(flash / "qccamflash8992.sys")
    state = 0x444760
    args = d.alloc(20)
    tick = [0]
    load = []
    def time_stub(u):
        u.mem_write(u.reg_read(UC_ARM_REG_R0), struct.pack("<Q", tick[0]))
    def log(u):
        if u.reg_read(UC_ARM_REG_R1) == 0x433b10:
            load.append(u.reg_read(UC_ARM_REG_R2))
    stub(d, 0x406814, time_stub, status=1)
    stub(d, 0x403930, log)
    for now, flash_mode, weighted_duration, expected in ((1_000_000, 2, 132, 1_320_000),
                                                        (1_500_000, 3, 132, 2_140_000),
                                                        (4_000_000, 2, 132, 1_320_000)):
        tick[0] = now
        d.w32(args + 8, flash_mode)
        assert d.call(0x406b1c, args, weighted_duration, 10_000) == 1
        assert struct.unpack("<Q", d.u.mem_read(state + 8, 8))[0] == expected
        assert load[-1] == expected
    # Simulate the module storage reads used by the original PMIC ID formatter.
    module = [7]
    def storage(u):
        parameter = u.reg_read(UC_ARM_REG_R1)
        assert parameter in (0x28, 0xb)
        u.mem_write(u.reg_read(UC_ARM_REG_R2), bytes([1 if parameter == 0x28 else module[0]]))
    stub(d, 0x406c9c, storage, status=1)
    names = {}
    for design, expected in ((3, "FE000500"), (5, "FE000500"), (6, "FE000600"), (7, "FE000700")):
        module[0] = design
        assert d.call(0x40b9cc) == 1
        names[design] = d.string(0x444b4c).decode("ascii")
        assert names[design] == expected
    codes = []
    stub(d, 0x40bce0, lambda u: codes.append(u.reg_read(UC_ARM_REG_R1)), status=1)
    for entry in (0x40bc34, 0x40bb24, 0x40bbc8, 0x40bb70):
        stub(d, entry, status=1)
    pmic_current_codes = {}
    for design, mode, expected in ((7, 2, 42), (7, 3, 79), (6, 2, 23), (3, 2, 3)):
        module[0] = design
        for power in (10, 100):
            d.w32(args + 4, mode)
            d.w32(args + 12, power)
            assert d.call(0x40bdfc, args) == 1 and codes[-1] == expected
        pmic_current_codes[f"{design}/{mode}"] = expected
    return dict(replay_heatload_100ns=load, pmic_filename_stem=names, pmic_config_current_code=pmic_current_codes)


print(json.dumps(dict(
    dfc={name: decode_dfc(flash / name) for name in ("06002000.dfc", "FE000700.dfc")},
    driver_slot_6e8=core_transfer(), pulse_validator_40756c=pulse_validation(),
    avs_preflash=avs_completion(), thermal_and_module=thermal_and_module()), indent=2))
