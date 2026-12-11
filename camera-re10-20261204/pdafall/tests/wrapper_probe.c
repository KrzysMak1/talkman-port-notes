/* Adapt the existing RE5 standalone ARM32 probe to the all-mode entry point. */
#ifdef PDAFALL_RED
#define run_pdaf_probe run_re5_pdaf_probe
#include "pdaf_wrapper_probe.c"
#undef run_pdaf_probe
#else
#include "re5-shims.h"
#endif

int run_pdaf_probe(struct ducati_sensor_lib *lib, unsigned all)
{
#ifdef PDAFALL_RED
    (void)all;
    return run_re5_pdaf_probe(lib, 3);
#else
    if (all == 2) {
        int result = program_pdaf_bottom_lines(lib, 1);
        return result ? result : talkman_apply_windows_geometry(lib);
    }
    return program_pdaf_bottom_lines(lib, all != 0);
#endif
}
