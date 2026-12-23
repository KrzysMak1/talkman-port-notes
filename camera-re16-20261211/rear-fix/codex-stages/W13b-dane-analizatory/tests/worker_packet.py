#!/usr/bin/env python3
"""W12 review 1+2: compile the worker's real packet loading/reservation code on
the host and run it on a sealable memfd and on an unlinked mkstemp file (the
cameraserver HAL path). --mutate runs the two mutations that must fail."""
import subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
src = (w.parents[3] / 'android-19/device/msft/talkman/camera/windows_arc/talkman_icaros_worker.c').read_text()

def block(first, last):
    a = src.index(first)
    return src[a:src.index(last, a)]

code = (block('static int shot_time, raw_fd', 'static void release_job(void)')
        + block('static uint8_t *read_whole_fd(int fd, size_t *bytes)\n{', '\n}\n') + '\n}\n')

HEAD = r'''#define _GNU_SOURCE
#include <assert.h>
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
'''
MAIN = r'''
static void fill(int fd, size_t n) {
    uint8_t *b = malloc(n);
    for (size_t i = 0; i < n; i++) b[i] = (uint8_t)(i * 7);
    assert(pwrite(fd, b, n, 0) == (ssize_t)n);
    free(b);
}
int main(int argc, char **argv) {
    const size_t n = 56 + 2592u * 1944 * 2;
    setenv("W12_arcreserve", "1", 1);
    raw_fd = atoi(argv[1]);
    reserve_job(1);
    assert(!!reserve_base == !raw_fd);
    for (int round = 0; round < 2; round++) {
        /* sealable memfd (app path) */
        int fd = memfd_create("p", MFD_CLOEXEC | MFD_ALLOW_SEALING);
        assert(fd >= 0); fill(fd, n);
        size_t got = 0; void *map;
        uint8_t *p = load_packet(fd, 1, &got, &map);
        assert(p && got == n && p[1000] == (uint8_t)(1000 * 7));
        if (raw_fd) {
            assert(map != MAP_FAILED);
            /* page-aligned mapping: plane at 56 is not 32-byte aligned */
            assert(!packet_borrowable(p, 1));
            munmap(map, got);
        } else {
            assert(map == MAP_FAILED && p == reserve_packet && packet_borrowable(p, 0));
        }
        close(fd);
        /* unlinked file (cameraserver HAL path) */
        char path[] = "/tmp/w13-packet-XXXXXX";
        fd = mkstemp(path); assert(fd >= 0); unlink(path); fill(fd, n);
        p = load_packet(fd, 1, &got, &map);
        assert(p && got == n && map == MAP_FAILED && p[1000] == (uint8_t)(1000 * 7));
        assert(reserve_base && p == reserve_packet);  /* arcreserve stays active */
        assert(packet_borrowable(p, raw_fd));
        assert(!((uintptr_t)(p + 56) & 31));
        close(fd);
    }
    /* a heap packet that only happens to be direct must be copied */
    uint8_t *h = aligned_alloc(32, 128);
    assert(!packet_borrowable(h, 1) && packet_borrowable(h + 8, 1) && !packet_borrowable(h + 8, 0));
    free(h); free(reserve_base);
    printf("PASS rawfd=%d: memfd and unlinked-file packets, reservation, alignment\n", raw_fd);
    return 0;
}
'''

def run(body, label, expect_fail=False):
    with tempfile.TemporaryDirectory() as td:
        t = Path(td)
        (t / 'p.c').write_text(HEAD + body + MAIN)
        subprocess.run(['gcc', '-std=gnu11', '-g', '-O1', '-fsanitize=address,undefined', '-fno-sanitize-recover=all',
                        '-Wall', '-Werror', '-Wno-unused-variable', str(t / 'p.c'), '-o', str(t / 'p')], check=True)
        rcs = [subprocess.run([str(t / 'p'), m], capture_output=expect_fail).returncode for m in ('0', '1')]
    if expect_fail:
        assert any(rcs), label + ' was not detected'
        print('PASS mutation detected:', label, rcs)
    else:
        assert not any(rcs), (label, rcs)

run(code, 'current source')
if '--mutate' in sys.argv:
    a = ' && !((uintptr_t)(packet + 56) & 31);'
    assert a in code
    run(code.replace(a, ';'), 'no alignment condition (W12 behaviour)', True)
    b = '(raw_fd && !unsealable_seen)) return;'
    assert b in code
    run(code.replace(b, 'raw_fd) return;'), 'reservation disabled by rawfd (W12 behaviour)', True)
