"""Compare the C reconstruction with original Thumb code, all on the host."""
import ctypes as C
import json
import math
import random
import struct
import sys

from replay import OUT, CORE, Replay, windows
from eis_replay import PE, sha


class Sample(C.Structure):
    _fields_ = [('rate', C.c_int32 * 3), ('ns', C.c_uint64)]


class Window(C.Structure):
    _fields_ = [('start_ns', C.c_uint64), ('end_ns', C.c_uint64), ('count', C.c_uint32),
                ('samples', Sample * 15)]

    @classmethod
    def pack(cls, window):
        start, end, samples = window
        out = cls(start, end, len(samples))
        for i, (ns, *rate) in enumerate(samples):
            out.samples[i] = Sample((C.c_int32 * 3)(*rate), ns)
        return out


class State(C.Structure):
    _fields_ = [('output_width', C.c_uint32), ('output_height', C.c_uint32),
                ('input_width', C.c_uint32), ('input_height', C.c_uint32),
                ('virtual_margin', C.c_double), ('alpha', C.c_double), ('motion', C.c_double),
                ('bias', C.c_int32 * 3), ('orientation', C.c_double * 4),
                ('combined', C.c_double * 9), ('corner_x', C.c_double), ('corner_y', C.c_double),
                ('have_corners', C.c_int)]


class Result(C.Structure):
    _fields_ = [('matrix', C.c_float * 9), ('margin_x', C.c_double), ('margin_y', C.c_double),
                ('rs_integral', C.c_int32 * 3), ('frame_rotation', C.c_double * 4),
                ('stationary', C.c_int), ('narrowed', C.c_int), ('held', C.c_int)]


def generated(frame, count, mode):
    rng = random.Random(frame)
    for start, end, base in windows(frame, 0):
        step = base[1][0] - base[0][0]
        epoch = base[0][0]
        samples = []
        for i in range(count):
            if mode == 'still' or (mode == 'settle' and frame > 25):
                rate = [0, 0, 0]
            elif mode == 'pan':
                rate = [30000, -70000, 11500]
            else:
                rate = [rng.randint(-350000, 350000) for _ in range(3)]
            samples.append((epoch + i * step, *rate))
        yield (start, max(start + 1, samples[-1][0] - step // 7), samples)


def compare(lib, width, height, count, mode, virtual, alpha, frames):
    ref = Replay(width, height)
    ref.write(0x550, '<d', virtual)
    ref.write(0x540, '<f', alpha)
    state = State()
    assert lib.wineis_init(state, width, height, width * 11 // 10, height * 11 // 10, virtual) == 0
    exact = mismatched = close = zero_only = 0
    flags = [0, 0, 0]
    max_abs = [0.] * 9
    first = None
    peak = None
    for frame in frames:
        rs, dr = windows(frame, 70000) if mode == 'sine' else generated(frame, count, mode)
        status, original = ref.frame(frame, rs, dr)
        result = Result()
        actual_status = lib.wineis_frame(state, frame, alpha, Window.pack(rs), Window.pack(dr), result)
        assert actual_status == status, (mode, frame, status, actual_status)
        if status:
            continue
        flags = [a + b for a, b in zip(flags, (result.stationary, result.narrowed, result.held))]
        target = struct.unpack('<9f', original)
        differences = [abs(a - b) for a, b in zip(target, result.matrix)]
        if max(differences) > max(max_abs):
            peak = dict(frame=frame, original=target, actual=list(result.matrix))
        max_abs = list(map(max, zip(max_abs, differences)))
        if all(math.isclose(a, b, rel_tol=2e-6, abs_tol=2e-6)
               for a, b in zip(target, result.matrix)):
            close += 1
        if original == bytes(result.matrix):
            exact += 1
        else:
            mismatched += 1
            zero_only += target == tuple(result.matrix)
            if first is None:
                first = dict(frame=frame, original=target, actual=list(result.matrix),
                             alpha=[ref.read(0x198, '<d')[0], state.alpha],
                             motion=[ref.read(0x1a0, '<d')[0], state.motion],
                             bias=[ref.read(0x57c, '<3i'), list(state.bias)],
                             rs=list(result.rs_integral), q=list(result.frame_rotation),
                             flags=[result.stationary, result.narrowed, result.held])
    return dict(size=[width,height], mode=mode, count=count, virtual=virtual,
                alpha_input=alpha, exact=exact, close=close, mismatched=mismatched,
                max_abs=max_abs, signed_zero_only=zero_only, flags=flags, first_difference=first, peak_difference=peak)


def compare_missing(lib):
    ref = Replay(1920, 1080)
    state = State()
    assert lib.wineis_init(state, 1920, 1080, 2112, 1188, .025) == 0
    assert ref.read(0x550, '<d') == (.025,)
    rs, dr = windows(16, 5000)
    for index in (0, 1):
        inputs = [rs, dr]
        start, end, _ = inputs[index]
        inputs[index] = (start, end, [])
        before = bytes(state)
        result = Result()
        original, _ = ref.frame(16, *inputs)
        status = lib.wineis_frame(state, 16, 0, *map(Window.pack, inputs), result)
        assert original == status == 29 and bytes(state) == before
    return {'empty_rs': 29, 'empty_3dr': 29, 'state_preserved': True}


def main():
    lib = C.CDLL(str(OUT / 'build/libtalkman_wineis.so'))
    lib.wineis_init.argtypes = [C.POINTER(State)] + [C.c_uint32] * 4 + [C.c_double]
    lib.wineis_frame.argtypes = [C.POINTER(State), C.c_uint32, C.c_float,
                                 C.POINTER(Window), C.POINTER(Window), C.POINTER(Result)]
    cases = []
    for width, height in ((1920,1080), (1280,720)):
        for mode, count, virtual, alpha in (
            ('sine', 0, .025, 0), ('still', 8, 0, 0), ('pan', 8, 0, .1),
            ('settle', 10, .0167, 0), ('jitter', 15, .05, .3), ('jitter', 2, 0, .01), ('jitter', 1, .025, 0),
        ):
            cases.append(compare(lib, width, height, count, mode, virtual, alpha,
                                 range(0, 91)))
    pe = PE(CORE)
    print(json.dumps(dict(sha256=sha(pe.b), cases=cases, missing=compare_missing(lib)), indent=2))
    if '--diagnose' not in sys.argv:
        assert all(row['mismatched'] == row['signed_zero_only'] for row in cases)
        assert sum(row['exact'] for row in cases) > 400
        assert all(sum(row['flags'][i] for row in cases) > 0 for i in range(3))


if __name__ == '__main__':
    main()
