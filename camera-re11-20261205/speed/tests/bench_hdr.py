#!/usr/bin/env python3
"""Replay the original embedded CPU HDR prepare/render on 128×128 crops."""
from hashlib import sha256
import json
from pathlib import Path
import sys
from time import perf_counter

ROOT = Path(__file__).resolve().parents[3]
PARITY = ROOT / "camera-parity-20261113"
RESEARCH = PARITY / "full-plan/hdr-research-20261115"
HARNESS = PARITY / "full-plan/hdr-framework"
sys.dont_write_bytecode = True
sys.path.insert(0, str(PARITY / "gamma"))
from icaros_decoder import Icaros

SIZE = 128
Y_BYTES = SIZE * SIZE
PIPE = (
    "real-single-analyzer-rear-20261115",
    "repeat-single-analyzer-rear-20261115",
    "real-rear-whole-HDR-long-20261115",
)


def crop(path, w=5344, h=3744):
    x, y = (w - SIZE) // 2, (h - SIZE) // 2
    with path.open("rb") as source:
        assert path.stat().st_size == w * h * 3 // 2
        rows = []
        for start, count in ((y * w, SIZE), (w * h + (y // 2) * w, SIZE // 2)):
            for row in range(count):
                source.seek(start + row * w + x)
                rows.append(source.read(SIZE))
    return b"".join(rows)


def run(images):
    d = Icaros()
    start = perf_counter()
    d.bind_math_runtime()
    obj_slot = d.alloc(4)
    assert d.call(0x1016200C, 0, obj_slot) == 0
    obj = d.r32(obj_slot)
    assert d.call(0x10160B10, obj, 0) == 0
    state = d.r32(d.r32(obj + 0x118))
    buffers = d.alloc(24)
    for index, image in enumerate(images):
        assert len(image) == Y_BYTES * 3 // 2
        addr = d.alloc(len(image))
        d.u.mem_write(addr, image)
        d.w32(buffers + 8 * index, addr)
        d.w32(buffers + 8 * index + 4, addr + Y_BYTES)
    pre = perf_counter()
    assert d.call(0x101A6F0C, state, buffers, 3, SIZE, SIZE, SIZE, 0, 0,
                  budget=200_000_000) == 0
    prepared = perf_counter()
    params, planes, metadata, aux = (d.alloc(n) for n in (8, 8, 20, 16))
    target = d.alloc(Y_BYTES * 3 // 2)
    d.w32(params, 20)
    d.w32(params + 4, (-10) & 0xFFFFFFFF)
    d.w32(planes, target)
    d.w32(planes + 4, target + Y_BYTES)
    render = perf_counter()
    assert d.call(0x101A716C, state, params, planes, metadata, aux,
                  budget=200_000_000) == 0
    end = perf_counter()
    timing = dict(setup_ms=(pre - start) * 1000, prepare_ms=(prepared - pre) * 1000,
                  render_ms=(end - render) * 1000)
    return bytes(d.u.mem_read(target, Y_BYTES * 3 // 2)), timing


def main():
    control = [(RESEARCH / f"fixture-{i}.nv12").read_bytes() for i in range(3)]
    known = (RESEARCH / "pixel-baseline/original-hdr-output-fixture.nv12").read_bytes()
    result, timing = run(control)
    assert result == known
    print(json.dumps({"case": "original-fixture", "sha256": sha256(result).hexdigest(),
                      **timing}), flush=True)
    # Recorded ARC outputs from different runs. This is a pixel-kernel
    # workload, with no claim that these three images form a real bracket.
    crops = [crop(HARNESS / name / "output.nv12") for name in PIPE]
    baseline, timing = run(crops)
    repeat, timing_repeat = run(crops)
    assert baseline == repeat
    print(json.dumps({"case": "recorded-nv12-crops", "repeat_equal": True,
                      "inputs": [sha256(c).hexdigest() for c in crops],
                      "sha256": sha256(repeat).hexdigest(), **timing,
                      "repeat": timing_repeat}), flush=True)


if __name__ == "__main__":
    main()
