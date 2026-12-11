#define _GNU_SOURCE
#include <assert.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
/* Native tests exercise the data policy. ARM build checks the real layout. */
#define _Static_assert(condition, message)
#include "clark_sensor_abi.h"
#undef _Static_assert
#include "winmodes_policy.h"

static int word(const struct ducati_setting *table, unsigned address)
{
    int hi = -1, lo = -1;
    for (unsigned i = 0; i < table->size; ++i) {
        if (table->regs[i].address == address)
            hi = table->regs[i].value;
        if (table->regs[i].address == address + 1)
            lo = table->regs[i].value;
    }
    return hi >= 0 && lo >= 0 ? 256 * hi + lo : -1;
}

#include "winmodes_dpcm.inc"

int main(int argc, char **argv)
{
    assert(argc == 2);
    (void)install_dpcm_modes;
    (void)dpcm_video_mode;
    int fd = open(argv[1], O_RDONLY);
    assert(fd >= 0);
    assert(win_candidate(WIN_RAW_BUNDLE, 5344, 3744, 3000) == 0);
    assert(win_dpcm_slot(WIN_STREAM_RAW, 1920, 1080, 11, 3000, 0, 13) == -1);
    assert(win_dpcm_slot(WIN_STREAM_SNAPSHOT, 1920, 1080, 11, 3000, 0, 13) == -1);
    assert(win_dpcm_slot(WIN_STREAM_VIDEO | WIN_STREAM_SNAPSHOT, 3840, 2160, 13, 3000, 0, 13) == -1);
    assert(win_dpcm_slot(2, 1920, 1080, win_candidate(WIN_PREVIEW, 1920, 1080, 3000), 3000, 0, 13) == 7);
    assert(win_dpcm_slot(2, 1440, 1080, win_candidate(WIN_PREVIEW, 1440, 1080, 3000), 3000, 0, 13) == 8);
    assert(win_dpcm_slot(WIN_STREAM_VIDEO, 2112, 1188, win_candidate(WIN_VIDEO, 2112, 1188, 3000), 3000, 0, 13) == 9);
    assert(win_dpcm_slot(WIN_STREAM_VIDEO, 1920, 1080, win_candidate(WIN_VIDEO, 1920, 1080, 6000), 6000, 1, 10) == 9);
    assert(win_dpcm_slot(WIN_STREAM_VIDEO, 1920, 1080, 10, 6000, 1, 13) == -1);
    for (unsigned i = 0; i < 4; ++i) {
        struct ducati_reg regs[256] = {{0x0340, 0, 0}, {0x0341, 0, 0}};
        struct ducati_setting table = {.regs = regs, .size = 2};
        const struct win_dpcm_mode *spec = &win_dpcm_modes[i];
        assert(merge_dpcm_mode(fd, spec, &table) == 0);
        const unsigned fll = word(&table, 0x0340);
        assert(fll == (spec->fps == 60 ? 1646u : 3293u));
        printf("PASS DCC %u %ux%u bin=%u fll=%u fmt=0x%x\n",
               spec->id, spec->width, spec->height, spec->binning, fll, word(&table, 0x0112));
        struct win_dpcm_mode invalid = *spec;
        invalid.hash ^= 1;
        assert(merge_dpcm_mode(fd, &invalid, &table) != 0);
    }
    close(fd);
    puts("PASS RAW/still and 4K guards, viewfinder and 30/60 fps video selection");
}
