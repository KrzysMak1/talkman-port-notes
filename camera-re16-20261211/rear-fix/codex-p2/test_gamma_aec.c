#include <assert.h>
#include <stdio.h>
#include "gamma_live_ev.h"

int main(void)
{
    assert(talkman_gamma_ev_matches(6, 1.f));
    assert(talkman_gamma_ev_matches(-18, -3.f));
    assert(talkman_gamma_ev_matches(0, 0.f));
    assert(!talkman_gamma_ev_matches(6, 0.f));
    assert(!talkman_gamma_ev_matches(19, 19.f / 6.f));
    assert(!talkman_gamma_ev_matches(6, __builtin_nanf("")));
    puts("PASS gamma live EV: exact signed sixths, rejects stale, out-of-range and NaN");
}
