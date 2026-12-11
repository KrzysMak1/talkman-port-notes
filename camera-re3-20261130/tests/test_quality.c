#define _POSIX_C_SOURCE 200809L
#include "af_pdaf_wire.h"
#include "af_regions.h"
#include "TalkmanIsoSharpness.h"

#include <assert.h>
#include <stdio.h>

int main(void)
{
    struct af_pd_sample phase = {.magic = AF_PD_WIRE_MAGIC, .frame = 9,
        .identity = 0x20003, .received_us = 500000};
    assert(af_pd_sample_valid(&phase, 9, 0x20010, 500000));
    assert(af_pd_sample_valid(&phase, 9, 0, 700000));
    assert(!af_pd_sample_valid(&phase, 9, 0x20010, 700001));
    assert(!af_pd_sample_valid(&phase, 8, 0x20010, 500000));
    assert(!af_pd_sample_valid(&phase, 9, 0x30001, 500001));
    assert(!af_pd_sample_valid(&phase, 9, 0x20010, 499999));
    phase.motor = 2;
    assert(!af_pd_sample_valid(&phase, 9, 0x20010, 500000));

    const struct af_region sensor = {0, 0, 4000, 3000};
    const struct af_region view = {1000, 750, 2000, 1500};
    const struct af_region regions[] = {
        {0, 0, 400, 1000}, {800, 900, 600, 600}, {1800, 1300, 600, 600},
        {1000, 750, 65535, 65535},
    };
    assert(af_region_choose(regions, 1, view, sensor).width == 0);
    assert(af_region_choose(regions, 2, view, sensor).width == 400);
    struct af_region best = af_region_choose(regions, 4, view, sensor);
    assert(best.x == 1800 && best.y == 1300 && best.width == 600);
    assert(af_region_close(best, (struct af_region){1810,1310,600,600}, view));
    assert(!af_region_close(best, (struct af_region){1890,1310,600,600}, view));
    float out[4];
    af_region_normalize(out, best, view);
    assert(out[0] == 0.4f && out[2] == 0.3f);

    assert(talkmanWindowsStillPower(49) == 90);
    assert(talkmanWindowsStillPower(50) == 90);
    assert(talkmanWindowsStillPower(75) == 85);
    assert(talkmanWindowsStillPower(100) == 80);
    assert(talkmanWindowsStillPower(200) == 70);
    assert(talkmanWindowsStillPower(400) == 70);
    assert(talkmanWindowsStillPower(1600) == 60);
    assert(talkmanWindowsStillPower(3200) == 50);
    assert(talkmanWindowsStillPower(6400) == 50);
    assert(talkmanIsoEdgeStrength(3200, 12, 0, 12, 1) == 7);
    assert(talkmanIsoEdgeStrength(3200, 255, 0, 12, 1) == 255);
    assert(talkmanIsoEdgeStrength(100, 12, 0, 12, 0) == 12);
    puts("PASS same-frame PDAF wire, ROI clipping and selection, manual ISO ASF");
}
