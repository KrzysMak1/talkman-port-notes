"""Exercise the ISP routine and compiled F11 HAL selection without Android services."""
from ctypes import CDLL, POINTER, byref, c_uint64, c_uint32, c_int64
import ctypes
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
import tempfile

stage = Path(__file__).resolve().parent
sys.path.insert(0, str(stage.parents[2] / 'neon-tuning/N5-worker-zsl/tests'))
from test_zsl_unicorn_and_pixels import build_zsl_shared_lib, run_unicorn_zsl, hal3


def compare(tmp):
    select = CDLL(str(build_zsl_shared_lib(tmp))).bridge_select
    select.argtypes = [POINTER(c_uint64), c_uint32, c_int64, c_uint32, POINTER(c_uint64)]
    count = 0
    base = 2**32 - 200000
    for length in range(1, 9):
        ts = [base + i * 400000 for i in range(length)]
        for target in range(base-200000, ts[-1]+200001, 200000):
            for lag in (0, 50, 100, 200):
                # qccamisp receives the already adjusted target. Only Android converts ns.
                diff = c_uint64()
                trigger = (target + lag * 10000) * 100 + 99
                got = select((c_uint64 * length)(*ts), length, trigger, lag, byref(diff))
                ref = run_unicorn_zsl(ts, target)
                want = min(range(length), key=lambda i: (abs(ts[i]-target), -i))
                assert got == ref == want and diff.value == abs(ts[want]-target)
                count += 1
    print('PASS ISP vs header', count, 'strictly increasing, ties, crossing 2^32')
    for offsets, expected in [([0, 0, 100], (1, 1)), ([0, 0, 0], (1, 1)),
                              ([-100, 0, 0], (1, 1))]:
        dup = [base+i for i in offsets]
        got = select((c_uint64*3)(*dup), 3, base*100, 0, None)
        win = run_unicorn_zsl(dup, base)
        print('DIFF' if got != win else 'CONTROL', offsets, 'F11', got, 'Windows', win)
        assert (got, win) == expected


def exercise_hal(tmp):
    src = (hal3 / 'talkman_arc_hal.cpp').read_bytes()
    print('HAL source', sha256(src).hexdigest())
    import test_zsl_unicorn_and_pixels as n
    from fixtures import other
    files = {}
    other(n.scene, files, {}, n.work, n.vendor, 'A')
    raw = files[b'packet'][56:]
    (tmp/'raw').write_bytes(raw)
    packed = ctypes.create_string_buffer(6680*3744)
    pack = CDLL(str(tmp/'libzsl_bridge.so')).bridge_pack_mipi10
    pack.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_uint32, ctypes.c_uint32]
    pack(raw, packed, 5344, 3744, 6680)
    (tmp/'mipi').write_bytes(packed.raw)
    exe = tmp / 'probe'
    subprocess.run(['g++', '-std=c++14', '-Wall', '-Wextra', '-Werror', '-pthread',
                    '-fsanitize=address,undefined', '-fno-sanitize-recover=all', '-no-pie',
                    '-I', hal3, '-I', stage/'stubs', stage/'selection.cpp',
                    '-Wl,--wrap=sendto', '-o', exe], check=True)
    subprocess.run([exe, tmp/'mipi', tmp/'raw'], check=True)


with tempfile.TemporaryDirectory(dir=stage) as directory:
    compare(Path(directory))
    exercise_hal(Path(directory))
