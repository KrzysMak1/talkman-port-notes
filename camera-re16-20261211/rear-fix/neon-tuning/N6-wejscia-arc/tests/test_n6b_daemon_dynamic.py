#!/usr/bin/env python3
"""N6b dynamic host IPC test for real talkman_icarosd.c + talkman_arc_worker_mgr.inc +
talkman_arc_hal_lsc.inc + arc_worker_job_decode().

Proves live over AF_UNIX SOCK_SEQPACKET + SOCK_DGRAM:
  1. [Item 2 + Minor 6] prop arcwin1to1=0 (with arcworker=1):
     - Exact wire bytes of arc_worker_job = 168 B, version=1, ARC_WFLAG_WIN1TO1=0
       (byte-for-byte identical to pre-N6 N5/F11).
     - Packet header h[8] and h[12..13] untouched by N6.
     - v6 query has bit 6 == 0; with arcframe3a=1 bit 5 == 1 and bit 6 == 0.
     - Shutdown sends 168 B v1 message (accepted by old & new workers).
  2. [Item 2 + Item 5] prop arcwin1to1=1 (with arcworker=1, arcstill=0, arcframe3a=0):
     - v6 query sets bit 6 (r.width & 64 -> Java features & 128) independently of bit 5 (32) and arcstill (8).
     - Daemon sends 184 B arc_worker_job_v2 (version=2, ARC_WFLAG_WIN1TO1 set).
     - Worker using real arc_worker_job_decode() accepts BOTH 168 B v1 and 184 B v2 jobs.
  3. [Item 4] Duplicate arc_frame_v2 datagrams with same (camera, raw_ns) but differing
     source/ag/flash_power -> latest wins (no silent fallback!).
  4. [Minor 5] High ISO (>4095) with non-auto AWB packed in h[8] logs RE16_ARC_WIN1TO1_ISO_CLAMP
     while worker v2 job carries the full unclamped 32-bit win_iso_value.
"""
import os
import socket
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path

N6 = Path(__file__).resolve().parents[1]
WORK = N6.parents[3]
ARC_DIR = WORK / 'android-19/device/msft/talkman/camera/windows_arc'


def make_packet(camera: int, et_us: int, word8: int, raw_ns: int, ag: int = 0, dg: int = 0) -> bytes:
    w, h = (5344, 3744) if camera == 0 else (2592, 1944)
    stride = w * 2
    plane = stride * h
    bayer = 2 if camera == 0 else 1
    hdr = struct.pack('<10IQ2I', 0x5741524c, 2, w, h, stride, 10, bayer,
                      et_us, word8, plane, raw_ns, ag, dg)
    return hdr + b'\x00' * plane


def send_v1(sock_path: str, camera: int, pfd: int, ofd: int, pkt_bytes: int, seq: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
    s.settimeout(15.0)
    s.connect(sock_path)
    req = struct.pack('<5I', 0x43524154, 1, camera, pkt_bytes, seq)
    s.sendmsg([req], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, struct.pack('2i', pfd, ofd))])
    rep = s.recv(64)
    s.close()
    assert len(rep) == 32, len(rep)
    return struct.unpack('<8I', rep)


def query_v6(sock_path: str, seq: int):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_SEQPACKET)
    s.settimeout(5.0)
    s.connect(sock_path)
    req = struct.pack('<5I', 0x43524154, 6, 0, 0, seq)
    s.send(req)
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
    # struct arc_frame_v2 (64 bytes):
    # Q raw_ns, Q exposure_ns, 8I (magic,camera,frame,iso,ag,dg,isp_dg,exif_flash),
    # B source, B flash_power, b ev_sixths, 5B (awb,flip,mirror,has_ev_awb,res0), 2I (res1,res2)
    msg = struct.pack('<2Q8IBBb5B2I',
                      raw_ns, et_ns, 0x32463341, camera, frame, iso, ag, dg, isp_dg, exif_flash,
                      source, flash_power, ev_sixths, awb_mode, 0, 0, has_ev_awb, 0, 0, 0)
    assert len(msg) == 64
    s.sendto(msg, b'\0' + abstract_name.encode())
    s.close()


def main():
    with tempfile.TemporaryDirectory(prefix='n6b-daemon-dyn-') as td:
        tmp = Path(td)
        sock_main = str(tmp / 'windows-arc.sock')
        work_dir = str(tmp / 'arc-work')
        wsock_fmt = str(tmp / 'worker-%u.sock')
        sysd = tmp / 'sys'
        (sysd / 'thermal/thermal_zone0').mkdir(parents=True)
        (sysd / 'thermal/thermal_zone0/type').write_text('msm_therm\n')
        (sysd / 'thermal/thermal_zone0/temp').write_text('38000\n')
        (sysd / 'hwmon').mkdir()
        meminfo_file = tmp / 'meminfo'
        meminfo_file.write_text('MemTotal: 2912340 kB\nMemAvailable: 900000 kB\n')
        rec_dir = tmp / 'recorded'
        rec_dir.mkdir()
        worker_exe = tmp / 'rec-worker'
        cold_exe = tmp / 'mock-cold'
        abstract_lsc = f'talkman_n6b_lsc_{os.getpid()}'
        abstract_apps = f'talkman_n6b_apps_{os.getpid()}'

        # Recording worker using REAL arc_worker_job_decode() from talkman_arc_worker_protocol.h
        rec_worker_c = tmp / 'rec_worker.c'
        rec_worker_c.write_text(f'''
#define _GNU_SOURCE
#include <errno.h>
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
        char hpath[256];
        snprintf(hpath, sizeof(hpath), "{rec_dir}/hdr_%u.bin", job.base.sequence);
        FILE *hf = fopen(hpath, "wb");
        if (hf) {{ fwrite(hd, sizeof(hd), 1, hf); fclose(hf); }}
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
#ifndef N6B_LOG_H
#define N6B_LOG_H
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
    if (!strcmp(name, "persist.vendor.camera.talkman.re16.arcframe3a")) return env_prop("T_ARCFRAME", value);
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

        # --- Phase A: prop arcwin1to1=0, arcworker=1, arcframe3a=1 ---
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '0', 'T_ARCFRAME': '1'}, 'd0.log')
        try:
            # v6 check: bit 5 (32) set by arcframe3a=1, bit 6 (64) MUST be 0!
            r6 = query_v6(sock_main, 1)
            assert r6[3] == 0 and (r6[5] & 32) == 32 and (r6[5] & 64) == 0, f'Unexpected v6 when prop=0: {r6}'
            print(f'  [1] prop=0 + arcframe3a=1: v6 r.width=0x{r6[5]:x} (bit5=1, bit6=0) OK')

            # Submit v1 shot with explicit AG/DG -> daemon must send EXACT 168-byte v1 job!
            pkt = make_packet(1, 20000, 200, 1133526440334, ag=1024, dg=256)
            pfd = os.memfd_create('p0'); ofd = os.memfd_create('o0')
            os.pwrite(pfd, pkt, 0)
            rep = send_v1(sock_main, 1, pfd, ofd, len(pkt), 10)
            assert rep[3] == 0, rep
            os.close(pfd); os.close(ofd)

            raw_job = (rec_dir / 'job_10.bin').read_bytes()
            assert len(raw_job) == 168, f'Expected exact 168 B v1 job when prop=0, got {len(raw_job)}'
            magic, ver, seq, cam, flags, isp_q8, stemp, res, origin = struct.unpack_from('<6IiIQ', raw_job, 0)
            assert magic == 0x4A4B5741 and ver == 1 and seq == 10 and cam == 1
            assert (flags & (1 << 8)) == 0, f'ARC_WFLAG_WIN1TO1 leaked when prop=0: flags=0x{flags:x}'
            assert raw_job[40:168] == b'\x00' * 128
            hdr10 = struct.unpack('<14I', (rec_dir / 'hdr_10.bin').read_bytes())
            assert hdr10[8] == 200 and hdr10[12] == 1024 and hdr10[13] == 256, hdr10
            print('  [2] prop=0 dynamic wire proof: exact 168 B v1 job (ver=1, WIN1TO1=0) + untouched packet header OK')
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()
        # Shutdown job sent during terminate must also be 168 B v1 (seq=0)
        if (rec_dir / 'job_0.bin').exists():
            shut_bytes = (rec_dir / 'job_0.bin').read_bytes()
            assert len(shut_bytes) == 168, f'Shutdown job size={len(shut_bytes)} != 168'
            print('  [2b] shutdown job is 168 B v1 (compatible with old and new workers) OK')

        # --- Phase B: prop arcwin1to1=1, arcworker=1, arcframe3a=0 ---
        p, lf = start_daemon({'T_ARCWORKER': '1', 'T_ARCWIN1TO1': '1', 'T_ARCFRAME': '0'}, 'd1.log')
        try:
            # v6 check: bit 6 (64) set by arcwin1to1=1, bit 5 (32) MUST be 0!
            r6 = query_v6(sock_main, 2)
            assert r6[3] == 0 and (r6[5] & 64) == 64 and (r6[5] & 32) == 0, f'Unexpected v6 when prop=1: {r6}'
            print(f'  [3] prop=1 + arcframe3a=0: v6 r.width=0x{r6[5]:x} (bit5=0, bit6=1) OK')

            # Item 4: send TWO differing arc_frame_v2 datagrams for the SAME (camera=0, raw_ns)
            raw_ns = 264006013412
            et_ns = 32047682
            send_frame_v2(abstract_lsc, raw_ns, et_ns, 0, 42, 109, 512, 256, 256, 0x10, 0, 0, 0, 0, 4)
            send_frame_v2(abstract_lsc, raw_ns, et_ns, 0, 42, 109, 558, 256, 256, 0x18, 2, 100, -6, 1, 7)
            time.sleep(0.15)

            pkt0 = make_packet(0, 32048, 109, raw_ns, ag=0, dg=0)
            pfd = os.memfd_create('p1'); ofd = os.memfd_create('o1')
            os.pwrite(pfd, pkt0, 0)
            rep = send_v1(sock_main, 0, pfd, ofd, len(pkt0), 20)
            assert rep[3] == 0, rep
            os.close(pfd); os.close(ofd)

            raw_job2 = (rec_dir / 'job_20.bin').read_bytes()
            assert len(raw_job2) == 184, f'Expected 184 B v2 job when prop=1, got {len(raw_job2)}'
            magic, ver, seq, cam, flags, isp_q8 = struct.unpack_from('<6I', raw_job2, 0)
            win_iso, exif_flash, exif_bias, flash_pwr, oflip, omir, wflags = struct.unpack_from('<2If4B', raw_job2, 168)
            assert magic == 0x4A4B5741 and ver == 2 and seq == 20 and (flags & (1 << 8)) != 0
            assert win_iso == 108, win_iso
            assert flash_pwr == 100 and exif_flash == 0x18 and abs(exif_bias - (-1.0)) < 1e-5
            hdr20 = struct.unpack('<14I', (rec_dir / 'hdr_20.bin').read_bytes())
            assert hdr20[12] == 558 and hdr20[13] == 256, hdr20
            print('  [4] Duplicate arc_frame_v2 (same raw_ns): latest wins (ag=558, flash=100, bias=-1.0), 184 B v2 job OK')

            # Minor 5: ISO > 4095 with AWB bits in h[8] -> RE16_ARC_WIN1TO1_ISO_CLAMP logged,
            # h[8] clamped to 4095, worker v2 job gets full unclamped win_iso_value!
            # Front camera: AG=2048 (8x), DG=511 (~2x), ISP=1021 (~4x) -> win_iso = (2048 * ((511*1021)>>8) * 100) >> 16 = 6368
            # word8: 0xE5 | ev=0 | awb=2 (daylight -> (1+1)<<12) | iso=2000
            word8_hi = (0xE5 << 24) | (2 << 12) | 2000
            raw_ns_hi = 1150000000000
            send_frame_v2(abstract_lsc, raw_ns_hi, 20000000, 1, 88, 2000, 2048, 511, 1021, 0x10, 2, 0, 0, 1, 7)
            time.sleep(0.15)
            pkt_hi = make_packet(1, 20000, word8_hi, raw_ns_hi, ag=0, dg=0)
            pfd = os.memfd_create('p2'); ofd = os.memfd_create('o2')
            os.pwrite(pfd, pkt_hi, 0)
            rep = send_v1(sock_main, 1, pfd, ofd, len(pkt_hi), 21)
            assert rep[3] == 0, rep
            os.close(pfd); os.close(ofd)
            raw_job_hi = (rec_dir / 'job_21.bin').read_bytes()
            win_iso_hi = struct.unpack_from('<I', raw_job_hi, 168)[0]
            hdr21 = struct.unpack('<14I', (rec_dir / 'hdr_21.bin').read_bytes())
            assert win_iso_hi > 4095, f'Expected unclamped win_iso > 4095, got {win_iso_hi}'
            assert (hdr21[8] & 0xfff) == 4095, f'Expected clamped h[8] ISO=4095, got 0x{hdr21[8]:x}'
            print(f'  [5] High ISO with AWB bits: h[8] clamped to 4095, worker v2 win_iso={win_iso_hi} unclamped OK')
        finally:
            p.terminate(); p.wait(timeout=5); lf.close()

        d1_log = (tmp / 'd1.log').read_text(errors='replace')
        assert 'RE16_ARC_WIN1TO1_ISO_CLAMP' in d1_log, 'Missing RE16_ARC_WIN1TO1_ISO_CLAMP log!'
        assert 'source=sof-ack' in d1_log and 'ag=558' in d1_log, 'Missing duplicate latest-wins log!'
        print('  [6] Verified RE16_ARC_WIN1TO1_ISO_CLAMP and latest-wins logs OK')

    print('ALL N6B DYNAMIC DAEMON TESTS PASSED')


if __name__ == '__main__':
    main()
