"""Compare the PE's AWB controls on identical recorded front statistics."""
import contextlib
import io
from pathlib import Path
import struct
import sys

work = Path(__file__).resolve().parents[3]
re16 = work / "camera-re16-20261211"
awb = work / "camera-awb-solver-20261107"
sys.path[:0] = [str(re16 / ".pylib"), str(awb)]
from awb_solver_oracle import AWB

capture = awb / "private/completed-front-late"
bg = (capture / "frame-0040-bg.bin").read_bytes()
hist = (capture / "frame-0040-hist.bin").read_bytes()
dim_bg = bytearray(bg)
for offset in range(36, 36 + 4 * 15552, 4):
    sample, = struct.unpack_from("<I", bg, offset)
    struct.pack_into("<I", dim_bg, offset, sample // 32)
dim_hist = bytearray(len(hist))
for channel in range(4):
    bins = struct.unpack_from("<256I", hist, channel * 1024)
    for index in range(8):
        struct.pack_into("<I", dim_hist, channel * 1024 + index * 4,
                         sum(bins[32*index:32*(index+1)]))
curves = {}
for control0, control1 in ((1, 0), (0, 1), (1, 1)):
    with contextlib.redirect_stdout(io.StringIO()):
        engine = AWB(1)
        engine.d.w32(engine.controls + 4, control1)
        outputs = []
        for i in range(12):
            # Three dark startup samples followed by the same measured scene.
            # Both control sets receive identical BG/BHIST and exposure.
            startup = i < 3
            result = engine.frame(bytes(dim_bg) if startup else bg,
                                  bytes(dim_hist) if startup else hist,
                                  control=control0, cap=256,
                                  exposure_us=10000 if startup else 46367,
                                  analog=455 if startup else 1365,
                                  digital=271 if startup else 290)
            skip = engine.d.u.mem_read(engine.awb + 0x78, 1)[0]
            outputs.append((result["CCT"], *result["gains_q8"], skip))
    curves[control0, control1] = outputs
    print(f"controls={control0}/{control1} CCT/R/G/B/skip={outputs}")

settled = curves[1, 1][-1][1:4]
def gain_error(row):
    return sum(abs(actual - target) for actual, target in zip(row[1:4], settled))
assert gain_error(curves[1, 1][4]) < gain_error(curves[0, 1][4])
assert all(row[-1] == 0 for row in curves[1, 1])

# Compare the previous-session seed with the first live Windows CCT at the
# same sensor gain. The metadata grid's center is index 110 of 17x13.
from front_lsc_oracle import FrontLSC

with contextlib.redirect_stdout(io.StringIO()):
    lsc = FrontLSC().prepare_frame(2592, 1944)
    seed = lsc.frame(2483, 2048)["channels"]
    live = lsc.frame(2590, 2048)["channels"]
changes = {}
for channel in ("R", "Gr", "Gb", "B"):
    a, b = seed[channel]["values"], live[channel]["values"]
    assert abs(a[110] / b[110] - 1) < .002
    changes[channel] = max(abs(x/y - 1) for x, y in zip(a, b))
assert changes["B"] < .016
print("PASS front LSC 2483 K -> 2590 K, center delta <0.2%, "
      f"maximum B delta {100*changes['B']:.2f}%")
