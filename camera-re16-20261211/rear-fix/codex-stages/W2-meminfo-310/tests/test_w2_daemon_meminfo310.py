#!/usr/bin/env python3
"""W2 dynamic host IPC test for real talkman_icarosd.c + talkman_arc_worker_mgr.inc +
talkman_arc_worker_protocol.h.

Verifies:
  1. Linux 3.10.108 /proc/meminfo (no MemAvailable:) -> persistent worker starts & runs
     multiple shots cleanly, NO meminfo-unreadable, logs RE16_MEMAVAIL source=estimated-3.10
     who=icarosd EXACTLY ONCE across opens + multiple shots.
  2. Fail-closed on unreadable/corrupt 3.10 meminfo -> RE16_ARC_WORKER_SKIP reason=meminfo-unreadable.
  3. Low-memory 3.10 meminfo (< 350 MiB) -> RE16_ARC_WORKER_SKIP reason=low-memory.
  4. Precedence: arclsc=1 + arcwin1to1=1 on rear camera v7 (lsc_request, 3 fds) ->
     arcwin1to1 wins (RE16_ARC_WIN1TO1_FRAME source=sof-ack + 184 B v2 worker job);
     with arcwin1to1=0, v7 keeps exact pre-W2 168 B v1 job (zero impact).
"""
import os
import socket
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path

W2 = Path(__file__).resolve().parents[1]
WORK = W2.parents[3]
ARC_DIR = WORK / 'android-19/device/msft/talkman/camera/windows_arc'
FIXTURE = W2 / 'tests/meminfo-3.10.108-lumia950.txt'


def make_packet(camera: int, et_us: int, word8: int, raw_ns: int, ag: int = 0, dg: int = 0) -> bytes:
    w, h = (5344, 3744) if camera == 0 else (2592, 1944)
    stride = w * 2
    plane = stride * h
    bayer = 2 if camera == 0 else 1
    hdr = struct.pack('<10IQ2I', 0x5741524c, 2, w, h, stride, 10, bayer,
                      et_us, word8, plane, raw_ns, ag, dg)
    return hdr + b'\x00' * plane


def send_req(sock_path: str, version: int, camera: int, fds: list[int], pkt_bytes: int, seq: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
    s.settimeout(15.0)
    s.connect(sock_path)
    req = struct.pack('<5I', 0x43524154, version, camera, pkt_bytes, seq)
    s.sendmsg([req], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, struct.pack(f'{len(fds)}i', *fds))])
    rep = s.recv(64)
    s.close()
    assert len(rep) == 32, len(rep)
    return struct.unpack('<8I', rep)


def send_lifecycle(abstract_name: str, event: int, camera: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    msg = struct.pack('<4IQ', 0x43464C41, event, camera, 0, int(time.monotonic() * 1e6))
    s.sendto(msg, b'\0' + abstract_name.encode())
    s.close()


def send_frame_v2(abstract_name: str, raw_ns: int, et_ns: int, camera: int, frame: int,
                  iso: int, ag: int, dg: int, isp_dg: int, exif_flash: int, source: int,
                  flash_power: int, ev_sixths: int, awb_mode: int, has_ev_awb: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    msg = struct.pack('<2Q8IBBb5B2I',
                      raw_ns, et_ns, 0x32463341, camera, frame, iso, ag, dg, isp_dg, exif_flash,
                      source, flash_power, ev_sixths, awb_mode, 0, 0, has_ev_awb, 0, 0, 0)
    assert len(msg) == 64
    s.sendto(msg, b'\0' + abstract_name.encode())
    s.close()


def main():
    with tempfile.TemporaryDirectory(prefix='w2-daemon-310-') as td:
        tmp = Path(td)
        sock_main = str(tmp / 'windows-arc.sock')
        work_dir = str(tmp / 'arc-work')
        wsock_fmt = str(tmp / 'worker-%u.sock')
        sysd = tmp / 'sys'
        (sysd / 'thermal/thermal_zone0').mkdir(parents=True)
        (sysd / 'thermal/thermal_zone0/type').write_text('msm_therm\n')
        (sysd / 'thermal/thermal_zone0/temp').write_text('36000\n')
        (sysd / 'hwmon').mkdir()
        meminfo_file = tmp / 'meminfo'
        meminfo_file.write_text(FIXTURE.read_text())
        rec_dir = tmp / 'recorded'
        rec_dir.mkdir()
        worker_exe = tmp / 'rec-worker'
        cold_exe = tmp / 'mock-cold'
        abstract_lsc = f'talkman_w2_lsc_{os.getpid()}'
        abstract_apps = f'talkman_w2_apps_{os.getpid()}'

        rec_worker_c = tmp / 'rec_worker.c'
        rec_worker_c.write_text(f'''
#define _GNU_SOURCE
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
#include "talkman_arc_worker_protocol.h"

static volatile sig_atomic_t stop_flag;
static void on_sig(int s) {{ (void)s; stop_flag = 1; }}

int main(int argc, char **argv) {{
    signal(SIGTERM, on_sig);
    signal(SIGINT, on_sig);
    int lfd = -1, rfd = -1;
    for (int i = 1; i < argc; i++) {{
        if (!strcmp(argv[i], "--listen-fd") && i + 1 < argc) lfd = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--ready-fd") && i + 1 < argc) rfd = atoi(argv[++i]);
    }}
    if (lfd < 0) return 2;
    if (rfd >= 0) {{ unsigned char ok = 'R'; (void)write(rfd, &ok, 1); close(rfd); }}
    unsigned idx = 0;
    while (!stop_flag) {{
        struct pollfd p = {{lfd, POLLIN, 0}};
        if (poll(&p, 1, 500) <= 0) continue;
        int c = accept4(lfd, NULL, NULL, SOCK_CLOEXEC);
        if (c < 0) continue;
        struct arc_worker_job_v2 raw, job;
        memset(&raw, 0, sizeof(raw));
        char ctrl[CMSG_SPACE(3 * sizeof(int))];
        struct iovec iov = {{&raw, sizeof(raw)}};
        struct msghdr m = {{.msg_iov = &iov, .msg_iovlen = 1, .msg_control = ctrl, .msg_controllen = sizeof(ctrl)}};
        ssize_t n = recvmsg(c, &m, MSG_CMSG_CLOEXEC);
        int fds[3] = {{-1, -1, -1}}; unsigned nfd = 0;
        for (struct cmsghdr *cm = CMSG_FIRSTHDR(&m); cm; cm = CMSG_NXTHDR(&m, cm))
            if (cm->cmsg_level == SOL_SOCKET && cm->cmsg_type == SCM_RIGHTS) {{
                nfd = (unsigned)((cm->cmsg_len - CMSG_LEN(0)) / sizeof(int));
                memcpy(fds, CMSG_DATA(cm), nfd * sizeof(int));
            }}
        int ok = n > 0 && !(m.msg_flags & MSG_TRUNC) && arc_worker_job_decode(&raw, (size_t)n, &job);
        struct arc_worker_reply rep;
        memset(&rep, 0, sizeof(rep));
        rep.magic = ARC_WORKER_JOB_MAGIC;
        rep.version = ok ? job.base.version : ARC_WORKER_JOB_VERSION;
        rep.sequence = ok ? job.base.sequence : 0u;
        if (!ok) {{
            rep.status = 11;
            send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
            for (unsigned i = 0; i < nfd; i++) close(fds[i]);
            close(c);
            continue;
        }}
        char rpath[256];
        snprintf(rpath, sizeof(rpath), "{rec_dir}/job_%u.bin", job.base.sequence);
        FILE *rf = fopen(rpath, "wb");
        if (rf) {{ fwrite(&raw, 1, (size_t)n, rf); fclose(rf); }}
        if (job.base.flags & ARC_WFLAG_SHUTDOWN) {{
            rep.status = 0;
            send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
            close(c);
            break;
        }}
        uint32_t hd[14]; pread(fds[0], hd, sizeof(hd), 0);
        size_t out_bytes = (size_t)hd[2] * hd[3] * 3 / 2;
        ftruncate(fds[1], (off_t)out_bytes);
        rep.status = 0; rep.output_bytes = (uint32_t)out_bytes;
        rep.width = hd[2]; rep.height = hd[3]; rep.job_index = ++idx;
        send(c, &rep, sizeof(rep), MSG_NOSIGNAL);
        for (unsigned i = 0; i < nfd; i++) close(fds[i]);
        close(c);
    }}
    close(lfd);
    return 0;
}}
''')
        subprocess.check_call(['cc', '-m32', '-O2', f'-I{ARC_DIR}', str(rec_worker_c), '-o', str(worker_exe)])
        (tmp / 'mock_cold.c').write_text('int main(void){return 99;}\n')
        subprocess.check_call(['cc', '-O2', str(tmp / 'mock_cold.c'), '-o', str(cold_exe)])

        stubs_dir = tmp / 'inc'
        (stubs_dir / 'android').mkdir(parents=True)
        (stubs_dir / 'sys').mkdir(parents=True)
        (stubs_dir / 'android/log.h').write_text('''
#ifndef W2_LOG_H
#define W2_LOG_H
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
        stubs_c = tmp / 'stubs.c'
        stubs_c.write_text('''
#include <stdlib.h>
#include <string.h>
#include <sys/system_properties.h>
static int env_prop(const char *env, char *v) {
    const char *e = getenv(env);
    if (e && *e) { strcpy(v, e); return (int)strlen(v); }
    v[0] = '\\0'; return 0;
}
int __system_property_get(const char *name, char *value) {
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcworker")) return env_prop("T_ARCWORKER", value);
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcwin1to1")) return env_prop("T_ARCWIN1TO1", value);
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arclsc")) return env_prop("T_ARCLSC", value);
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcdirect")) { strcpy(value, "1"); return 1; }
    value[0] = '\\0'; return 0;
}
int __system_property_set(const char *name, const char *value) { (void)name; (void)value; return 0; }
''')

        mirror = tmp / 'windows_arc'
        mirror.mkdir()
        for f in ARC_DIR.glob('*'):
            if f.is_file():
                (mirror / f.name).write_bytes(f.read_bytes())

        uid = os.getuid()
        (mirror / 'talkman_arc_protocol.h').write_text(
            (mirror / 'talkman_arc_protocol.h').read_text().replace(
                '"/data/vendor/camera/windows-arc.sock"', f'"{sock_main}"'))
        wprot = (mirror / 'talkman_arc_worker_protocol.h').read_text()
        wprot = wprot.replace('"/vendor/bin/talkman-icaros-worker"', f'"{worker_exe}"')
        wprot = wprot.replace('"/data/vendor/camera/windows-arc-worker-%u.sock"', f'"{wsock_fmt}"')
        (mirror / 'talkman_arc_worker_protocol.h').write_text(wprot)
        (mirror / 'talkman_arc_hal_lsc.h').write_text(
            (mirror / 'talkman_arc_hal_lsc.h').read_text().replace('"talkman_arc_hal_lsc"', f'"{abstract_lsc}"'))
        (mirror / 'talkman_arc_hal_lsc.inc').write_text(
            (mirror / 'talkman_arc_hal_lsc.inc').read_text().replace(
                '(uid != 1047 && uid != 1006)', f'(uid != (uid_t){uid})'))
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
            f'-I{stubs_dir}', f'-I{mirror}', f'-I{ARC_DIR}',
            str(mirror / 'talkman_icarosd.c'), str(stubs_c), '-lm', '-ldl',
            '-o', str(daemon_bin)
        ])

        def start_daemon(env_overrides, log_name):
            if os.path.exists(sock_main):
                os.unlink(sock_main)
            for s in tmp.glob('worker-*.sock'):
                s.unlink()
            env = os.environ.copy()
            env.update(env_overrides)
            lf = open(tmp / log_name, 'wb')
            p = subprocess.Popen([str(daemon_bin)], stdout=lf, stderr=lf, env=env)
            for _ in range(100):
                if os.path.exists(sock_main):
                    break
                time.sleep(0.05)
            assert os.path.exists(sock_main), f'Daemon failed to start ({log_name})'
            return p, lf

        # Phase 1: kernel 3.10 meminfo + arcworker=1 + arcwin1to1=1 + arclsc=1 (rear v7 lsc_request!)
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '1', 'T_ARCLSC': '1'}, 'p1.log')
        try:
            send_lifecycle(abstract_lsc, 1, 0)  # OPEN rear -> parent spawns persistent worker & logs once
            time.sleep(0.25)
            send_lifecycle(abstract_lsc, 1, 0)  # second OPEN -> must NOT log RE16_MEMAVAIL again
            time.sleep(0.1)

            raw_ns = 3079666866094
            send_frame_v2(abstract_lsc, raw_ns, 39909000, 0, 213, 429, 2048, 256, 0, 0x10, 2, 0, 0, 0, 4)
            time.sleep(0.1)
            pkt = make_packet(0, 39909, 429, raw_ns, ag=0, dg=0)
            lsc_bytes = struct.pack('<884f', *([1.0] * 884))
            for seq in (101, 102):
                pfd = os.memfd_create('p'); ofd = os.memfd_create('o'); lfd = os.memfd_create('l')
                os.pwrite(pfd, pkt, 0)
                os.pwrite(lfd, lsc_bytes, 0)
                rep = send_req(sock_main, 7, 0, [pfd, ofd, lfd], len(pkt), seq)
                assert rep[3] == 0, f'v7 rear shot seq={seq} failed: {rep}'
                os.close(pfd); os.close(ofd); os.close(lfd)
                jb = (rec_dir / f'job_{seq}.bin').read_bytes()
                assert len(jb) == 184, f'Expected 184 B v2 job for v7+arcwin1to1=1, got {len(jb)}'
                _, ver, _, _, flags, _ = struct.unpack_from('<6I', jb, 0)
                assert ver == 2 and (flags & (1 << 8)) != 0, (ver, hex(flags))
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()
        log1 = (tmp / 'p1.log').read_text(errors='replace')
        est_hits = [ln for ln in log1.splitlines() if 'RE16_MEMAVAIL source=estimated-3.10 who=icarosd' in ln]
        assert len(est_hits) == 1, f'Expected exactly 1 RE16_MEMAVAIL log, got {len(est_hits)}:\n{log1}'
        assert 'avail_kb=962187' in est_hits[0], est_hits[0]
        assert 'meminfo-unreadable' not in log1, log1
        assert 'RE16_ARC_WIN1TO1_FRAME camera=0' in log1 and 'source=sof-ack' in log1, log1
        print('  [1] 3.10 meminfo + arcworker=1 + arclsc=1 + arcwin1to1=1 (v7 rear): persistent worker 2/2 OK, 184 B v2 job, RE16_MEMAVAIL logged once OK')

        # Phase 2: zero-impact when arcwin1to1=0 + arclsc=1 (v7 keeps 168 B v1 job)
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '0', 'T_ARCLSC': '1'}, 'p2.log')
        try:
            send_lifecycle(abstract_lsc, 1, 0)
            time.sleep(0.25)
            pkt = make_packet(0, 39909, 429, 3079666866999, ag=2048, dg=256)
            lsc_bytes = struct.pack('<884f', *([1.0] * 884))
            pfd = os.memfd_create('p'); ofd = os.memfd_create('o'); lfd = os.memfd_create('l')
            os.pwrite(pfd, pkt, 0); os.pwrite(lfd, lsc_bytes, 0)
            rep = send_req(sock_main, 7, 0, [pfd, ofd, lfd], len(pkt), 201)
            assert rep[3] == 0, rep
            os.close(pfd); os.close(ofd); os.close(lfd)
            jb = (rec_dir / 'job_201.bin').read_bytes()
            assert len(jb) == 168, f'Expected 168 B v1 job when arcwin1to1=0, got {len(jb)}'
            _, ver, _, _, flags, _ = struct.unpack_from('<6I', jb, 0)
            assert ver == 1 and (flags & (1 << 8)) == 0
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()
        log2 = (tmp / 'p2.log').read_text(errors='replace')
        assert 'RE16_ARC_WIN1TO1_FRAME' not in log2, log2
        print('  [2] 3.10 meminfo + arclsc=1 + arcwin1to1=0 (v7 rear): exact 168 B v1 job, zero-impact OK')

        # Phase 3: fail-closed when meminfo is truncated / unreadable
        meminfo_file.write_text('MemTotal: 2776844 kB\n')
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '1', 'T_ARCLSC': '0'}, 'p3.log')
        try:
            send_lifecycle(abstract_lsc, 1, 0)
            time.sleep(0.25)
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()
        log3 = (tmp / 'p3.log').read_text(errors='replace')
        assert 'RE16_ARC_WORKER_SKIP camera=0 reason=meminfo-unreadable' in log3 and 'errno=22' in log3, log3
        print('  [3] Corrupt/truncated meminfo: fail-closed (meminfo-unreadable errno=22) OK')

        # Phase 4: low-memory 3.10 meminfo (< 350 MiB) -> low-memory skip
        meminfo_file.write_text(
            'MemTotal: 2776844 kB\nMemFree: 20000 kB\nActive(file): 100000 kB\n'
            'Inactive(file): 50000 kB\nSReclaimable: 10000 kB\n'
        )
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '1', 'T_ARCLSC': '0'}, 'p4.log')
        try:
            send_lifecycle(abstract_lsc, 1, 0)
            time.sleep(0.25)
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()
        log4 = (tmp / 'p4.log').read_text(errors='replace')
        assert 'RE16_ARC_WORKER_SKIP camera=0 reason=low-memory' in log4, log4
        print('  [4] Low-memory 3.10 meminfo (< 350 MiB): rejected (reason=low-memory) OK')

    print('ALL W2 DAEMON MEMINFO-310 & PRECEDENCE TESTS PASSED')


if __name__ == '__main__':
    main()
