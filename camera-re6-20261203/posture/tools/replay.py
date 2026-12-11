"""Feed outputs of the actual C conversion into the original Thumb routines."""
import contextlib
import io
import json
from pathlib import Path
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parents[1]
WORK = HERE.parents[1]
sys.path[:0] = [str(WORK / p) for p in (
    "windows-rear-camera-20261030/pythonlib",
    "camera-re6-20261203/afbranches",
)]
from replay import Decoder, Replay, replay_nips, verify_bytes
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0

ESP = WORK / "camera-re2-20261129/driver/evidence/icaros_cam_esp.sys"


def replay_pose(replay, name, xyz, settings_bytes):
    replay.u.mem_write(replay.af, bytes(0xdc))
    assert replay.call(0x48b200, replay.af, replay.converted + 0x1f8, replay.lens) == replay.af
    assert replay.call(0x48b310, replay.af) == 0
    replay.controller = replay.r32(replay.af + 4)
    posture = replay.r32(replay.controller + 0x10)
    verify_bytes(replay, posture + 8, "<I", (110,))
    replay.call(0x48c71c, replay.settings)
    replay.u.mem_write(replay.settings + 0x338, struct.pack("<5f", 0, 0, 1, 1, 1))
    replay.w32(replay.statistics + 0x2dc, 901)
    inp = replay.call(0x4943e8, replay.statistics)
    cfg = replay.call(0x48d610, replay.settings)
    replay.call(0x48b500, replay.af, 0, inp, 0, cfg, replay.ae, replay.control, replay.aec + 0x194)
    replay.call(0x48b9d8, replay.af, cfg)
    replay.u.mem_write(replay.settings + 0x358, settings_bytes)
    cfg = replay.call(0x48d610, replay.settings)
    verify_bytes(replay, cfg + 0x54, "<B3x3f", (1, *xyz))
    amounts = []
    for step in range(1, 5):
        replay.call(0x48b500, replay.af, 0, inp, 0, cfg, replay.ae, replay.control, replay.aec + 0x194)
        mean = xyz[2] * step / 4
        delta = -int(110 * mean)
        adjusted, _, _ = verify_bytes(replay, posture + 0x10, "<Ifi", (901 - delta, mean, delta))
        reference, = verify_bytes(replay, posture + 0xc, "<I", (901,))
        amounts.append(dict(mean_z=mean, delta=delta, adjusted=adjusted, offset=adjusted-reference))
    # Exercise valid BF too. The controller may change the reference/adjusted
    # state itself; delta is still the measured adjustment to scan bounds.
    replay.u.mem_write(replay.statistics + 0x2e4, b"\x01")
    replay.u.mem_write(replay.statistics + 0x314, b"\x01\x00\x01\x01\x01")
    with contextlib.redirect_stdout(io.StringIO()):
        replay.synthetic_frame(1, full=True)
    verify_bytes(replay, posture + 0x14, "<fi", (xyz[2], amounts[-1]["delta"]))
    replay.call(0x48b41c, replay.af)
    return dict(pose=name, xyz=xyz, frames=amounts)


def replay_esp(vectors):
    esp = Decoder(ESP)
    sent, output, temp, actual = [esp.alloc(size) for size in (32, 36, 4, 4)]
    thermal = []

    def stub_thermal(cpu, _address, _size, _user):
        thermal.append(cpu.reg_read(UC_ARM_REG_R0))
        cpu.reg_write(UC_ARM_REG_R0, 0)
        cpu.reg_write(UC_ARM_REG_PC, cpu.reg_read(UC_ARM_REG_LR))

    esp.u.hook_add(UC_HOOK_CODE, stub_thermal, begin=0x401f50, end=0x401f50)
    esp.w32(temp, 3020)
    for index, (_, xyz, _) in enumerate(vectors):
        record = struct.pack("<I3fI3f", 1, *xyz, index % 2, 1.25, -2.5, 3.75)
        esp.u.mem_write(sent, record)
        esp.call(0x4018e8)
        assert esp.r32(0x404340) == 1
        esp.call(0x401ba8, sent)
        assert esp.u.mem_read(0x404314, 32) == record
        esp.w32(0x404344, 67 + index)
        for _ in range(2):  # Windows can query the same cached writer sample twice.
            esp.u.mem_write(output, b"\xa5" * 36)
            assert esp.call(0x401eb8, temp, 4, output, 36, actual) == 0
            assert esp.r32(actual) == 36 and esp.r32(0x404340) == 0
            assert esp.u.mem_read(output, 36) == record + struct.pack("<I", 67 + index)
    assert thermal == [3020] * (2 * len(vectors))
    return dict(records=len(vectors), reads=len(thermal), bytes_per_read=36)


def main():
    report = subprocess.check_output([HERE / "build/test_conversion", "--vectors"], text=True)
    vectors = [(name, tuple(map(float.fromhex, (x, y, z))), bytes.fromhex(settings))
               for name, x, y, z, settings in map(str.split, report.splitlines())]
    original = Replay()
    original.start()
    poses = [replay_pose(original, *vector) for vector in vectors]
    assert [row["frames"][-1]["offset"] for row in poses] == [-110, 110, 0, 0, 0, 0, -55]
    regression_replay = Replay()
    regression_replay.start()
    regression = replay_nips(regression_replay)
    print(json.dumps(dict(esp=replay_esp(vectors), poses=poses,
                          prior_posture_frames=len(regression["posture_frames"]),
                          prior_bf_frames=len(regression["contrast_only"])), indent=2))


if __name__ == "__main__":
    main()
