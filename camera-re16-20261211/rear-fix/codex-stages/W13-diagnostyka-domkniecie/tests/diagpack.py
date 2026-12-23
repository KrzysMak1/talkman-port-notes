#!/usr/bin/env python3
"""Compile the real talkman_diagpack.h on the host, write every record type through
it and read the files back with tests/analiza/tkdg.py: layout, off=no files,
size limit and rotation, two producers."""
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
int main(void) {
    assert(!tkd_enabled());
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
    /* rotation: 4 slots of at most TKD_FILE_LIMIT, records 0..99 of 1000 bytes */
    static char blob[1000 - sizeof(struct tkd_record)];
    for (unsigned i = 0; i < 100; i++) tkd_write(&big, 99, i, blob, sizeof(blob), NULL, 0);
    /* oversize payloads are dropped, not truncated */
    tkd_write(&big, 99, 1000, blob, TKD_PAYLOAD_MAX + 1u, NULL, 0);
    return 0;
}
'''
STUB = '''#include <stdio.h>
#include <string.h>
#define PROP_VALUE_MAX 92
extern int prop_on_value;
static inline int __system_property_get(const char *k, char *v) {
    if (strcmp(k, "persist.vendor.camera.talkman.re16.diagpack") || !prop_on_value) { v[0] = 0; return 0; }
    strcpy(v, "1"); return 1;
}
'''
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    (t / 'sys').mkdir()
    (t / 'sys/system_properties.h').write_text(STUB)
    (t / 'd.c').write_text(C)
    out = t / 'diag'
    subprocess.run(['gcc', '-std=gnu11', '-Wall', '-Wextra', '-Werror', '-fsanitize=address,undefined',
                    '-fno-sanitize-recover=all', '-pthread', '-I', t, '-I', camera,
                    f'-DTKD_DIR="{out}"', '-DTKD_FILE_LIMIT=10032u', t / 'd.c', '-o', t / 'd'], check=True)
    sizes = subprocess.run([t / 'd'], check=True, capture_output=True, text=True).stdout.split()
    want = [tkdg.FILE.size, tkdg.RECORD.size, tkdg.HAL.size, 8, tkdg.AF.size, tkdg.CELL.size, 16,
            tkdg.AE.size, tkdg.ACK.size]
    assert [int(x) for x in sizes] == want, (sizes, want)
    # the hal file exceeds the small test limit because of the AE record: read all of it
    recs = [r for f in sorted(out.glob('hal-*.tkdg')) for r in tkdg.read_file(f)]
    by = {r['type']: r for r in recs}
    assert sorted(by) == [1, 2, 10, 11, 20, 30] and not any('error' in r for r in recs)
    assert by[1]['sensor_ns'] == 123456789012345 and by[1]['iso'] == 400 and by[1]['ccm'][8] == 1.5
    assert by[1]['af_state'] == 2 and by[1]['blob'] == 1 and by[1]['faces'] == [(0, 0, 0, 77)]
    assert len(by[1]['backend_faces']) == 2 and by[1]['backend_faces'][1][0] == 5 and by[1]['frame'] == 7
    assert by[2]['stage'] == 'pp_input' and by[2]['value'] == -3
    assert by[10]['physical'] == 901 and len(by[10]['cells']) == 4 and by[10]['cells'][3][3] == 1 << 40
    assert by[10]['cells'][3][8] == 9
    assert by[11] | {} and (by[11]['exchange'], by[11]['status'], by[11]['accepted']) == (-6, 13, 0)
    assert by[20]['analog_q8'] == 512 and by[20]['program_us'] == 55 and by[20]['hist'][3][255] == 4
    assert by[20]['count'][3][191] == 6 and by[30]['done_us'] == 999999 and by[30]['register_count'] == 17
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
print('PASS diagpack: off, 6 record layouts, rotation (4 files, newest 40 kept), truncation')
