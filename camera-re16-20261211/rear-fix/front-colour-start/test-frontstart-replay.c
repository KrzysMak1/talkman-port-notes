/* Replays the real front-camera logs (ab, ab2, ab3: night and day, frontstart 0 and 1)
 * through the production hand-over gate. Native requests come from the NATIVE_AEC_SOF
 * lines (the port logs only the first eight; the last value is held afterwards, which
 * is what a settled native AE does). Windows requests come from ORIGINAL_AEC_APPLIED
 * and RE16_FRONT_START_AE_LIMIT (requestedLines). */
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "front_start.h"

#define LL 2750u
#define VT 168000000u

static uint64_t stamp_us(const char *line)
{
    unsigned h, m, s, ms;
    if (sscanf(line, "%*d-%*d %u:%u:%u.%u", &h, &m, &s, &ms) != 4)
        return 0;
    return (((uint64_t)h * 60 + m) * 60 + s) * 1000000ull + ms * 1000ull;
}

struct report {
    unsigned decisions, held, old_jump_n;
    double first_ratio;       /* first Windows request / native request, old policy */
    unsigned open_frame;      /* native SOF where the new gate hands over */
    int by;
    double open_ms;
};

static int replay(const char *path, struct report *r)
{
    FILE *f = fopen(path, "r");
    if (!f) {
        perror(path);
        return 1;
    }
    char line[4096];
    int in_front = 0;
    struct talkman_front_start_ae st = {0};
    double native = 0, limit_request = 0;
    unsigned limit_frame = 0;
    memset(r, 0, sizeof(*r));
    while (fgets(line, sizeof(line), f)) {
        if (strstr(line, "RE16MARK: front1")) {
            in_front = 1;
            continue;
        }
        if (strstr(line, "RE16MARK: rear1"))
            break;
        if (!in_front)
            continue;
        unsigned frame, lines, source, nframe, req;
        float gain;
        const char *p;
        if ((p = strstr(line, "NATIVE_AEC_SOF profile=1")) &&
            sscanf(p, "NATIVE_AEC_SOF profile=1 frame=%u lines=%u gain=%f", &frame, &lines, &gain) == 3) {
            if (!st.first_us)
                talkman_front_start_begin(&st, stamp_us(line));
            native = talkman_front_start_product(lines, LL, VT, gain);
            talkman_front_start_note_native(&st, frame, native);
        } else if ((p = strstr(line, "RE16_FRONT_START_AE_LIMIT")) &&
                   sscanf(p, "RE16_FRONT_START_AE_LIMIT route=original nativeFrame=%u statsFrame=%*u budgetUsGain=%*f requestedLines=%u",
                          &limit_frame, &req) == 2) {
            limit_request = req;
        } else if ((p = strstr(line, "ORIGINAL_AEC_APPLIED profile=1")) &&
                   sscanf(p, "ORIGINAL_AEC_APPLIED profile=1 sourceFrame=%u nativeFrame=%u targetUs=%*u lines=%u gain=%f",
                          &source, &nframe, &lines, &gain) == 4 && st.first_us) {
            if (limit_frame == nframe && limit_request > 0)
                lines = (unsigned)limit_request;
            const double w = talkman_front_start_product(lines, LL, VT, gain);
            talkman_front_start_note_native(&st, nframe, native);   /* held native */
            int takeover = 0;
            const int wait = talkman_front_start_gate(&st, stamp_us(line), source, w, native, &takeover);
            if (!r->decisions)
                r->first_ratio = w / native;
            if (w > 1.5 * native)
                r->old_jump_n++;
            r->decisions++;
            if (wait)
                r->held++;
            if (!wait && !r->open_frame) {
                r->open_frame = nframe;
                r->by = takeover;
                r->open_ms = (stamp_us(line) - st.first_us) / 1000.0;
            }
        }
    }
    fclose(f);
    return 0;
}

int main(int argc, char **argv)
{
    const char *root = argc > 1 ? argv[1] : ".";
    static const struct { const char *name; int fs1, night; } cases[] = {
        {"ab/fs0", 0, 1}, {"ab/fs1", 1, 1}, {"ab2/fs0", 0, 1}, {"ab2/fs1", 1, 1},
        {"ab3/fs0", 0, 0}, {"ab3/fs1", 1, 0}, {"ab3/fs1b", 1, 0}};
    for (unsigned i = 0; i < sizeof(cases) / sizeof(cases[0]); ++i) {
        char path[512];
        struct report r;
        snprintf(path, sizeof(path), "%s/%s.logcat.txt", root, cases[i].name);
        if (replay(path, &r))
            return 1;
        /* Every recording has Windows requests during the first 14 native SOFs, and all of
         * them are far above the native exposure (the old policy applied them). */
        assert(r.decisions >= 8);
        assert(r.first_ratio > 2.0);
        assert(r.old_jump_n >= 1);
        /* The new gate keeps the native AE for a good part of the start and opens before 1 s. */
        assert(r.held >= 6);
        printf("  replay %-9s %s fs%d: %2u Windows requests, first %.1fx native, %u above 1.5x, %u held; gate open at SOF %u (%.0f ms, %s)\n",
               cases[i].name, cases[i].night ? "night" : "day  ", cases[i].fs1, r.decisions, r.first_ratio,
               r.old_jump_n, r.held, r.open_frame, r.open_ms,
               r.by == TALKMAN_FRONT_START_BY_SETTLED ? "settled" : r.by == TALKMAN_FRONT_START_BY_TIMEOUT ? "timeout" : "never");
        /* Hand-over never before the native ramp has run: SOF >= 14 and > 300 ms. */
        assert(r.open_frame >= 14 && r.open_ms > 300.0 && r.open_ms < 1000.0);
    }
    puts("PASS replay of 7 recorded front starts (night/day, frontstart 0/1) through the hand-over gate");
    return 0;
}
