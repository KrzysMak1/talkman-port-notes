#include <assert.h>
#include <stdio.h>
#include "winmodes_policy.h"

int main(void)
{
    assert(win_fll(460800000, 6024, 1504, 3000, 86, 234) == 2549);
    assert(win_fll(460800000, 6024, 1504, 6000, 86, 234) == 1590);
    assert(win_fll(480000000, 6000, 100, 3000, 86, 234) == 2666);
    assert(win_fll(460800000, 6000, 100, 60000, 86, 234) == 234);
    assert(win_fll(460800000, 6024, 1504, 0, 86, 234) == 1590);
    assert(win_fll(0, 6024, 1504, 3000, 86, 234) == 0);
    assert(win_fll(460800000, 0, 1504, 3000, 86, 234) == 0);
    assert(win_fll(460800000, 6024, 1504, 1, 86, 234) == 0);
    assert(win_fll(460800000, 6024, 65535, 3000, 86, 234) == 0);
    assert(win_candidate(WIN_STILL, 4992, 3744, 3000) == 3);
    assert(win_candidate(WIN_STILL, 5344, 3008, 3000) == 2);
    assert(win_candidate(WIN_STILL, 5344, 3744, 3000) == 1);
    assert(win_candidate(WIN_STILL, 5350, 3008, 3000) == 0);
    assert(win_candidate(WIN_PREVIEW, 1920, 1080, 3000) == 11);
    assert(win_candidate(WIN_PREVIEW, 800, 600, 3000) == 12);
    assert(win_candidate(WIN_PREVIEW, 0, 0, 3000) == 0);
    assert(win_candidate(WIN_VIDEO, 1280, 720, 3000) == 11);
    assert(win_candidate(WIN_VIDEO, 1920, 1080, 3000) == 13);
    assert(win_candidate(WIN_VIDEO, 1920, 1080, 6000) == 10);
    assert(win_candidate(WIN_VIDEO, 3840, 2160, 3000) == 0);
    assert(win_candidate(WIN_VIDEO, 1920, 1080, 12000) == 0);
    assert(win_exact_still(0x000a, 5344, 3008, 2, 0, 3000) == 2);
    assert(win_exact_still(0x010a, 5344, 3008, 2, 0, 3000) == -1);
    assert(win_exact_still(0x001a, 5344, 3008, 2, 0, 3000) == -1);
    assert(win_exact_still(0x000a, 4992, 3744, 3, 0, 3000) == 0);
    assert(win_exact_still(0x000a, 4992, 3744, 3, 1, 3000) == -1);
    assert(win_exact_still(0x000a, 4992, 3744, 3, 0, 6000) == -1);
    assert(win_exact_still(0x000a, 1920, 1080, 2, 0, 3000) == -1);
    puts("PASS C policy, frame length bounds, exact still guard");
}
