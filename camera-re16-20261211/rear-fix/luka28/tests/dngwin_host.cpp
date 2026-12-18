#include "talkman_dng_win.h"
#include <cassert>
#include <cstdio>

int main() {
    // Includes both table selections, the start/end points and ISO beyond
    // the sensor-DG range, where the residual belongs to the ISP.
    const int isos[] = {50, 64, 100, 145, 200, 300, 399, 400, 800, 1600, 3200, 6400, 12800};
    for (unsigned front = 0; front < 2; ++front) {
        for (unsigned windowsSplit = 0; windowsSplit < 2; ++windowsSplit) {
            for (int iso : isos) {
                unsigned ag, dg;
                double noise[2];
                assert(talkman_dng_win_gains(front, iso, windowsSplit, &ag, &dg));
                talkman_dng_win_noise(front, ag, dg, noise);
                printf("%u %u %d %u %u %.17g %.17g %u\n", front, windowsSplit, iso, ag, dg,
                       noise[0], noise[1], talkman_dng_win_black(front, ag, dg));
            }
        }
    }

    unsigned ag, dg;
    assert(!talkman_dng_win_gains(false, 0, false, &ag, &dg));
    int32_t neutral[3];
    assert(talkman_dng_win_neutral(2.0f, 1.0f, 1.0f, 4.0f, neutral));
    assert(neutral[0] == 5000 && neutral[1] == 10000 && neutral[2] == 2500);
    assert(talkman_dng_win_neutral(1.0f, 1.0f, 1.2f, 2.0f, neutral));
    assert(neutral[0] == 11000 && neutral[2] == 5500);
    assert(!talkman_dng_win_neutral(0, 1, 1, 2, neutral));
    assert(!talkman_dng_win_neutral(NAN, 1, 1, 2, neutral));
    assert(!talkman_dng_win_neutral(2, 1, INFINITY, 2, neutral));
}
