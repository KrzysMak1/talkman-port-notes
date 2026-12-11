#!/usr/bin/env python3
"""Replay local ARM routines for FD selection, ROI, front NIPS and Clarity uniforms."""
import contextlib
import hashlib
import io
import json
from pathlib import Path
import random
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parents[1]
WORK = HERE.parents[1]
sys.path[:0] = [str(WORK / p) for p in (
    'camera-original-aec-actuation-20261108', 'windows-rear-camera-20261030/parser-port',
    'windows-rear-camera-20261030/pythonlib', 'windows-ref-tools/re')]
from original_aec_oracle import AEC
from emulate_dcc import Decoder
from pedis import PE
import pefile
from unicorn import UC_HOOK_CODE
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3,
                               UC_ARM_REG_R5, UC_ARM_REG_R7, UC_ARM_REG_PC, UC_ARM_REG_LR)

WIN = WORK / 'camera-parity-20261113/gamma/windows-user-pipeline'
CORE = WORK / 'local-resources/extracted/windows-camera-audio/qccamcore8992.sys'


def dll_replay(name):
    d = Decoder()
    # User-mode PE images occupy the ordinary Core harness's heap base.
    d.u.mem_unmap(d.heap, d.limit - d.heap)
    d.heap, d.limit = 0x14000000, 0x18000000
    d.u.mem_map(d.heap, d.limit - d.heap)
    image = pefile.PE(str(WIN / name))
    base = image.OPTIONAL_HEADER.ImageBase
    d.u.mem_map(base, (image.OPTIONAL_HEADER.SizeOfImage + 4095) & ~4095)
    d.u.mem_write(base, image.get_memory_mapped_image())
    return d


def weight_cases():
    rng = random.Random(9502140)
    width, height = 1280, 960
    yield width, height, 1, [(23, 55, 62, 94), (200, 300, 240, 340)]
    yield width, height, 0, [(23, 55, 62, 94), (200, 300, 240, 340)]
    yield width, height, 1, [(540, 430, 560, 450), (720, 510, 740, 530)]
    for i in range(120):
        boxes = []
        for _ in range(1 + i % 7):
            x, y = rng.randrange(width - 150), rng.randrange(height - 150)
            boxes.append((x, y, x + rng.randrange(1,151), y + rng.randrange(1,151)))
        yield width, height, int(i % 11 == 0), boxes


def weights(d):
    tracker, descriptor, rectangles = (d.alloc(n) for n in (0x160, 8, 160))
    d.w32(tracker + 0xe0, descriptor)
    d.w32(descriptor, rectangles)
    lines, winners, java_expected = [], [], []
    compared = 0
    for width, height, reset, boxes in weight_cases():
        if reset:
            d.w32(tracker + 0x11c, 0)
        flat = tuple(n for box in boxes for n in box)
        d.u.mem_write(tracker + 0xd4, struct.pack('<2I', width, height))
        d.w32(descriptor + 4, len(boxes))
        d.u.mem_write(rectangles, struct.pack(f'<{len(flat)}i', *flat))
        d.call(0x1002ac90, tracker)
        selection = d.call(0x1002ae90, tracker)
        raw_weights = bytes(d.u.mem_read(tracker + 0xf0, 4 * len(boxes)))
        values = struct.unpack(f'<{len(boxes)}I', raw_weights)
        lines.append(' '.join(map(str, (width, height, len(boxes), reset, *flat))))
        winners.append(selection)
        java_expected.append((selection, *values))
        compared += len(raw_weights)
    payload = ('\n'.join(lines) + '\n').encode()
    c = subprocess.check_output([HERE / 'build/test_face'], input=payload)
    java = subprocess.check_output(['java', '-cp', HERE / 'build/java', 'FaceWeights'], input=payload)
    assert list(map(int, c.split())) == winners
    for line, expected in zip(java.splitlines(), java_expected, strict=True):
        actual = tuple(map(int, line.split()))
        assert struct.pack(f'<{len(actual)}I', *actual) == struct.pack(f'<{len(expected)}I', *expected)
    return dict(cases=len(winners), weights_bytes_equal=compared, java_indices_equal=len(winners),
                c_indices_equal=len(winners))


def roi_bytes(d):
    tracker, roi_stack = (d.alloc(n) for n in (0x160, 0x40))
    cases = [(40,40,320,400,1120,1280), (40,40,0,0,2560,1920),
             (38,38,19,17,505,399), (20,22,670,780,1275,1056)]
    result = []
    end = 0x1002b3a6
    # Run only the arithmetic and stores in SaveFaceRoi. The stash dispatch
    # starts at end; TROI's default type/weight words are originally zero.
    d.u.hook_add(UC_HOOK_CODE, lambda u, *_: u.reg_write(UC_ARM_REG_PC, d.stop | 1),
                 begin=end, end=end)
    for cell_w, cell_h, *edges in cases:
        d.u.mem_write(tracker + 0xd4, struct.pack('<2I', cell_w * 64, cell_h * 48))
        d.u.mem_write(tracker + 0x128, struct.pack('<4I', *edges))
        d.u.mem_write(roi_stack, bytes(0x40))
        d.u.reg_write(UC_ARM_REG_R7, roi_stack)
        d.u.reg_write(UC_ARM_REG_R5, tracker)
        d.call(0x1002b332)
        expected = bytes(d.u.mem_read(roi_stack + 0x18, 28))
        actual = subprocess.check_output([HERE / 'build/test_face', 'roi'],
                                         input=' '.join(map(str,(cell_w,cell_h,*edges))).encode())
        assert actual == expected, (expected.hex(), actual.hex())
        result.append(actual)
    return result


def awb_roi(rois):
    d = Decoder()
    adapter, packed, roi = (d.alloc(n) for n in (0x110,50,28))
    d.w32(adapter+0xa8,packed)
    rows = []
    for payload in rois:
        d.u.mem_write(roi,payload)
        d.call(0x499478,adapter,1,roi)
        values = struct.unpack_from('<4f',payload,4)
        expected = bytes(int(struct.unpack('<f',struct.pack('<f',v*255))[0]) for v in values)+b'\x01'
        actual = bytes(d.u.mem_read(packed,5))
        assert actual == expected and d.u.mem_read(adapter+0xac,1) == b'\x01'
        rows.append(list(actual))
    d.call(0x499478,adapter,0,0)
    assert d.u.mem_read(adapter+0xac,1) == b'\x01'
    d.call(0x499478,adapter,0xffffffff,0)
    assert d.u.mem_read(adapter+0xac,1) == b'\x00'
    return rows


def synthetic_stats(pattern):
    q = bytearray(128760)
    struct.pack_into('<12I',q,48,1,1,2750,99840000,1211,7680,7680,28,33000,4096,256,4096)
    struct.pack_into('<12I',q,160,0,2,1,1,5000,512,256,1,256,0,0,0)
    bg = 208
    struct.pack_into('<7I4H',q,bg,64,48,20,16,40*40,40,40,255,255,255,255)
    for i in range(3072):
        face = 8 <= i % 64 < 28 and 10 <= i // 64 < 32
        rgb = pattern[face]
        for c, value in enumerate(rgb):
            struct.pack_into('<I',q,bg+36+4*(c*3888+i),400*value)
            struct.pack_into('<I',q,bg+36+4*((c+4)*3888+i),400)
    for c in range(4):
        for face, count in ((False,3072-440), (True,440)):
            base = 124660 + c * 1024 + pattern[face][c] * 4
            old = struct.unpack_from('<I', q, base)[0]
            struct.pack_into('<I', q, base, old + 400 * count)
    return bytes(q)


def frame_trajectory(q, rois):
    with contextlib.redirect_stdout(io.StringIO()):
        aec = AEC(1, struct.unpack_from('<12I', q, 48))
    d, s = aec.d, aec.settings
    roi = d.alloc(28)
    rows = []
    active = False
    for payload in rois:
        if payload or active:
            d.u.mem_write(roi, payload or bytes(28))
            d.call(0x48d970,s,int(payload is not None),roi,1)
            d.call(0x48deb4,s,int(payload is not None),roi,1)
            if not payload:
                d.call(0x499478,aec.awb,0xffffffff,0)
        active = payload is not None
        assert d.r32(s+0xb8) == active and d.r32(s+0xa4) == active
        if active:
            assert bytes(d.u.mem_read(d.r32(s+0xb4)+4,24)) == payload[4:]
            assert bytes(d.u.mem_read(d.r32(s+0x6c)+4,20)) == payload[4:24]
        rows.append(aec.frame_aec(q))
    return rows


def summary(rows):
    return [dict(us=struct.unpack_from('<I', row)[0],
                 ag_q8=struct.unpack_from('<H', row,0x12)[0],
                 dg_q8=struct.unpack_from('<I', row,0x1c)[0],
                 cct=struct.unpack_from('<I', row,116+24)[0]) for row in rows]


def solver(roi):
    counts = {}
    for name, pattern in (
        ('dark_neutral', ((130,130,130,130),(24,24,24,24))),
        ('mixed_light', ((62,70,78,70),(48,42,30,42))),
    ):
        q = synthetic_stats(pattern)
        base = frame_trajectory(q, [None]*10)
        masked = frame_trajectory(q, [None]*2+[roi]*5+[None]*3)
        assert base[:2] == masked[:2]
        ae_diffs = sum(a[:116] != b[:116] for a,b in zip(base,masked))
        wb_diffs = sum(a[116:228] != b[116:228] for a,b in zip(base,masked))
        counts[name] = dict(base=summary(base), face_then_reset=summary(masked),
                            ae116_frames_different=ae_diffs, wb112_frames_different=wb_diffs,
                            base_first_two_bytes_equal=2*len(base[0]))
    assert counts['dark_neutral']['ae116_frames_different']
    return counts


def clarity():
    d = dll_replay('Icaros.dll')
    obj = d.alloc(0x200)
    uniforms = {}
    def capture(u, *_):
        name = d.string(u.reg_read(UC_ARM_REG_R1)).decode()
        assert u.reg_read(UC_ARM_REG_R3)==4 and name not in uniforms
        uniforms[name] = bytes(u.mem_read(u.reg_read(UC_ARM_REG_R2),4))
        u.reg_write(UC_ARM_REG_R0,0)
        u.reg_write(UC_ARM_REG_PC,u.reg_read(UC_ARM_REG_LR))
    d.u.hook_add(UC_HOOK_CODE,capture,begin=0x10181a5c,end=0x10181a5c)
    results = {}
    for amount in (0,25,30,100):
        for face in (0,50,100):
            uniforms.clear()
            assert d.call(0x10171e48,obj,amount*256//100,face)==0
            assert len(uniforms)==11
            assert uniforms['minWei']==struct.pack('<f',(255*face//100)/256)
            assert uniforms['clarityAmount']==struct.pack('<f',(amount*256//100)/256)
            results[f'{amount}/{face}']={k:struct.unpack('<f',v)[0] for k,v in uniforms.items()}
    return results


def main():
    mft = dll_replay('LumiaDeviceMFT.dll')
    rois = roi_bytes(mft)
    symbols = {
        CORE: (0x48d970,0x48deb4,0x4891b0,0x4977b8,0x499478,0x44882e,0x448846,0x448960),
        WIN/'LumiaDeviceMFT.dll': (0x1002ac90,0x1002ae90,0x1002b332,0x1002b3a6),
        WIN/'Icaros.dll': (0x1009e014,0x1017191e,0x10171e48,0x10181a5c)}
    files = {path.name: dict(sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                            file_offsets={hex(va):hex(PE(path).off(va)) for va in vas})
             for path,vas in symbols.items()}
    print(json.dumps(dict(files=files, weights=weights(mft), roi_bytes_equal=28*len(rois),
                          awb_roi_u8=awb_roi(rois), solver=solver(rois[0]), clarity_uniforms=clarity()), indent=2))


if __name__ == '__main__':
    main()
