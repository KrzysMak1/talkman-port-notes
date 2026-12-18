/* Offline verification of the RE16 PDAF fixes (P0-1, P0-5) on REAL phone grids.
 *
 * Grids come from the PDAF_GRID log lines of S6/S7/V0 (lens sweeping 650..1400
 * DAC, scene static, DCC12 layout) via camera-re15-20261210/tests/grids_from_log.py;
 * slopes from the owner's NVM. Everything below calls the shipped af_pdaf.h
 * functions; only the "Neon promote" strategy is a local reference of the
 * rejected idea so that its cost can be measured next to the shipped code.
 *
 * The engine model is the Windows consumer qccamcore:0x4f1dd4 (also run under
 * Unicorn by test_pdaf_nips_unicorn.py): among cells with conf > 0xe5 take the
 * MINIMUM defocus, target = physical - minDefocus. */
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "af_pdaf.h"

#define MAXF 1200
static struct af_pd_grid grids[MAXF];
static int dacs[MAXF];
static unsigned nframes;
static uint16_t slopes[AF_PD_CLARK_SLOPES];
static const enum af_pd_layout L = AF_PD_LAYOUT_DCC12;

static void load_nvm_slopes(const char *path)
{
    uint8_t nvm[1932];
    FILE *f = fopen(path, "rb");
    assert(f != NULL);
    assert(fread(nvm, 1, sizeof(nvm), f) == sizeof(nvm));
    fclose(f);
    assert(af_pd_eaca_slopes(slopes, nvm, sizeof(nvm)) == 0);
}

static void load_grids(const char *path)
{
    FILE *f = fopen(path, "r");
    assert(f != NULL);
    char hex[2048];
    int dac;
    nframes = 0;
    while (nframes < MAXF && fscanf(f, "%d %2047s", &dac, hex) == 2) {
        if (strlen(hex) != 2 * AF_PD_COMPACT_BYTES)
            continue;
        uint8_t compact[AF_PD_COMPACT_BYTES];
        for (unsigned i = 0; i < AF_PD_COMPACT_BYTES; ++i) {
            unsigned b = 0;
            assert(sscanf(hex + 2 * i, "%2x", &b) == 1);
            compact[i] = (uint8_t)b;
        }
        assert(af_pd_decode(&grids[nframes], compact, sizeof(compact)) == 0);
        dacs[nframes++] = dac;
    }
    fclose(f);
    assert(nframes > 200);
}

static int cmp_int(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

/* Windows consumer: min defocus over cells with conf >= 230; 1 if any. */
static int engine_min_defocus(const struct af_pd_vectors *v, int32_t *out)
{
    int found = 0;
    for (unsigned i = 0; i < AF_PD_CELLS; ++i)
        if (v->confidence[i] >= AF_PD_NIPS_MIN_CONFIDENCE && (!found || v->defocus[i] < *out)) {
            *out = v->defocus[i];
            found = 1;
        }
    return found;
}

enum strategy { STOCK, NEON_PROMOTE, CONSENSUS };

/* Rejected variant (Neon): every valid cell with conf >= min_conf is promoted
 * to 230 and the engine then takes the minimum over all of them. */
static unsigned neon_promote(struct af_pd_vectors *v, const struct af_pd_grid *g,
                             uint32_t physical, unsigned min_conf)
{
    unsigned usable = 0;
    for (int col = 0; col < AF_PD_COLUMNS; ++col)
        for (int row = 0; row < AF_PD_ROWS; ++row) {
            const unsigned i = col * AF_PD_ROWS + row;
            if (af_pd_cell_excluded(v, g, physical, L, 0, 0, col, row))
                v->confidence[i] = 0;
            else if (v->confidence[i] >= min_conf) {
                v->confidence[i] = AF_PD_NIPS_MIN_CONFIDENCE;
                ++usable;
            }
        }
    return usable;
}

static int frame_target(unsigned k, enum strategy st, int *target)
{
    struct af_pd_vectors v;
    af_pd_windows_vectors_orient(&v, &grids[k], slopes, L, 0);
    unsigned usable;
    if (st == STOCK)
        usable = af_pd_limit_vectors_conf(&v, &grids[k], (uint32_t)dacs[k], L, 0, 0, AF_PD_NIPS_MIN_CONFIDENCE);
    else if (st == NEON_PROMOTE)
        usable = neon_promote(&v, &grids[k], (uint32_t)dacs[k], AF_PD_OPTIN_MIN_CONFIDENCE);
    else
        usable = af_pd_limit_vectors_conf(&v, &grids[k], (uint32_t)dacs[k], L, 0, 0, AF_PD_OPTIN_MIN_CONFIDENCE);
    int32_t md = 0;
    if (!usable || !engine_min_defocus(&v, &md))
        return 0;
    *target = dacs[k] - md;
    return 1;
}

/* Focus of the scene: median per-cell target over the confident (>= 160) cells. */
static int estimate_focus(void)
{
    static int t[MAXF * AF_PD_CELLS];
    unsigned n = 0;
    for (unsigned k = 0; k < nframes; ++k)
        for (int col = 0; col < AF_PD_COLUMNS; ++col)
            for (int row = 0; row < AF_PD_ROWS; ++row) {
                const struct af_pd_cell *c = &grids[k].cells[row * AF_PD_COLUMNS + col];
                if (c->phase == -512 || c->confidence < 160 || !af_pd_window_valid(col, row, L))
                    continue;
                t[n++] = dacs[k] - af_pd_window_defocus(slopes, c->phase, col, row, L);
            }
    assert(n > 100);
    qsort(t, n, sizeof(int), cmp_int);
    return t[n / 2];
}

struct stats {
    unsigned far_frames, far_out, near_frames, near_out, wrong, within60;
    int median_err, near_max_err;
};

static struct stats evaluate(enum strategy st, int focus)
{
    struct stats s = {0};
    static int errs[MAXF];
    unsigned ne = 0;
    for (unsigned k = 0; k < nframes; ++k) {
        const int off = abs(dacs[k] - focus);
        int target = 0;
        if (off >= 100) {
            ++s.far_frames;
            if (frame_target(k, st, &target)) {
                ++s.far_out;
                const int e = target - focus;
                errs[ne++] = e;
                s.within60 += abs(e) < 60;
                s.wrong += (focus - dacs[k]) * (target - dacs[k]) < 0;
            }
        } else if (off < 40) {
            ++s.near_frames;
            if (frame_target(k, st, &target)) {
                ++s.near_out;
                if (abs(target - focus) > s.near_max_err)
                    s.near_max_err = abs(target - focus);
            }
        }
    }
    if (ne) {
        qsort(errs, ne, sizeof(int), cmp_int);
        s.median_err = errs[ne / 2];
    }
    return s;
}

static void test_p05_y0(void)
{
    /* Clark tables (checked against the .so by test_pdaf_clark_y0.py): modes 0/1
     * (5344x4016) 0x3152=0x0058, modes 2/5 (5344x3006, crop 504) 0x00e0. */
    assert(AF_PD_FULL_Y0 == 88 && AF_PD_WIDE_Y0 == 224 && AF_PD_CLARK_Y0 == 224);
    assert(af_pd_window_y0(AF_PD_LAYOUT_FULL) == 88);
    assert(af_pd_window_y0(AF_PD_LAYOUT_FULL_WIN_5344) == 88);
    assert(af_pd_window_y0(AF_PD_LAYOUT_FULL_WIN_4992) == 88);
    assert(af_pd_window_y0(AF_PD_LAYOUT_WIDE) == 224);
    /* LEGACY is only reachable for WIDE frames (bridge pd_layout_ok) -> WIDE origin. */
    assert(af_pd_window_y0(AF_PD_LAYOUT_LEGACY) == 224);
    /* The WIDE (crop 504 + 224) and FULL (88) lattices coincide on the NVM knots:
     * row r of WIDE sits at the same sensor Y as row r+2 of FULL. */
    for (int row = 0; row < 8; ++row) {
        int wx, wy, fx, fy;
        af_pd_window_center(3, row, AF_PD_LAYOUT_WIDE, &wx, &wy);
        af_pd_window_center(3, row + 2, AF_PD_LAYOUT_FULL, &fx, &fy);
        assert(wx == fx && wy == fy);
    }
    /* FULL: all 12 rows fit 5344x4016 (88 + 12*320 = 3928); WIDE: 8 rows of 3008. */
    for (int row = 0; row < AF_PD_ROWS; ++row) {
        assert(af_pd_window_valid(5, row, AF_PD_LAYOUT_FULL) == 1);
        assert(af_pd_window_valid(5, row, AF_PD_LAYOUT_WIDE) == (row < 8));
    }
    /* The native DCC layouts used on the phone do not depend on y0 at all. */
    const struct talkman_native_mode *m = af_pd_layout_mode(L);
    assert(m != NULL);
    puts("PASS [P0-5] y0: FULL*=88 (Clark modes 0/1), WIDE=LEGACY=224 (modes 2/5); DCC12 native geometry independent of y0");
}

static void test_conf_parser(void)
{
    assert(af_pd_parse_min_confidence(NULL) == 230);
    assert(af_pd_parse_min_confidence("") == 230);
    assert(af_pd_parse_min_confidence("0") == 230);
    assert(af_pd_parse_min_confidence("1") == 120);
    assert(af_pd_parse_min_confidence("40") == 40);
    assert(af_pd_parse_min_confidence("120") == 120);
    assert(af_pd_parse_min_confidence("230") == 230);
    assert(af_pd_parse_min_confidence("39") == 230);
    assert(af_pd_parse_min_confidence("231") == 230);
    assert(af_pd_parse_min_confidence("2") == 230);
    assert(af_pd_parse_min_confidence("-10") == 230);
    assert(af_pd_parse_min_confidence("abc") == 230);
    assert(af_pd_parse_min_confidence("120x") == 230);
    puts("PASS [P0-1] pdafconf parser (default/0 -> 230, 1 -> 120, 40..230 explicit, junk -> 230)");
}

static void test_cell_semantics(const char *label)
{
    unsigned invalid = 0, nonzero_invalid_conf = 0, valid = 0, at_limit = 0;
    int max_abs = 0;
    for (unsigned k = 0; k < nframes; ++k)
        for (unsigned i = 0; i < AF_PD_CELLS; ++i) {
            const struct af_pd_cell *c = &grids[k].cells[i];
            if (c->phase == -512) {
                ++invalid;
                nonzero_invalid_conf += c->confidence != 0;
            } else {
                ++valid;
                if (abs(c->phase) > max_abs) max_abs = abs(c->phase);
                at_limit += abs(c->phase) >= 470;
            }
        }
    /* -512 is the hardware "no correlation" code (always conf 0), valid phases never
     * reach it: the range is clamped at +-480 and only ~1-2 % of the valid cells sit
     * there, so -512 is neither saturation nor a scaling artefact. */
    assert(nonzero_invalid_conf == 0);
    assert(max_abs <= 480);
    assert(100.0 * at_limit / valid < 3.0);
    printf("PASS [P0-1] %s cells: invalid(-512)=%u all conf==0; valid=%u max|phase|=%d, |phase|>=470: %.1f%%\n",
           label, invalid, valid, max_abs, 100.0 * at_limit / valid);
}

static void test_center_cell(const char *label, int focus)
{
    unsigned oof = 0, c86 = 0, rep_ok = 0;
    for (unsigned k = 0; k < nframes; ++k) {
        if (abs(dacs[k] - focus) < 100)
            continue;
        ++oof;
        c86 += grids[k].cells[6 * AF_PD_COLUMNS + 8].phase != -512;
        struct af_pd_rep rep;
        if (af_pd_select_representative(&grids[k], L, 0, &rep)) {
            assert(rep.phase != -512 && rep.confidence > 0);
            ++rep_ok;
        }
    }
    assert(100.0 * rep_ok / oof >= 95.0);
    printf("PASS [P0-1] %s diagnostics: cell(8,6) valid in %.0f%% of frames (scene texture), representative cell valid in %.0f%%\n",
           label, 100.0 * c86 / oof, 100.0 * rep_ok / oof);
}

static void run_recording(const char *label, const char *path, double stock_cov_lo, double stock_cov_hi,
                          double cons_cov_min, double cons_within_min, int promote_expect_wrong)
{
    load_grids(path);
    test_cell_semantics(label);
    const int F = estimate_focus();
    test_center_cell(label, F);
    struct stats s0 = evaluate(STOCK, F), s1 = evaluate(NEON_PROMOTE, F), s2 = evaluate(CONSENSUS, F);
    assert(s0.far_frames > 100);
    const double c0 = 100.0 * s0.far_out / s0.far_frames, c1 = 100.0 * s1.far_out / s1.far_frames,
                 c2 = 100.0 * s2.far_out / s2.far_frames;
    printf("  %s focus~%d DAC, %u frames >=100 DAC off focus (%u within 40)\n", label, F, s0.far_frames, s0.near_frames);
    printf("    stock 230 min      : coverage %5.1f%%  median err %+4d  |err|<60 %5.1f%%  wrong-dir %u | near-focus max err %d (%u/%u)\n",
           c0, s0.median_err, s0.far_out ? 100.0 * s0.within60 / s0.far_out : 0.0, s0.wrong, s0.near_max_err, s0.near_out, s0.near_frames);
    printf("    >=120 promote+min  : coverage %5.1f%%  median err %+4d  |err|<60 %5.1f%%  wrong-dir %u | near-focus max err %d (%u/%u)  [rejected]\n",
           c1, s1.median_err, 100.0 * s1.within60 / s1.far_out, s1.wrong, s1.near_max_err, s1.near_out, s1.near_frames);
    printf("    >=120 consensus    : coverage %5.1f%%  median err %+4d  |err|<60 %5.1f%%  wrong-dir %u | near-focus max err %d (%u/%u)  [shipped, opt-in]\n",
           c2, s2.median_err, 100.0 * s2.within60 / s2.far_out, s2.wrong, s2.near_max_err, s2.near_out, s2.near_frames);
    /* the stock gate is unreachable (or half-reachable) on these scenes */
    assert(c0 >= stock_cov_lo && c0 <= stock_cov_hi);
    /* consensus: far better coverage, unbiased, never the wrong way, accurate when it speaks */
    assert(c2 >= cons_cov_min && c2 > c0);
    assert(abs(s2.median_err) <= 20);
    assert(100.0 * s2.within60 / s2.far_out >= cons_within_min);
    assert(s2.wrong == 0);
    /* promote+min (Neon): biased high (overshoot) and much less accurate than consensus */
    assert(s1.median_err >= 25 || s1.wrong >= (unsigned)promote_expect_wrong);
    assert(100.0 * s1.within60 / s1.far_out < 100.0 * s2.within60 / s2.far_out - 10.0);
    assert(s1.wrong >= (unsigned)promote_expect_wrong);
    /* near focus the jump target stays inside the contrast-AF refinement range */
    assert(s2.near_max_err <= 60);
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IOLBF, 0);
    assert(argc == 5);
    load_nvm_slopes(argv[1]);
    test_p05_y0();
    test_conf_parser();
    run_recording("S6-vaf-pdaf", argv[2], 45.0, 75.0, 85.0, 85.0, 0);
    run_recording("S7-vaf-dt",   argv[3], 0.0, 10.0, 35.0, 78.0, 10);
    run_recording("V0-base",     argv[4], 0.0, 15.0, 80.0, 85.0, 0);
    puts("ALL C PDAF TESTS PASSED");
    return 0;
}
