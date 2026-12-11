#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <sys/mman.h>
#include "contrast_ioctl_observer.h"

struct packet {
    struct vfe_list32 nodes[13];
    struct vfe_reg32 regs[13][5];
    uint32_t data[13][259];
};

static const struct packet *fixture;

static int read_fixture(void *out, const void *input, size_t bytes)
{
    uintptr_t at = (uintptr_t)input, start = (uintptr_t)fixture;
    if (at < start || bytes > sizeof(*fixture) || at - start > sizeof(*fixture) - bytes)
        return 1;
    memcpy(out, input, bytes);
    return 0;
}

int main(void)
{
    struct packet *p = mmap(NULL, sizeof(*p), PROT_READ | PROT_WRITE,
                            MAP_PRIVATE | MAP_ANONYMOUS | MAP_32BIT, -1, 0);
    assert(p != MAP_FAILED);
    fixture = p;
    for (unsigned i = 0; i < 13; ++i) {
        p->nodes[i] = (struct vfe_list32){
            {1, 0, (uintptr_t)p->data[i], (uintptr_t)p->regs[i]},
            i == 12 ? 0 : (uintptr_t)&p->nodes[i+1], sizeof(p->nodes[i])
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

    p->nodes[9].cfg.cmd_len = 36;
    p->regs[9][0] = (struct vfe_reg32){0x640, 0, 36, 0};
    p->nodes[10].cfg.num_cfg = 5;
    p->nodes[10].cfg.cmd_len = 0x40c;
    const struct vfe_reg32 gamma[] = {
        {0x910, 0, 4, 1}, {0x914, 4, 4, 1}, {0x10, 12, 0x400, 5},
        {0x910, 8, 4, 1}, {0x914, 4, 4, 1},
    };
    memcpy(p->regs[10], gamma, sizeof(gamma));
    p->data[10][0] = 0x10c;
    p->data[10][2] = 0x100;
    p->data[10][3] = 21;
    p->data[10][131] = 42;
    p->data[10][258] = 63;
    p->nodes[11].cfg.cmd_len = 4;
    p->regs[11][0] = (struct vfe_reg32){0x638, 0, 4, 0};
    p->data[11][0] = 2;
    p->nodes[12].cfg.num_cfg = 3;
    p->nodes[12].cfg.cmd_len = 4;
    p->regs[12][0] = (struct vfe_reg32){0x668, 0x07ffffff, 0x01234567, 3};
    p->regs[12][1] = (struct vfe_reg32){0x66c, 0x07ffffff, 0x07654321, 3};
    p->regs[12][2] = (struct vfe_reg32){0x664, 0, 4, 0};
    p->data[12][0] = 0x43215678;
    p->data[5][0] = 0x1200080;
    p->data[6][9] = 0x7ff;
    p->data[6][12] = 2;

    struct contrast_observation out[TALKMAN_COLOUR_WRITE_COUNT] = {0};
    contrast_extract_writes(p->nodes, out, read_fixture);
    for (unsigned i = 0; i < TALKMAN_COLOUR_WRITE_COUNT; ++i) {
        if (i == TALKMAN_COLOUR_GAMMA_G || i == TALKMAN_COLOUR_GAMMA_R) {
            assert(!out[i].count);
            continue;
        }
        if (out[i].count != 1)
            fprintf(stderr, "block %u count %u\n", i, out[i].count);
        assert(out[i].count == 1);
    }
    const struct contrast_observation *la = out + TALKMAN_COLOUR_LA_DMI;
    assert(la->node == 2 && la->bank == 1 && la->bytes == 256 && la->selector_bytes == 4);
    assert(la->first == 101 && la->middle == 202 && la->last == 303);
    assert(out[TALKMAN_COLOUR_LA_BANK].bank == 1);

    const struct contrast_observation *gamma_b = out + TALKMAN_COLOUR_GAMMA_B;
    assert(gamma_b->bank == 1 && gamma_b->bytes == 1024);
    assert(gamma_b->first == 21 && gamma_b->middle == 42 && gamma_b->last == 63);
    assert(out[TALKMAN_COLOUR_GAMMA_BANK].bank == 2);
    assert(out[TALKMAN_COLOUR_WB].colour_words[0] == 0x1200080);
    assert(out[TALKMAN_COLOUR_CC].colour_words[9] == 0x7ff);
    assert(out[TALKMAN_COLOUR_CC].colour_words[12] == 2);
    assert(out[TALKMAN_COLOUR_CS].bytes == 20);
    assert(out[TALKMAN_COLOUR_CS].first == 0x43215678);
    assert(out[TALKMAN_COLOUR_CS].middle == 0x01234567);
    assert(out[TALKMAN_COLOUR_CS].last == 0x07654321);

    p->regs[10][2].data_offset = 8; /* Wrong payload field. */
    p->regs[12][1].offset = 0x670; /* Wrong masked register. */
    p->data[1][0] = 0x119; /* A different use of the shared DMI port. */
    memset(out, 0, sizeof(out));
    contrast_extract_writes(p->nodes, out, read_fixture);
    assert(!la->count && out[TALKMAN_COLOUR_LA_BANK].count == 1 && !gamma_b->count);

    assert(!out[TALKMAN_COLOUR_CS].count);

    p->data[1][0] = 0x112;
    p->nodes[2].cfg.data = 4;
    memset(out, 0, sizeof(out));
    contrast_extract_writes(p->nodes, out, read_fixture);
    assert(!la->count && out[TALKMAN_COLOUR_CC].count == 1);
    munmap(p, sizeof(*p));
    puts("PASS Clark LA/Gamma DMI, WB/CC/CE/CS/SCE and invalid packet filters");
    return 0;
}
