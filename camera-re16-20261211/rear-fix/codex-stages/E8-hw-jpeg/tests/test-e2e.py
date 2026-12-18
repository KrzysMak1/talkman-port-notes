#!/usr/bin/env python3
"""E8 end-to-end host test: the real talkman_icarosd.c (v8 handler, fork/exec/timeout) + the real talkman_hwjpeg.c
(parameter checks, ION-style input buffer, mm_jpeg call sequence, output memfd) against a double of the JPEG engine
(tests/host/host_mmjpeg.c). Checks protocol, pixels the engine would receive, every failure status."""
import os, socket, struct, subprocess, sys, time, hashlib

BIN = sys.argv[1]
MODE = os.path.join(BIN, 'mode')
fails = 0
def check(cond, msg):
    global fails
    print(('PASS ' if cond else 'FAIL ') + msg)
    if not cond: fails += 1

def set_mode(m):
    open(MODE, 'w').write(m + '\n')

def Y(x, y): return (x * 7 + y * 13 + 1) & 255
def U(x, y): return (x * 3 + y * 5 + 100) & 255

def frame(W, H, junk_before=0):
    """memfd with [junk_before bytes][NV12 W x H]; the pattern is Y(x,y)/U(x,y) of the helpers above"""
    fd = os.memfd_create('nv12')
    base = bytes((x * 7 + 1) & 255 for x in range(W))
    ubase = bytes((x * 3 + 100) & 255 for x in range(W))
    os.write(fd, b'\xee' * junk_before)
    for y in range(H):
        os.write(fd, base.translate(bytes((v + 13 * y) & 255 for v in range(256))))
    for y in range(H // 2):
        os.write(fd, ubase.translate(bytes((v + 5 * y) & 255 for v in range(256))))
    return fd

def params(W, H, off, L, T, w, h, q=95, magic=0x504a5748, ver=2, flags=0, dw=None, dh=None):
    return struct.pack('<14I', magic, ver, W, H, off, L, T, w, h, q, flags, dw or w, dh or h, 0)

def memfd_with(data):
    fd = os.memfd_create('p'); os.write(fd, data); return fd

seq = 100
def request(version, fds, camera=0):
    global seq
    seq += 1
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
    s.connect('\0talkman_arc'); s.settimeout(20)
    socket.send_fds(s, [struct.pack('<5I', 0x43524154, version, camera, 0, seq)], fds)
    r = s.recv(32); s.close()
    return dict(zip('magic version seq status bytes w h ms'.split(), struct.unpack('<8I', r))), seq

def expected(L, T, w, h, q=95, dw=None, dh=None):
    dw, dh = dw or w, dh or h
    out = b'\xff\xd8' + b'\xff\xc0\x00\x11\x08' + struct.pack('>HH', dh, dw) + bytes([3, 1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1])
    for c in range(8):
        out += bytes([Y(L + c, T), Y(L + w - 8 + c, T + h - 1), U(L + c, T // 2), U(L + w - 8 + c, T // 2 + h // 2 - 1)])
    return out + bytes([1, q]) + struct.pack('>HH', w, h) + b'\xff\xd9'

def hw(W, H, off, L, T, w, h, junk=None, q=95, prm=None, same_fd=False, nv=None, dw=None, dh=None):
    fd = nv if nv is not None else frame(W, H, off)
    jpg = fd if same_fd else os.memfd_create('jpg')
    pfd = memfd_with(prm if prm is not None else params(W, H, off, L, T, w, h, q, dw=dw, dh=dh))
    t = time.time()
    r, sq = request(8, [fd, jpg, pfd])
    dt = (time.time() - t) * 1000
    data = os.pread(jpg, 1 << 22, 0) if r['status'] == 0 else b''
    for f in {fd, jpg, pfd}: os.close(f)
    return r, sq, data, dt

env = dict(os.environ, PROP_persist_vendor_camera_talkman_re16_hwjpeg='1', HOST_JPEG_MODE_FILE=MODE)
set_mode('ok')
d = subprocess.Popen([os.path.join(BIN, 'talkman-icarosd-host')], env=env, stderr=open(os.path.join(BIN, 'icarosd.log'), 'w'))
try:
    for _ in range(100):
        try:
            s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET); s.connect('\0talkman_arc'); s.close(); break
        except OSError: time.sleep(0.1)
    else:
        print('FAIL daemon did not start'); sys.exit(1)

    # v6 feature query: hwjpeg is bit 4 of the reply "width" (app feature bit 32)
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET); s.connect('\0talkman_arc')
    s.send(struct.pack('<5I', 0x43524154, 6, 0, 0, 7)); r = struct.unpack('<8I', s.recv(32)); s.close()
    check(r[1] == 6 and r[3] == 0 and (r[5] & 16) == 16, 'v6 feature query reports hwjpeg (width=%#x)' % r[5])

    # 1. the normal rear 4:3 window of the 5344x3744 render (timing printed for the log)
    r, sq, data, dt = hw(5344, 3744, 0, 176, 0, 4992, 3744)
    check(r['status'] == 0 and r['version'] == 8 and r['seq'] == sq and r['w'] == 4992 and r['h'] == 3744 and r['bytes'] == len(data),
          '4:3 rear window status=%d bytes=%d (%dx%d) host_ms=%.0f' % (r['status'], r['bytes'], r['w'], r['h'], dt))
    check(data == expected(176, 0, 4992, 3744), '4:3 rear window: engine received exactly the window pixels, stride/geometry accepted, q=95')
    # 2. 16:9 window of the same render and the front camera
    r, sq, data, dt = hw(5344, 3744, 0, 0, 368, 5344, 3008)
    check(r['status'] == 0 and data == expected(0, 368, 5344, 3008), '16:9 window of the 4:3 render (rows 368..3376)')
    r, sq, data, dt = hw(2592, 1944, 0, 0, 0, 2592, 1944)
    check(r['status'] == 0 and data == expected(0, 0, 2592, 1944), 'front 2592x1944 full frame')
    # 3. HDR Artistic: the second half of the memfd (offset)
    off = 640 * 480 * 3 // 2
    fd = frame(640, 480)
    os.lseek(fd, 0, 0)
    half = os.pread(fd, off, 0)
    both = os.memfd_create('both'); os.write(both, b'\x55' * off + half)
    r, sq, data, dt = hw(640, 480, off, 64, 32, 256, 200, nv=both)
    check(r['status'] == 0 and data == expected(64, 32, 256, 200), 'Artistic half (offset %d)' % off)

    # 3b. engine scaling (E8 v2): zoom 2x (window 2496x1872 -> 4992x3744) and 8 MP / small targets; the engine
    #     receives the WINDOW as input and the target as dst_dim, the reply carries the target size
    for name, (W, H, L, T, w, h, dw, dh) in [
            ('zoom 2x up', (5344, 3744, 1424, 936, 2496, 1872, 4992, 3744)),
            ('zoom 4x up', (5344, 3744, 2048, 1404, 1248, 936, 4992, 3744)),
            ('8 MP down', (5344, 3744, 176, 0, 4992, 3744, 3264, 2448)),
            ('16:9 8 MP down', (5344, 3744, 0, 368, 5344, 3008, 3840, 2160)),
            ('1280x960 down', (5344, 3744, 176, 0, 4992, 3744, 1280, 960))]:
        r, sq, data, dt = hw(W, H, 0, L, T, w, h, dw=dw, dh=dh)
        check(r['status'] == 0 and r['w'] == dw and r['h'] == dh and data == expected(L, T, w, h, dw=dw, dh=dh),
              'engine scaling %s: %dx%d -> %dx%d (status %d, reply %dx%d)' % (name, w, h, dw, dh, r['status'], r['w'], r['h']))
    for name, (w, h, dw, dh) in [('8x zoom', (624, 468, 4992, 3744)), ('7.8x down', (4992, 3744, 640, 480)), ('mixed', (4992, 3744, 5200, 2000)), ('odd target', (4992, 3744, 3263, 2448))]:
        r, sq, data, dt = hw(5344, 3744, 0, 176, 0, w, h, dw=dw, dh=dh)
        check(r['status'] == 12 and r['bytes'] == 0, 'scaling outside the range refused: %s -> status %d' % (name, r['status']))

    # 4. rejected requests (status from icarosd, helper not started) and the file is left empty
    bad = [
        ('odd left',            dict(prm=params(640, 480, 0, 63, 32, 256, 200)), 12),
        ('window outside',      dict(prm=params(640, 480, 0, 500, 32, 256, 200)), 12),
        ('quality 30',          dict(prm=params(640, 480, 0, 64, 32, 256, 200, q=30)), 12),
        ('bad magic',           dict(prm=params(640, 480, 0, 64, 32, 256, 200, magic=1)), 12),
        ('frame bigger than memfd', dict(prm=params(1280, 960, 0, 0, 0, 256, 200)), 12),
        ('short params',        dict(prm=b'\0' * 20), 11),
        ('same fd in and out',  dict(prm=params(640, 480, 0, 64, 32, 256, 200), same_fd=True), 13),
    ]
    for name, kw, want in bad:
        r, sq, data, dt = hw(640, 480, 0, 64, 32, 256, 200, **kw)
        check(r['status'] == want and r['bytes'] == 0, 'rejected: %s -> status %d (want %d)' % (name, r['status'], want))
    # a request with the wrong number of fds is not served as v8 (generic status 1 reply)
    fd = frame(640, 480); jpg = os.memfd_create('j')
    r, sq = request(8, [fd, jpg]); check(r['status'] == 1, 'v8 with two fds -> status 1 (ignored), got %d' % r['status'])

    # 5. helper failure modes -> status; the app falls back to software on every one
    #    (hang = job never completes: the helper's own 2 s job wait ends it, exit 9 -> 109; hang_session = stuck before
    #    the job, e.g. waiting for the device: the supervisor kills it -> 22)
    for m, want in [('crash', 23), ('joberr', 110), ('nojpeg', 111), ('open_fail', 106), ('session_fail', 107), ('hang', 109), ('hang_session', 22), ('nohw', 113)]:
        set_mode(m)
        t = time.time()
        r, sq, data, dt = hw(640, 480, 0, 64, 32, 256, 200)
        check(r['status'] == want and r['bytes'] == 0, 'helper %s -> status %d (want %d) after %.1fs' % (m, r['status'], want, dt / 1000))
    set_mode('ok')

    # 6. concurrent requests (icarosd forks a handler per connection)
    import threading
    res = []
    def one():
        r, sq, data, dt = hw(640, 480, 0, 64, 32, 256, 200); res.append(r['status'] == 0 and data == expected(64, 32, 256, 200))
    th = [threading.Thread(target=one) for _ in range(4)]
    [t.start() for t in th]; [t.join() for t in th]
    check(len(res) == 4 and all(res), '4 concurrent requests all ok')
    # 7. daemon still alive after all that
    r, sq, data, dt = hw(640, 480, 0, 64, 32, 256, 200)
    check(r['status'] == 0 and d.poll() is None, 'daemon alive and serving after the failure modes')
finally:
    d.kill(); d.wait()

# 8. helper teardown hang AFTER the result: its own alarm ends it with exit code 0 and the JPEG is already in the output
set_mode('slow_destroy')
fd = frame(640, 480); jpg = os.memfd_create('j'); pfd = memfd_with(params(640, 480, 0, 64, 32, 256, 200))
for f in (fd, jpg, pfd): os.set_inheritable(f, True)
t = time.time()
p = subprocess.run([os.path.join(BIN, 'talkman-hwjpeg-host'), str(fd), str(jpg), str(pfd)], env=env, pass_fds=[fd, jpg, pfd],
                   stderr=subprocess.PIPE, timeout=20)
dt = time.time() - t
check(p.returncode == 0 and 3 < dt < 6 and os.pread(jpg, 1 << 20, 0) == expected(64, 32, 256, 200),
      'teardown hang: helper leaves with exit 0 after its alarm (4 s) (%.1fs), result intact' % dt)
set_mode('ok')
p = subprocess.run([os.path.join(BIN, 'talkman-hwjpeg-host'), '1'], env=env, stderr=subprocess.PIPE, timeout=20)
check(p.returncode == 2, 'helper with wrong argument count exits 2')
print('e2e: %d failure(s)' % fails)
sys.exit(1 if fails else 0)
