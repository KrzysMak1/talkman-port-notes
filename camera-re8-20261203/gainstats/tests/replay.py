"""Compare the C result to WinCore's packing and replay the NIPS ramp."""
import contextlib
import hashlib
import io
import json
from pathlib import Path
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parents[1]
WORK = HERE.parents[1]
sys.path[:0] = [str(WORK / p) for p in (
    "camera-re7-20261203/front/tools",
    "camera-original-aec-actuation-20261108",
    "windows-rear-camera-20261030/parser-port",
)]
from replay_front_face import synthetic_stats
from original_aec_oracle import AEC
from emulate_dcc import Decoder
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_PC, UC_ARM_REG_R4, UC_ARM_REG_R5,
                               UC_ARM_REG_S0, UC_ARM_REG_S16, UC_ARM_REG_S17, UC_ARM_REG_SP)


def win_digital_gain(d, sensor, isp):
    """Run the exact normal and cached-capture Q8 products."""
    stats, driver, sensor_state = [d.alloc(n) for n in (0x160, 0x300, 16)]
    d.u.reg_write(UC_ARM_REG_R4, stats)
    d.u.reg_write(UC_ARM_REG_R5, driver)
    d.w32(driver + 0x20, sensor_state)
    d.w32(stats + 0x130, isp)
    stack = d.stack + 0xff000
    d.u.mem_write(stack + 0x2c, struct.pack("<HH", 2048, sensor))
    d.call(0x53905e)
    assert d.u.reg_read(UC_ARM_REG_SP) == stack
    normal = d.r32(stack + 0x1c)
    d.u.mem_write(driver + 0x250, struct.pack("<HHH", sensor, 0, isp))
    d.call(0x539326)
    assert d.r32(stats + 0x128) == normal
    assert (d.r32(stats + 0x12c), d.r32(stats + 0x130)) == (sensor, isp)
    return normal


def win_channel_gain(d, requested, cap):
    # Execute only the arithmetic after the original virtual getter.
    owner, configuration, lanes = (d.alloc(n) for n in (16, 32, 16))
    d.w32(owner+4, configuration)
    d.u.reg_write(UC_ARM_REG_R4, owner)
    d.u.reg_write(UC_ARM_REG_R5, lanes)
    d.u.reg_write(UC_ARM_REG_S0, struct.unpack("<I", struct.pack("<f", requested))[0])
    d.u.reg_write(UC_ARM_REG_S16, 0x3f800000)
    d.u.reg_write(UC_ARM_REG_S17, struct.unpack("<I", struct.pack("<f", cap))[0])
    d.u.mem_write(lanes, struct.pack("<4f", 1., 1.25, 1.5, 2.))
    d.call(0x52074a)
    actual = struct.unpack("<4f", d.u.mem_read(lanes, 16))
    residual = struct.unpack("<f", d.u.mem_read(configuration+0x14, 4))[0]
    return actual, residual


def feedback(d, limits):
    """Uniform grey scene, with output ET/AG/DG fed back into a linear sensor model."""
    with contextlib.redirect_stdout(io.StringIO()):
        reference, candidate = AEC(0, limits), AEC(0, limits)
    exposure, analog, digital = 8333, 2048, 1024
    trajectory = []
    for frame in range(1, 9):
        scale = exposure * analog * digital / (8333 * 2048 * 1024)
        grey = max(1, min(250, round(100 * scale)))
        block = (grey,) * 4
        packet = bytearray(synthetic_stats((block, block)))
        struct.pack_into("<12I", packet, 48, *limits)
        pe_dg = win_digital_gain(d, 256, digital)
        c_dg = int(subprocess.check_output(
            [HERE / "build/test_gain_stats", str(analog), str(digital)], text=True))
        struct.pack_into("<5I", packet, 168, frame, frame, exposure, analog, pe_dg)
        expected = reference.frame_aec(bytes(packet))
        struct.pack_into("<I", packet, 184, c_dg)
        actual = candidate.frame_aec(bytes(packet))
        assert actual == expected and c_dg == pe_dg
        exposure = struct.unpack_from("<I", actual, 0)[0]
        analog = struct.unpack_from("<H", actual, 0x12)[0]
        digital = struct.unpack_from("<I", actual, 0x1c)[0]
        trajectory.append(dict(frame=frame, grey=grey, c_input_dg_q8=c_dg,
                               pe_input_dg_q8=pe_dg, next_exposure_us=exposure,
                               next_analog_q8=analog, next_digital_q8=digital,
                               settled=actual[0x3a], bytes_compared=len(actual)))
        if actual[0x3a]:
            return trajectory
    raise AssertionError("Synthetic feedback did not settle")


def main():
    c_rows = [tuple(map(int, row.split())) for row in
              subprocess.check_output([HERE / "build/test_gain_stats"], text=True).splitlines()]
    d = Decoder()
    for end in (0x53907e, 0x539348, 0x52079e):
        d.u.hook_add(UC_HOOK_CODE, lambda u, *_: u.reg_write(UC_ARM_REG_PC, d.stop | 1),
                     begin=end, end=end)
    capped_lanes, remainder = win_channel_gain(d, 40., 16.)
    assert capped_lanes == (16., 20., 24., 32.) and remainder == 2.5
    # Synthetic rear preview, no LED and no hardware. The 8x plateaus
    # appear both at launch and after prior high gain (independent state).
    limits = (1, 0, 6024, 600000000, 3316, 3840, 7680, 11, 66465, 2048, 4057, 32456)
    with contextlib.redirect_stdout(io.StringIO()):
        reference, candidate, uncompensated = (AEC(0, limits) for _ in range(3))
    rows = []
    assert win_digital_gain(d, 383, 513) == 767  # requires a Q8 truncation
    for first_frame, total, c_dg in c_rows:
        win_dg = win_digital_gain(d, 256, total * 32)
        assert win_dg == c_dg
        factor = total // 8
        channels, residual = win_channel_gain(d, factor, 16.)
        assert channels == tuple(c * factor for c in (1., 1.25, 1.5, 2.))
        assert residual == 1.
        grid = tuple(tuple(pixel * factor for pixel in block)
                     for block in ((10, 9, 8, 9), (24, 21, 19, 20)))
        base = bytearray(synthetic_stats(grid))
        struct.pack_into("<12I", base, 48, *limits)
        struct.pack_into("<I", base, 176, 8333)
        difference = 0
        ae_words = []
        for n in range(6):
            frame = first_frame + n
            struct.pack_into("<2I", base, 168, frame, frame)
            packets = []
            for digital in (win_dg, c_dg, 256):
                packet = bytearray(base)
                struct.pack_into("<2I", packet, 180, 2048, digital)
                packets.append(bytes(packet))
            assert packets[0][208:] == packets[1][208:] == packets[2][208:]
            expected, actual, legacy = (solver.frame_aec(packet) for solver, packet in
                                        zip((reference, candidate, uncompensated), packets))
            assert actual == expected
            for solver in (reference, candidate):
                solver.d.call(0x4943e8, solver.stats)
                assert solver.d.r32(solver.stats+0x8a8) == 8333 * total
            difference += actual[:116] != legacy[:116]
            ae_words.append({
                "time_us": struct.unpack_from("<I", actual, 0)[0],
                "ag_q8": struct.unpack_from("<H", actual, 0x12)[0],
                "dg_q8": struct.unpack_from("<I", actual, 0x1c)[0],
                "settled": actual[0x3a],
                "ae_sha256": hashlib.sha256(actual[:116]).hexdigest()
            })
        rows.append(dict(first_accepted_fixture_frame=first_frame, total=total,
                         c_digital_q8=c_dg, pe_digital_q8=win_dg,
                         channel_gain=channels, residual=residual,
                         bytes_compared=6 * len(expected), legacy_ae_differences=difference,
                         nips=ae_words))
    assert sum(row["legacy_ae_differences"] for row in rows) > 0
    print(json.dumps({"scope": "synthetic input equivalence, no physical frame binding",
                      "core_sha256": hashlib.sha256(d.pe.__data__).hexdigest(),
                      "core_offsets": {hex(va): hex(d.pe.get_offset_from_rva(va-d.base))
                                       for va in (0x53905e, 0x53906a, 0x539126, 0x539326,
                                                  0x4923f0, 0x492546, 0x493368, 0x493a2c,
                                                  0x494104, 0x494532, 0x4891b0,
                                                  0x52074a, 0x520c42, 0x539b46, 0x539bfa)},
                      "channel_gain_capped_fixture": {"lanes": capped_lanes, "residual": remainder},
                      "linear_grey_feedback": feedback(d, limits),
                      "rows": rows}, indent=2))


if __name__ == "__main__":
    main()
