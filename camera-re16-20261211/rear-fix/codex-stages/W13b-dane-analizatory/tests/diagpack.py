#!/usr/bin/env python3
"""Compile the real talkman_diagpack.h, windows_gamma/isp_diagpack.h,
eis/talkman_cpp_diag.h and windows_aec/aec_diagstats.h on the host, write every
record type through them and read the files back with tests/analiza/tkdg.py:
layout, off=no files, rotation, queue drops and their record, disk-space guard,
hash-only repeats, ZSL frames kept before a still."""
import subprocess, sys, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(w / 'tests/analiza'))
import tkdg
camera = w.parents[3] / 'android-19/device/msft/talkman/camera'

C = r'''#include <assert.h>
#include <stdlib.h>
#include "talkman_diagpack.h"
int prop_on_value;
TKD_WRITER(hal, "hal");
TKD_WRITER(big, "big");
TKD_WRITER(drop, "drop");
int main(void) {
    assert(!tkd_enabled());
    assert(access(TKD_DIR, F_OK));
    prop_on_value = 1;
    assert(tkd_enabled());
    printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof(struct tkd_file_header), sizeof(struct tkd_record),
           sizeof(struct tkd_hal_result), sizeof(struct tkd_stage), sizeof(struct tkd_af_stats),
           sizeof(struct tkd_bf_cell), sizeof(struct tkd_af_reject), sizeof(struct tkd_ae_submit),
           sizeof(struct tkd_sensor_ack));
    struct tkd_hal_result h;
    memset(&h, 0, sizeof(h));
    h.sensor_ns = 123456789012345ll; h.iso = 400; h.ccm[8] = 1.5f; h.af_state = 2; h.blob = 1;
    h.face_count = 1; h.faces[0][3] = 77; h.backend_face_count = 2; h.backend_faces[1][0] = 5;
    tkd_write(&hal, TKD_HAL_RESULT, 7, &h, sizeof(h), NULL, 0);
    struct tkd_stage s = {TKD_STAGE_PP_INPUT, -3};
    tkd_write(&hal, TKD_HAL_STAGE, 8, &s, sizeof(s), NULL, 0);
    struct tkd_af_stats a = {.h = 2, .v = 2, .physical = 901};
    struct tkd_bf_cell cells[4];
    memset(cells, 0, sizeof(cells));
    cells[3].sharp[3] = 1ull << 40; cells[3].count[0] = 9;
    tkd_write(&hal, TKD_AF_STATS, 9, &a, sizeof(a), cells, sizeof(cells));
    struct tkd_af_reject rj = {-6, 13, 0, 901};
    tkd_write(&hal, TKD_AF_REJECT, 10, &rj, sizeof(rj), NULL, 0);
    static struct tkd_ae_submit ae;
    ae.analog_q8 = 512; ae.cols = 64; ae.rows = 48; ae.program_us = 55; ae.hist[3][255] = 4; ae.count[3][191] = 6;
    tkd_write(&hal, TKD_AE_SUBMIT, 11, &ae, sizeof(ae), NULL, 0);
    struct tkd_sensor_ack ack = {1, 2, 3, 17, 4000, 100, 2, 200, {256, 256, 256, 256}, 999999};
    tkd_write(&hal, TKD_SENSOR_ACK, 3, &ack, sizeof(ack), NULL, 0);
    struct tkd_ae_full full = {1, 2, 3, 4, 1, 0};
    uint32_t planes[8 * 12];
    for (unsigned i = 0; i < 96; i++) planes[i] = i;
    tkd_write(&hal, TKD_AE_FULL, 12, &full, sizeof(full), planes, sizeof(planes));
    struct tkd_gyro gyro = {5000, 7, {1.0f, -2.0f, 3.5f}, 0};
    tkd_write(&hal, TKD_GYRO, 0, &gyro, sizeof(gyro), NULL, 0);
    struct tkd_ois ois = {2, 1, -5};
    tkd_write(&hal, TKD_OIS, 0, &ois, sizeof(ois), NULL, 0);
    struct tkd_isp_event ev = {3, 44, 0, 9, 123456};
    tkd_write(&hal, TKD_ISP_EVENT, 44, &ev, sizeof(ev), NULL, 0);
    printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof(struct tkd_ae_full), sizeof(struct tkd_gyro),
           sizeof(struct tkd_ois), sizeof(struct tkd_isp_list), sizeof(struct tkd_isp_event),
           sizeof(struct tkd_cpp), sizeof(struct tkd_dropped));
    /* rotation: 4 slots of at most TKD_FILE_LIMIT, records 0..99 of 1000 bytes */
    static char blob[1000 - sizeof(struct tkd_record)];
    for (unsigned i = 0; i < 100; i++) tkd_write(&big, 99, i, blob, sizeof(blob), NULL, 0);
    /* oversize payloads are dropped, not truncated */
    tkd_write(&big, 99, 1000, blob, TKD_PAYLOAD_MAX + 1u, NULL, 0);
    tkd_flush(&hal);
    tkd_flush(&big);
    assert(!hal.dropped && !big.dropped);
    /* queue limit: the oversize record is counted, the next one reports it */
    static char huge[250000];
    tkd_write(&drop, 98, 1, huge, sizeof(huge), NULL, 0);
    tkd_write(&drop, 99, 2, blob, 10, NULL, 0);
    tkd_flush(&drop);
    assert(drop.dropped == 1);
    return 0;
}
'''
STUB = '''#include <stdio.h>
#include <string.h>
#define PROP_VALUE_MAX 92
extern int prop_on_value;
static inline int __system_property_get(const char *k, char *v) {
    if (!strcmp(k, "persist.vendor.camera.talkman.re16.diagstats")) { strcpy(v, "4"); return 1; }
    if (strcmp(k, "persist.vendor.camera.talkman.re16.diagpack") || !prop_on_value) { v[0] = 0; return 0; }
    strcpy(v, "1"); return 1;
}
'''
EXTRA = r'''#include <assert.h>
#include <stdlib.h>
#include <sys/mman.h>
#include "windows_gamma/isp_diagpack.h"
#include "windows_aec/aec_diagstats.h"
#include "eis/talkman_cpp_diag.h"
int prop_on_value = 1;
TKD_WRITER(ae, "ae");
static void *low(size_t n) { /* built -m32: the pinned VFE ABI is ARM32 */
    void *p = mmap(NULL, n, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(p != MAP_FAILED);
    return p;
}
#define A(x) ((uint32_t)(uintptr_t)(x))
int main(void) {
    assert(!mkdir(TKD_DIR, 0770));
    /* two-node list as VFE_NATIVE_LIST_REQUEST passes it */
    struct vfe_list32 *n = low(4096);
    struct vfe_reg32 *cmd = low(4096);
    uint32_t *data = low(4096);
    cmd[0] = (struct vfe_reg32){0x440, 0, 4, 1};
    data[0] = 0xabcd;
    n[0] = (struct vfe_list32){{1, 4, A(data), A(cmd)}, A(&n[1]), sizeof(struct vfe_list32)};
    n[1] = (struct vfe_list32){{1, 4, A(data), A(cmd)}, 0, 0};
    tkd_isp_list(5, n, 1);
    tkd_flush(&gIspDiag); /* the file now exists: hashes are per file */
    tkd_isp_list(5, n, 1);
    tkd_isp_list(5, n, 1);
    data[0] = 0x1234;
    tkd_isp_list(5, &n[1].cfg, 0);
    n[1].cfg.data = 8;
    tkd_isp_list(5, &n[1].cfg, 0); /* unreadable: header only */
    struct vfe_event32 event;
    struct vfe_event_payload32 payload;
    memset(&event, 0, sizeof(event));
    memset(&payload, 0, sizeof(payload));
    event.type = VFE_KERNEL_PIX_EPOCH0; event.sequence = 3;
    payload.mono_sec = 2; payload.mono_usec = 5; payload.frame = 77;
    memcpy(event.payload, &payload, sizeof(payload));
    tkd_isp_event(&event);
    tkd_flush(&gIspDiag);
    /* CPP: the preload's ioctl forwards and keeps errno */
    struct tkd_cpp_ioctl32 *outer = low(4096);
    uint32_t *frame = low(4096), *msg = low(4096);
    frame[0] = 9; frame[4] = 0x20003; frame[9] = 3; frame[10] = A(msg); frame[21] = 0x18;
    msg[0] = 1; msg[1] = 2; msg[2] = 3;
    *outer = (struct tkd_cpp_ioctl32){0, 200, 0, A(frame)};
    const int fd = open("/dev/null", O_RDWR);
    errno = 0;
    assert(ioctl(fd, (int)TKD_CPP_CFG32, outer) == -1 && errno == ENOTTY);
    tkd_flush(&gCppDiag);
    frame[0] = 10;
    assert(ioctl(fd, (int)TKD_CPP_CFG32, outer) == -1 && errno == ENOTTY);
    frame[0] = 11; /* the file existed before frame 10, so this one is a repeat */
    assert(ioctl(fd, (int)TKD_CPP_CFG32, outer) == -1);
    assert(ioctl(fd, (int)TKD_CPP_CFG32, (void *)8) == -1); /* unreadable pointer: no crash */
    prop_on_value = 0;
    assert(ioctl(fd, (int)TKD_CPP_CFG32, outer) == -1);
    prop_on_value = 1;
    tkd_flush(&gCppDiag);
    /* full grid: 3x2 cells; every 4th frame, and 4 kept frames around a still */
    static uint8_t bg[36 + 8 * 4 * 16];
    const uint32_t cols = 3, rows = 2, regions = 16;
    memcpy(bg, &cols, 4); memcpy(bg + 4, &rows, 4);
    for (uint32_t f = 1; f <= 8; f++) {
        for (uint32_t c = 0; c < 8; c++)
            for (uint32_t i = 0; i < 6; i++) {
                const uint32_t v = f * 1000 + c * 10 + i;
                memcpy(bg + 36 + 4 * (c * regions + i), &v, 4);
            }
        if (f == 8) tkd_still_mark();
        tkd_ae_full_grid(&ae, 0, 42, f, bg, regions);
    }
    static uint8_t q[128760], reply[280];
    q[0] = 'W'; q[128759] = 9; reply[0] = 7;
    for (unsigned i = 0; i < 160; i++)
        tkd_aec_exchange(&ae, 0, 5, i, q, sizeof(q), reply, sizeof(reply), 0, 0);
    tkd_aec_exchange(&ae, 0, 5, 999, q, sizeof(q), reply, sizeof(reply), 1, 1);
    tkd_flush(&ae);
    return 0;
}
'''
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    (t / 'sys').mkdir()
    (t / 'sys/system_properties.h').write_text(STUB)
    (t / 'd.c').write_text(C)
    out = t / 'diag'
    cc = ['gcc', '-std=gnu11', '-D_GNU_SOURCE', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
          '-fsanitize=address,undefined', '-fno-sanitize-recover=all', '-pthread', '-I', t, '-I', camera,
          '-DTKD_SLOTS=4u', '-DTKD_MIN_FREE=0ull', '-DTKD_QUEUE_LIMIT=200000u']
    subprocess.run(cc + [f'-DTKD_DIR="{out}"', '-DTKD_FILE_LIMIT=10032u', t / 'd.c', '-o', t / 'd'],
                   check=True)
    run = subprocess.run([t / 'd'], capture_output=True, text=True)
    assert run.returncode == 0, run.stderr[-3000:]
    sizes = run.stdout.split()
    want = [tkdg.FILE.size, tkdg.RECORD.size, tkdg.HAL.size, 8, tkdg.AF.size, tkdg.CELL.size, 16,
            tkdg.AE.size, tkdg.ACK.size,
            tkdg.AE_FULL_HEAD.size, tkdg.GYRO_REC.size, 12, tkdg.ISP_HEAD.size, tkdg.ISP_EV.size,
            tkdg.CPP_HEAD.size, 16]
    assert [int(x) for x in sizes] == want, (sizes, want)
    # the hal file exceeds the small test limit because of the AE record: read all of it
    recs = [r for f in sorted(out.glob('hal-*.tkdg')) for r in tkdg.read_file(f)]
    by = {r['type']: r for r in recs}
    assert sorted(by) == [1, 2, 10, 11, 20, 21, 30, 50, 51, 61] and not any('error' in r for r in recs)
    assert by[1]['sensor_ns'] == 123456789012345 and by[1]['iso'] == 400 and by[1]['ccm'][8] == 1.5
    assert by[1]['af_state'] == 2 and by[1]['blob'] == 1 and by[1]['faces'] == [(0, 0, 0, 77)]
    assert len(by[1]['backend_faces']) == 2 and by[1]['backend_faces'][1][0] == 5 and by[1]['frame'] == 7
    assert by[2]['stage'] == 'pp_input' and by[2]['value'] == -3
    assert by[10]['physical'] == 901 and len(by[10]['cells']) == 4 and by[10]['cells'][3][3] == 1 << 40
    assert by[10]['cells'][3][8] == 9
    assert by[11] | {} and (by[11]['exchange'], by[11]['status'], by[11]['accepted']) == (-6, 13, 0)
    assert by[20]['analog_q8'] == 512 and by[20]['program_us'] == 55 and by[20]['hist'][3][255] == 4
    assert by[20]['count'][3][191] == 6 and by[30]['done_us'] == 999999 and by[30]['register_count'] == 17
    assert by[21]['sum'][1] == tuple(range(12, 24)) and by[21]['count'][0] == tuple(range(48, 60))
    assert by[50]['sensor_ns'] == 5000 and by[50]['rate'] == (1.0, -2.0, 3.5)
    assert (by[51]['runmode'], by[51]['result']) == (2, -5) and by[61]['kernel_mono_us'] == 123456
    dropped = [r for r in tkdg.read_file(out / 'drop-0.tkdg')]
    assert [r['type'] for r in dropped] == [99, 40] and dropped[1]['records'] == 1, dropped
    assert dropped[1]['bytes'] == 250000 + tkdg.RECORD.size
    big = sorted(out.glob('big-*.tkdg'))
    assert len(big) == 4 and all(f.stat().st_size <= 10032 for f in big), [f.stat().st_size for f in big]
    frames = []
    for f in big:
        data = f.read_bytes()
        at = 32
        while at + 24 <= len(data):
            _, _, _, length, frame, _ = tkdg.RECORD.unpack_from(data, at)
            frames.append(frame)
            at += 24 + length
    assert sorted(frames) == list(range(60, 100)), (min(frames), max(frames), len(frames))
    # truncated file: the complete records are still returned
    one = out / 'cut.tkdg'
    whole = sorted(out.glob('hal-*.tkdg'))[0].read_bytes()
    one.write_bytes(whole[:-3])
    assert len(list(tkdg.read_file(one))) == len(list(tkdg.read_file(sorted(out.glob("hal-*.tkdg"))[0]))) - 1
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    (t / 'sys').mkdir()
    (t / 'sys/system_properties.h').write_text(STUB)
    (t / 'e.c').write_text(EXTRA)
    out = t / 'diag'
    base = ['gcc', '-std=gnu11', '-D_GNU_SOURCE', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function',
            '-fsanitize=address,undefined', '-fno-sanitize-recover=all', '-pthread', '-I', t, '-I', camera,
            f'-DTKD_DIR="{out}"']
    base += ['-m32', '-Wno-misleading-indentation', '-D_FILE_OFFSET_BITS=64']
    subprocess.run(base + ['-DTKD_MIN_FREE=0ull', t / 'e.c', '-o', t / 'e'], check=True)
    subprocess.run([t / 'e'], check=True)
    isp = tkdg.read_dir(out)
    lists = [r for r in isp if r['type'] == tkdg.ISP_LIST]
    assert [r['node'] for r in lists] == [0, 1, 0, 1, 0, 1, 0, 0]
    # first call: node 0 stores the content, node 1 (same bytes) only the hash
    assert [r['full'] for r in lists] == [1, 0, 1, 0, 0, 0, 1, 0], [r['full'] for r in lists]
    assert not any(r.get('missing') for r in lists[:7])
    assert all(r['commands'] == [(0x440, 0, 4, 1)] for r in lists[:7])
    assert lists[3]['data'] == (0xabcd).to_bytes(4, 'little') and lists[6]['data'] == (0x1234).to_bytes(4, 'little')
    assert lists[7]['unreadable'] == 1 and lists[7]['missing']
    ev = [r for r in isp if r['type'] == tkdg.ISP_EVENT]
    assert [(r['kind'], r['kernel_frame'], r['kernel_mono_us'], r['frame']) for r in ev] == [(3, 77, 2000005, 77)]
    cpp = [r for r in isp if r['type'] == tkdg.CPP]
    assert [(r['frame_id'], r['identity'], r['feature_mask'], r['full']) for r in cpp] == [
        (9, 0x20003, 0x18, 1), (10, 0x20003, 0x18, 1), (11, 0x20003, 0x18, 0)], cpp
    assert cpp[2]['message'] == cpp[0]['message'] == bytes([1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0])
    full = [r for r in isp if r['type'] == tkdg.AE_FULL]
    # frames 1 and 5 by N=4; the still before frame 8 keeps 5 (already written), 6, 7, then 8
    assert [(r['frame'], r['still_window']) for r in full] == [(1, 0), (5, 0), (6, 1), (7, 1), (8, 1)], full
    assert full[-1]['sum'][0] == tuple(8000 + i for i in range(6))
    assert full[2]['count'][3] == tuple(6070 + i for i in range(6))
    reqs = [r for r in isp if r['type'] == tkdg.AEC_REQUEST]
    replies = [r for r in isp if r['type'] == tkdg.AEC_REPLY]
    # first 150 consecutive, then every 4th (diagstats), plus the still computation
    assert [r['index'] for r in reqs if not r['still']] == list(range(150)) + [152, 156]
    assert len(replies) == 161 and len(reqs[0]['request']) == 128760 and reqs[0]['request'][-1] == 9
    assert [(r['frame'], r['calc_error']) for r in reqs if r['still']] == [(999, 1)] and replies[0]['reply'][0] == 7
    # disk-space guard: nothing is created, the records are counted as dropped
    for f in out.glob('*.tkdg'):
        f.unlink()
    (out / 'still').unlink()
    out.rmdir()
    subprocess.run(base + ['-DTKD_MIN_FREE=(~0ull)', t / 'e.c', '-o', t / 'g'], check=True)
    subprocess.run([t / 'g'], check=True)
    assert not list(out.glob('*.tkdg'))
print('PASS diagpack: off, 6 record layouts, rotation (4 files, newest 40 kept), truncation, drops, register lists, CPP, full grid, disk guard')
