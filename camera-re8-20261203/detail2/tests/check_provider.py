"""Byte-level provider compatibility on all built ARM32 profiles."""
from pathlib import Path
import sys

OUT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(OUT / "tools"))
from fit import ASF, WNR, ASF_STRIDE, WNR_STRIDE, ASF_PROP, WNR_PROP, load
from replay_registers import Arm, Clark, KNOTS, LIB


def changed(a, b):
    return {i for i, (x, y) in enumerate(zip(a, b, strict=True)) if x != y}


def allowed(address, stride, fields):
    return {address + i*stride + offset + pos
            for i in range(len(KNOTS)) for offset, size in fields for pos in range(size)}


def stable_command(clark, payload, gain):
    first = clark.command(payload, gain)
    clark.command(payload, .5 if gain > 1 else 90)
    assert first == clark.command(payload, gain), gain


def main():
    asf_fields = [(0, 8), (0x54, 200), (0x470, 256), (0x570, 256), (0x98c, 8)]
    wnr_fields = [(0, 8), (0x20, 16), (0xb0, 16)]
    asf_ok = allowed(ASF, ASF_STRIDE, asf_fields)
    wnr_ok = allowed(WNR, WNR_STRIDE, wnr_fields)
    build = OUT/"build"
    clark = Clark()
    count = 0
    for library in sorted(build.glob("libchromatix_mot_imx230_cpp_*.so")):
        profile = library.stem.removeprefix("libchromatix_mot_imx230_cpp_")
        donor = LIB / (library.name if profile != "fullres_vf" else "libchromatix_mot_imx230_cpp_snapshot.so")
        orig = Arm(donor)
        addr = orig.call(orig.symbol("load_chromatix"))
        off = bytes(orig.u.mem_read(addr, 0x884c))
        assert load(profile, 0, build) == load(profile, "", build) == off
        assert load(profile, "02", build, "20") == load(profile, "3", build, "true") == off
        for a, w in ((1, 0), (0, 1), (1, 1)):
            assert load(profile, a, build, w) == load(profile, a, build/"v20", w)
        both = load(profile, 2, build)
        a, w = load(profile, 2, build, 0), load(profile, 0, build, 2)
        da, dw = changed(off, a), changed(off, w)
        assert da <= asf_ok and dw <= wnr_ok
        assert bool(da) == (off[ASF-4] == 1) and bool(dw) == (off[WNR-4] == 1)
        assert changed(both, a) == dw and changed(both, w) == da
        assert load(profile, 2, build, 1)[WNR:] == load(profile, 1, build)[WNR:]
        assert load(profile, 1, build, 2)[:WNR] == load(profile, 1, build)[:WNR]
        for gain in (.5, 1, 1.5, 2, 4, 8, 16, 32, 48, 64, 90):
            stable_command(clark, both, gain)
        count += 1
        print(f"PASS {profile}: OFF stock {len(off)} B, v1 compatible, v2 ASF {len(da)} B, WNR {len(dw)} B; replay stable")
    assert count == 12


if __name__ == "__main__":
    main()
