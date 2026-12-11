"""Próby Thumb oryginalnego PE z istniejącym harness'em NIPS."""
import itertools
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[1]
sys.path.insert(0, str(WORK / 'camera-re3-20261130/tools'))
from replay_nips import Replay
sys.path.insert(0, str(WORK / 'camera-resume-20261104/nvm'))
from primary_runtime import Decoder
from unicorn import UC_HOOK_BLOCK, UC_HOOK_CODE
from unicorn.arm_const import UC_ARM_REG_LR, UC_ARM_REG_PC, UC_ARM_REG_R0


def verify_bytes(emulator, address, fmt, expected):
    packed = struct.pack(fmt, *expected)
    observed = bytes(emulator.u.mem_read(address, len(packed)))
    assert packed == observed, (hex(address), fmt, expected, struct.unpack(fmt, observed))
    return list(struct.unpack(fmt, observed))


def replay_dispatch(replay):
    """Run the real ELFS dispatch with minimal objects carrying original vtables."""
    elfs, qualcomm, nokia = [replay.alloc(0x54) for _ in range(3)]
    replay.w32(qualcomm, 0x5f3090)
    replay.w32(nokia, 0x5f21c8)
    calls = []

    def record_and_return(cpu, pc, _size, _user):
        calls.append(pc)
        cpu.reg_write(UC_ARM_REG_R0, 0)
        cpu.reg_write(UC_ARM_REG_PC, cpu.reg_read(UC_ARM_REG_LR))

    hooks = [replay.u.hook_add(UC_HOOK_CODE, record_and_return, begin=pc, end=pc)
             for pc in (0x54b98c, 0x53bf5c)]
    rows = []
    for qc_present, qc_active, nokia_present in itertools.product((0, 1), repeat=3):
        replay.w32(elfs + 0x14, qualcomm if qc_present else 0)
        replay.u.mem_write(elfs + 0x18, bytes([qc_active]))
        replay.w32(elfs + 0x50, nokia if nokia_present else 0)
        calls.clear()
        assert replay.call(0x422f3c, elfs, 0, 0) == 0
        expected = [0x54b98c] if qc_present and qc_active else []
        if nokia_present:
            expected.append(0x53bf5c)
        assert calls == expected
        rows.append(dict(qc_present=qc_present, qc_active=qc_active,
                         nokia_present=nokia_present, calls=list(map(hex, calls))))
    for hook in hooks:
        replay.u.hook_del(hook)
    return rows


def replay_qualcomm(replay):
    af = replay.alloc(0x1600)
    args = replay.alloc(0x40)
    max_index = args + 0x20
    video = args + 0x24
    roi = args + 0x28
    replay.w32(af + 0x28, max_index)
    replay.w32(af + 0x1574, args)
    replay.w32(args + 0xc, video)
    replay.w32(args + 0x10, roi)
    replay.u.mem_write(af + 0x1298, struct.pack('<2H', 123, 700))
    replay.u.mem_write(af + 0x1526, struct.pack('<H', 1))

    checked = 0
    for mode, is_video, first, roi_type, peak in itertools.product(
            (0, 1), (0, 1), (0, 1), (0, 1, 2), (699, 700, 701)):
        replay.w32(af, mode)
        replay.u.mem_write(af + 0xc, bytes([first]))
        replay.u.mem_write(video, bytes([is_video]))
        replay.w32(roi, roi_type)
        replay.w32(af + 0x74, peak)
        expected = not (mode == 1 and is_video == 1) and (
            (first == 1 and roi_type != 2) or peak >= 700 or roi_type == 1)
        assert replay.call(0x65206c, af) == int(expected)
        checked += 1

    core = replay.alloc(0x7800)
    tuning = replay.alloc(0x490)
    replay.w32(core + 0x58bc, tuning)
    replay.u.mem_write(tuning + 0x478, struct.pack('<3I', 900, 850, 1020))
    gravity = []
    for enabled, valid, z in itertools.product((0, 1), (0, 1), (-9.81, -4.905, 0, 4.905, 9.81)):
        replay.u.mem_write(tuning + 0x474, bytes([enabled]))
        replay.u.mem_write(core + 0x4888, bytes([valid]))
        replay.u.mem_write(core + 0x4894, struct.pack('<f', z))
        expected = -int(z / 9.81 * (50 if z > 0 else 120)) if enabled and valid else 0
        actual = replay.call(0x64e6b8, core)
        assert actual == expected & 0xffffffff, (z, actual, expected)
        gravity.append(dict(enabled=enabled, valid=valid, z=z, delta=expected))
    return dict(fine_decision_vectors=checked, fixture_threshold=700, gravity=gravity)


def replay_esp():
    """Verify the frame IOCTL worker's two independent outputs."""
    image = WORK / 'camera-re2-20261129/driver/evidence/icaros_cam_esp.sys'
    esp = Decoder(image)
    sample = struct.pack('<I3fI3f', 1, 0.03125, 0, -0.75, 1, 2, 3, 4)
    esp.u.mem_write(0x4042a9, b'\x01')
    esp.u.mem_write(0x404314, sample)
    esp.w32(0x404344, 67)
    input_word, output, actual_size = esp.alloc(4), esp.alloc(36), esp.alloc(4)
    forwarded = []

    def thermal_request(cpu, _pc, _size, _user):
        forwarded.append(cpu.reg_read(UC_ARM_REG_R0))
        cpu.reg_write(UC_ARM_REG_R0, 0)
        cpu.reg_write(UC_ARM_REG_PC, cpu.reg_read(UC_ARM_REG_LR))

    esp.u.hook_add(UC_HOOK_CODE, thermal_request, begin=0x401f50, end=0x401f50)
    for temperature in (0, 3020, 3170):
        esp.w32(input_word, temperature)
        esp.u.mem_write(output, bytes(36))
        assert esp.call(0x401eb8, input_word, 4, output, 36, actual_size) == 0
        assert esp.r32(actual_size) == 36
        assert bytes(esp.u.mem_read(output, 36)) == sample + struct.pack('<I', 67)
    assert forwarded == [0, 3020, 3170]
    return dict(forwarded_temperature=forwarded, unchanged_motion_bytes=32, thermal=67)


def replay_nips(replay):
    replay.u.mem_write(replay.af, bytes(0xdc))
    assert replay.call(0x48b200, replay.af, replay.converted + 0x1f8, replay.lens) == replay.af
    assert replay.call(0x48b310, replay.af) == 0
    replay.controller = replay.r32(replay.af + 4)
    posture = replay.r32(replay.controller + 0x10)
    capacity = replay.r32(replay.r32(posture + 0x1c) + 4)
    assert capacity == 4
    verify_bytes(replay, replay.af + 0x5a, '<5H', (621, 901, 1190, 1300, 1481))
    verify_bytes(replay, replay.af + 0x13, '<B', (100,))
    verify_bytes(replay, replay.af + 0x78, '<I', (110,))
    verify_bytes(replay, posture + 8, '<I', (110,))

    replay.call(0x48c71c, replay.settings)
    replay.u.mem_write(replay.settings + 0x338, struct.pack('<5f', 0, 0, 1, 1, 1))
    replay.w32(replay.statistics + 0x2dc, 901)
    inp = replay.call(0x4943e8, replay.statistics)
    visited = set()
    monitored = {0x48b500, 0x4b5bc4, 0x4e6348, 0x4e3fd4,
                 0x54b98c, 0x64bc8c, 0x65206c, 0x652f3c}
    hook = replay.u.hook_add(UC_HOOK_BLOCK, lambda u, pc, n, _: visited.add(pc) if pc in monitored else None)
    samples = []
    previous = 901
    last_four = [0.0] * capacity
    for valid, z in [(0, 1), (1, 0.0625), (1, 0), (1, 0), (1, 0), (1, 0),
                     (1, 1), (1, 1), (1, 1), (1, 1), (0, -1),
                     (1, -1), (1, -1), (1, -1), (1, -1), (1, 2), (1, 2),
                     (1, 2), (1, 2), (1, -2), (1, -2), (1, -2), (1, -2),
                     (1, -1.9375), (1, 2), (1, 2)]:
        replay.u.mem_write(replay.settings + 0x358, struct.pack('<B3x3f', valid, 0, 0, z))
        cfg = replay.call(0x48d610, replay.settings)
        verify_bytes(replay, cfg + 0x54, '<B3x3f', (valid, 0, 0, z))
        replay.call(0x48b500, replay.af, 0, inp, 0, cfg, replay.ae, replay.control, replay.aec + 0x194)
        if valid:
            last_four = last_four[1:] + [z]
        mean = sum(last_four) / capacity
        delta = -int(110 * max(-1, min(1, mean)))
        reference = replay.r32(posture + 0xc)
        target = reference - delta
        if abs(target - previous) >= 2:
            previous = target
        previous = min(1481, max(0, previous))
        verify_bytes(replay, posture + 0x10, '<ifi', (previous, mean, delta))
        samples.append(dict(valid=valid, z=z, mean=mean, delta=delta,
                            reference=reference, adjusted=previous))

    replay.call(0x48b41c, replay.af)
    replay.phase()
    trajectory = replay.trajectory(False)
    replay.u.hook_del(hook)
    assert visited == {0x48b500, 0x4b5bc4, 0x4e6348, 0x4e3fd4}, visited
    expected = json.loads((WORK / 'camera-re3-20261130/evidence/nips-replay.json').read_text())
    assert trajectory == expected['phase']['contrast_only']
    return dict(amplitude_dac=110, capacity=capacity, posture_frames=samples,
                visited=list(map(hex, sorted(visited))),
                contrast_only=trajectory)


def main():
    replay = Replay()
    replay.start()
    results = dict(dispatch=replay_dispatch(replay), esp=replay_esp(), qualcomm=replay_qualcomm(replay),
                   nips=replay_nips(replay))
    (HERE / 'evidence/replay.json').write_text(json.dumps(results, indent=2) + '\n')
    print('PASS Qualcomm fine-scan/lens sag and NIPS posture/route')


if __name__ == '__main__':
    main()
