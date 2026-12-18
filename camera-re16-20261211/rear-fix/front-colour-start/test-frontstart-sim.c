/* Closed-loop start-up simulation of the front AE, scene by scene.
 *
 * Model (calibrated on the recordings ab, ab2, ab3):
 *  - the sensor shows the exposure programmed at SOF k in frame k+3;
 *  - BHIST mean = clip(a*P - 2) with a per-scene brightness a, noise floor 0.5,
 *    knee at 135 (night: 31 at 214 ms*gain, 136 at 1056; day: 33 at 1056);
 *  - native AE: 19 ms*gain for SOF 4-5, then ramps up to 2.2x per SOF towards the
 *    scene exposure without overshoot (night 19,19,30,62,91,134,204,262; day
 *    19,19,37,128,277,578,1204), maximum 1204 ms*gain;
 *  - Windows AE: first reply from the floor-level statistics is the maximum
 *    (4032 lines x 16 = 1056 ms*gain) in every scene, stale-labelled statistics
 *    (label = previous program), 8 SOF hold after an increase, slow decay.
 * Policies: 0 = frontstart=0 (take Windows at the first reply), 1 = round 3 (280 ms*gain
 * ceiling, reproduced here), 2 = the production gate/slew from front_start.h. */
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "front_start.h"

#define LLN 2750u
#define VTC 168000000u
#define NFR 90
#define PMAXN 1204.0
#define PMAXW 1056.0
#define TW 31.0

struct model { int delay; double native_exp, windows_gain; int hold; };
struct result { double over, under, worst_late; int bad, settle; };

static double clampd(double v, double lo, double hi) { return v < lo ? lo : v > hi ? hi : v; }
static double mean_of(double a, double p) { return clampd(a * p - 2.0, 0.5, 135.0); }

static double round3_ceiling(uint64_t el)
{
    if (el >= 2000000u)
        return 0;
    if (el > 850000u)
        return 380000.0 + (1056000.0 - 380000.0) * (el - 850000.0) / (2000000.0 - 850000.0);
    if (el > 350000u)
        return 280000.0 + 100000.0 * (el - 350000.0) / (850000.0 - 350000.0);
    return 280000.0;
}

static void run(int policy, double pstar, const struct model *m, struct result *out)
{
    const double a = (TW + 2.0) / pstar, ms_per_line = LLN * 1000.0 / VTC;
    double A[NFR] = {0}, N[NFR] = {0}, ph[NFR] = {0}, mm[NFR] = {0}, rq = 0, t = 0;
    int last_up = 0;
    struct talkman_front_start_ae st;
    talkman_front_start_begin(&st, 1000000);
    for (int k = 4; k < NFR; ++k) {
        ph[k] = k - m->delay >= 4 ? A[k - m->delay] : 19.0;
        mm[k] = mean_of(a, ph[k]);
        N[k] = k < 6 ? 19.0 : clampd(N[k - 1] * clampd(pow(pstar / N[k - 1], m->native_exp), 1 / 2.2, 2.2), 1.0, PMAXN);
        int have = 0;
        unsigned stats = 0;
        if (k >= 6) {
            stats = k - 1;
            const double target = A[stats - 1 < 4 ? 4 : stats - 1] * TW / mm[stats];
            if (!rq) {
                rq = clampd(target, 1.0, PMAXW);
                last_up = stats;
            } else {
                double step = pow(target / rq, m->windows_gain);
                if (step > 1.10)
                    last_up = stats;
                if (step < 1.0 && (int)stats < last_up + m->hold)
                    step = 1.0;
                rq = clampd(rq * clampd(step, 0.7, 2.0), 1.0, PMAXW);
            }
            have = 1;
        }
        const uint64_t now = 1000000 + (uint64_t)(t * 1000.0);
        double applied = N[k];
        if (policy == 0) {
            if (have)
                applied = rq;
        } else if (policy == 1) {
            applied = have ? rq : N[k];
            const double budget = round3_ceiling(now - 1000000) / 1000.0;
            if (budget > 0 && applied > budget)
                applied = budget;
        } else {
            const double nat = N[k] * 1000.0;
            talkman_front_start_note_native(&st, k, nat);
            int takeover;
            if (have && !talkman_front_start_gate(&st, now, stats, rq * 1000.0, nat, &takeover)) {
                const double cap = talkman_front_start_slew(&st, now, rq * 1000.0, nat);
                applied = cap / 1000.0;
                talkman_front_start_applied(&st, cap);
            } else {
                talkman_front_start_applied(&st, nat);
            }
        }
        A[k] = applied;
        const double expo = clampd(applied / clampd(applied / 66.0, 1.0, 16.0) / ms_per_line, 1, 4032) * ms_per_line;
        t += expo > 33.0 ? expo + 1.0 : 33.33;
    }
    out->over = -99;
    out->under = 99;
    out->bad = 0;
    out->settle = 10;
    out->worst_late = 0;
    for (int j = 10; j < 70; ++j) {
        const double ev = log2(ph[j] / pstar);
        out->over = ev > out->over ? ev : out->over;
        out->under = ev < out->under ? ev : out->under;
        if (fabs(ev) > 0.6) {
            ++out->bad;
            out->settle = j + 1;
        }
        if (j >= 24 && fabs(ev) > out->worst_late)
            out->worst_late = fabs(ev);
    }
}

int main(void)
{
    static const double scenes[] = {20, 40, 80, 150, 230, 400, 700, 985, 1500};
    const struct model nominal = {3, 0.5, 0.35, 8};
    struct result r0[9], r1[9], r2[9];
    puts("  scene P* (ms*gain) | policy 0: over/bad | round 3: under/bad | new: over/under/bad/settled(SOF)");
    for (unsigned i = 0; i < 9; ++i) {
        run(0, scenes[i], &nominal, r0 + i);
        run(1, scenes[i], &nominal, r1 + i);
        run(2, scenes[i], &nominal, r2 + i);
        printf("  %6.0f | %+.2f EV %2d | %+.2f EV %2d | %+.2f %+.2f EV %2d %2d\n", scenes[i], r0[i].over, r0[i].bad,
               r1[i].under, r1[i].bad, r2[i].over, r2[i].under, r2[i].bad, r2[i].settle);
    }
    /* The model reproduces what was measured. Night, frontstart=0: long overexposure.
     * Day, frontstart=0: fine. Day, round 3 ceiling: dark start rising for about a second. */
    assert(r0[4].over > 1.8 && r0[4].bad >= 10);
    assert(r0[7].over < 0.2 && r0[7].bad <= 1);
    assert(r1[7].under < -1.5 && r1[7].bad >= 10);
    /* The new policy: no scene with a long overexposure, never worse than the old ones in
     * the number of badly exposed frames (except for the SOFs the native ramp needs). */
    for (unsigned i = 0; i < 9; ++i) {
        assert(r2[i].over < 0.6);
        assert(r2[i].bad <= 6);
        assert(r2[i].settle <= 16);
        assert(r2[i].worst_late < 0.55);
        assert(r2[i].bad <= r0[i].bad + 5 && r2[i].bad <= r1[i].bad + 5);
    }
    assert(r0[4].bad - r2[4].bad >= 8);   /* night: >= 8 frames fewer */
    assert(r1[7].bad - r2[7].bad >= 10);  /* day:   >= 10 frames fewer than round 3 */

    /* Sensitivity: 81 variants of the delay, native ramp, Windows gain and hold. */
    static const int delays[] = {2, 3, 4};
    static const double nexp[] = {0.3, 0.5, 0.8}, wgain[] = {0.2, 0.35, 0.5};
    static const int holds[] = {4, 8, 12};
    double worst_over = -99, worst_late = 0;
    int worst_bad = 0, worst_settle = 0, worst_old = 0;
    for (int a = 0; a < 3; ++a)
        for (int b = 0; b < 3; ++b)
            for (int c = 0; c < 3; ++c)
                for (int d = 0; d < 3; ++d)
                    for (unsigned i = 0; i < 9; ++i) {
                        const struct model v = {delays[a], nexp[b], wgain[c], holds[d]};
                        struct result n, o;
                        run(2, scenes[i], &v, &n);
                        run(0, scenes[i], &v, &o);
                        worst_over = n.over > worst_over ? n.over : worst_over;
                        worst_bad = n.bad > worst_bad ? n.bad : worst_bad;
                        worst_settle = n.settle > worst_settle ? n.settle : worst_settle;
                        worst_late = n.worst_late > worst_late ? n.worst_late : worst_late;
                        worst_old = o.bad > worst_old ? o.bad : worst_old;
                    }
    printf("  81 model variants x 9 scenes, new policy: worst overexposure %+.2f EV, worst %d bad frames, latest settle SOF %d, worst error after SOF 24 %.2f EV (frontstart=0: %d bad frames)\n",
           worst_over, worst_bad, worst_settle, worst_late, worst_old);
    assert(worst_over < 0.7 && worst_bad <= 8 && worst_settle <= 20 && worst_late < 0.6);
    puts("PASS closed-loop front start simulation, 9 scenes (dim to bright) x 3 policies, 81 model variants");
    return 0;
}
