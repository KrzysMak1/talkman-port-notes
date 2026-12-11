"""Replay original Windows tuning and compare unchanged bytes to local fixtures."""
import hashlib
import json
from pathlib import Path
import struct
import sys

from replay_clark import WORK, LIB
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0, UC_ARM_REG_R1

GAMMA = WORK / "camera-parity-20261113/gamma"
sys.path[:0] = [str(GAMMA), str(WORK / "windows-rear-camera-20261030/parser-port"),
                str(WORK / "camera-re-20261129/r01")]
from decode import DCC, parse_dcc, hardware_subblocks
from detail_oracle import GAINS, EXPOSURES
from dump_parameters import ParameterDecoder
from icaros_decoder import Icaros
from unicorn.arm_const import UC_ARM_REG_S0


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def kernel_dcc():
    path = DCC / "0AEACA05.dcc"
    raw = path.read_bytes()
    origin, block = parse_dcc(raw)[6]
    d = ParameterDecoder()
    src = d.alloc(len(block))
    d.u.mem_write(src, block)
    obj = d.alloc(0x75c)
    assert d.call(0x465eb4, obj, 6) == obj
    assert d.call(0x4d0814, obj, src, len(block), obj) == 0
    component = obj + 0x3b0
    d.w32(component + 4, d.writer)
    assert d.call(0x460a18, component, obj, 0, 0) == 0
    expected = json.loads((WORK / "windows-rear-camera-20261030/parser-port/"
                           "complete-parameters-0006.json").read_text())
    prior = next(c["fields"] for c in expected["components"] if c["object_offset"] == "0x3b0")
    fields = {}
    for rec, ref in zip(d.records, prior, strict=True):
        assert rec["name"] == ref["name"]
        if "raw_hex" in rec:
            assert rec["raw_hex"] == ref["raw_hex"]
            key = bytes.fromhex(rec["raw_hex"])
            addresses = [hex(origin + pos) for pos in range(len(block)) if block.startswith(key, pos)]
            fields[rec["name"]] = dict(values=rec["values"], bytes=len(key),
                                      unique_file_offset=addresses[0] if len(addresses) == 1 else None)
        else:
            assert rec["value"] == ref["value"]
            fields[rec["name"]] = rec["value"]
    return d, dict(file=str(path.relative_to(WORK)), sha256=sha(raw), block=hex(origin),
                   bytes_equal=sum(f.get("bytes", 0) for f in fields.values() if isinstance(f, dict)),
                   subblocks=[x for x in hardware_subblocks(block, origin) if 0x0a <= x["type"] <= 0x0f],
                   fields=fields)


def core_copy_rows(d, data):
    """Windows WinCore queries a fixture Chromatix provider, then copies on ARM."""
    profile = d.alloc(len(data))
    d.u.mem_write(profile, data)
    config, provider, table = d.alloc(0x2600), d.alloc(4), d.alloc(12)
    d.w32(config+0x25b8, provider)
    d.w32(provider, table)
    stub = d.alloc(4)
    d.u.mem_write(stub, b"\x70\x47")
    d.w32(table+8, stub|1)

    def provider_interface(u, address, *_):
        if address == 0x43c27c:
            assert u.reg_read(UC_ARM_REG_R1) == provider
            target, value = u.reg_read(UC_ARM_REG_R0), provider
        else:
            assert u.reg_read(UC_ARM_REG_R0) == provider
            target, value = u.reg_read(UC_ARM_REG_R1), profile
        d.w32(target, value)
        u.reg_write(UC_ARM_REG_R0, 0)
        u.reg_write(UC_ARM_REG_PC, u.reg_read(UC_ARM_REG_LR))

    for addr in (0x43c27c, stub):
        d.u.hook_add(UC_HOOK_CODE, provider_interface, begin=addr, end=addr)
    out = d.alloc(0x99c)
    mapping = [(0x1448, 0x44, 200), (0x1510, 0x10c, 60),
               (0x1564, 0x16c, 0x400), (0x1964, 0x56c, 0x400),
               (0x1d80, 0x980, 8)]
    for i in range(6):
        assert d.call(0x508d24, config, i, out) == 0
        assert d.call(0x508e7c, config, i, out+0x168) == 0
        for src, dest, n in mapping:
            start = src + i*0x9b0
            assert d.u.mem_read(out+dest, n) == data[start:start+n], (i, hex(src))
    return dict(va=["0x508d24", "0x508e7c"], rows=6, mapping=mapping,
                compared_bytes=6*sum(n for _, _, n in mapping))


def kernel_profile(d):
    path = WORK / "local-resources/extracted/windows-camera-dsp/qccamrearsensor_primarySMIApp8992.sys"
    p = path.read_bytes()
    profile = p[0x47aa8:0x502f4]
    for peer in ("qccamfrontsensor_secondarySMIApp8992.sys", "qccamsensor_tertiarySMIApp8992.sys"):
        assert (path.parent / peer).read_bytes()[0x47aa8:0x502f4] == profile
    assert struct.unpack_from("<I", p, 0x1a38)[0] == 0x449ca8
    rows = []
    for i in range(6):
        a = 0x13f4 + i * 0x9b0
        w = 0x6fc0 + i * 0xe0
        rows.append(dict(asf_file_offset=hex(0x47aa8+a), asf_trigger=struct.unpack_from("<2f", profile, a),
                         kernels_sha256=sha(profile[a+0x54:a+0x13a]),
                         gain_lut_sha256=sha(profile[a+0x470:a+0x570]),
                         soft_lut_sha256=sha(profile[a+0x570:a+0x670]),
                         clamp=struct.unpack_from("<2i", profile, a+0x98c),
                         wnr_file_offset=hex(0x47aa8+w), wnr_trigger=struct.unpack_from("<2f", profile, w),
                         y=struct.unpack_from("<4f", profile, w+0x20),
                         cb=struct.unpack_from("<4f", profile, w+0x40),
                         cr=struct.unpack_from("<4f", profile, w+0x60)))
    trig = d.alloc(48)
    idx, mix = d.alloc(4), d.alloc(4)
    pairs = [value for row in rows for value in row["asf_trigger"]]
    d.u.mem_write(trig, struct.pack("<12f", *pairs))
    replay = []
    for gain in (1., 1.5, 2., 3., 4., 6., 8., 16., 32., 64.):
        d.u.reg_write(UC_ARM_REG_S0, struct.unpack("<I", struct.pack("<f", gain))[0])
        status = d.call(0x503a7c, trig, 12, idx, mix)
        index = d.r32(idx)
        value, = struct.unpack("<f", d.u.mem_read(mix, 4))
        if status == 0:
            assert pairs[index] <= gain <= pairs[index+1]
        else:
            assert status == 0x27 and index == (0 if gain < pairs[0] else 11)
        replay.append(dict(gain=gain, result=status, interval_index=index, mix=value))
    return dict(file=str(path.relative_to(WORK)), offset="0x47aa8", va="0x449ca8",
                identical_bytes_three_sensors=len(profile), sha256=sha(profile),
                selector_va="0x503a7c", rows=rows, replay=replay, copy=core_copy_rows(d, profile))


def arc():
    result = {}
    for name in ("rear", "front"):
        d = Icaros()
        d.bind_math_runtime()
        path = LIB.parent / f"etc/camera/windows-{name}.dcc"
        raw = path.read_bytes()
        src, obj, dest = d.alloc(len(raw)), d.alloc(0x70), d.alloc(0x400)
        d.u.mem_write(src, raw)
        d.call(0x100ce0b4, obj)
        assert d.call(0x100ce52c, obj, src, len(raw), 0) == 0

        def invoke(va, size, args, constructor=None):
            d.u.mem_write(dest, b"\xa5" * 0x400)
            if constructor:
                d.call(constructor, dest)
            assert d.call(va, obj, *args, dest) == 0
            assert bytes(d.u.mem_read(dest+size, 0x400-size)) == b"\xa5" * (0x400-size)
            return bytes(d.u.mem_read(dest, size))

        sharp_noise = b"".join(
            invoke(0x100cebc4, 7, (ag, dg, exposure))
            for exposure in EXPOSURES for ag, dg in GAINS)
        sharp_noise += b"".join(invoke(0x100cee5c, 1, pair) for pair in GAINS)
        bm3d = b"".join(invoke(0x100cf448, 0x234, (EXPOSURES[i % 4], ag, dg,
                        384 if i % 2 else 256, flag, temperature & 0xffffffff, complexity), 0x10181db8)
                       for flag in (0, 1) for temperature in (-10, 20, 50) for complexity in (0, 1)
                       for i, (ag, dg) in enumerate(GAINS))
        assert sharp_noise == (GAMMA / f"{name}-icaros-sharpen-expected.bin").read_bytes()
        assert bm3d == (GAMMA / f"{name}-icaros-bm3d-expected.bin").read_bytes()
        split = {}
        for isp in (256, 1024, 2048):
            a = invoke(0x100cebc4, 7, (2048, 256, 15000))
            b = invoke(0x100cebc4, 7, (2048, isp, 15000))
            c = invoke(0x100cf448, 0x234, (15000, 2048, 256, isp, 0, 38, 0), 0x10181db8)
            split[isp] = dict(sharpen_sensor_gain=list(a), sharpen_folded_gain=list(b),
                              bm3d_sha256=sha(c))
        d.call(0x100ce120, obj)
        va = (0x100cebc4, 0x100cee5c, 0x100cf448)
        result[name] = dict(ddc_sha256=sha(raw), offsets={hex(v): hex(d.pe.get_offset_from_rva(v-d.base))
                            for v in va}, sharp_noise_bytes=len(sharp_noise), bm3d_bytes=len(bm3d), split=split)
    return result


if __name__ == "__main__":
    decoder, dcc = kernel_dcc()
    print(json.dumps(dict(dcc=dcc, kernel_profile=kernel_profile(decoder), arc=arc()), indent=2))
