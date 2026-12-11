#!/usr/bin/env python3
"""Replay WinCore using synthetic BG and locally captured AEC requests."""
from collections import Counter
import importlib.util
import json
from pathlib import Path
import struct
import sys

from extract_axis import WORK, donors
R8 = WORK / "camera-re8-20261203/toneidx"
sys.path.insert(0, str(R8 / "tools"))
spec = importlib.util.spec_from_file_location("tone_re8", R8 / "tools/replay.py")
prior = importlib.util.module_from_spec(spec)
spec.loader.exec_module(prior)
from disasm import STARTS
from bisect import bisect_right
from emulate_dcc import Decoder
from unicorn import UC_HOOK_CODE
from unicorn import arm_const as arm

GAINS = (256, 460, 461, 462, 2048, 4095, 4096, 4097, 8192, 16384, 32768, 32456)
LEVELS = (0, 1, 12, 49, 50, 51, 79, 156, 254, 255)


def u32(data, offset):
    return struct.unpack_from("<I", data, offset)[0]


def fnv(data):
    value = 2166136261
    for byte in data:
        value = ((value ^ byte) * 16777619) & 0xffffffff
    return f"{value:08x}"


def map_row(table, gain, lines):
    target = gain * lines
    costs = [abs(g * n - target) for g, n in table]
    cost = min(costs)
    exact = [i for i, pair in enumerate(table) if pair == (gain, lines)]
    return exact[0] if exact else costs.index(cost), cost, costs.count(cost)


def fixture(level):
    counts, sums = [[] for _ in range(4)], [[] for _ in range(4)]
    for c in range(4):
        for i in range(3072):
            count = 0 if i % 37 == c else 16 - ((i + c) % 4)
            measured = max(0, min(255, level + (i % 7) - 3 + c * 6))
            counts[c].append(count)
            sums[c].append(count * measured)
    return 8, 8, sums, counts


def archive(q):
    base = 160 + 48
    h, v, _, _, pixels, rh, rw = struct.unpack_from("<7I", q, base)
    assert (h, v) == (64, 48) and pixels == rw * rh
    grid = [struct.unpack_from("<3072I", q, base + 36 + i * 3888 * 4) for i in range(8)]
    return rw, rh, grid[:4], grid[4:]


def grid_reference(width, height, sums, counts):
    capacity = width * height * 3
    output = []
    for y in range(16):
        for x in range(16):
            indices = [64 * (3 * y + j) + 4 * x + i for j in range(3) for i in range(4)]
            channels = []
            for s, n in zip(sums, counts):
                amount, total = sum(n[i] for i in indices), sum(s[i] for i in indices)
                absent = max(0, capacity - amount)
                channels.append((total + 255 * absent) // max(1, amount + absent))
            red, blue, gr, gb = channels
            output.append((612 * red + 1202 * ((gr + gb) // 2) + 233 * blue) >> 11)
    return output


def archived_inputs(profile, paths):
    if not paths:
        path = WORK / "camera-original-aec-actuation-20261108" / f"requests-{profile}.bin"
        paths = [path]
    recorded = []
    for path in paths:
        raw = path.read_bytes()
        if len(raw) == 128760 + 280:
            if (u32(raw, 4) != 1 or u32(raw, 96) or u32(raw, 100) or
                    u32(raw, 112) != 2 or u32(raw, 120) or u32(raw, 128760 + 12)):
                continue
            raw = raw[:128760]
        assert len(raw) % 128760 == 0, path
        for pos in range(0, len(raw), 128760):
            q = raw[pos:pos + 128760]
            assert u32(q, 0) == 0x31454157
            if u32(q, 12) != profile:
                continue
            frame = u32(q, 172)
            analog, digital = u32(q, 180), u32(q, 184)
            clock = struct.unpack_from("<3I", q, 56)
            exposure = u32(q, 176)
            program = u32(q, 112) == 2
            lines = (u32(q, 116) << u32(q, 120)) if program else (
                exposure * clock[1] + clock[0] * 500000) // (clock[0] * 1000000)
            meta = dict(clock=clock, exposure_us=exposure, requested_q8=u32(q, 132),
                        program_present=program, epoch=struct.unpack_from("<Q", q, 24)[0],
                        queued_us=struct.unpack_from("<Q", q, 40)[0], generation=u32(q, 20),
                        session=u32(q, 16), source=path.name)
            recorded.append((frame, analog * digital >> 8, lines, archive(q), meta))
    yield from sorted(recorded, key=lambda row: row[-1]["queued_us"])


def fps_limits(chroma):
    d = Decoder()
    qc, storage = d.alloc(0x9000), d.alloc(394 * 8)
    d.u.mem_write(0x600008, b"\x02")  # same memcpy dispatcher as the installed mapper
    d.u.mem_write(qc + 0x7e0, chroma[0x7e2c:0x7e2c + 0x15ec])
    d.w32(qc + 0x2a4, storage)
    d.w32(qc + 0x2ac, 394)
    d.w32(qc + 0x2d4, struct.unpack_from("<H", chroma, 0x7e36)[0])
    d.w32(qc + 0x3388, 30 * 256)
    # This experiment measures the row limit before the downstream update.
    d.u.hook_add(UC_HOOK_CODE, prior.ignore_log, begin=0x6498f4, end=0x6498f4)
    results = []
    for first, second, expected in ((7680, 7680, 308), (7680, 3840, 394), (3840, 3840, 394)):
        assert d.call(0x649410, qc, first, second) == 1
        limit = d.r32(qc + 0x2a8)
        assert limit == expected
        assert bytes(d.u.mem_read(storage, 394 * 8)) == chroma[0x7e38:0x7e38 + 394 * 8]
        results.append(dict(fps_args_q8=(first, second), active_rows=limit))
    return results



class WorkerAdapter:
    """Load the compiled ARM32 wrapper beside the re8 WinCore Unicorn image."""

    def __init__(self):
        raw = (Path(__file__).resolve().parents[1] / "build/tone_arm.elf").read_bytes()
        assert raw[:6] == b"\x7fELF\x01\x01"
        self.entry, phoff = struct.unpack_from("<II", raw, 24)
        phsize, phnum = struct.unpack_from("<HH", raw, 42)
        self.d = Decoder()
        for i in range(phnum):
            kind, off, va, _, size, memsz = struct.unpack_from("<6I", raw, phoff + i * phsize)
            if kind == 1:
                floor = va & ~4095
                self.d.u.mem_map(floor, ((va - floor + memsz + 4095) & ~4095))
                if size:
                    self.d.u.mem_write(va, raw[off:off + size])
        self.request = self.d.alloc(128760)
        self.inputs, self.result = [], []
        self.d.u.hook_add(UC_HOOK_CODE, self.read_input, begin=0x64054c, end=0x64054c)
        self.d.u.hook_add(UC_HOOK_CODE, self.read_result, begin=0x6406ca, end=0x6406ca)

    def read_input(self, u, address, size, arg):
        qc = u.reg_read(arm.UC_ARM_REG_R0)
        self.inputs.append((qc, self.d.r32(qc + 0x7a4),
                            self.d.r32(qc + 0xb8),
                            bytes(u.mem_read(qc + 0x8144, 1024))))

    def read_result(self, u, address, size, arg):
        self.result.append(u.reg_read(arm.UC_ARM_REG_S16))

    def run(self, profile, frame, gain, lines, grid, epoch, mask=3):
        q = bytearray(128760)
        struct.pack_into("<6I", q, 0, 0x31454157, 1, frame, profile, 0x10000, 1)
        struct.pack_into("<Q", q, 24, epoch)
        struct.pack_into("<4I", q, 112, 2, lines, 0, lines + 20)
        struct.pack_into("<4I", q, 172, frame, 1, gain, 256)
        w, h, sums, counts = grid
        struct.pack_into("<7I", q, 208, 64, 48, 0, 0, w * h, h, w)
        for i, array in enumerate(sums + counts):
            struct.pack_into("<3072I", q, 244 + i * 3888 * 4, *array)
        self.inputs.clear()
        self.result.clear()
        self.d.u.mem_write(self.request, bytes(q))
        self.d.call(self.entry, self.request, mask)
        if mask != 3:
            assert not self.inputs and not self.result
            return
        assert len(self.inputs) == len(self.result) == 2


def replay(profile, chroma, paths):
    table = list(struct.iter_unpack("<H2xI", chroma[0x7e38:0x7e38 + 394 * 8]))
    d = Decoder()
    qc, desc, prop, blob = [d.alloc(n) for n in (0x9000, 0x80, 0x80, 0x1200)]
    channels = [d.alloc(3072 * 4) for _ in range(8)]
    inputs = []
    for i in range(36):
        f = 100 + i + int(i >= 24) * 2
        gain, lines = GAINS[i % len(GAINS)], 1 + (i * 97) % 3312
        inputs.append((f, gain, lines, fixture(LEVELS[i % len(LEVELS)]), None))
    inputs.extend(archived_inputs(profile, paths))
    adapter = WorkerAdapter()
    rows, history = [], []
    adapter_epoch = 1
    last_frame = last_epoch = 0
    before_imports = d.stats.copy()
    for i, (frame, gain, lines, grid, captured) in enumerate(inputs):
        epoch = (captured["epoch"], captured["session"], captured["generation"], captured["clock"]) if captured else 0
        if i == 0:
            for mask in (0, 1, 2):
                adapter.run(profile, frame, gain, lines, grid, adapter_epoch, mask)
        if epoch != last_epoch:
            adapter_epoch += 1
        if frame <= last_frame or frame - last_frame != 1 or epoch != last_epoch:
            d.w32(qc + 0xb8, 0)
            history.clear()
        last_frame, last_epoch = frame, epoch
        w, h, sums, counts = grid
        d.u.mem_write(desc, struct.pack("<4I", 64, 48, w, h))
        for slot, clark in enumerate((0, 2, 1, 3)):
            for kind, array in enumerate((sums, counts)):
                ptr = channels[slot * 2 + kind]
                d.u.mem_write(ptr, struct.pack("<3072I", *array[clark]))
                d.w32(desc + 0x24 + slot * 16 + kind * 4, ptr)
        assert d.call(0x63c9e8, qc + 0x8144, qc + 0x8544, desc, 256) == 1
        data = bytes(d.u.mem_read(qc + 0x8144, 1024))
        values = struct.unpack("<256I", data)
        expected = grid_reference(*grid)
        assert list(values) == expected, (profile, i, [(a, b) for a, b in zip(values, expected) if a != b][:5])
        index, error, ties = map_row(table, gain, lines)
        old_header = d.r32(qc + 0xb8)
        lux_now, _, _ = prior.index_case(d, qc, values=values, target=50, exp=index)
        d.w32(qc + 0xb8, old_header)
        head, _, amount = struct.unpack("<BBH", d.u.mem_read(qc + 0xb8, 4))
        ring = tuple(struct.unpack("<II", d.u.mem_read(qc + 0x18 + 16 * j, 8)) for j in range(amount))
        assert amount == len(history)
        eligible = [(f, ix) for f, ix in history if f <= (frame - 3) & 0xffffffff]
        stamp, base = eligible[-1] if eligible else (0, index)
        delayed, expected_base, mean = prior.index_case(d, qc, values=values, target=50, exp=index,
            ring=ring, head=head, frame=frame, lag=3)
        assert base == expected_base
        adapter.run(profile, frame, gain, lines, grid, adapter_epoch)
        assert [x[1:] for x in adapter.inputs] == [(index, 0, data), (index, old_header, data)]
        assert struct.pack("<2I", *adapter.result) == struct.pack("<2f", lux_now, delayed)
        prior.publisher(d, prop, blob, qc, delayed, gain / 256, i + 1, i % 3 == 0)
        d.call(0x6447f4, qc)
        head = (head + 1) % 10
        assert d.r32(qc + 0x18 + 16 * ((head - 1) % 10)) == frame
        history = (history + [(frame, index)])[-10:]
        assert d.r32(qc + 0xb8) == head | (len(history) << 16)
        actual_state = adapter.inputs[-1][0]
        assert adapter.d.r32(actual_state + 0xb8) == d.r32(qc + 0xb8)
        for h in range(len(history)):
            assert adapter.d.u.mem_read(actual_state + 0x18 + h * 16, 8) == d.u.mem_read(qc + 0x18 + h * 16, 8)
        rows.append(dict(frame=frame, gain_q8=gain, lines=lines, row=index, product_error=error,
                         product_ties=ties, mean=mean, y_fnv=fnv(data), delay_frame=stamp,
                         delay_row=base, head=head, count=len(history), index_now=int(lux_now),
                         index_lag3=int(delayed), capture=captured))
    imports = d.stats - before_imports
    assert not imports, imports
    repeats = Counter(g * n for g, n in table)
    return dict(profile=profile, cases=len(rows), grid_bytes=len(rows) * 1024,
                arm32_adapter_cases=len(rows), fps_limit_cases=fps_limits(chroma),
                repeated_products={key: n for key, n in repeats.items() if n > 1}, rows=rows)


def mapped_code():
    path = WORK / "android-19/vendor/msft/talkman/proprietary/vendor/etc/camera/windows-iq-mapped.bin"
    blob = path.read_bytes()
    assert fnv(blob) == "f3430d2c"
    lengths = {}
    for address in (0x63c9e8, 0x64054c, 0x6447f4, 0x401484, 0x401770, 0x401e90, 0x55d108):
        start, end = address - prior.BASE, STARTS[bisect_right(STARTS, address)] - prior.BASE
        assert blob[start:end] == prior.IMAGE[start:end], hex(address)
        lengths[hex(address)] = end - start
    return lengths


if __name__ == "__main__":
    print(json.dumps({"offsets": prior.offsets(0x63c9e8, 0x64054c, 0x6447f4, 0x6454cc, 0x649410),
                     "byte_matched_in_installed_mapper_input": mapped_code(),
                     "profiles": [replay(p, c, [Path(arg) for arg in sys.argv[1:]])
                                  for p, c in enumerate(donors())]}, indent=2))
