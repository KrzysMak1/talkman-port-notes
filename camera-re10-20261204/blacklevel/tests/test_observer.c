#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include "blacklevel_ioctl_observer.h"

struct result {
    unsigned count;
    struct blacklevel_write writes[2];
};

static void collect(const struct blacklevel_write *write, void *context)
{
    struct result *result = context;
    assert(result->count < 2);
    result->writes[result->count++] = *write;
}

static int copy_fixture(void *out, const void *in, size_t n)
{
    if ((uintptr_t)in < 4096)
        return 1;
    memcpy(out, in, n);
    return 0;
}

int main(int argc, char **argv)
{
    assert(argc == 2);
    FILE *fixture = fopen(argv[1], "rb");
    assert(fixture);
    struct vfe_reg32 bpc, linear[6];
    assert(fread(&bpc, sizeof(bpc), 1, fixture) == 1);
    assert(fread(linear, sizeof(linear), 1, fixture) == 1);
    assert(fclose(fixture) == 0);

    /* Non-PIE static storage models the ARM32 pointers on the host. */
    static struct vfe_list32 nodes[2];
    static struct vfe_reg32 cmds[7];
    static uint32_t bpc_data[4] = {0x6020, 0x00500802, 0x00500802, 0x00005002};
    static uint32_t linear_data[57];
    cmds[0] = bpc;
    memcpy(cmds + 1, linear, sizeof(linear));
    for (unsigned i = 0; i < 4; ++i)
        linear_data[41 + 4*i] = 0x2400000 | (0x100 + i);

    nodes[0] = (struct vfe_list32){{1, sizeof(bpc_data),
        (uintptr_t)bpc_data, (uintptr_t)cmds}, (uintptr_t)(nodes + 1), sizeof(*nodes)};
    nodes[1] = (struct vfe_list32){{6, sizeof(linear_data),
        (uintptr_t)linear_data, (uintptr_t)(cmds + 1)}, 0, 0};
    struct result result = {0};
    blacklevel_extract_writes(nodes, copy_fixture, collect, &result);
    assert(result.count == 2);
    assert(result.writes[0].block == BLACKLEVEL_BPC && result.writes[0].node == 0);
    assert(!memcmp(result.writes[0].words, bpc_data, sizeof(bpc_data)));
    assert(result.writes[1].block == BLACKLEVEL_LINEAR && result.writes[1].node == 1);
    assert(result.writes[1].lut_hash == 0x725c3305);
    for (unsigned i = 0; i < 4; ++i)
        assert(result.writes[1].words[i] == linear_data[41 + 4*i]);

    result.count = 0;
    cmds[0].offset += 4;
    cmds[3].data_offset += 4;
    blacklevel_extract_writes(nodes, copy_fixture, collect, &result);
    assert(result.count == 0);
    cmds[0] = bpc;
    nodes[0].cfg.data = 1;
    blacklevel_extract_writes(nodes, copy_fixture, collect, &result);
    assert(result.count == 0);
    nodes[0].cfg.data = (uintptr_t)bpc_data;
    nodes[0].next_size--;
    blacklevel_extract_writes(nodes, copy_fixture, collect, &result);
    assert(result.count == 1);
    result.count = 0;
    blacklevel_extract_writes(NULL, copy_fixture, collect, &result);
    assert(result.count == 0);
    puts("PASS VFE BPC and LINEAR packets, wrong descriptors, EFAULT and short list");
}
