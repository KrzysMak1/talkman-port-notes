#include <assert.h>
#include <stdio.h>
#include "startup_wb.h"

/* Same statements as original_awb_frame() in original_awb_engine.h (the Python
 * check below pins the source text). */
static void controls_for(int re16_controls, int startup_no_iir, uint32_t preview_control, uint32_t controls[4])
{
    controls[0] = preview_control; controls[1] = controls[2] = controls[3] = 0;
    if (re16_controls) { controls[0] = 0; controls[1] = 1; }
    talkman_awb_start_controls(startup_no_iir, controls);
}

int main(void)
{
    uint32_t c[4];
    /* Stock AWB (no property): preview control 1, frame skipping on. */
    controls_for(0, 0, 1, c);
    assert(c[0] == 1 && c[1] == 0 && c[2] == 0 && c[3] == 0);
    /* Startup property only: no skipping inside the window ... */
    controls_for(0, 1, 1, c);
    assert(c[0] == 1 && c[1] == 1 && c[2] == 0 && c[3] == 0);
    /* ... and exactly the stock controls again after it (rounds 1-3 kept {0,1}). */
    controls_for(0, 0, 1, c);
    assert(c[0] == 1 && c[1] == 0);
    /* re16.awb=1: {0,1} for the whole session, {1,1} while the window is open. */
    controls_for(1, 0, 1, c);
    assert(c[0] == 0 && c[1] == 1);
    controls_for(1, 1, 1, c);
    assert(c[0] == 1 && c[1] == 1);
    puts("PASS AWB controls: startup property is limited to its window, re16.awb unchanged");
    return 0;
}
