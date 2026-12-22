#!/usr/bin/env python3
"""N5 End-to-End host IPC test for real `talkman_icarosd.c` + `talkman_arc_worker_mgr.inc`.

Compiles the real `talkman_icarosd.c` against host stubs (redirecting only paths
and prop/thermal/boost hooks to a temporary test directory) and a fast mock
`talkman-icaros-worker` speaking the exact `arc_worker_job`/`arc_worker_reply`
SOCK_SEQPACKET + SCM_RIGHTS protocol, plus a mock cold `talkman-icaros-direct-analyzer`.

Verifies live IPC end-to-end:
  1. Camera OPEN lifecycle datagram spawns persistent worker for camera 0.
  2. Shot #1 & Shot #2 execute on the SAME persistent worker PID (job=1, job=2),
     boost property toggles 0 -> 1 -> 0 per shot, output NV12 is delivered cleanly.
  3. Thermal guard: when msm_therm >= 48000 mC, boost is SKIPPED (stays 0) while
     persistent worker still completes the job.
  4. Camera switch OPEN(1) stops camera 0 worker and spawns camera 1 worker.
  5. Camera CLOSE(1) stops camera 1 worker and removes its socket.
  6. Worker crash/error transparently falls back to cold direct analyzer (status=0).
"""
import os
import re
import socket
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path

stage = Path(__file__).resolve().parents[1]
work = stage.parents[3]
arc_dir = work / 'android-19/device/msft/talkman/camera/windows_arc'


def make_valid_packet(camera: int, fill_byte: int) -> bytes:
    w, h = (5344, 3744) if camera == 0 else (2592, 1944)
    stride = w * 2
    plane = stride * h
    bayer = 2 if camera == 0 else 1
    # [0]magic [1]ver=2 [2]w [3]h [4]stride [5]bits=10 [6]bayer [7]et_us [8]iso
    # [9]plane [10..11]ts_ns [12]ag=512 [13]dg=256
    hdr = struct.pack('<10IQ2I', 0x5741524c, 2, w, h, stride, 10, bayer,
                      20000, 100, plane, 1234567890123, 512, 256)
    return hdr + bytes([fill_byte]) * plane


def send_arc_request(sock_path: str, camera: int, pkt_fd: int, out_fd: int, pkt_bytes: int, seq: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
    s.settimeout(15.0)
    s.connect(sock_path)
    req = struct.pack('<5I', 0x43524154, 1, camera, pkt_bytes, seq)
    s.sendmsg([req], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, struct.pack('2i', pkt_fd, out_fd))])
    rep = s.recv(64)
    s.close()
    assert len(rep) == 32, len(rep)
    return struct.unpack('<8I', rep)


def send_lifecycle(abstract_name: str, event: int, camera: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    msg = struct.pack('<4IQ', 0x43464C41, event, camera, 0, int(time.monotonic() * 1e6))
    s.sendto(msg, b'\0' + abstract_name.encode())
    s.close()


def main():
    with tempfile.TemporaryDirectory(prefix='n5-daemon-e2e-') as td:
        tmp = Path(td)
        sock_main = str(tmp / 'windows-arc.sock')
        work_dir = str(tmp / 'arc-work')
        wsock_fmt = str(tmp / 'worker-%u.sock')
        # N5b #3: msm_therm is found by sensor name (type == msm_therm), not by hwmon index.
        sysd = tmp / 'sys'
        for zone, ztype, zval in (('thermal_zone0', 'pm8994_tz', '61000'), ('thermal_zone7', 'msm_therm', '38000')):
            (sysd / 'thermal' / zone).mkdir(parents=True)
            (sysd / 'thermal' / zone / 'type').write_text(ztype + '\n')
            (sysd / 'thermal' / zone / 'temp').write_text(zval + '\n')
        (sysd / 'hwmon').mkdir()
        therm_file = sysd / 'thermal' / 'thermal_zone7' / 'temp'
        meminfo_file = tmp / 'meminfo'
        meminfo_ok = 'MemTotal:        2912340 kB\nMemFree:          110200 kB\nMemAvailable:     900000 kB\n'
        meminfo_file.write_text(meminfo_ok)
        boost_log = tmp / 'boost.log'
        boost_log.write_text('')
        worker_exe = tmp / 'mock-worker'
        cold_exe = tmp / 'mock-cold'
        abstract_lsc = f'talkman_n5_lsc_{os.getpid()}'
        abstract_apps = f'talkman_n5_apps_{os.getpid()}'

        # 1. Build mock persistent worker speaking exact arc_worker_job/arc_worker_reply
        mock_worker_c = tmp / 'mock_worker.c'
        mock_worker_c.write_text(f'''
#define _GNU_SOURCE
#include <errno.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <unistd.h>
#include "talkman_arc_worker_protocol.h"

static volatile sig_atomic_t stop_flag;
static void on_sig(int s) {{ (void)s; stop_flag = 1; }}

int main(int argc, char **argv) {{
    signal(SIGTERM, on_sig);
    signal(SIGINT, on_sig);
    int lfd = -1, rfd = -1, cam = 0;
    for (int i = 1; i < argc; i++) {{
        if (!strcmp(argv[i], "--listen-fd") && i + 1 < argc) lfd = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--ready-fd") && i + 1 < argc) rfd = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--camera") && i + 1 < argc) cam = atoi(argv[++i]);
    }}
    if (lfd < 0) return 2;
    if (rfd >= 0) {{ unsigned char ok = 'R'; (void)write(rfd, &ok, 1); close(rfd); }}
    uint32_t jobs = 0;
    while (!stop_flag) {{
        struct pollfd p = {{lfd, POLLIN, 0}};
        int pr = poll(&p, 1, 500);
        if (pr <= 0) continue;
        int c = accept4(lfd, NULL, NULL, SOCK_CLOEXEC);
        if (c < 0) continue;
        struct arc_worker_job job;
        memset(&job, 0, sizeof(job));
        char ctrl[CMSG_SPACE(3 * sizeof(int))];
        struct iovec iov = {{&job, sizeof(job)}};
        struct msghdr m = {{.msg_iov = &iov, .msg_iovlen = 1, .msg_control = ctrl, .msg_controllen = sizeof(ctrl)}};
        ssize_t n = recvmsg(c, &m, MSG_CMSG_CLOEXEC);
        int fds[3] = {{-1, -1, -1}}; unsigned nfd = 0;
        for (struct cmsghdr *cm = CMSG_FIRSTHDR(&m); cm; cm = CMSG_NXTHDR(&m, cm))
            if (cm->cmsg_level == SOL_SOCKET && cm->cmsg_type == SCM_RIGHTS) {{
                nfd = (unsigned)((cm->cmsg_len - CMSG_LEN(0)) / sizeof(int));
                memcpy(fds, CMSG_DATA(cm), nfd * sizeof(int));
            }}
        struct arc_worker_reply rep;
        memset(&rep, 0, sizeof(rep));
        rep.magic = ARC_WORKER_JOB_MAGIC; rep.version = ARC_WORKER_JOB_VERSION; rep.sequence = job.sequence;
        if (n == (ssize_t)sizeof(job) && (job.flags & ARC_WFLAG_SHUTDOWN)) {{
            rep.status = 0; send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
            close(c); break;
        }}
        if (getenv("N5_FAIL_WORKER") && !strcmp(getenv("N5_FAIL_WORKER"), "1")) {{
            rep.status = 77; send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
            for (unsigned i = 0; i < nfd; i++) close(fds[i]);
            close(c); continue;
        }}
        uint32_t hd[14]; pread(fds[0], hd, sizeof(hd), 0);
        uint32_t w = hd[2], h = hd[3];
        size_t out_bytes = (size_t)w * h * 3 / 2;
        uint8_t tag = (uint8_t)(0x40 + cam * 0x10 + (++jobs));
        uint8_t block[65536]; memset(block, tag, sizeof(block));
        size_t done = 0;
        while (done < out_bytes) {{
            size_t chunk = sizeof(block) < out_bytes - done ? sizeof(block) : out_bytes - done;
            pwrite(fds[1], block, chunk, (off_t)done);
            done += chunk;
        }}
        rep.status = 0; rep.output_bytes = (uint32_t)out_bytes; rep.width = w; rep.height = h;
        rep.job_index = jobs; rep.compiles = 0; rep.links = (jobs == 1) ? 22 : 0;
        rep.rss_kb = 140000; rep.live_bytes = 20000000; rep.total_us = 12000;
        send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
        for (unsigned i = 0; i < nfd; i++) close(fds[i]);
        close(c);
    }}
    close(lfd);
    return 0;
}}
''')
        subprocess.check_call(['cc', '-m32', '-O2', f'-I{arc_dir}', str(mock_worker_c), '-o', str(worker_exe)])

        # 2. Build mock cold analyzer (writes 0xCC fill directly to TALKMAN_ARC_OUTPUT_FD)
        mock_cold_c = tmp / 'mock_cold.c'
        mock_cold_c.write_text('''
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int main(int argc, char **argv) {
    if (argc < 8) return 2;
    FILE *f = fopen(argv[7], "rb");
    if (!f) return 3;
    uint32_t hd[14];
    if (fread(hd, sizeof(hd), 1, f) != 1) return 4;
    fclose(f);
    size_t out_bytes = (size_t)hd[2] * hd[3] * 3 / 2;
    const char *ofd = getenv("TALKMAN_ARC_OUTPUT_FD");
    uint8_t block[65536]; memset(block, 0xCC, sizeof(block));
    if (ofd) {
        int fd = atoi(ofd);
        size_t done = 0;
        while (done < out_bytes) {
            size_t ch = sizeof(block) < out_bytes - done ? sizeof(block) : out_bytes - done;
            pwrite(fd, block, ch, (off_t)done);
            done += ch;
        }
    } else {
        char p[256]; snprintf(p, sizeof(p), "%s/frame0-output0.bin", argv[5]);
        FILE *o = fopen(p, "wb");
        size_t done = 0;
        while (done < out_bytes) {
            size_t ch = sizeof(block) < out_bytes - done ? sizeof(block) : out_bytes - done;
            fwrite(block, 1, ch, o);
            done += ch;
        }
        fclose(o);
    }
    return 0;
}
''')
        subprocess.check_call(['cc', '-O2', str(mock_cold_c), '-o', str(cold_exe)])

        # 3. Build host talkman-icarosd from real sources with redirected test paths/stubs
        stubs_dir = tmp / 'inc'
        (stubs_dir / 'android').mkdir(parents=True)
        (stubs_dir / 'sys').mkdir(parents=True)
        (stubs_dir / 'android/log.h').write_text('''
#ifndef N5_STUB_ANDROID_LOG_H
#define N5_STUB_ANDROID_LOG_H
#include <stdarg.h>
#include <stdio.h>
#define ANDROID_LOG_INFO 4
#define ANDROID_LOG_WARN 5
#define ANDROID_LOG_ERROR 6
static inline int __android_log_print(int p, const char *t, const char *fmt, ...) {
    (void)p; va_list ap; va_start(ap, fmt);
    fprintf(stderr, "%s: ", t); vfprintf(stderr, fmt, ap); fprintf(stderr, "\\n");
    va_end(ap); return 0;
}
#endif
''')
        (stubs_dir / 'sys/system_properties.h').write_text('''
#define PROP_VALUE_MAX 92
int __system_property_get(const char *name, char *value);
int __system_property_set(const char *name, const char *value);
''')

        stubs_c = tmp / 'host_stubs.c'
        stubs_c.write_text(f'''
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/system_properties.h>
int __system_property_get(const char *name, char *value) {{
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcworker")) {{
        const char *e = getenv("N5_ARCWORKER");
        strcpy(value, (e && *e) ? e : "1"); return 1;
    }}
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcdirect")) {{
        strcpy(value, "1"); return 1;
    }}
    value[0] = '\\0'; return 0;
}}
int __system_property_set(const char *name, const char *value) {{
    FILE *f = fopen("{boost_log}", "a");
    if (f) {{ fprintf(f, "%s=%s\\n", name, value); fclose(f); }}
    return 0;
}}
''')

        # Mirror talkman_icarosd.c and headers with redirected paths only
        mirror = tmp / 'windows_arc'
        mirror.mkdir()
        for f in arc_dir.glob('*'):
            if f.is_file():
                (mirror / f.name).write_bytes(f.read_bytes())

        # Redirect socket, worker exe, direct analyzer exe, work_dir, therm path, and UID checks for non-root host test
        uid = os.getuid()
        prot = (mirror / 'talkman_arc_protocol.h').read_text()
        prot = prot.replace('"/data/vendor/camera/windows-arc.sock"', f'"{sock_main}"')
        (mirror / 'talkman_arc_protocol.h').write_text(prot)

        wprot = (mirror / 'talkman_arc_worker_protocol.h').read_text()
        wprot = wprot.replace('"/vendor/bin/talkman-icaros-worker"', f'"{worker_exe}"')
        wprot = wprot.replace('"/data/vendor/camera/windows-arc-worker-%u.sock"', f'"{wsock_fmt}"')
        (mirror / 'talkman_arc_worker_protocol.h').write_text(wprot)

        hlsc = (mirror / 'talkman_arc_hal_lsc.h').read_text()
        hlsc = hlsc.replace('"talkman_arc_hal_lsc"', f'"{abstract_lsc}"')
        (mirror / 'talkman_arc_hal_lsc.h').write_text(hlsc)

        hlsc_inc = (mirror / 'talkman_arc_hal_lsc.inc').read_text()
        hlsc_inc = hlsc_inc.replace('(uid != 1047 && uid != 1006)', f'(uid != (uid_t){uid})')
        (mirror / 'talkman_arc_hal_lsc.inc').write_text(hlsc_inc)

        dsrc = (mirror / 'talkman_icarosd.c').read_text()
        dsrc = dsrc.replace('"/vendor/bin/talkman-icaros-direct-analyzer"', f'"{cold_exe}"')
        dsrc = dsrc.replace('"/data/vendor/camera/arc-work"', f'"{work_dir}"')
        dsrc = dsrc.replace('"talkman_arc"', f'"{abstract_apps}"')
        dsrc = dsrc.replace('(peer.uid!=0&&peer.uid!=1047&&peer.uid!=1006)', f'(peer.uid!=(uid_t){uid})')
        (mirror / 'talkman_icarosd.c').write_text(dsrc)

        daemon_bin = tmp / 'talkman-icarosd-host'
        subprocess.check_call([
            'cc', '-m32', '-O2', '-Wno-unused-function', '-Wno-attributes', '-rdynamic',
            f'-DARC_WORKER_THERMAL_DIR="{sysd}/thermal"', f'-DARC_WORKER_HWMON_DIR="{sysd}/hwmon"',
            f'-DARC_WORKER_MEMINFO_PATH="{meminfo_file}"',
            f'-I{stubs_dir}', f'-I{mirror}', f'-I{arc_dir}',
            str(mirror / 'talkman_icarosd.c'), str(stubs_c), '-lm', '-ldl',
            '-o', str(daemon_bin)
        ])

        log_path = tmp / 'daemon.log'
        log_f = open(log_path, 'wb')
        proc = subprocess.Popen([str(daemon_bin)], stdout=log_f, stderr=log_f)
        try:
            # Wait for daemon socket
            for _ in range(100):
                if os.path.exists(sock_main):
                    break
                time.sleep(0.05)
            assert os.path.exists(sock_main), 'Daemon did not create socket'

            # Test 1: Camera 0 OPEN lifecycle pre-warms persistent worker
            send_lifecycle(abstract_lsc, 1, 0)  # OPEN cam 0
            wsock0 = wsock_fmt % 0
            for _ in range(100):
                if os.path.exists(wsock0):
                    break
                time.sleep(0.05)
            assert os.path.exists(wsock0), 'Worker 0 socket was not created on OPEN'
            print('  [1] OPEN(0) pre-warmed persistent worker 0 OK')

            # Test 2: Shot 1 and Shot 2 on SAME persistent worker 0 (verify boost 1->0 and job=1,2)
            pkt0 = make_valid_packet(0, 0x11)
            for seq, expected_tag in [(1, 0x41), (2, 0x42)]:
                pfd = os.memfd_create('pkt')
                ofd = os.memfd_create('out')
                os.pwrite(pfd, pkt0, 0)
                rep = send_arc_request(sock_main, 0, pfd, ofd, len(pkt0), seq)
                assert rep[3] == 0, f'Shot {seq} failed: {rep}'
                assert rep[4] == 5344 * 3744 * 3 // 2
                first_byte = os.pread(ofd, 1, 0)[0]
                assert first_byte == expected_tag, f'Shot {seq} expected tag {hex(expected_tag)}, got {hex(first_byte)}'
                os.close(pfd); os.close(ofd)
            boosts = [l for l in boost_log.read_text().splitlines() if l]
            assert boosts.count('vendor.camera.talkman.arcboost=1') == 2, boosts
            assert boosts[-1] == 'vendor.camera.talkman.arcboost=0', boosts
            print(f'  [2] Shot 1 & Shot 2 ran on SAME warm worker 0 (tags 0x41, 0x42), boost transitions={len(boosts)} OK')

            # Test 3: Thermal ceiling (>= 48000 mC) skips boost while still running shot 3 on warm worker!
            therm_file.write_text('49500\n')
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt0, 0)
            rep = send_arc_request(sock_main, 0, pfd, ofd, len(pkt0), 3)
            assert rep[3] == 0 and os.pread(ofd, 1, 0)[0] == 0x43
            os.close(pfd); os.close(ofd)
            boosts_after = [l for l in boost_log.read_text().splitlines() if l]
            assert boosts_after.count('vendor.camera.talkman.arcboost=1') == 2, f'Boost fired above 48C: {boosts_after}'
            print('  [3] Thermal ceiling 49.5 C skipped boost while warm worker completed Shot 3 (tag 0x43) OK')

            # Test 3b (N5b #3): unreadable sensor is fail-closed -> no boost, job still runs warm
            therm_file.unlink()
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt0, 0)
            rep = send_arc_request(sock_main, 0, pfd, ofd, len(pkt0), 31)
            assert rep[3] == 0 and os.pread(ofd, 1, 0)[0] == 0x44, rep
            os.close(pfd); os.close(ofd)
            boosts_after = [l for l in boost_log.read_text().splitlines() if l]
            assert boosts_after.count('vendor.camera.talkman.arcboost=1') == 2, f'Boost fired with unreadable sensor: {boosts_after}'
            print('  [3b] Unreadable msm_therm -> fail-closed, no boost, warm job still OK')

            # Test 4: Camera switch OPEN(1) stops worker 0 and spawns worker 1
            therm_file.write_text('36000\n')
            send_lifecycle(abstract_lsc, 1, 1)  # OPEN cam 1
            wsock1 = wsock_fmt % 1
            for _ in range(100):
                if os.path.exists(wsock1) and not os.path.exists(wsock0):
                    break
                time.sleep(0.05)
            assert os.path.exists(wsock1) and not os.path.exists(wsock0), 'Camera switch 0->1 failed'
            pkt1 = make_valid_packet(1, 0x22)
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt1, 0)
            rep = send_arc_request(sock_main, 1, pfd, ofd, len(pkt1), 4)
            assert rep[3] == 0 and rep[4] == 2592 * 1944 * 3 // 2 and os.pread(ofd, 1, 0)[0] == 0x51
            os.close(pfd); os.close(ofd)
            print('  [4] Camera switch 0->1 tore down worker 0 and warmed worker 1 (tag 0x51) OK')

            # Test 5: Camera CLOSE(1) stops worker 1 and cleans up socket
            send_lifecycle(abstract_lsc, 2, 1)  # CLOSE cam 1
            for _ in range(100):
                if not os.path.exists(wsock1):
                    break
                time.sleep(0.05)
            assert not os.path.exists(wsock1), 'Worker 1 was not torn down on CLOSE'
            print('  [5] CLOSE(1) cleanly released worker 1 and socket OK')

            # Test 5b (N5b #2): unreadable /proc/meminfo is fail-closed -> no persistent worker, cold path
            meminfo_file.unlink()
            send_lifecycle(abstract_lsc, 1, 0)  # OPEN cam 0
            time.sleep(1.0)
            assert not os.path.exists(wsock0), 'Worker spawned although MemAvailable is unreadable'
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt0, 0)
            rep = send_arc_request(sock_main, 0, pfd, ofd, len(pkt0), 51)
            assert rep[3] == 0 and os.pread(ofd, 1, 0)[0] == 0xCC, f'meminfo fail-closed did not use cold path: {rep}'
            os.close(pfd); os.close(ofd)
            # low (readable) memory also refuses the persistent worker
            meminfo_file.write_text('MemTotal: 2912340 kB\nMemAvailable:     100000 kB\n')
            send_lifecycle(abstract_lsc, 1, 0)
            time.sleep(1.0)
            assert not os.path.exists(wsock0), 'Worker spawned under low MemAvailable'
            meminfo_file.write_text(meminfo_ok)
            send_lifecycle(abstract_lsc, 2, 0)  # CLOSE cam 0 (clean state for next test)
            time.sleep(0.3)
            print('  [5b] meminfo unreadable/low -> fail-closed: no worker, cold fallback OK')

            # Test 6: Worker failure triggers seamless cold fallback (mock-cold returns 0xCC)
            os.environ['N5_FAIL_WORKER'] = '1'
            # Restart daemon with N5_FAIL_WORKER=1 so spawned worker fails job
            proc.terminate(); proc.wait(timeout=5)
            proc = subprocess.Popen([str(daemon_bin)], stdout=log_f, stderr=log_f, env=os.environ.copy())
            for _ in range(100):
                if os.path.exists(sock_main):
                    break
                time.sleep(0.05)
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt1, 0)
            rep = send_arc_request(sock_main, 1, pfd, ofd, len(pkt1), 5)
            assert rep[3] == 0 and os.pread(ofd, 1, 0)[0] == 0xCC, f'Cold fallback failed: rep={rep}'
            os.close(pfd); os.close(ofd)
            print('  [6] Worker error triggered seamless cold fallback (tag 0xCC, status=0) OK')

            log_f.flush()
            dlog = log_path.read_text(errors='replace')
            for marker in ('RE16_ARC_WORKER_SPAWN', 'RE16_ARC_WORKER_WARM', 'RE16_ARC_WORKER_JOB',
                           'RE16_ARC_WORKER_STOP', 'RE16_ARC_WORKER_FALLBACK'):
                assert marker in dlog, f'Missing log marker {marker}'
            print('  [7] All expected daemon log markers verified OK')
        finally:
            proc.terminate()
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc.kill()
            log_f.close()

        # Test 8 (N5b #1): re16.arcworker=0 -> zero property writes, no worker, no lifecycle reaction,
        # cold/stock path unchanged.
        boost_log.write_text('')
        for stale in tmp.glob('worker-*.sock'):
            stale.unlink()
        env0 = os.environ.copy(); env0['N5_ARCWORKER'] = '0'; env0.pop('N5_FAIL_WORKER', None)
        log0 = open(tmp / 'daemon0.log', 'wb')
        proc0 = subprocess.Popen([str(daemon_bin)], stdout=log0, stderr=log0, env=env0)
        try:
            for _ in range(100):
                if os.path.exists(sock_main):
                    break
                time.sleep(0.05)
            assert os.path.exists(sock_main), 'Daemon (arcworker=0) did not create socket'
            # With arcworker=0 (and HAL-LSC off) the lifecycle listener is not even bound.
            try:
                send_lifecycle(abstract_lsc, 1, 0)
                listener = True
            except ConnectionRefusedError:
                listener = False
            time.sleep(0.8)
            assert not os.path.exists(wsock_fmt % 0), 'Worker spawned with arcworker=0'
            pfd = os.memfd_create('pkt'); ofd = os.memfd_create('out')
            os.pwrite(pfd, pkt0, 0)
            rep = send_arc_request(sock_main, 0, pfd, ofd, len(pkt0), 80)
            assert rep[3] == 0 and os.pread(ofd, 1, 0)[0] == 0xCC, rep
            os.close(pfd); os.close(ofd)
            try:
                send_lifecycle(abstract_lsc, 2, 0)
            except ConnectionRefusedError:
                pass
            time.sleep(0.3)
            assert boost_log.read_text() == '', f'arcworker=0 wrote properties: {boost_log.read_text()!r}'
            print(f'  [8] arcworker=0: zero property writes, no worker, lifecycle listener bound={listener}, cold path unchanged OK')
        finally:
            proc0.terminate()
            try:
                proc0.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc0.kill()
            log0.close()

    print('\nALL N5 DAEMON E2E TESTS PASSED')


if __name__ == '__main__':
    main()
