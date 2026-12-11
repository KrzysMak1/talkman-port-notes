#!/usr/bin/env python3
"""Replay local ARM32 Clark ELF routines. Only host services and fixtures are stubbed."""
import ctypes
import json
import hashlib
import math
from pathlib import Path
import struct
import sys

OUT = Path(__file__).resolve().parents[1]
WORK = OUT.parents[1]
sys.path.insert(0, str(WORK / "camera-re7-20261203/front/build/deps"))
sys.path.insert(0, str(WORK / "camera-re5-20261130/tools"))
from eis_replay import hook, ret
from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB
from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2,
    UC_ARM_REG_R3, UC_ARM_REG_R4, UC_ARM_REG_R5, UC_ARM_REG_R6, UC_ARM_REG_R7, UC_ARM_REG_R8,
    UC_ARM_REG_R9, UC_ARM_REG_R10, UC_ARM_REG_R11, UC_ARM_REG_PC, UC_ARM_REG_SP, UC_ARM_REG_LR,
    UC_ARM_REG_S16, UC_ARM_REG_C1_C0_2, UC_ARM_REG_FPEXC, UC_CPU_ARM_CORTEX_A15)

VENDOR = WORK / 'android-19/vendor/msft/talkman/proprietary/vendor/lib'
HEAP, SP, STOP = 0x200000, 0x2f0000, 0x2ff000
REGS = UC_ARM_REG_R0, UC_ARM_REG_R1, UC_ARM_REG_R2, UC_ARM_REG_R3
IS_BASE = 0x80000
IDENTITY = 0x10003

class Replay:
    def __init__(self):
        self.u = u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        u.ctl_set_cpu_model(UC_CPU_ARM_CORTEX_A15)
        u.reg_write(UC_ARM_REG_C1_C0_2, 0xf00000)
        u.reg_write(UC_ARM_REG_FPEXC, 0x40000000)
        u.mem_map(HEAP, 0x100000)
        self.free = HEAP + 64
        self.images = {}
        self.guard = self.alloc(4)

    def alloc(self, size):
        address = self.free
        self.free = (address + size + 15) & ~15
        assert self.free < SP
        return address

    def load(self, name, base, relocs):
        path = VENDOR / (name + '.so')
        data = path.read_bytes()
        self.images[name] = hashlib.sha256(data).hexdigest()
        off, size, count = struct.unpack_from('<IxxxxxxxxxxHH', data, 28)
        for i in range(count):
            kind, offset, va, _, disk, mem, _, _ = struct.unpack_from('<8I', data, off + size*i)
            if kind != 1:
                continue
            lo, hi = va & ~4095, (va+mem+4095) & ~4095
            self.u.mem_map(base+lo, hi-lo)
            self.u.mem_write(base+va, data[offset:offset+disk])
        for offset in relocs:
            self.put(base+offset, 'I', self.guard)

    def put(self, address, fmt, *values):
        self.u.mem_write(address, struct.pack('<'+fmt, *values))

    def get(self, address, fmt='I'):
        return struct.unpack('<'+fmt, self.u.mem_read(address, struct.calcsize('<'+fmt)))

    def stub(self, address, function=lambda: 0):
        hook(self.u, address, lambda *_: ret(self.u, function()))

    def arg(self, index):
        return self.u.reg_read(REGS[index])

    def copy(self):
        target, source, count = (self.arg(i) for i in range(3))
        self.u.mem_write(target, bytes(self.u.mem_read(source, count)))
        return target

    def fill(self):
        target, byte, count = (self.arg(i) for i in range(3))
        self.u.mem_write(target, bytes([byte & 255])*count)
        return target

    def call(self, address, *args, until=STOP, regs=()):
        for reg, value in zip(REGS, (*args[:4], *([0]*max(0,4-len(args))))):
            self.u.reg_write(reg, value)
        self.put(SP, 'I'*max(4, len(args)-4), *args[4:], *([0]*max(0, 8-max(4,len(args)))))
        for reg, value in regs:
            self.u.reg_write(reg, value)
        self.u.reg_write(UC_ARM_REG_SP, SP)
        self.u.reg_write(UC_ARM_REG_LR, STOP | 1)
        try:
            self.u.emu_start(address | 1, until, count=2000000)
        except Exception as error:
            raise RuntimeError(f'{address:#x}: PC={self.u.reg_read(UC_ARM_REG_PC):#x}') from error
        assert self.u.reg_read(UC_ARM_REG_PC) == until
        return self.arg(0)

def route():
    m = Replay()
    m.load('libmmcamera2_pproc_modules', 0, [])
    stream, chain = m.alloc(0x8460), m.alloc(24)
    cpp,c2d,vstab = 0x210000,0x211000,0x212000
    hook(m.u, 0x5436, lambda *_: m.put(SP+8,'II',vstab,c2d))
    cases = []
    for is_type, expected in ((4,[vstab,c2d,cpp]),(0,[vstab,cpp])):
        m.put(stream+0x8444,'I',is_type)
        m.put(chain,'6I',*([0]*6))
        # Enter the original VIDEO table-jump target after submodule lookup.
        m.call(0x5436, until=0x54dc,
               regs=[(UC_ARM_REG_R5,stream),(UC_ARM_REG_R6,stream),
                     (UC_ARM_REG_R7,0),(UC_ARM_REG_R8,cpp),(UC_ARM_REG_R10,chain)])
        assert list(m.get(chain,'I'*len(expected))) == expected
        cases.append(dict(is_type=is_type, path=['vstab fixture'] +
                          (['c2d'] if is_type == 4 else []) + ['cpp']))
    return dict(sha256=m.images, cases=cases)

def dis_packet():
    m = Replay()
    m.load('libmmcamera2_stats_modules', 0, [0x3cb38, 0x3cb0c])
    port, stats = m.alloc(0x100), m.alloc(0x2cc00)
    matrix = (1.,.04,3.,.01,1.,-5.,.00005,-.00015,1.)
    m.put(stats, 'II', IDENTITY, IDENTITY-1)
    m.put(stats+0x10, 'I', 32)
    m.put(stats+0x18, 'ii', 96,68)
    m.put(stats+0x34, '9f', *matrix)
    m.put(stats+0x68, 'I', 1)
    m.put(stats+0x70, 'I', 4)
    m.put(stats+0x2c9b0, 'I', 15)
    m.put(stats+0x2c9bc, '4I', 1920,1080,1280,720)
    m.put(stats+0x2c9dc, 'I', IDENTITY)
    events = []
    def send():
        event = m.arg(1)
        kind,identity,direction,event_type,_,data = m.get(event,'6I')
        assert (kind,direction,event_type) == (2,0,0x34)
        events.append((identity,m.get(data,'III9fIIIII')))
        return 1
    m.stub(0x516c,send)
    m.stub(0x4f08)
    for recording, identity, width,height in ((1,IDENTITY,1920,1080),(0,IDENTITY-1,1280,720)):
        m.put(stats+0x68,'I',recording)
        m.call(0x287f4,port,stats)
        event_id, payload = events[-1]
        assert event_id == identity and payload[:3] == (identity,32,1)
        assert struct.pack('<9f',*payload[3:12]) == struct.pack('<9f',*matrix)
        assert payload[12:] == (15,96,68,width,height)
    m.put(stats+0x18, 'i', -1)
    m.call(0x287f4,port,stats)
    assert len(events) == 2
    return dict(sha256=m.images, events=events, negative_crop_suppressed=True)

def consumers():
    results = {}
    matrix = (1., .07, 4., -.03, 1., -8., .0001, -.0002, 1.)
    for is_cpp in (False, True):
        m = Replay()
        name = 'cpp' if is_cpp else 'c2d'
        m.load('libmmcamera2_'+name+'_module', 0,
               [0x26b74] if is_cpp else [0xdde8])
        module, event, data, session, stream, linked = (
            m.alloc(n) for n in (64, 32, 68, 0x7000, 0x3600, 0x3600))
        m.put(module+0x20, 'I', module)
        m.put(event+4, 'I', IDENTITY)
        m.put(event+0x14, 'I', data)
        m.put(data, 'III9fIIIII', IDENTITY, 30, 1, *matrix, 7, 96, 54, 1920, 1080)
        enabled, valid, frame, hold, seq = (
            (0x3280, 0x3284, 0x3288, 0x328c, 0x32cc) if is_cpp else
            (0x4e4, 0x4e8, 0x4ec, 0x4f0, 0x530))
        m.put(stream+(0x327c if is_cpp else 0x4c0), 'I', linked)
        m.put(stream+0x1088, 'II', 1920, 1080)
        m.stub(0x5088 if is_cpp else 0x21f0, lambda: (
            m.put(m.arg(2), 'I', session), m.put(m.arg(3), 'I', stream), 0)[2])
        for addr in ((0x4ecc, 0x4ed8, 0x4d64) if is_cpp else (0x20e8, 0x2100)):
            m.stub(addr)
        sent = []
        m.stub(0x8454 if is_cpp else 0x22a4, lambda: (sent.append(m.arg(2)), 0)[1])

        entry = 0x94c0 if is_cpp else 0x4ef4
        m.put(session+hold, 'I', 1)
        m.put(session+seq, 'I', 29)
        assert m.call(entry, module, event) == 0
        assert not sent and m.get(session+valid) == (0,)
        m.put(session+enabled, 'I', 1)
        for buffer_id, expected in ((31, False), (30, True), (29, True)):
            sent.clear()
            m.put(session+hold, 'I', 1)
            m.put(session+seq, 'I', buffer_id)
            m.put(data+8, 'I', 0)  # consumer's DIS readiness is independent of warp flag
            assert m.call(entry, module, event) == 0
            assert bool(sent) == expected
            assert m.get(session+valid, 'II') == (1, 30)
        for stream_ptr in (stream, linked):
            if is_cpp:
                assert m.get(stream_ptr+0x1068, '4I') == (96, 54, 1920, 1080)
                assert struct.pack('<9f', *matrix) not in m.u.mem_read(stream_ptr, 0x3600)
            else:
                assert m.get(stream_ptr+0x38, '5I') == (0, 96, 54, 1920, 1080)
                assert bytes(m.u.mem_read(stream_ptr+0x4c,36)) == struct.pack('<9f', *matrix)
                assert m.get(stream_ptr+0x70) == (7,)
        if not is_cpp:
            # The constructor snapshots per-stream state after DIS_UPDATE.
            frame_buffer, event_bytes, stream_list = (m.alloc(n) for n in (0xa4,0x560,8))
            m.put(frame_buffer+0x38, 'I', 30)
            m.stub(0x1f68, lambda: event_bytes)
            def clear():
                m.u.mem_write(m.arg(0), bytes(m.arg(1)))
                return 0
            m.stub(0x2034,clear)
            m.stub(0x2238,m.copy)
            m.stub(0x2268,m.copy)
            result = m.call(0x4298,30,4,0,stream,frame_buffer,IDENTITY,0,stream_list)
            assert result == event_bytes
            assert m.get(result+0x50) == (30,)
            assert bytes(m.u.mem_read(result+0x11c,36)) == struct.pack('<9f',*matrix)
            assert m.get(result+0x108) == (0,) and m.get(result+0x140) == (7,)
        results[name] = dict(sha256=m.images, bytes=36 if not is_cpp else 0,
                             held_frame_31=False, held_frame_30=True, held_frame_29=True)
    return results

def scaler():
    m = Replay()
    m.load('libmmcamera_isp_scaler_encoder44', 0, [])
    state = m.alloc(0x720)
    cases = []
    for w,h,iw,ih in ((1920,1080,2112,1216),(1280,720,1408,800),(3840,2160,4224,2400)):
        m.put(state+0x39c, 'I', 1)
        m.put(state+0x310, 'II', w,h)
        m.put(state+0x88, '4I', 0, 5343, 0, 3999)
        m.put(state+0x1c, 'I', 1)
        m.call(0x2ff0, state)
        assert m.get(state+0x304, '3I') == (iw, ih, 1)
        cases.append(dict(output=[w,h], dis=[iw,ih]))
    m.put(state+0x88, '4I', 0, 4000, 0, 2299)
    m.call(0x2ff0, state)
    assert m.get(state+0x304, '3I') == (4001,2300,1)
    return dict(sha256=m.images, cases=cases, clipped=[4001,2300])

def lens():
    m = Replay()
    m.load('libmmcamera2_c2d_module', 0, [])
    lens_base = 0x100000
    m.load('libC2D2', lens_base, [])
    m.stub(lens_base+0x49f0, m.copy)
    ctx, dst, mat, lib, param, src, dest = (
        m.alloc(n) for n in (256, 256, 36, 0x1c8, 8, 0x130, 0x130))
    blank = m.alloc(48)
    m.put(param, 'II', src, dest)
    m.put(lib+0x10, 'I', STOP | 1)
    matrices = [
        (1., 0., 0., 0., 1., 0., 0., 0., 1.),
        (.92, .03125, 5., -.0625, .92, -9., 2**-14, -2**-15, 1.),
        (.99, 0., 21., 0., .98, -9., 0., 0., 1.),
    ]
    mode_t = ctypes.c_uint32 * 4
    matrix_t = ctypes.c_float * 9
    convert = ctypes.CDLL(str(OUT / 'build/libwarp_host.so')).wineis_c2d_matrix
    convert.argtypes = [mode_t, matrix_t, matrix_t]
    convert.restype = ctypes.c_bool
    cases = []
    for width,height,input_w,input_h in ((1920,1080,2112,1216),(1280,720,1408,800)):
        m.put(src+0xe8, '6I', (input_w-width)//2, (input_h-height)//2, width,height,1,mat)
        m.put(src+0x100, 'I', 15)
        m.put(src+0x108, '4I', input_w,input_h,0,width)
        m.put(src+0x118, 'I', height)
        m.put(dest+0x108, 'II', width,height)
        m.call(0x7f56, until=0x804a, regs=[(UC_ARM_REG_R4, lib),(UC_ARM_REG_R6,param)])
        obj = m.arg(1)
        assert m.get(obj+36,'4I') == (0,0,15,mat)
        m.put(dst+24, 'II', width,height)
        def prepare(*_):
            m.put(SP+136, 'I', blank)
            m.put(SP+168, 'I', dst)
            m.put(SP+104, 'I', 0)
            m.u.reg_write(UC_ARM_REG_S16,m.get(lens_base+0x12124)[0])
        hook(m.u, lens_base+0x11e64, prepare)

        for matrix in matrices:
            exact = tuple(matrix_t(*matrix))
            converted = matrix_t()
            assert convert(mode_t(width,height,input_w,input_h), matrix_t(*matrix), converted)
            m.put(mat, '9f', *converted)
            m.call(lens_base+0x11e64, until=lens_base+0x11cfa,
                   regs=[(UC_ARM_REG_R4, ctx), (UC_ARM_REG_R5, obj)])
            correction = m.get(ctx+104, '2f')
            m.call(lens_base+0x11cfa, until=lens_base+0x11d52,
                   regs=[(UC_ARM_REG_R4,ctx)])
            normalized = [m.get(ctx+48+16*i, '3f') for i in range(3)]
            points = []
            for x,y in ((0,0),(width//3,height//5),(width-1,height-1),(width//2,height//2)):
                ux,uy = (x+.5)/width,(y+.5)/height
                q = [a*ux+b*uy+c for a,b,c in normalized]
                tx,ty = x-width/2,y-height/2
                ref = [a*tx+b*ty+c for a,b,c in zip(exact[::3],exact[1::3],exact[2::3])]
                actual = [q[0]/q[2]*width-correction[0]*width,
                          q[1]/q[2]*height-correction[1]*height]
                expected = [ref[0]/ref[2],ref[1]/ref[2]]
                assert max(abs(u-v) for u,v in zip(actual,expected)) < .001, (actual,expected)
                points.append(dict(output=[x,y], source_centre_relative=actual, reference=expected))
            cases.append(dict(output=[width,height], input=[input_w,input_h],
                              matrix=exact, c2d=list(converted), correction=correction, points=points))
    return dict(sha256=m.images, cases=cases)

def producer():
    m = Replay()
    m.load('libmmcamera2_stats_modules', 0, [0x3cb38, 0x3cb0c])
    m.load('libmmcamera2_is', IS_BASE, [0xaed4])
    state, cfg, out, times = (m.alloc(n) for n in (0x1790, 0x68, 0x60, 32))
    m.stub(IS_BASE+0x1adc)
    m.stub(0x4f08)
    m.stub(0x5904, lambda: (m.put(m.arg(1), 'II', 1, 0), 0)[1])
    def numeric(fmt_in, fmt_out, fn):
        lo, hi = m.arg(0), m.arg(1)
        value, = struct.unpack('<'+fmt_in, struct.pack('<II', lo, hi))
        lo, hi = struct.unpack('<II', struct.pack('<'+fmt_out, fn(value)))
        m.u.reg_write(UC_ARM_REG_R1, hi)
        return lo
    m.stub(0x5910, lambda: numeric('Q', 'd', float))
    m.stub(0x591c, lambda: numeric('d', 'q', int))
    cases = []
    windows = []
    covered = True
    def gyro():
        start, end = m.get(m.arg(0), 'QQ')
        dst = m.arg(1)
        windows.append([start,end])
        if covered:
            count, samples = 4, m.get(dst+4)[0]
            m.put(dst, 'I', count)
            for i in range(count):
                ts = start+(end-start)*i//(count-1)
                m.put(samples+i*24, 'iiiIQ', 500*i, -800*i, 110*i, 0, ts)
        return 0
    m.stub(0x585c, gyro)
    def stabilize(*_):
        m.u.reg_write(UC_ARM_REG_PC, (IS_BASE+0x42e8)|1)
    hook(m.u, 0x5928, stabilize)
    m.stub(0x5934, lambda: 0)
    for w,h,iw,ih in ((1920,1080,2112,1188),(1280,720,1408,792),(1920,1080,2176,1200)):
        m.u.mem_write(state, bytes(0x1790))
        m.put(cfg, '4H', (iw-w)//2,(ih-h)//2,w,h)
        m.put(cfg+24, 'd', .025)
        assert m.call(IS_BASE+0x40d8, state, cfg) == 0
        m.put(state+0x408, '4q', 0, 0, -3000, 3000)
        m.put(state+0x460-4, 'I', 0)
        m.put(times, 'QQf', 1000000, 33333, .004)
        m.put(out, 'I', 17)
        windows.clear()
        covered = True
        assert m.call(0x29718, state, times, out) == 0
        first = m.get(out+0x24,'9f')
        assert math.isclose(first[0], 1/1.05, rel_tol=1e-6) and first[-1] == 1
        assert m.get(state)[0] == 1
        covered = False
        assert m.call(0x29718, state, times, out) == 0
        assert m.get(state)[0] == 1 and m.get(out+0x24,'9f') == first
        margin, scale = m.get(state+992,'2d')
        cases.append(dict(input=[iw,ih], output=[w,h], window_us=windows[:],
                          physical_per_side=[(iw-w)//2,(ih-h)//2],
                          margin_ratio=margin, virtual_scale=scale,
                          warmup_matrix=first, no_samples='matrix untouched'))
    return dict(sha256=m.images, cases=cases)

if __name__ == '__main__':
    runs = {'route': route, 'dis_packet': dis_packet, 'consumers': consumers, 'producer': producer, 'scaler': scaler, 'lens': lens}
    print(json.dumps({key: runs[key]() for key in (sys.argv[1:] or runs)}, indent=2))
