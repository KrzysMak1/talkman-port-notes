"""Replay the actual WinCore window producers, including their getters."""
import ctypes as C
import json
import struct
from replay import OUT, CORE, Core, hook, ret
from eis_replay import PE, sha


def run():
    lib = C.CDLL(str(OUT / 'build/libtalkman_wineis.so'))
    bounds = C.c_uint64 * 4
    lib.wineis_bounds.argtypes = [C.c_uint64, C.c_uint32, C.c_float,
                                  C.c_uint64, C.POINTER(C.c_uint64)]
    pe = PE(CORE)
    core = Core()
    u = core.u
    obj, out, extra, exposure = (core.alloc(n) for n in (0x14300, 16, 8, 4))
    hook(u, 0x426700, lambda *_: ret(u))
    assert struct.unpack('<3I', pe.b[0x1e5fe4:0x1e5ff0]) == (0x438305, 0x438359, 0x4383e9)
    results = []
    prev = 0
    base = 5_000_000_000
    for frame, (offset, fps, et) in enumerate((
        (0, 30, .01), (33_333_333, 30, .0167), (66_666_666, 30, .033),
        (100_000_000, 30, .002), (104_000_000, 60, .016),
        (150_000_000, 24, .007123456), (180_000_000, 30, .0),
    ), 101):
        ts = base + offset
        u.mem_write(obj + 8 + 0x34c8, struct.pack('<f', et))
        assert core.call(0x430e34, obj + 8, frame, ts & 0xffffffff, ts >> 32, fps) == 0
        reference = []
        for address in (0x438358, 0x4383e8):
            assert core.call(address, obj, frame, out, extra, exposure) == 0
            reference.extend(struct.unpack('<2Q', u.mem_read(out, 16)))
            assert bytes(u.mem_read(exposure, 4)) == struct.pack('<f', et)
            assert core.call(address, obj, frame - 1, out, extra, exposure) == 39
        actual = bounds()
        assert lib.wineis_bounds(ts, fps, et, prev, actual) == 0
        assert bytes(actual) == struct.pack('<4Q', *reference), (list(actual), reference)
        prev = actual[3]
        results.append(dict(frame=frame, fps=fps, et=et, reference=reference, input_ns=ts))
    print(json.dumps(dict(sha256=sha(pe.b), cases=results), indent=2))


if __name__ == '__main__':
    run()
