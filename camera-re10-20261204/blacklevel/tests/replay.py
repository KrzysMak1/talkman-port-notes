"""Re-run the existing original Windows and Clark oracles without writes to them."""
import contextlib
import json
from pathlib import Path
import struct
import sys

root = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(root / "camera-re5-20261130/tools"))
from replay_imaging import BIN, BlackLevel, bpc, decode_iq, load_elf
from unicorn import UC_HOOK_CODE, UC_HOOK_MEM_WRITE
from replay_pdaf import ret
import pefile


def windows_bpc_mmio(endpoints):
    oracle = BlackLevel().d
    path = root / "local-resources/extracted/windows-camera-audio/qccamisp8992.sys"
    pe = pefile.PE(str(path), fast_load=True)
    oracle.u.mem_write(pe.OPTIONAL_HEADER.ImageBase, pe.get_memory_mapped_image())
    mmio, obj, data = (oracle.alloc(n) for n in (0x1000, 0x800, 0x40))
    oracle.w32(obj + 0x44, mmio)
    writes = []

    def store(_emu, _access, address, size, value, _user):
        writes.append((address - mmio, size, value))

    oracle.u.hook_add(UC_HOOK_MEM_WRITE, store, begin=mmio, end=mmio + 0xfff)
    result = {}
    for mode in ("normal", "lowlight"):
        payload = struct.pack("<11H", 1, endpoints[f"{mode}_fmax"],
                              endpoints[f"{mode}_fmin"], *endpoints[f"{mode}_offsets"])
        oracle.u.mem_write(data, payload)
        writes.clear()
        oracle.call(0x419c70, obj, data)
        assert [x[:2] for x in writes] == [(offset, 4) for offset in range(0x444, 0x454, 4)]
        expected = 0x6020 if mode == "normal" else 0x4020
        assert [x[2] for x in writes] == [expected, 0x205002, 0x1405002, 0x5002]
        result[mode] = [f"0x{value:08x}" for _, _, value in writes]
    return result


def windows_cpp_capabilities():
    oracle = BlackLevel().d
    path = root / "local-resources/extracted/windows-camera-audio/qccamisp8992.sys"
    pe = pefile.PE(str(path), fast_load=True)
    oracle.u.mem_write(pe.OPTIONAL_HEADER.ImageBase, pe.get_memory_mapped_image())
    hw, reply = oracle.alloc(4), oracle.alloc(4)
    oracle.w32(0x4589ac, hw)
    oracle.u.hook_add(UC_HOOK_CODE, lambda emu, *_: ret(emu),
                       begin=0x407ec0, end=0x407ec0)
    result = {}
    for version, expected in ((0x50010000, "0101"), (0x50000000, "0101"),
                              (0x10000000, "0100"), (0x20000000, "0000")):
        oracle.w32(hw, version)
        oracle.u.mem_write(reply, b"\xa5" * 4)
        assert oracle.call(0x4128b4, reply) == 0
        actual = bytes(oracle.u.mem_read(reply, 4)).hex()
        assert actual == expected + "a5a5"
        result[hex(version)] = actual
    return result


def clark_initial_linear():
    oracle = BlackLevel().d
    library_base = 0x62000000
    load_elf(oracle, root / "camera-lsc-20261105/original/libmmcamera_isp_linearization40.so", library_base)
    source = (BIN / "libchromatix_mot_imx230_common.so").read_bytes()
    curves = source[0x3004 + 0xbc4:0x3004 + 0xbc4 + 288]
    private, arg = oracle.alloc(0x2000), oracle.alloc(len(curves))
    # Resolve the original library's internal Thumb symbols as the ELF loader does.
    for offset, target in ((0x7178, 0x2a39), (0x6fdc, 0x1621), (0x6fe0, 0x2a39)):
        oracle.w32(library_base + offset, library_base + target)
    assert oracle.call(library_base + 0x294c, private) == 1
    def pack(curve_bytes):
        oracle.u.mem_write(arg, curve_bytes)
        assert oracle.call(library_base + 0x1dd4, private, arg) == 1
        packed = bytes(oracle.u.mem_read(private, 0xe4))
        knees = struct.unpack_from("<16I", packed, 0xa4)
        return {"first_knee_isp12": [(word >> 16) & 0xfff for word in knees[::4]],
                "knee_words": [f"0x{value:08x}" for value in knees]}

    result = pack(curves)
    assert result["first_knee_isp12"] == [256] * 4
    result["chromatix_payload_file_offset"] = "0x3bc8"
    result["windows_curves_packed"] = {}
    win = BlackLevel()
    for gain, expected in ((256, 256), (2048, 260)):
        reference = win.frame(gain, 256)
        built = pack(b"".join(bytes.fromhex(c["raw_hex"]) for c in reference["curves"]))
        assert built["first_knee_isp12"] == [expected] * 4
        result["windows_curves_packed"][str(gain)] = built
    return result


with contextlib.redirect_stdout(sys.stderr):
    tuning = decode_iq()
    bpc_result = bpc()
    reference = json.loads((root / "camera-lsc-20261105/original-blacklevel-fixtures.json").read_text())
    cases = []
    for front in (False, True):
        oracle = BlackLevel(front)
        for expected in reference:
            if expected["sensor"] != front:
                continue
            got = oracle.frame(expected["analog_q8"], expected["digital_q8"])
            assert got == expected
            cases.append({key: value for key, value in got.items() if key != "curves"})
            cases[-1]["first_knee_isp12"] = [c["knees"][0] for c in got["curves"]]

old = json.loads((root / "camera-re5-20261130/evidence/imaging-replay.json").read_text())
assert bpc_result == old["hardware_bpc"]
assert tuning == old["dcc"]
print(json.dumps({"windows_cpp_capabilities": windows_cpp_capabilities(),
                  "windows_bpc_mmio": windows_bpc_mmio(bpc_result["windows"]),
                  "clark_initial_linear": clark_initial_linear(),
                  "linearization_curves_matched": 4 * len(cases),
                  "cases": cases, "bpc": bpc_result, "dcc": tuning}, indent=2))
