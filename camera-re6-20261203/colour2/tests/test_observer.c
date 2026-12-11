#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <sys/mman.h>
#include "contrast_ioctl_observer.h"

struct packet {
    struct vfe_list32 nodes[9];
    struct vfe_reg32 regs[9][2];
    uint32_t data[9][64];
};

static int read_fixture(void *out, const void *input, size_t bytes)
{
    if ((uintptr_t)input < 4096)
        return 1;
    memcpy(out, input, bytes);
    return 0;
}

int main(void)
{
    struct packet *p = mmap(NULL, sizeof(*p), PROT_READ | PROT_WRITE,
                            MAP_PRIVATE | MAP_ANONYMOUS | MAP_32BIT, -1, 0);
    assert(p != MAP_FAILED);
    for (unsigned i = 0; i < 9; ++i) {
        p->nodes[i] = (struct vfe_list32){
            {1, 0, (uintptr_t)p->data[i], (uintptr_t)p->regs[i]},
            i == 8 ? 0 : (uintptr_t)&p->nodes[i+1], sizeof(p->nodes[i])
        };
    }
    p->nodes[0].cfg.data = 0; /* A mask command may have no cfg_data. */
    p->nodes[1].cfg.num_cfg = p->nodes[3].cfg.num_cfg = 2;
    p->nodes[1].cfg.cmd_len = p->nodes[3].cfg.cmd_len = 4;
    for (unsigned i = 1; i <= 3; i += 2) {
        p->regs[i][0] = (struct vfe_reg32){0x910, 0, 4, 1};
        p->regs[i][1] = (struct vfe_reg32){0x914, 4, 4, 1};
    }
    p->data[1][0] = 0x113;
    p->data[3][0] = 0x100;
    p->nodes[2].cfg.cmd_len = 0x100;
    p->regs[2][0] = (struct vfe_reg32){0, 0, 0x100, 5};
    p->data[2][0] = 101;
    p->data[2][32] = 202;
    p->data[2][63] = 303;
    p->data[4][0] = 1;

    const struct vfe_reg32 direct[] = {
        {0x63c, 0, 4, 0}, {0x58c, 0, 8, 0}, {0x5d0, 0, 0x34, 0},
        {0x694, 0, 0x88, 0}, {0x694, 0, 0x84, 0}
    };
    for (unsigned i = 0; i < sizeof(direct)/sizeof(*direct); ++i) {
        p->regs[i+4][0] = direct[i];
        p->nodes[i+4].cfg.cmd_len = direct[i].length;
    }

    struct contrast_observation out[TALKMAN_COLOUR_WRITE_COUNT] = {0};
    contrast_extract_writes(p->nodes, out, read_fixture);
    for (unsigned i = 0; i < TALKMAN_COLOUR_WRITE_COUNT; ++i) {
        if (out[i].count != 1)
            fprintf(stderr, "block %u count %u\n", i, out[i].count);
        assert(out[i].count == 1);
    }
    const struct contrast_observation *la = out + TALKMAN_COLOUR_LA_DMI;
    assert(la->node == 2 && la->bank == 1 && la->bytes == 256 && la->selector_bytes == 4);
    assert(la->first == 101 && la->middle == 202 && la->last == 303);
    assert(out[TALKMAN_COLOUR_LA_BANK].bank == 1);

    p->data[1][0] = 0x119; /* A different use of the shared DMI port. */
    memset(out, 0, sizeof(out));
    contrast_extract_writes(p->nodes, out, read_fixture);
    assert(!la->count && out[TALKMAN_COLOUR_LA_BANK].count == 1);

    p->data[1][0] = 0x112;
    p->nodes[2].cfg.data = 4;
    memset(out, 0, sizeof(out));
    contrast_extract_writes(p->nodes, out, read_fixture);
    assert(!la->count && out[TALKMAN_COLOUR_CC].count == 1);
    munmap(p, sizeof(*p));
    puts("PASS Clark LA DMI filters, WB/CC/SCE packets and unavailable payload");
    return 0;
}
