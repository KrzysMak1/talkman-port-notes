#!/usr/bin/env python3
"""Replay the original embedded CPU HDR kernel with actual rear FE9D config."""
import hashlib
import json
from pathlib import Path
import struct
import sys
import time

sys.dont_write_bytecode = True
root = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(root / "camera-re11-20261205/speed/tests"))
from bench_hdr import HARNESS, Icaros, PIPE, RESEARCH, SIZE, Y_BYTES, crop

PREPARE = 0x101A6F0C
RENDER = 0x101A716C


def fe9d_parameters():
    data = (HARNESS / "original-rear-fe9d-expanded.bin").read_bytes()
    configs = {}
    for name in ("Natural", "Artistic"):
        anchor = f"Arc.HDR_ArcSoft.Config[{name}]".encode() + b"\0"
        assert data.count(anchor) == 1
        start = data.index(anchor) + len(anchor)
        entries = {}
        for tag in (b"ToneMapLength", b"Brightness"):
            offset = data.index(b"\x04\x04\x00\x00\x00" + tag + b"\x00", start, start + 75)
            value = struct.unpack_from("<i", data, offset + 6 + len(tag))[0]
            entries[tag.decode()] = {"value": value, "offset": offset + 6 + len(tag)}
        configs[name] = entries
    return configs


def run(images, parameters):
    d = Icaros()
    start = time.perf_counter()
    d.bind_math_runtime()
    slot = d.alloc(4)
    assert d.call(0x1016200C, 0, slot) == 0
    obj = d.r32(slot)
    assert d.call(0x10160B10, obj, 0) == 0
    state = d.r32(d.r32(obj + 0x118))
    buffers = d.alloc(24)
    for index, image in enumerate(images):
        addr = d.alloc(len(image))
        d.u.mem_write(addr, image)
        d.w32(buffers + 8 * index, addr)
        d.w32(buffers + 8 * index + 4, addr + Y_BYTES)
    setup_done = time.perf_counter()
    assert d.call(PREPARE, state, buffers, 3, SIZE, SIZE, SIZE, 0, 0,
                  budget=200_000_000) == 0
    prepare_done = time.perf_counter()
    results, renders = [], []
    for tone, brightness in parameters:
        params, planes, metadata, aux = (d.alloc(n) for n in (8, 8, 20, 16))
        target = d.alloc(Y_BYTES * 3 // 2)
        d.u.mem_write(params, struct.pack("<ii", tone, brightness))
        d.w32(planes, target)
        d.w32(planes + 4, target + Y_BYTES)
        entered = time.perf_counter()
        assert d.call(RENDER, state, params, planes, metadata, aux,
                      budget=200_000_000) == 0
        renders.append(round((time.perf_counter() - entered) * 1000, 3))
        results.append(bytes(d.u.mem_read(target, Y_BYTES * 3 // 2)))
    return results, {"setup_ms": round((setup_done - start) * 1000, 3),
                     "prepare_ms": round((prepare_done - setup_done) * 1000, 3),
                     "render_ms": renders}


def main():
    configs = fe9d_parameters()
    params = [tuple(c[k]["value"] for k in ("ToneMapLength", "Brightness"))
              for c in configs.values()]
    print(json.dumps(configs), flush=True)
    fixture = [(RESEARCH / f"fixture-{i}.nv12").read_bytes() for i in range(3)]
    known = (RESEARCH / "pixel-baseline/original-hdr-output-fixture.nv12").read_bytes()
    assert run(fixture, [(20, -10)])[0][0] == known
    for label, inputs in (("fixture", fixture),
                          ("archive-nv12-crops", [crop(HARNESS / p / "output.nv12") for p in PIPE])):
        natural, tn = run(inputs, params[:1])
        artistic, ta = run(inputs, params[1:])
        pair, tp = run(inputs, params)
        reverse, tr = run(inputs, params[::-1])
        expected = natural + artistic
        assert pair == expected and reverse[::-1] == expected
        assert natural != artistic
        print(json.dumps({"case": label, "bytes_each": len(natural[0]),
                          "sha256": [hashlib.sha256(data).hexdigest() for data in pair],
                          "same_both_orders": True, "separate": [tn, ta], "pair": tp,
                          "reverse": tr}), flush=True)


if __name__ == "__main__":
    main()
