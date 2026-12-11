#define _GNU_SOURCE
#include <assert.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include "native_guard.h"
#include "native_ready.h"
#include "winmodes_policy.h"
#include "af_pdaf.h"
#include "af_lens_command.h"

/* The daemon publishes from a child process; "ready" must follow its life. */
static void test_ready_channel(void)
{
    char path[] = "/tmp/talkman-ready.XXXXXX";
    const int fd = mkstemp(path);
    assert(fd >= 0);
    close(fd);
    assert(!talkman_native_ready_check(path));          /* file without lock */
    assert(!talkman_native_ready_check("/nonexistent/talkman-ready"));
    int up[2], down[2];
    assert(!pipe(up) && !pipe(down));
    const pid_t child = fork();
    assert(child >= 0);
    if (!child) {
        char ok = talkman_native_ready_publish(path) == 0;
        ok &= talkman_native_ready_publish(path) == 0;  /* idempotent */
        assert(write(up[1], &ok, 1) == 1);
        char wait_for_parent;
        (void)!read(down[0], &wait_for_parent, 1);
        _exit(0);
    }
    char ok = 0;
    assert(read(up[0], &ok, 1) == 1 && ok);
    assert(talkman_native_ready_check(path));
    assert(talkman_native_ready_publish(path) != 0);    /* a second daemon is refused */
    assert(kill(child, SIGKILL) == 0);
    int status;
    assert(waitpid(child, &status, 0) == child);
    assert(!talkman_native_ready_check(path));          /* crash clears readiness */
    assert(talkman_native_ready_publish(path) == 0);    /* restarted daemon */
    assert(talkman_native_ready_check(path) == 0);      /* own lock is not foreign */
    unlink(path);
}

static int exists(const char *path)
{
    struct stat st;
    return !stat(path, &st);
}

static void text_is(const char *path, const char *expect)
{
    char text[NATIVE_GUARD_TEXT];
    assert(native_guard_read(path, text) >= 0 && !strcmp(text, expect));
}

/* native_guard.h with real files: arm, survive, crash, verdict, retry. */
static void test_native_guard(void)
{
    char dir[] = "/tmp/talkman-guard.XXXXXX";
    assert(mkdtemp(dir));
    char pending[160], failed[160];
    snprintf(pending, sizeof(pending), "%s/p", dir);
    snprintf(failed, sizeof(failed), "%s/f", dir);
    int crashed = -1;

    /* Clean start. */
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 0 && crashed == 0);
    /* A session that survives the grace period removes its own marker. */
    assert(talkman_native_guard_arm(pending, "dpcm", 30) == 0);
    text_is(pending, "dpcm");
    usleep(300000);
    assert(!exists(pending));
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 0 && crashed == 0);

    /* The daemon dies inside the grace period: the marker is still there. */
    assert(talkman_native_guard_arm(pending, "dpcm", 60000) == 0);
    text_is(pending, "dpcm");
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 1 && crashed == 1);
    assert(!exists(pending));
    text_is(failed, "dpcm");
    /* It stays tripped over restarts... */
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 1 && crashed == 0);
    /* ...until another variant is selected, which also clears the record. */
    assert(talkman_native_guard_begin(pending, failed, "raw10", &crashed) == 0);
    assert(!exists(failed));
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 0);

    /* A newer arm() owns the marker: the older timer must not delete it. */
    assert(talkman_native_guard_arm(pending, "raw10", 40) == 0);
    assert(talkman_native_guard_arm(pending, "raw10", 60000) == 0);
    usleep(300000);
    text_is(pending, "raw10");
    /* The marker text decides who is blamed: raw10 crashed, dpcm is requested
     * now, so dpcm is not blocked and the stale raw10 verdict is dropped. */
    assert(talkman_native_guard_arm(pending, "raw10", 60000) == 0);
    assert(talkman_native_guard_begin(pending, failed, "dpcm", &crashed) == 0 && crashed == 1);
    assert(!exists(failed) && !exists(pending));
    /* Same again with raw10 requested: blocked. */
    assert(talkman_native_guard_arm(pending, "raw10", 60000) == 0);
    assert(talkman_native_guard_begin(pending, failed, "raw10", &crashed) == 1 && crashed == 1);
    text_is(failed, "raw10");
    /* An unwritable directory means "unguarded", never an abort. */
    char missing[160];
    snprintf(missing, sizeof(missing), "%s/no/such/p", dir);
    assert(talkman_native_guard_arm(missing, "dpcm", 10) == -1);
    unlink(failed);
    rmdir(dir);
    printf("PASS native guard: arm, expire, crash verdict, per-variant retry, stale timer\n");
}

int main(void)
{
    test_ready_channel();
    test_native_guard();
    assert(win_native_dcc(2, 1440, 1080, 3000, 0) == 12);
    assert(win_native_dcc(0xc02, 1920, 1080, 3000, 0) == 11);
    assert(win_native_dcc(0x80a, 4992, 3744, 3000, 0) == 3);
    assert(win_native_dcc(0x80a, 5344, 3008, 3000, 0) == 2);
    assert(win_native_dcc(0x10a, 5344, 3744, 3000, 0) == 0);
    assert(win_native_dcc(0x812, 1920, 1080, 3000, 0) == 0);
    assert(win_native_dcc(2, 1920, 1080, 6000, 1) == 0);
    assert(win_native_dcc(2, 1920, 1080, 6000, 0) == 0);
    assert(win_native_dcc(2, 3000, 2250, 3000, 0) == 0);
    assert(win_native_dcc(0x800, 640, 480, 3000, 0) == 0);
    assert(win_native_dcc(0x80a, 5344, 3744, 3000, 0) == 0);
    assert(win_native_dcc(0x80a, 4992, 3744, 0, 0) == 3);
    /* The HAL still predicate is this same function (TalkmanWindowsSizes.h). */
    assert(win_native_dcc(WIN_STREAM_SNAPSHOT, 4000, 3000, 0, 0) == 3);
    assert(win_native_dcc(WIN_STREAM_SNAPSHOT, 3840, 2160, 0, 0) == 2);
    assert(win_native_dcc(WIN_STREAM_SNAPSHOT, 5344, 3008, 0, 0) == 2);
    assert(win_native_dcc(WIN_STREAM_SNAPSHOT, 5344, 3744, 0, 0) == 0);
    assert(win_native_dcc(WIN_STREAM_SNAPSHOT, 5000, 3750, 0, 0) == 0);

    const unsigned dccs[] = {2, 3, 11, 12};
    for (unsigned i = 0; i < 4; ++i) {
        const struct talkman_native_mode *mode = talkman_native_mode(dccs[i]);
        struct af_pd_geometry g = af_pd_native_geometry(mode);
        assert(g.x0 * 2 + AF_PD_COLUMNS * g.dx <= mode->width);
        assert(mode->width - (g.x0 * 2 + AF_PD_COLUMNS * g.dx) <
               AF_PD_COLUMNS * AF_PD_NATIVE_PITCH_ALIGN + 2 * AF_PD_NATIVE_ORIGIN_ALIGN);
        assert(g.y0 * 2 + AF_PD_ROWS * g.dy <= mode->height);
        assert(mode->height - (g.y0 * 2 + AF_PD_ROWS * g.dy) <
               AF_PD_ROWS * AF_PD_NATIVE_PITCH_ALIGN + 2 * AF_PD_NATIVE_ORIGIN_ALIGN);
        assert(g.dx % AF_PD_NATIVE_PITCH_ALIGN == 0 && g.dy % AF_PD_NATIVE_PITCH_ALIGN == 0);
        assert(g.x0 % AF_PD_NATIVE_ORIGIN_ALIGN == 0 && g.y0 % AF_PD_NATIVE_ORIGIN_ALIGN == 0);
        printf("PD_ROI dcc=%u x0=%u y0=%u dx=%u dy=%u\n", mode->dcc, g.x0, g.y0, g.dx, g.dy);
        assert(g.dx * mode->binning <= AF_PD_CLARK_PITCH);
        assert(g.dy * mode->binning <= AF_PD_CLARK_PITCH);
        assert(af_pd_native_rdi_layout(mode->width, mode->height) == AF_PD_LAYOUT_DCC2 + i);
    }
    /* Each binned preview mode knows its plain RAW10 twin in the Windows DCC. */
    assert(talkman_native_mode(11)->raw_dcc == 4 && talkman_native_mode(11)->raw_offset == 0x0c6d);
    assert(talkman_native_mode(12)->raw_dcc == 5 && talkman_native_mode(12)->raw_offset == 0x0d4b);
    assert(!talkman_native_mode(2)->raw_dcc && !talkman_native_mode(3)->raw_dcc);
    assert(TALKMAN_NATIVE_LINK_MBPS_DPCM == 3040 && TALKMAN_NATIVE_OP_MPY_DPCM == 380);
    assert(af_pd_rdi_layout(5344, 3744) == AF_PD_LAYOUT_FULL);
    assert(af_pd_rdi_layout(5344, 3006) == AF_PD_LAYOUT_WIDE);
    assert(af_pd_rdi_layout(4664, 2624) == AF_PD_LAYOUT_LEGACY);
    assert(talkman_af_dac_from_index(0) == 1481);
    assert(talkman_af_dac_from_index(999) == 621);
    for (unsigned i = 1; i <= 999; ++i)
        assert(talkman_af_dac_from_index(i) <= talkman_af_dac_from_index(i - 1));
    /* Forward and inverse DAC mapping share the 621..1481 range (finding 5). */
    for (unsigned dac = 621; dac <= 1481; ++dac) {
        const unsigned index = talkman_af_index_from_dac(dac);
        assert(index <= 999);
        assert(talkman_af_dac_from_index(index) == dac);
        assert(dac == 621 || talkman_af_index_from_dac(dac - 1) >= index);
    }
    assert(talkman_af_index_from_dac(621) == 999 && talkman_af_index_from_dac(1481) == 0);
    assert(talkman_af_index_from_dac(0) == 999 && talkman_af_index_from_dac(5000) == 0);

    /* Finding 4: cells outside the modelled PD area are counted, not hidden. */
    for (unsigned i = 0; i < 4; ++i) {
        const struct talkman_native_mode *mode = talkman_native_mode(dccs[i]);
        const struct af_pd_geometry g = af_pd_native_geometry(mode);
        unsigned outside = 0;
        for (unsigned row = 0; row < AF_PD_ROWS; ++row)
            for (unsigned col = 0; col < AF_PD_COLUMNS; ++col)
                outside += !af_pd_native_cell_valid(mode, g, col, row);
        printf("PD_GRID dcc=%u outside=%u/%u\n", mode->dcc, outside, AF_PD_CELLS);
        assert(!af_pd_native_cell_valid(mode, g, AF_PD_COLUMNS, 0));
        assert(!af_pd_native_cell_valid(mode, g, 0, AF_PD_ROWS));
        assert(af_pd_native_cell_valid(mode, g, 0, 0));
    }
    /* RE15: RAW8 (DPCM 0a08) DT 0x36 line from the phone, C27 frame 3, and
     * the same cells in RAW10 packing must compact identically. */
    {
        static uint8_t raw8[21376], raw10[5 * (1 + AF_PD_CELLS)];
        uint8_t c8[AF_PD_COMPACT_BYTES], c10[AF_PD_COMPACT_BYTES];
        const char *hex = getenv("C27_FRAME3_HEX");
        assert(hex);
        FILE *f = fopen(hex, "r");
        assert(f);
        unsigned n = 0, v;
        while (n < sizeof(raw8) && fscanf(f, "%2x", &v) == 1)
            raw8[n++] = (uint8_t)v;
        fclose(f);
        assert(n == sizeof(raw8));
        assert(!af_pd_rdi_groups_valid(raw8, 1 + AF_PD_CELLS));
        assert(af_pd_rdi_compact_stride(c8, raw8, sizeof(raw8)) == AF_PD_RAW8_STRIDE);
        unsigned phased = 1, confident = 1;
        af_pd_compact_census(c8, &phased, &confident);
        printf("PD_RAW8 c27 frame3 stride=4 phased=%u confident=%u\n", phased, confident);
        assert(phased == 0 && confident == 0);
        for (unsigned i = 0; i <= AF_PD_CELLS; ++i) {
            memcpy(raw10 + 5 * i, raw8 + 4 * i, 4);
            raw10[5 * i + 4] = 0x55;
        }
        assert(af_pd_rdi_compact_stride(c10, raw10, sizeof(raw10)) == AF_PD_RAW10_STRIDE);
        assert(!memcmp(c8, c10, sizeof(c8)));
        /* A valid cell survives both strides: confidence 240, phase +37. */
        raw8[4 * 5 + 0] = 240; raw8[4 * 5 + 1] = 37 >> 2; raw8[4 * 5 + 2] = (uint8_t)((37 & 3) << 6 | 0x15);
        assert(af_pd_rdi_compact_stride(c8, raw8, sizeof(raw8)) == AF_PD_RAW8_STRIDE);
        af_pd_compact_census(c8, &phased, &confident);
        assert(phased == 1 && confident == 1);
        assert(af_pd_decode_cell(c8 + 4 * 5).phase == 37 && af_pd_decode_cell(c8 + 4 * 5).confidence == 240);
        /* Short or broken lines are rejected. */
        assert(!af_pd_rdi_compact_stride(c8, raw8, 4 * (1 + AF_PD_CELLS) - 1));
        raw8[4 * 7 + 3] = 0x54;
        assert(!af_pd_rdi_compact_stride(c8, raw8, sizeof(raw8)));
    }
    return 0;
}
